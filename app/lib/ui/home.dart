import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart' show Brew;
import '../state/brew_state.dart';
import '../state/community.dart';
import '../state/providers.dart';
import '../state/settings.dart';
import 'ad_slot.dart';
import 'common.dart';
import 'labels.dart';
import 'log.dart' show memoryLine;
import 'scene.dart' show MethodGlyph;
import 'tactile.dart';
import 'theme.dart';

final _memoryDate = DateFormat('d MMMM', 'tr_TR');
final _dayStamp = DateFormat('EEE · dd.MM', 'tr_TR');
final _clockStamp = DateFormat('HH:mm', 'tr_TR');

class _Flag {
  bool done = false;
}

/// Uygulama oturumu başına bir kez aktif demleme kontrolü.
final _resumeCheckProvider = Provider((ref) => _Flag());

/// Günün saatine göre dev başlık.
String _greeting(DateTime now) => switch (now.hour) {
  < 12 => 'Sabah\nkahvesi',
  < 17 => 'Öğle\nkahvesi',
  _ => 'Akşam\nkahvesi',
};

/// Ana ekran (kahraman ekran, KB-045, KB-046): günün başlığı, sıradaki tarifin
/// ölçüleri ve tek birincil eylem; ardından yöntem seçimi, favoriler,
/// ekipmana uygun tarifler, arama, aktif uzun demlemeler, son anılar
/// (UC-01, UC-07, KHV-FR-RCP-011, RCP-012, BRW-010, KB-032).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _query = '';

  /// "Ne demliyoruz?" seçimi; `null` tüm yöntemler.
  BrewMethod? _method;

  /// "Bugün kiminle?" seçimi (kişi sayısı); `null` tarif olduğu gibi
  /// (KB-032).
  int? _people;

  @override
  void initState() {
    super.initState();
    // Kesinti sonrası aktif demlemeye doğrudan dön (KHV-HMI-023).
    final flag = ref.read(_resumeCheckProvider);
    if (!flag.done) {
      flag.done = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final active = await loadActiveBrew(ref);
        if (active != null && mounted) context.push('/brew');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final recipes = ref.watch(allRecipesProvider);
    final longBrews = ref.watch(longBrewsProvider).value ?? const [];
    final now = ref.watch(clockProvider)();
    // Ana ekranda son iki anı (KB-032).
    final memories = (ref.watch(brewsProvider).value ?? const <Brew>[])
        .where((b) => memoryLine(b) != null)
        .take(2)
        .toList();
    final owned = settings.equipment.brewers;
    final filtered = [
      for (final r in recipes)
        if ((_method == null || r.method == _method) &&
            matchesQuery(_query, [r.name, methodName(r.method)]))
          r,
    ];
    final methods = [
      ...BrewMethod.values.where(owned.contains),
      ...BrewMethod.values.where((m) => !owned.contains(m)),
    ];
    final favorites = filtered.where((r) => r.favorite).toList();
    final mine = filtered
        .where((r) => !r.favorite && owned.contains(r.method))
        .toList();
    final others = filtered
        .where((r) => !r.favorite && !owned.contains(r.method))
        .toList();
    // Sıradaki tarif: ilk favori, yoksa ekipmana uygun ilk tarif.
    final next =
        favorites.firstOrNull ?? mine.firstOrNull ?? others.firstOrNull;

    return Scaffold(
      body: ContentGate(
        builder: (context, content) => ScanlineBackdrop(
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppTokens.s6),
            children: [
              EdgeHeader(
                eyebrow:
                    'SYS · ${_dayStamp.format(now)} · ${_clockStamp.format(now)}',
                title: _greeting(now),
                titleSize: 46,
                actions: [
                  if (ref.watch(communityEnabledProvider))
                    // test: topluluk: akış hesapsız okunur
                    TactileIconButton(
                      tooltip: 'Topluluk',
                      icon: LucideIcons300.messagesSquare,
                      onPressed: () => context.push('/community'),
                    ),
                  // test: hesaplayıcı
                  TactileIconButton(
                    tooltip: 'Hesaplayıcı',
                    icon: LucideIcons300.calculator,
                    onPressed: () => context.push('/calculator'),
                  ),
                  // test: yardım: sözlük araması
                  TactileIconButton(
                    tooltip: 'Yardım ve sözlük',
                    icon: LucideIcons300.circleHelp,
                    onPressed: () => context.push('/help'),
                  ),
                ],
              ),
              if (next != null) _NextBrew(recipe: next, people: _people),
              _Question('Bugün kiminle?'),
              // Üç seçenek dar ekranda da görünür kalsın diye kaydırma yerine
              // alt satıra geçer. Yeniden dokunmak seçimi kaldırır.
              // test: kalabalıkta araç sınırı
              TactileChoice<int>(
                options: const {
                  1: 'Kendimle',
                  2: 'Bir arkadaşla',
                  4: 'Kalabalık',
                },
                selected: _people,
                onSelected: (n) =>
                    setState(() => _people = _people == n ? null : n),
              ),
              _Question('Ne demliyoruz?'),
              // test: ne demliyoruz: yöntem seçimi
              TactileChoice<BrewMethod?>(
                scrollable: true,
                options: {
                  null: 'Tümü',
                  for (final m in methods) m: methodName(m),
                },
                selected: _method,
                onSelected: (m) => setState(() => _method = m),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.gutter,
                  AppTokens.s3,
                  AppTokens.gutter,
                  AppTokens.s2,
                ),
                // test: arama Türkçe karakterlere duyarsız
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  style: t.body,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Tarif veya yöntem ara',
                    prefixIcon: Icon(
                      LucideIcons300.search,
                      size: 20,
                      color: t.inkMuted,
                    ),
                  ),
                ),
              ),
              for (final b in longBrews) _LongBrewRow(brew: b),
              if (memories.isNotEmpty) ...[
                const _Section('Son anılar'),
                for (final b in memories) _MemoryRow(brew: b),
              ],
              if (favorites.isNotEmpty) ...[
                const _Section('Favoriler'),
                for (final r in favorites)
                  _RecipeRow(r, quickStart: true, people: _people),
              ],
              if (mine.isNotEmpty) ...[
                const _Section('Ekipmanınızla'),
                for (final r in mine) _RecipeRow(r, people: _people),
              ],
              if (others.isNotEmpty) ...[
                _Section(owned.isEmpty ? 'Tüm yöntemler' : 'Diğer yöntemler'),
                for (final r in others) _RecipeRow(r, people: _people),
              ],
              if (filtered.isEmpty)
                const EmptyState(
                  icon: LucideIcons300.searchX,
                  title: 'Sonuç yok',
                  message: 'Farklı bir kelimeyle aramayı deneyin.',
                ),
              // Liste sonunda tek reklam alanı (KB-037).
              const AdSlot(placement: AdPlacement.home),
            ],
          ),
        ),
      ),
    );
  }
}

