import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../data/database.dart';
import '../services/platform.dart';
import '../state/brew_state.dart';
import '../state/providers.dart';
import '../state/settings.dart';
import 'common.dart';
import 'log.dart' show BeanEditScreen;
import 'brew_scene.dart';
import 'theme.dart';
import 'tactile.dart';

/// Rehber modun nasıl açıldığı.
@immutable
class BrewLaunch {
  const BrewLaunch({
    this.recipe,
    this.recipeId,
    this.quick = false,
    this.longBrewId,
    this.people,
  });

  final Recipe? recipe;
  final String? recipeId;

  /// Hazırlık listesini atla (UC-07).
  final bool quick;

  /// Arka planda izlenen uzun demlemeyi tamamla (KHV-FR-BRW-009).
  final String? longBrewId;

  /// "Bugün kiminle?" kişi sayısı (KB-032).
  final int? people;
}

/// Rehber mod ve zamanlayıcı (UC-02, KHV-FR-BRW-001 - BRW-012,
/// KHV-HMI-001 - HMI-010, HMI-019 - HMI-023).
class GuidedBrewScreen extends ConsumerStatefulWidget {
  const GuidedBrewScreen({super.key, required this.launch});

  final BrewLaunch launch;

  @override
  ConsumerState<GuidedBrewScreen> createState() => _GuidedBrewScreenState();
}

enum _Phase { loading, checklist, running }

/// Rehber modda 1 m'den okunacak kalan süre ve hedef ağırlığın en küçük
/// yazı boyutu (sp). DIN 1450'ye göre 1 m için büyük harf yüksekliği 5 mm;
/// büyük harf yazı boyutunun ~0,7'si, 1 sp ≈ 0,16 mm → ≥ 45 sp
/// (KHV-NFR-007).
const guidedReadableSp = 48.0;

