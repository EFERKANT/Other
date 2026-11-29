import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import '../state/providers.dart';
import '../state/settings.dart';
import 'labels.dart';
import 'line_icons.dart';

/// İlk açılış: tanışma (UC-01, KB-041 K-1). Üç kısa adım: (1) demleme
/// araçları, (2) yardımcı ekipman, (3) kahvenin kendisi ve alışkanlık.
/// 2. ve 3. adımda her soru boş bırakılabilir; boş kalan soru ilgili özellik
/// ilk kullanıldığında sorulur (KHV-HMI-016). Hesap ve izin istenmez; üç
/// adım tek ekrandadır, ilk rehberli demleme en fazla 3 ekran ötede
/// (KHV-HMI-038). Tamamı atlanabilir (KHV-FR-ONB-005). Seviye sorulmaz,
/// ekipmandan tahmin edilir (KHV-FR-ONB-002, K-2).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  final _brewers = <BrewMethod>{};
  GrinderType? _grinder;
  bool? _scale;
  KettleType? _kettle;
  bool? _frother;
  CoffeeForm? _form;
  RoastPreference? _roast;
  TastePreference? _taste;
  DailyCups? _cups;
  CoffeeRoutine? _routine;

  Future<void> _finish({required bool skipped}) async {
    final controller = ref.read(settingsProvider.notifier);
    await controller.change(
      (s) => s.copyWith(
        onboardingDone: true,
        onboardingSkipped: skipped,
        equipment: skipped
            ? s.equipment
            : s.equipment.copyWith(
                brewers: {..._brewers},
                grinder: _grinder,
                hasScale: _scale,
                kettle: _kettle,
                hasMilkFrother: _frother,
              ),
        coffee: skipped
            ? null
            : CoffeeProfile(
                form: _form,
                roast: _roast,
                taste: _taste,
                cups: _cups,
                routine: _routine,
              ),
      ),
    );
    if (!mounted) return;
    if (!skipped && _brewers.isNotEmpty) {
      // İlk rehberli demlemeye en kısa yoldan (KHV-HMI-038).
      final content = await ref.read(contentProvider.future);
      if (!mounted) return;
      final first = content.recipes.firstWhere(
        (r) => _brewers.contains(r.method),
      );
      context.go('/recipe/${first.id}');
    } else {
      context.go('/');
    }
  }

  // Güncel değer dokunuş anında okunur; art arda hızlı dokunuşlar birbirini
  // ezmez. Seçili seçeneğe yeniden dokunmak seçimi kaldırır.
  void _toggle<T>(T? current, T value, void Function(T?) set) =>
      setState(() => set(current == value ? null : value));

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final (title, hint) = switch (_step) {
      0 => ('Hangi demleme araçlarınız var?', 'Birden fazla seçebilirsiniz.'),
      1 => (
        'Yanında neler var?',
        'Bilmediğinizi boş bırakın; gerektiğinde sorarız.',
      ),
      _ => (
        'Kahveniz ve alışkanlığınız',
        'Size göre püf noktaları için. Hepsi isteğe bağlı.',
      ),
    };
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                sliver: SliverList.list(
                  children: [
                    if (_step == 0) ...[
                      Text('Ev Kahvesi', style: t.headlineMedium),
                      const SizedBox(height: 8),
                      Text(
                        'Önce kahve köşenizi tanıyalım; her şeyi elinizdekine '
                        'göre anlatalım.',
                        style: t.bodyLarge,
                      ),
                      const SizedBox(height: 24),
                    ],
                    Text(
                      'Adım ${_step + 1} / 3',
                      style: t.labelLarge,
                      semanticsLabel: 'Adım ${_step + 1}, toplam 3',
                    ),
                    const SizedBox(height: 4),
                    Text(title, style: t.titleMedium),
                    const SizedBox(height: 4),
                    Text(hint),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              ...switch (_step) {
                0 => [_brewerGrid(context)],
                1 => [_gearStep()],
                _ => [_coffeeStep()],
              },
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            // Büyük yazıda sığmazsa düğmeler alt alta geçer (KHV-HMI-028).
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              overflowSpacing: 8,
              children: [
                if (_step == 0)
                  TextButton(
                    onPressed: () => _finish(skipped: true),
                    child: const Text('Şimdilik atla'),
                  )
                else
                  // test: tanışma: yardımcı ekipman ve kahve sorulur
                  TextButton(
                    onPressed: () => setState(() => _step--),
                    child: const Text('Geri'),
                  ),
                if (_step < 2)
                  FilledButton.icon(
                    onPressed: _brewers.isEmpty
                        ? null
                        : () => setState(() => _step++),
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Devam'),
                  )
                else
                  FilledButton.icon(
                    onPressed: () => _finish(skipped: false),
                    icon: const Icon(Icons.check),
                    label: const Text('Köşemi kur'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _brewerGrid(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    sliver: SliverGrid.builder(
      // Kart yüksekliği yazı ölçeğiyle büyür: en büyük yazıda iki satırlık
      // ad sığar (KHV-HMI-028, KB-036).
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        mainAxisExtent: math.max(
          140,
          // dolgu 24 + aralık 8 + işaret 18 + en küçük çizim 32
          82 + 2 * MediaQuery.textScalerOf(context).scale(14) * 1.45,
        ),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: BrewMethod.values.length,
      itemBuilder: (context, i) {
        final m = BrewMethod.values[i];
        final on = _brewers.contains(m);
        return _MethodTile(
          method: m,
          selected: on,
          onTap: () =>
              setState(() => on ? _brewers.remove(m) : _brewers.add(m)),
        );
      },
    ),
  );

  Widget _gearStep() => SliverList.list(
    children: [
      _Question<GrinderType>(
        glyph: LineGlyph.grinder,
        title: 'Öğütücü',
        options: const {
          GrinderType.none: 'Yok',
          GrinderType.blade: 'Bıçaklı',
          GrinderType.handBurr: 'Elle çevrilen',
          GrinderType.electricBurr: 'Elektrikli',
        },
        value: _grinder,
        onSelect: (v) => _toggle(_grinder, v, (x) => _grinder = x),
      ),
      _Question<bool>(
        glyph: LineGlyph.scale,
        title: 'Mutfak terazisi',
        options: const {true: 'Var', false: 'Yok'},
        value: _scale,
        onSelect: (v) => _toggle(_scale, v, (x) => _scale = x),
      ),
      _Question<KettleType>(
        glyph: LineGlyph.kettle,
        title: 'Su ısıtıcı',
        options: const {
          KettleType.standard: 'Normal',
          KettleType.gooseneck: 'İnce ağızlı',
          KettleType.temperatureControlled: 'Isı ayarlı',
        },
        value: _kettle,
        onSelect: (v) => _toggle(_kettle, v, (x) => _kettle = x),
      ),
      _Question<bool>(
        glyph: LineGlyph.milkFrother,
        title: 'Süt köpürtücü',
        options: const {true: 'Var', false: 'Yok'},
        value: _frother,
        onSelect: (v) => _toggle(_frother, v, (x) => _frother = x),
      ),
    ],
  );

  Widget _coffeeStep() {
    return SliverList.list(
      children: [
        _Question<CoffeeForm>(
          title: 'Kahveyi nasıl alıyorsunuz?',
          options: const {
            CoffeeForm.beans: 'Çekirdek',
            CoffeeForm.ground: 'Öğütülmüş',
            CoffeeForm.unknown: 'Bilmiyorum',
          },
          value: _form,
          onSelect: (v) => _toggle(_form, v, (x) => _form = x),
        ),
        _Question<RoastPreference>(
          title: 'Kavrum',
          options: const {
            RoastPreference.light: 'Açık',
            RoastPreference.medium: 'Orta',
            RoastPreference.dark: 'Koyu',
            RoastPreference.unknown: 'Bilmiyorum',
          },
          value: _roast,
          onSelect: (v) => _toggle(_roast, v, (x) => _roast = x),
        ),
        _Question<TastePreference>(
          title: 'Nasıl seversiniz?',
          options: const {
            TastePreference.black: 'Sade',
            TastePreference.milky: 'Sütlü',
            TastePreference.strong: 'Sert',
            TastePreference.mild: 'Yumuşak',
          },
          value: _taste,
          onSelect: (v) => _toggle(_taste, v, (x) => _taste = x),
        ),
        _Question<DailyCups>(
          title: 'Günde kaç fincan?',
          options: const {
            DailyCups.oneOrTwo: '1-2',
            DailyCups.threeOrFour: '3-4',
            DailyCups.more: 'Daha çok',
          },
          value: _cups,
          onSelect: (v) => _toggle(_cups, v, (x) => _cups = x),
        ),
        _Question<CoffeeRoutine>(
          title: 'Kahveniz çoğunlukla',
          options: const {
            CoffeeRoutine.rushed: 'Aceleyle, işe giderken',
            CoffeeRoutine.leisurely: 'Keyifle, acelesiz',
            CoffeeRoutine.guests: 'Misafirle',
          },
          value: _routine,
          onSelect: (v) => _toggle(_routine, v, (x) => _routine = x),
        ),
      ],
    );
  }
}

/// Tanışmada tek bir soru: simge, başlık ve seçenekler (KB-041). Seçim
/// dolguyla değil çerçeve ve ✓ ile gösterilir (K-9); seçili seçeneğe
/// yeniden dokunmak seçimi kaldırır.
class _Question<T> extends StatelessWidget {
  const _Question({
    required this.title,
    this.glyph,
    required this.options,
    required this.value,
    required this.onSelect,
  });

  final LineGlyph? glyph;
  final String title;
  final Map<T, String> options;
  final T? value;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (glyph case final g?) ...[
                LineIcon(g, size: 24, color: scheme.onSurfaceVariant),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final MapEntry(:key, value: label) in options.entries)
                // test: tanışma: yardımcı ekipman ve kahve sorulur
                ChoiceChip(
                  label: Text(label),
                  selected: key == value,
                  onSelected: (_) => onSelect(key),
                  selectedColor: scheme.surface,
                  backgroundColor: scheme.surface,
                  checkmarkColor: scheme.primary,
                  side: BorderSide(
                    color: key == value
                        ? scheme.primary
                        : scheme.outlineVariant,
                    width: key == value ? 2 : 1,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final BrewMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      label: methodName(method),
      excludeSemantics: true,
      // Seçim dolguyla değil çerçeve ve ✓ ile (KB-041 K-9).
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        // test: ilk açılış: araçlar sorulur
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Yer yetmezse (iki satır ad, büyük yazı) çizim küçülür,
                // yazı kesilmez (KHV-HMI-028).
                Flexible(
                  child: FittedBox(
                    child: LineIcon(
                      LineGlyph.forMethod(method),
                      size: 48,
                      color: selected ? scheme.primary : scheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  methodName(method),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Visibility.maintain(
                  visible: selected,
                  child: Icon(Icons.check, size: 18, color: scheme.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