/// Seçim sorusu ("Bugün kiminle?").
class _Question extends StatelessWidget {
  const _Question(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppTokens.gutter,
      AppTokens.s4,
      AppTokens.gutter,
      0,
    ),
    child: Semantics(
      header: true,
      child: Text(text, style: AppTokens.of(context).title),
    ),
  );
}

/// Liste bölümü: mikro etiket ve altında kıl çizgi.
class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppTokens.s8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.gutter,
            0,
            AppTokens.gutter,
            AppTokens.s2,
          ),
          child: Semantics(header: true, child: MicroLabel(text)),
        ),
        const Hairline(),
      ],
    ),
  );
}

/// Sıradaki tarif: solda ölçü satırları, sağda oran göstergesi. Gösterge
/// rehberli demlemeyi başlatan tek birincil eylemdir (KHV-FR-RCP-011,
/// KHV-FR-BRW-001, KB-032, KB-046).
class _NextBrew extends ConsumerWidget {
  const _NextBrew({required this.recipe, required this.people});

  final Recipe recipe;
  final int? people;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTokens.of(context);
    final cupMl =
        (ref.watch(settingsProvider).value ?? const AppSettings()).cupMl;
    final r = people == null
        ? recipe
        : scaleForPeople(recipe, people!, cupMl: cupMl);
    final duration = r.plannedDurationS;
    final readouts = [
      ('Kahve', '${formatNumber(r.coffeeG)} g'),
      if (r.method.isCupBased)
        ('Fincan', '${r.cups ?? 1}')
      else
        ('Su', '${formatNumber(r.waterG, decimals: 0)} g'),
      if (duration > 0) ('Süre', formatDuration(duration)),
    ];
    // Gösterge yayı demlemenin gücünü gösterir: 1:18 hafif → 1:10 sert;
    // espresso ve cezve dolu.
    final strength = ((18 - r.ratio) / 8).clamp(0.08, 1.0);
    final label = 'Rehberle demle: ${r.name}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.gutter,
        AppTokens.s2,
        AppTokens.gutter,
        0,
      ),
      child: CornerFrame(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s3),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MicroLabel('Sıradaki · ${r.name}', color: t.inkPrimary),
                    const SizedBox(height: 2),
                    MicroLabel('${r.steps.length} adım · hazır'),
                    const SizedBox(height: AppTokens.s3),
                    for (final (name, value) in readouts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppTokens.s1),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            SizedBox(width: 64, child: MicroLabel(name)),
                            Flexible(
                              child: Text(
                                value,
                                maxLines: 1,
                                overflow: TextOverflow.fade,
                                softWrap: false,
                                style: t.readout(size: 22),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Tooltip(
                message: label,
                child: Semantics(
                  button: true,
                  // test: rehberle demle: sıradaki tarif
                  child: PressScale(
                    primary: true,
                    onPressed: () => context.push(
                      '/brew?recipe=${r.id}'
                      '${people == null ? '' : '&people=$people'}',
                    ),
                    child: GaugeRing(
                      // Büyük yazıda gösterge de büyür (KHV-HMI-028).
                      size:
                          150 *
                          MediaQuery.textScalerOf(context)
                              .scale(1)
                              .clamp(1.0, 1.5),
                      progress: strength,
                      child: FittedBox(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              formatRatio(r.ratio),
                              style: t.gauge(size: 26),
                            ),
                            const SizedBox(height: 4),
                            Icon(
                              LucideIcons300.play,
                              size: 22,
                              color: t.accent,
                              shadows: t.glowText(),
                            ),
                            MicroLabel('Başlat', color: t.inkPrimary),
                          ],
                        ),
                      ),
                    ),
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

/// Tarif satırı: yöntem çizimi, ad, ölçüler; favoride tek dokunuşla
/// başlatma (UC-07, KHV-FR-RCP-011).
class _RecipeRow extends ConsumerWidget {
  const _RecipeRow(this.recipe, {this.quickStart = false, this.people});

  final Recipe recipe;
  final bool quickStart;

  /// "Bugün kiminle?" kişi sayısı; tarife ve hızlı başlatmaya taşınır.
  final int? people;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTokens.of(context);
    final r = recipe;
    final measures = r.method.isCupBased
        ? '${r.cups ?? 1} fincan · ${formatNumber(r.coffeeG)} g kahve'
        : r.method.isEspresso
        ? '${formatNumber(r.coffeeG)} g → ${formatNumber(r.waterG)} g'
        : '${formatNumber(r.coffeeG)} g · ${formatNumber(r.waterG)} g su · '
              '${formatRatio(r.ratio)}';
    return Column(
      children: [
        Semantics(
          button: true,
          // test: tarif: doz değişince su ölçeklenir
          child: PressScale(
            onPressed: () => context.push(
              '/recipe/${r.id}${people == null ? '' : '?people=$people'}',
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.gutter,
                AppTokens.s3,
                AppTokens.s2,
                AppTokens.s3,
              ),
              child: Row(
                children: [
                  MethodGlyph(r.method),
                  const SizedBox(width: AppTokens.s4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.name,
                          style: t.body.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${methodName(r.method)}'
                          '${r.owner == RecipeOwner.user ? ' · Benim' : ''}',
                          style: t.bodyMuted,
                        ),
                        Text(
                          measures,
                          style: t.mono().copyWith(color: t.inkMuted),
                        ),
                      ],
                    ),
                  ),
                  if (quickStart)
                    // Tek dokunuşla favori tarifi başlat (UC-07).
                    // test: favori ana ekranda, tek dokunuşla başlar
                    TactileIconButton(
                      tooltip: '${r.name} hemen başlat',
                      icon: LucideIcons300.play,
                      onPressed: () => context.push(
                        '/brew?recipe=${r.id}&quick=1'
                        '${people == null ? '' : '&people=$people'}',
                      ),
                    )
                  else
                    SizedBox.square(
                      dimension: AppTokens.minTouch,
                      child: Icon(
                        LucideIcons300.chevronRight,
                        size: 20,
                        color: t.inkMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const Hairline(indent: AppTokens.gutter),
      ],
    );
  }
}

/// Son anı satırı; dokununca anıyı açar (KB-032).
class _MemoryRow extends StatelessWidget {
  const _MemoryRow({required this.brew});

  final Brew brew;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final b = brew;
    return Column(
      children: [
        Semantics(
          button: true,
          // test: ana ekranda son iki anı
          child: PressScale(
            onPressed: () => context.go('/log/${b.id}'),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.gutter,
                vertical: AppTokens.s3,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(memoryLine(b)!, style: t.body),
                        Text(
                          '${brewRecipe(b).name} · '
                          '${_memoryDate.format(b.brewedAt)}',
                          style: t.bodyMuted,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    LucideIcons300.chevronRight,
                    size: 20,
                    color: t.inkMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
        const Hairline(indent: AppTokens.gutter),
      ],
    );
  }
}

/// Aktif uzun demleme satırı: bitince "Tamamla" ile kalan adımlara geçer
/// (KHV-FR-BRW-010).
class _LongBrewRow extends ConsumerWidget {
  const _LongBrewRow({required this.brew});

  final LongBrew brew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTokens.of(context);
    final now = ref.watch(clockProvider)();
    final done = !now.isBefore(brew.endsAt);
    final fmt = DateFormat('d MMM HH:mm', 'tr_TR');
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.gutter,
        AppTokens.s3,
        AppTokens.gutter,
        0,
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: t.surfaceRecessed,
          shape: AppTokens.chamfer(side: BorderSide(color: t.hairline)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s3),
          child: Row(
            children: [
              MethodGlyph(brew.recipe.method),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      brew.recipe.name,
                      style: t.body.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      done ? 'Hazır' : 'Bitiş: ${fmt.format(brew.endsAt)}',
                      style: t.mono().copyWith(color: t.inkMuted),
                    ),
                  ],
                ),
              ),
              // test: uzun demleme bitmeden açılınca
              TactileButton(
                label: done ? 'Tamamla' : 'Aç',
                kind: done ? TactileButtonKind.ink : TactileButtonKind.recessed,
                onPressed: () =>
                    context.push('/brew?long=${Uri.encodeComponent(brew.id)}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