class _GuidedBrewScreenState extends ConsumerState<GuidedBrewScreen>
    with WidgetsBindingObserver {
  _Phase _phase = _Phase.loading;
  Recipe? _recipe;
  BrewTimer? _timer;
  String? _beanId;

  /// Ortak terazi arayüzü (KHV-ARC-007); MVP'de elle giriş.
  late final Scale _scale;
  final _guard = WeightGuard();
  StreamSubscription<WeightReading>? _weightSub;
  StreamSubscription<ScaleConnection>? _connSub;

  /// Hazırlıkta tartılan kahve (g); yalnız terazisi olana sorulur.
  double? _actualCoffeeG;
  LongBrew? _longBrew;
  final _checked = <int>{};
  Timer? _ticker;
  int _lastPersistMs = 0;
  int _lastStepStartMs = 0;
  bool _flash = false;
  final _safetyStep = <SafetyWarning, int>{};
  bool _finishing = false;

  /// Uygulama ekranı bilerek kapatıyor; geri hareketi kilidi kalkar.
  bool _leaving = false;
  final _controlsKey = GlobalKey();

  late final int Function() _clock = ref.read(monotonicMsProvider);

  int get _now => _clock();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scale = ref.read(scaleFactoryProvider)();
    unawaited(WakelockPlus.enable().catchError((Object _) {}));
    unawaited(_init());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    unawaited(_weightSub?.cancel());
    unawaited(_connSub?.cancel());
    unawaited(_scale.dispose());
    unawaited(WakelockPlus.disable().catchError((Object _) {}));
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Arka plana alınırken durumu sakla (KHV-NFR-003, KHV-HMI-040).
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      unawaited(_persist());
    }
    if (state == AppLifecycleState.paused) unawaited(_enterBackground());
    if (state == AppLifecycleState.resumed) unawaited(_cancelBackground());
  }

  static const _ongoingId = 900;
  static const _stepBaseId = 1000;
  static const _maxStepNotifications = 20;

  /// Sesli ve bildirimde kullanılan kısa adım komutu (KHV-HMI-007).
  static String _command(BrewStep s) {
    final w = s.targetWaterG;
    if (w != null && s.title.contains('dök')) {
      return '${formatNumber(w)} grama kadar dök';
    }
    return s.title;
  }

  /// Terazi akışını zamanlayıcıya bağlar (KHV-ARC-007). Canlı terazide
  /// ağırlık adımları ağırlıkla ilerler (KHV-FR-SCL-004); veri tutarsızsa
  /// otomatik ilerleme durur ve adım onaya döner (KHV-FR-SCL-005). Elle
  /// girişte adımlar mevcut tetikleyicileriyle ilerler.
  void _attachScale() {
    final t = _timer!;
    t.weightMode = _scale.isManual ? WeightMode.none : WeightMode.live;
    _weightSub ??= _scale.weights.listen((r) {
      if (!mounted) return;
      if (!_scale.isManual) {
        final before = _guard.autoAdvanceAllowed;
        _guard.feed(r);
        _applyGuard(before);
        _handle(t.feedWeight(_now, r.grams));
      }
      setState(() {});
    });
    _connSub ??= _scale.connection.listen((c) {
      if (!mounted || _scale.isManual) return;
      final before = _guard.autoAdvanceAllowed;
      _guard.onConnection(c);
      _applyGuard(before);
    });
  }

  void _applyGuard(bool wasAllowed) {
    final t = _timer;
    if (t == null || !wasAllowed || _guard.autoAdvanceAllowed) return;
    t.weightMode = WeightMode.degraded;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: _snackMargin(),
        content: Text(
          _guard.health == WeightHealth.disconnected
              ? 'Terazi bağlantısı koptu. Adımları dokunarak ilerletin.'
              : 'Terazi verisi tutarsız. Adımları dokunarak ilerletin.',
        ),
      ),
    );
    setState(() {});
  }

  Future<void> _enterWeight() async {
    final c = TextEditingController();
    final value = await showHudDialog<double>(
      context: context,
      builder: (ctx) => HudDialog(
        title: const Text('Terazide kaç gram görünüyor?'),
        // test: elle ağırlık girişi demleme kaydına
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(suffixText: 'g'),
          onSubmitted: (v) => Navigator.pop(ctx, parseNumber(v)),
        ),
        actions: [
          // test: elle ağırlık girişinde Vazgeç
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          // test: elle ağırlık girişi demleme kaydına
          FilledButton(
            onPressed: () => Navigator.pop(ctx, parseNumber(c.text)),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    final s = _scale;
    if (value != null && value >= 0 && s is ManualScale) s.enter(value);
  }

  /// Uygulama arka plana alınınca adım geçişlerini bildirim olarak planlar
  /// (KHV-FR-BRW-005) ve kilit ekranında kalan süreyi gösterir
  /// (KHV-HMI-022, Android).
  Future<void> _enterBackground() async {
    final t = _timer;
    final r = _recipe;
    if (t == null || r == null || _longBrew != null) return;
    final v = t.view(_now);
    if (v.finished) return;
    final prefs =
        (ref.read(settingsProvider).value ?? const AppSettings()).notifications;
    final n = ref.read(notificationsProvider);
    final wall = ref.read(clockProvider)();
    try {
      if (scheduleNotification(NotificationType.brewStep, wall, prefs) !=
          null) {
        for (final (i, tr)
            in t
                .upcomingTransitions(_now)
                .take(_maxStepNotifications)
                .indexed) {
          final next = tr.stepIndex < t.steps.length
              ? t.steps[tr.stepIndex]
              : null;
          await n.schedule(
            _stepBaseId + i,
            r.name,
            next == null ? 'Demleme bitti. Tadına bakın.' : _command(next),
            wall.add(Duration(milliseconds: tr.inMs)),
          );
        }
      }
      await n.showOngoing(
        _ongoingId,
        r.name,
        'Adım ${v.stepIndex + 1}/${v.stepCount}: ${_command(t.currentStep)}',
        endsAt: v.paused || v.stepRemainingMs == null
            ? null
            : wall.add(Duration(milliseconds: v.stepRemainingMs!)),
      );
    } on Object {
      // Bildirim izni yoksa rehber mod uygulama içi uyarılarla sürer
      // (KHV-HMI-037).
    }
  }

  Future<void> _cancelBackground() async {
    final n = ref.read(notificationsProvider);
    try {
      for (var i = 0; i < _maxStepNotifications; i++) {
        await n.cancel(_stepBaseId + i);
      }
      await n.cancel(_ongoingId);
    } on Object {
      // Yok sayılır.
    }
  }

  /// Adım geçişinde sesli komut; Türkçe ses yoksa uyarı tonu
  /// (KHV-HMI-007, KHV-FR-BRW-013).
  Future<void> _speak(BrewStep step) async {
    final s = ref.read(settingsProvider).value ?? const AppSettings();
    if (!s.voiceGuidance) return;
    // Sesli rehber özellik bayrağıyla kapatılabilir (KHV-ARC-006, KB-031).
    if (!(ref.read(contentProvider).value?.flag('tts') ?? true)) return;
    final speaker = ref.read(speakerProvider);
    try {
      await speaker.playThroughSilentSwitch(enabled: s.soundInSilentMode);
      // Türkçe ses yoksa sesli komut verilmez; uyarı sesi ancak ses kanalı
      // açıksa adım uyarısıyla zaten çalar. Kapalı ses kanalı hiçbir
      // yoldan ses çıkarmaz (KHV-FR-BRW-003, KB-036).
      if (await speaker.turkishAvailable()) {
        await speaker.speak(_command(step));
      }
    } on Object {
      // Ses motoru hatası rehber modu durdurmaz.
    }
  }

  /// Bildirime ihtiyaç duyan özellik ilk kullanıldığında, faydasını
  /// açıklayan ön izin ekranı (KHV-HMI-037). Ret ve kabul eşit ağırlıkta
  /// (KHV-HMI-039).
  Future<void> _prepare() async {
    final ctrl = ref.read(settingsProvider.notifier);
    final s = ref.read(settingsProvider).value ?? const AppSettings();
    if (!s.notificationPermissionAsked) {
      await ctrl.change((x) => x.copyWith(notificationPermissionAsked: true));
      if (!mounted) return;
      final allow = await showHudSheet<bool>(
        context: context,
        showDragHandle: true,
        builder: (c) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Telefon kilitliyken de haber verelim mi?',
                  style: Theme.of(c).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ekran kapandığında veya başka uygulamaya geçtiğinizde adım '
                  'geçişlerini ve cold brew bitişini bildirimle iletiriz. '
                  'İzin vermezseniz uyarılar yalnız uygulama açıkken gelir.',
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: const Text('Şimdi değil'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      // test: ön izin ekranı ilk demlemede bir kez
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('İzin ver'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      if (allow == true) {
        try {
          await ref.read(notificationsProvider).requestPermission();
        } on Object {
          // İzin alınamazsa uygulama içi uyarılar sürer.
        }
      }
    }
    final s2 = ref.read(settingsProvider).value ?? const AppSettings();
    if (s2.voiceGuidance && !s2.ttsHelpShown) {
      final available = await ref
          .read(speakerProvider)
          .turkishAvailable()
          .catchError((Object _) => false);
      if (!available) {
        await ctrl.change((x) => x.copyWith(ttsHelpShown: true));
        if (!mounted) return;
        await showHudDialog<void>(
          context: context,
          builder: (c) => HudDialog(
            title: const Text('Türkçe ses bulunamadı'),
            content: const Text(
              'Sesli adım komutu için cihazınıza Türkçe ses paketi yükleyin. '
              'Android: Ayarlar > Sistem > Diller > Metin okuma > Ses '
              'verilerini yükle > Türkçe. iOS: Ayarlar > Erişilebilirlik > '
              'Seslendirilen İçerik > Sesler > Türkçe. O zamana kadar adım '
              'geçişlerinde uyarı tonu çalacağız.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('Anladım'),
              ),
            ],
          ),
        );
      }
    }
  }

  Future<void> _init() async {
    final l = widget.launch;
    if (l.longBrewId != null) {
      final list = await ref.read(longBrewsProvider.future);
      final lb = list.where((b) => b.id == l.longBrewId).firstOrNull;
      if (lb == null) return _closeEmpty();
      _longBrew = lb;
      _beanId = lb.beanId;
      final after = _stepsAfterLongStep(lb.recipe);
      _recipe = lb.recipe;
      // Bitmeden açılırsa önce kalan süre gösterilir; sonraki adımlar ve
      // kayıt süre dolmadan başlamaz (KB-024, KHV-FR-BRW-009).
      final remainingS = lb.endsAt
          .difference(ref.read(clockProvider)())
          .inSeconds;
      _startTimer([
        if (remainingS > 0)
          BrewStep(
            title: 'Demleniyor',
            description:
                'Süre dolunca bildirim gelir. Bu ekrandan çıkmak '
                'demlemeyi durdurmaz.',
            trigger: StepTrigger.time,
            durationS: remainingS,
          ),
        if (after.isEmpty)
          const BrewStep(title: 'Demleme hazır', trigger: StepTrigger.confirm)
        else
          ...after,
      ]);
      return;
    }
    if (l.recipe == null && l.recipeId == null) {
      final active = await loadActiveBrew(ref);
      if (active == null) return _closeEmpty();
      _recipe = active.recipe;
      _beanId = active.beanId;
      final gap = ref.read(clockProvider)().difference(active.savedAt);
      _timer = BrewTimer.restore(
        active.recipe.steps,
        active.snapshot,
        nowMs: _now,
        elapsedSinceSnapshotMs: gap.inMilliseconds,
      );
      _attachScale();
      if (!active.snapshot.started) {
        _timer = null;
        setState(() => _phase = _Phase.checklist);
        return;
      }
      _lastStepStartMs = _now - _timer!.view(_now).stepElapsedMs;
      _beginTicking();
      setState(() => _phase = _Phase.running);
      return;
    }
    final content = await ref.read(contentProvider.future);
    if (!mounted) return;
    _recipe =
        l.recipe ??
        ref.read(recipeByIdProvider(l.recipeId!)) ??
        content.recipes.where((r) => r.id == l.recipeId).firstOrNull;
    if (_recipe == null) return _closeEmpty();
    final people = l.people;
    if (people != null && l.recipe == null) {
      final cupMl = ref.read(settingsProvider).value?.cupMl ?? 200;
      _recipe = scaleForPeople(_recipe!, people, cupMl: cupMl);
    }
    if (l.quick) {
      _startTimer(_recipe!.steps);
    } else {
      setState(() => _phase = _Phase.checklist);
    }
  }

  /// Hazırlık listesi hatırlatıcıdır: işaretlenmemiş madde varsa başlatmadan
  /// önce sorulur, engellemez (ürün sahibi kararı, KB-029,
  /// KHV-FR-BRW-001).
  Future<void> _confirmStart(List<BrewStep> steps, int itemCount) async {
    final open = itemCount - _checked.length;
    if (open > 0) {
      final go = await showHudDialog<bool>(
        context: context,
        builder: (c) => HudDialog(
          title: Text('Hazırlıkta $open madde işaretlenmedi'),
          content: const Text('Yine de demlemeye başlansın mı?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Listeye dön'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Yine de başlat'),
            ),
          ],
        ),
      );
      if (go != true || !mounted) return;
    }
    await _startTimer(steps);
  }

  void _closeEmpty() => unawaited(_leave());

  List<BrewStep> _stepsAfterLongStep(Recipe r) {
    final i = r.steps.indexWhere(
      (s) => (s.durationS ?? 0) > longBrewThreshold.inSeconds,
    );
    return i < 0 ? const [] : r.steps.sublist(i + 1);
  }

  Future<void> _startTimer(List<BrewStep> steps) async {
    await _prepare();
    if (!mounted) return;
    final t = BrewTimer(steps);
    _timer = t;
    _attachScale();
    _handle(t.start(_now));
    _beginTicking();
    setState(() => _phase = _Phase.running);
    unawaited(_persist());
  }

  void _beginTicking() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final t = _timer;
      if (t == null) return;
      _handle(t.tick(_now));
      if (_now - _lastPersistMs > 5000) unawaited(_persist());
      if (mounted) setState(() {});
    });
  }

  Future<void> _persist() async {
    final t = _timer;
    final r = _recipe;
    if (r == null || _longBrew != null) return;
    _lastPersistMs = _now;
    final db = ref.read(databaseProvider);
    if (t != null && t.view(_now).finished) return;
    await db.writeJson(
      activeBrewKey,
      ActiveBrew(
        recipe: r,
        snapshot:
            t?.snapshot(_now) ??
            const BrewTimerSnapshot(
              started: false,
              stepIndex: 0,
              paused: false,
              finished: false,
              totalElapsedMs: 0,
              stepStartTotalMs: 0,
            ),
        savedAt: ref.read(clockProvider)(),
        beanId: _beanId,
      ).toJson(),
    );
  }

  Set<AlertChannel> get _alerts =>
      ref.read(settingsProvider).value?.alerts ?? AlertChannel.values.toSet();

  /// Uyarılar en az iki kanaldan verilir (KHV-HMI-005).
  void _alert({required bool strong}) {
    final a = _alerts;
    if (a.contains(AlertChannel.sound)) {
      unawaited(
        SystemSound.play(
          strong ? SystemSoundType.alert : SystemSoundType.click,
        ),
      );
    }
    if (a.contains(AlertChannel.vibration)) {
      unawaited(
        strong ? HapticFeedback.heavyImpact() : HapticFeedback.selectionClick(),
      );
    }
    if (a.contains(AlertChannel.visual) && strong) {
      setState(() => _flash = true);
      Future<void>.delayed(const Duration(milliseconds: 300), () {
        if (mounted) setState(() => _flash = false);
      });
    }
  }

  void _handle(List<TimerEvent> events) {
    for (final e in events) {
      switch (e) {
        case StepAdvanced():
          _lastStepStartMs = _now;
          if (e.stepIndex > 0) _alert(strong: true);
          unawaited(_speak(_timer!.steps[e.stepIndex]));
          unawaited(_persist());
        case PreWarning():
          _alert(strong: false);
        case CountdownTick():
          if (_alerts.contains(AlertChannel.vibration)) {
            unawaited(HapticFeedback.lightImpact());
          }
        case BrewFinished():
          _alert(strong: true);
          unawaited(_finish(e.totalElapsedMs));
      }
    }
  }

  Future<void> _finish(int totalMs) async {
    if (_finishing) return;
    _finishing = true;
    _ticker?.cancel();
    // Bitmiş demlemede "Geri al" gibi bildirim tat ekranına taşınmaz (KB-020).
    ScaffoldMessenger.of(context).clearSnackBars();
    final r = _recipe!;
    final db = ref.read(databaseProvider);
    final id = ref.read(idProvider)();
    final lb = _longBrew;
    final actualS = lb != null
        ? ref.read(clockProvider)().difference(lb.startedAt).inSeconds
        : (r.method.isEspresso
              ? ((_now - _lastStepStartMs) / 1000).round()
              : (totalMs / 1000).round());
    final settings = ref.read(settingsProvider).value ?? const AppSettings();
    await db.insertBrew(
      BrewsCompanion.insert(
        id: id,
        brewedAt: ref.read(clockProvider)(),
        recipeId: r.id,
        lineageId: r.sourceRecipeId ?? r.id,
        methodId: r.method.id,
        recipeJson: jsonEncode(r.toJson()),
        beanId: Value(_beanId),
        equipmentJson: Value(jsonEncode(settings.equipment.toJson())),
        actualTimeS: Value(actualS),
        // Yalnız sonuç değerleri kaydedilir (KHV-FR-SCL-009).
        actualCoffeeG: Value(_actualCoffeeG),
        actualWaterG: Value(_scale.latest?.grams),
      ),
      doseG: _actualCoffeeG ?? r.coffeeG,
    );
    await db.deleteKey(activeBrewKey);
    await _cancelBackground();
    if (lb != null) await ref.read(longBrewsProvider.notifier).remove(lb.id);
    if (!mounted) return;
    // Bitişte tat değerlendirme ekranı açılır (KHV-FR-BRW-007).
    context.pushReplacement('/taste/$id');
  }

  /// Kaydetmeden bırakma; geri alınamaz, onay istenir (KB-029,
  /// KHV-HMI-009).
  Future<void> _confirmDiscard() async {
    final ok = await showHudDialog<bool>(
      context: context,
      builder: (c) => HudDialog(
        title: const Text('Demleme kaydedilmesin mi?'),
        content: const Text(
          'Bu demleme günlüğe eklenmez ve tadı değerlendirilmez.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Devam et'),
          ),
          // test: kaydetmeden çıkış menüden ve onayla
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Kaydetmeden çık'),
          ),
        ],
      ),
    );
    if (ok == true) await _stop();
  }

  /// Ekranı bilerek kapatır: önce geri hareketi kilidini kaldırır, sonra
  /// çıkar (KB-021 kilidi uygulamanın kendi çıkışını engellememeli, KB-030).
  Future<void> _leave() async {
    if (!mounted) return;
    setState(() => _leaving = true);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    // Demleme sayfası kök gezgindedir; go_router'ın pop'u alttaki sekme
    // yığınını kapatabilir.
    final nav = Navigator.of(context);
    nav.canPop() ? await nav.maybePop() : context.go('/');
  }

  Future<void> _stop() async {
    _ticker?.cancel();
    await _cancelBackground();
    await ref.read(databaseProvider).deleteKey(activeBrewKey);
    await _leave();
  }

  /// Uzun adımı arka plana taşır (KHV-FR-BRW-009).
  Future<void> _moveToBackground() async {
    final t = _timer!;
    final remaining = Duration(milliseconds: t.remainingPlannedMs(_now));
    final now = ref.read(clockProvider)();
    final lb = LongBrew(
      id: ref.read(idProvider)(),
      recipe: _recipe!,
      startedAt: now.subtract(
        Duration(milliseconds: t.view(_now).totalElapsedMs),
      ),
      endsAt: now.add(remaining),
      beanId: _beanId,
    );
    await ref.read(longBrewsProvider.notifier).add(lb);
    _ticker?.cancel();
    await ref.read(databaseProvider).deleteKey(activeBrewKey);
    await _leave();
  }

  /// Demleme bildirimleri kontrol düğmelerinin üstünde açılır; altta kalan
  /// Duraklat ve Bitir dokunulabilir kalır (KHV-HMI-009).
  EdgeInsets _snackMargin() {
    final box = _controlsKey.currentContext?.findRenderObject() as RenderBox?;
    final lift = box != null && box.hasSize ? box.size.height : 0.0;
    return EdgeInsets.fromLTRB(16, 0, 16, lift);
  }

  void _skip() {
    final t = _timer!;
    _handle(t.skip(_now));
    // Son adım atlandıysa demleme bitti; geri alınacak adım yok (KB-020).
    if (_finishing) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: _snackMargin(),
          duration: const Duration(seconds: 5),
          content: const Text('Adım atlandı'),
          action: SnackBarAction(
            label: 'Geri al',
            onPressed: () {
              // Ekran kapandıysa (demleme bitti) geri alma yapılmaz (KB-020).
              if (!mounted || _finishing) return;
              if (t.undoSkip(_now)) {
                _finishing = false;
                _beginTicking();
                setState(() {});
              }
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return switch (_phase) {
      _Phase.loading => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      _Phase.checklist => _checklist(context),
      _Phase.running => _running(context),
    };
  }

  /// Hazırlık kontrol listesi (KHV-FR-BRW-001).
  Widget _checklist(BuildContext context) {
    final r = _recipe!;
    final content = ref.watch(contentProvider).value;
    final items = content?.method(r.method).checklist ?? const <String>[];
    final beans = (ref.watch(beansProvider).value ?? const <Bean>[])
        .where((b) => !b.archived)
        .toList();
    return Scaffold(
      appBar: HudBar(title: Text('Hazırlık · ${r.name}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Boş ekipmanın sahnesi; demleme başlayınca dolar (KB-047).
          ClipPath(
            clipper: ShapeBorderClipper(
              shape: AppTokens.shape(radius: AppTokens.radiusPrimary),
            ),
            child: SizedBox(
              height: 230,
              child: BrewScene(
                method: r.method,
                level: 0,
                wide: true,
                alignment: const Alignment(0, -.28),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${formatNumber(r.coffeeG)} g kahve · '
            '${formatNumber(r.waterG)} g ${r.method.isEspresso ? 'çıktı' : 'su'}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          for (final (i, item) in items.indexed)
            // test: hazırlık listesi hatırlatıcıdır
            HudCheckTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
              value: _checked.contains(i),
              title: Text(item),
              onChanged: (v) => setState(
                () => v == true ? _checked.add(i) : _checked.remove(i),
              ),
            ),
          if ((ref.watch(settingsProvider).value?.equipment.hasScale ?? false))
            NumberStepper(
              label: 'Tartılan kahve',
              value: _actualCoffeeG ?? r.coffeeG,
              unit: 'g',
              step: 0.1,
              min: 1,
              max: 500,
              showSlider: false,
              onChanged: (v) => setState(() => _actualCoffeeG = v),
            ),
          const SectionTitle('Çekirdek', inset: false),
          // test: bitmiş çekirdek arşivlenir
          DropdownButtonFormField<String?>(
            isExpanded: true,
            initialValue: _beanId,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: 'Kullanılan çekirdek (isteğe bağlı)',
              helperText: beans.isEmpty ? 'Kayıtlı çekirdek yok.' : null,
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('Seçilmedi')),
              for (final b in beans)
                DropdownMenuItem(value: b.id, child: Text(b.name)),
            ],
            onChanged: (v) => setState(() => _beanId = v),
          ),
          // Boş liste kullanıcıyı çıkmazda bırakmaz: eklenen çekirdek
          // dönüşte listede görünür (KHV-FR-LOG-004).
          if (beans.isEmpty)
            Align(
              alignment: Alignment.centerLeft,
              // test: kayıtlı çekirdek yoksa hazırlıktan
              child: TextButton.icon(
                // Form sekme yapısının dışında, tam ekran demlemenin üstünde
                // açılır; '/beans/new' adresi burada yönlendirici yığınını
                // bozar.
                onPressed: () =>
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const BeanEditScreen(),
                      ),
                    ),
                icon: const Icon(LucideIcons300.plus),
                label: const Text('Çekirdek ekle'),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: () => _confirmStart(r.steps, items.length),
            icon: const Icon(LucideIcons300.play),
            label: const Text('Demlemeyi başlat'),
          ),
        ),
      ),
    );
  }

  Widget _running(BuildContext context) {
    final t = _timer!;
    final v = t.view(_now);
    final step = t.currentStep;
    final next = t.nextStep;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final paused = v.paused;
    final countdown = v.stepRemainingS != null && v.stepRemainingS! <= 3
        ? v.stepRemainingS
        : null;
    // Aynı uyarı bir demlemede yalnız ilk göründüğü adımda gösterilir
    // (KHV-HMI-021).
    final safety = step.safety;
    final showSafety =
        safety != null &&
        _safetyStep.putIfAbsent(safety, () => v.stepIndex) == v.stepIndex;
    final isLongStep =
        step.advancesByTime &&
        (step.durationS ?? 0) > longBrewThreshold.inSeconds;

    // Birincil: hedef kümülatif ağırlık veya adım komutu (KHV-HMI-001).
    final primary =
        step.targetWaterG != null && step.trigger == StepTrigger.weight
        ? '${formatNumber(step.targetWaterG!)} g'
        : step.title;
    final secondary = v.stepRemainingS != null
        ? formatDuration(v.stepRemainingS!)
        : (step.observation != null
              ? '${step.observation}: dokunun'
              : 'Hazır olunca dokunun');

    final bg = paused
        ? scheme.surfaceContainerHighest
        : _flash
        ? scheme.primaryContainer
        : scheme.surface;
    final day = scheme.brightness == Brightness.light;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    // Sahnedeki seviye ve dökme temposu; bağlı terazi varsa ölçümle
    // (KB-047, KHV-FR-SCL-004).
    final live = _scale.isManual ? null : _scale.latest?.grams;
    final method = _recipe!.method;
    final expected = brewLevel(method, t.steps, v);
    final level = live == null
        ? expected
        : brewLevel(method, t.steps, v, liveG: live);
    final pouring =
        step.trigger == StepTrigger.weight && step.targetWaterG != null;
    final paceG = expected.waterG;
    final pace = paceG == null || paused
        ? null
        : live == null
        ? 'Tempo: şu an ${formatNumber(paceG, decimals: 0)} g'
        : switch (pourPace(liveG: live, expectedG: paceG)) {
            PourPace.fast =>
              'Yavaşlayın: ${formatNumber(live - paceG, decimals: 0)} g öndesiniz',
            PourPace.slow =>
              'Hızlanın: ${formatNumber(paceG - live, decimals: 0)} g geridesiniz',
            PourPace.good => 'Tempo iyi',
          };
    final portrait = MediaQuery.orientationOf(context) == Orientation.portrait;

    final body = LayoutBuilder(
      builder: (context, c) {
        final landscape = c.maxWidth > c.maxHeight;
        final primaryStyle = text.displayLarge?.copyWith(
          fontWeight: FontWeight.w700,
          // Ağırlık tek sayıdır, dev; adım adı uzundur ve sahneyi
          // örtmemesi için daha küçük (yine 1 m'den okunur, KHV-NFR-007).
          fontSize:
              step.trigger != StepTrigger.weight || step.targetWaterG == null
              ? (primary.length > 16 ? 38 : 52)
              : landscape
              ? 64
              : 72,
          height: 1.05,
          color: paused ? scheme.onSurfaceVariant : scheme.onSurface,
        );
        final info = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Adım ${v.stepIndex + 1}/${v.stepCount}',
              style: text.titleMedium,
            ),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                countdown != null ? '$countdown' : primary,
                textAlign: TextAlign.center,
                style: primaryStyle,
                maxLines: 3,
              ),
            ),
            if (countdown == null &&
                step.trigger == StepTrigger.weight &&
                step.targetWaterG != null)
              Text(
                step.title,
                style: text.titleLarge,
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 12),
            // Kalan süre de 1 m'den okunur: en az 45 sp (KHV-NFR-007;
            // DIN 1450: harf yüksekliği ≥ mesafe / 200).
            Text(
              secondary,
              style: v.stepRemainingS != null
                  ? text.displaySmall?.copyWith(
                      fontSize: guidedReadableSp,
                      height: 1.1,
                      fontFeatures: AppTokens.tabular,
                      fontWeight: FontWeight.w600,
                    )
                  : text.headlineMedium,
              textAlign: TextAlign.center,
            ),
            if (pace != null)
              Text(
                pace,
                style: text.titleLarge?.copyWith(
                  fontFeatures: AppTokens.tabular,
                ),
                textAlign: TextAlign.center,
              ),
            if (step.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(step.description, textAlign: TextAlign.center),
              ),
            if (step.targetWaterG != null) ...[
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  // test: elle ağırlık girişi demleme kaydına
                  ActionChip(
                    avatar: const Icon(LucideIcons300.scale, size: 18),
                    label: Text(
                      _scale.latest == null
                          ? 'Terazideki değeri gir'
                          : 'Terazi: ${formatNumber(_scale.latest!.grams)} g',
                    ),
                    onPressed: _enterWeight,
                  ),
                  if (_scale.supportsTare)
                    ActionChip(
                      avatar: const Icon(LucideIcons300.circleDashed, size: 18),
                      label: const Text('Dara'),
                      onPressed: () => unawaited(_scale.tare()),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Text(
              [
                if (next != null) 'Sonra: ${next.title}',
                'Toplam ${formatDuration(v.totalElapsedMs ~/ 1000)}',
              ].join('  ·  '),
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: AppTokens.tabular,
              ),
            ),
          ],
        );
        final controls = Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            IconButton.filledTonal(
              iconSize: 32,
              tooltip: paused ? 'Devam et' : 'Duraklat',
              onPressed: () =>
                  setState(() => paused ? t.resume(_now) : t.pause(_now)),
              icon: Icon(paused ? LucideIcons300.play : LucideIcons300.pause),
            ),
            IconButton.filledTonal(
              iconSize: 32,
              tooltip: 'Adımı atla',
              onPressed: paused ? null : _skip,
              icon: const Icon(LucideIcons300.skipForward),
            ),
            // Basılı tutunca o ana kadarki demleme kaydedilir ve tat
            // ekranı açılır (ürün sahibi kararı, KB-029).
            // test: Bitir basılı tutulunca
            HoldButton(
              label: 'Bitir',
              onConfirmed: () => unawaited(_finish(v.totalElapsedMs)),
            ),
            if (isLongStep && _longBrew == null)
              FilledButton.tonalIcon(
                onPressed: _moveToBackground,
                icon: const Icon(LucideIcons300.clock),
                label: const Text('Arka planda takip et'),
              ),
          ],
        );
        final children = [
          // Alan yetmezse (yatay telefon, büyük yazı) bilgi bütün olarak
          // küçülür, kesilmez (KHV-HMI-019, HMI-028).
          Expanded(
            flex: 3,
            child: LayoutBuilder(
              builder: (context, box) => Align(
                // Dikeyde sahnenin altında, yatayda ortada.
                alignment: landscape
                    ? Alignment.center
                    : Alignment.bottomCenter,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0, .16, 1],
                        colors: [
                          bg.withValues(alpha: 0),
                          bg.withValues(alpha: .82),
                          bg,
                        ],
                      ),
                    ),
                    child: SizedBox(
                      width: box.maxWidth,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          AppTokens.s4,
                          landscape ? 0 : AppTokens.s6,
                          AppTokens.s4,
                          0,
                        ),
                        child: info,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(
            key: _controlsKey,
            width: landscape ? null : double.infinity,
            color: bg,
            padding: const EdgeInsets.all(16),
            child: controls,
          ),
        ];
        return Column(
          children: [
            if (paused)
              Container(
                width: double.infinity,
                color: scheme.secondaryContainer,
                padding: const EdgeInsets.all(12),
                child: Text(
                  'DURAKLATILDI',
                  textAlign: TextAlign.center,
                  style: text.titleLarge?.copyWith(
                    color: scheme.onSecondaryContainer,
                  ),
                ),
              ),
            if (showSafety)
              Padding(
                padding: const EdgeInsets.all(16),
                child: SafetyBanner(safety),
              ),
            Expanded(
              child: landscape
                  ? Row(children: children)
                  : Column(children: children),
            ),
          ],
        );
      },
    );

    // Demleme sürerken geri tuşu veya kenardan kaydırma demlemeyi sessizce
    // kapatmaz; bitirmek basılı tutmayla olur (KB-021, KHV-HMI-009).
    // Uzun demleme arka planda sürer; ekrandan çıkmak onu durdurmaz.
    return PopScope(
      canPop: _longBrew != null || _leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              margin: _snackMargin(),
              content: const Text(
                "Demlemeyi bitirmek için Bitir'e basılı tutun.",
              ),
            ),
          );
      },
      child: Scaffold(
        extendBodyBehindAppBar: portrait,
        appBar: HudBar(
          title: Text(_recipe!.name),
          automaticallyImplyLeading: false,
          backgroundColor: portrait ? bg.withValues(alpha: 0) : bg,
          actions: [
            // test: kaydetmeden çıkış menüden ve onayla
            PopupMenuButton<String>(
              icon: const Icon(LucideIcons300.ellipsisVertical),
              tooltip: 'Diğer işlemler',
              onSelected: (_) => _confirmDiscard(),
              itemBuilder: (c) => const [
                PopupMenuItem(
                  value: 'discard',
                  child: Text('Vazgeç, kaydetme'),
                ),
              ],
            ),
          ],
        ),
        body: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 250),
          color: bg,
          child: Stack(
            children: [
              // Canlı sahne: su döküldükçe kahve yükselir (KB-047). Yatayda
              // yer adım bilgisinindir (KHV-HMI-019).
              if (portrait)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: MediaQuery.sizeOf(context).height * .66,
                  child: AnimatedOpacity(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 250),
                    opacity: paused ? .4 : 1,
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (r) => LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [.75, 1],
                        colors: [bg, bg.withValues(alpha: 0)],
                      ).createShader(r),
                      child: DecoratedBox(
                        // Başlık beyaz seramiğin üstünde de okunur.
                        position: DecorationPosition.foreground,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0, .2, .34],
                            colors: [
                              bg.withValues(
                                alpha: day ? dayVeil(method).$1 : .92,
                              ),
                              bg.withValues(
                                alpha: day ? dayVeil(method).$2 : .62,
                              ),
                              bg.withValues(alpha: 0),
                            ],
                          ),
                        ),
                        child: BrewScene(
                          method: method,
                          level: level.level,
                          pouring: pouring && !paused,
                          animate: !paused && !reduceMotion,
                          decorative: true,
                          // Sürahi yazının üstünde görünür kalır; AeroPress uzundur.
                          alignment: Alignment(
                            0,
                            method == BrewMethod.aeropress ? -.4 : .06,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              SafeArea(
                // Onay adımlarında ekranın herhangi bir yerine dokunarak
                // ilerlenir (KHV-HMI-006).
                // test: tam döngü: rehberli demleme
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: v.waitingForConfirm && !paused
                      ? () => setState(() => _handle(t.confirm(_now)))
                      : null,
                  child: Semantics(
                    onTapHint: v.waitingForConfirm ? 'Sonraki adıma geç' : null,
                    child: body,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
