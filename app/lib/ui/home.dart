import 'dart:math' as math;

import 'package:flutter/services.dart';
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
import 'brew_scene.dart';
import 'common.dart';
import 'labels.dart';
import 'log.dart' show memoryLine;
import 'tactile.dart';
import 'theme.dart';

final _memoryDate = DateFormat('d MMMM', 'tr_TR');

class _Flag {
  bool done = false;
}

/// Uygulama oturumu başına bir kez aktif demleme kontrolü.
final _resumeCheckProvider = Provider((ref) => _Flag());

/// Günün saatine göre başlık.
String _greeting(DateTime now) => switch (now.hour) {
  < 12 => 'Sabah kahvesi',
  < 17 => 'Öğle kahvesi',
  _ => 'Akşam kahvesi',
};

/// Ana ekran (KB-047): kenardan kenara canlı kahve sahnesi, sıradaki tarifin
/// ölçüleri ve tek birincil eylem; sahne yana kaydırılınca öbür yöntem;
/// ardından yöntem seçimi, favoriler, ekipmana uygun tarifler, arama, aktif uzun demlemeler, son anılar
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
    final scale = MediaQuery.textScalerOf(context).scale(1);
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
    // Vitrin: önce favoriler, sonra ekipmana uygun her yöntemden bir tarif;
    // ikisi de yoksa bütün yöntemler.
    final seen = <BrewMethod>{};
    final showcase = [
      ...favorites.take(5),
      for (final r in mine)
        if (seen.add(r.method)) r,
    ];
    if (showcase.isEmpty) {
      showcase.addAll([
        for (final r in others)
          if (seen.add(r.method)) r,
      ]);
    }

    return Scaffold(
      body: ContentGate(
        builder: (context, content) => LayoutBuilder(
          builder: (context, box) => ListView(
            padding: const EdgeInsets.only(bottom: AppTokens.s6),
            children: [
              // İlk ekran: vitrin ve "Bugün kiminle?" görünen alanı tam doldurur;
              // sorudan artan yer sahnenindir (KB-048). Büyük yazıda metin
              // sığacak kadar uzar (KHV-HMI-028).
              SizedBox(
                height: math.max(
                  box.maxHeight,
                  470 + 130 * scale + 1070 * math.max(0.0, scale - 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _Showcase(
                        key: ValueKey(showcase.map((r) => r.id).join('|')),
                        recipes: showcase,
                        people: _people,

                        greeting: _greeting(now),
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
                    ),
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
                    const SizedBox(height: AppTokens.s2),
                  ],
                ),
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

/// Liste bölümü: etiket ve altında kıl çizgi.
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

/// Vitrin: kenardan kenara fotogerçekçi sahne; yana kaydırınca öbür tarif
/// (KHV-FR-RCP-011, KHV-FR-BRW-001, KB-047). Aynı seçim alttaki "Ne
/// demliyoruz?" ile kaydırmadan da yapılır.
class _Showcase extends StatefulWidget {
  const _Showcase({
    super.key,
    required this.recipes,
    required this.people,
    required this.greeting,
    required this.actions,
  });

  final List<Recipe> recipes;
  final int? people;
  final String greeting;
  final List<Widget> actions;

  @override
  State<_Showcase> createState() => _ShowcaseState();
}

class _ShowcaseState extends State<_Showcase> {
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final header = Padding(
      padding: EdgeInsets.fromLTRB(
        AppTokens.gutter,
        top + AppTokens.s2,
        AppTokens.s2,
        AppTokens.s2,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(widget.greeting, style: t.title),
            ),
          ),
          ...widget.actions,
        ],
      ),
    );
    if (widget.recipes.isEmpty) {
      return ColoredBox(color: t.canvas, child: header);
    }
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppTokens.radiusSheet),
      ),
      child: ColoredBox(
        color: t.canvas,
        child: SizedBox.expand(
          child: Stack(
            children: [
              Positioned.fill(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: widget.recipes.length,
                  onPageChanged: (i) {
                    HapticFeedback.selectionClick();
                    setState(() => _page = i);
                  },
                  itemBuilder: (context, i) => _ShowcasePage(
                    recipe: widget.recipes[i],
                    people: widget.people,
                    pages: _pages,
                    index: i,
                    animate: i == _page,
                  ),
                ),
              ),
              header,
              if (widget.recipes.length > 1)
                Positioned(
                  left: AppTokens.gutter,
                  bottom: AppTokens.s3,
                  right: AppTokens.gutter,
                  child: Semantics(
                    label: '${_page + 1} / ${widget.recipes.length} tarif',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < widget.recipes.length; i++)
                          AnimatedContainer(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _page ? 20 : 6,
                            height: 6,
                            decoration: ShapeDecoration(
                              color: i == _page ? t.accent : t.hairline,
                              shape: AppTokens.shape(radius: 3),
                            ),
                          ),
                      ],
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

/// Vitrindeki tek tarif: sahne, yöntem, ölçüler ve rehberli demlemeyi
/// başlatan tek birincil eylem (KHV-FR-BRW-001, KB-032, KB-047).
class _ShowcasePage extends ConsumerWidget {
  const _ShowcasePage({
    required this.recipe,
    required this.people,
    required this.pages,
    required this.index,
    required this.animate,
  });

  final Recipe recipe;
  final int? people;
  final PageController pages;
  final int index;
  final bool animate;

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
        (
          r.method.isEspresso ? 'Çıktı' : 'Su',
          '${formatNumber(r.waterG, decimals: 0)} g',
        ),
      if (duration > 0) ('Süre', formatDuration(duration)),
    ];
    final label = 'Rehberle demle: ${r.name}';
    // Gündüz perdesi beyaz seramiği soldurmasın diye daha ince.
    final day = Theme.of(context).brightness == Brightness.light;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final headerBottom = MediaQuery.paddingOf(context).top + 60;
    return LayoutBuilder(
      builder: (context, box) {
        // Ekipman (sahnenin %19-64'ü) başlık ile yazı arasına oturur; yazı
        // fotoğrafın değil perdenin üstünde kalır (KHV-HMI-034, KB-048).
        final h = box.maxHeight;
        final textTop = (h - 116 - 116 * scale).clamp(h * .2, h);
        final cover = math.max(h, box.maxWidth / sceneWide * 2.1);
        final slack = cover - h;
        final shift = math
            .min(.64 * cover - textTop, .19 * cover - headerBottom)
            .clamp(0.0, slack);
        final alignment = Alignment(0, slack < 1 ? 0 : 2 * shift / slack - 1);
        return Stack(
          fit: StackFit.expand,
          children: [
            // Sahne sayfadan yavaş kayar (derinlik).
            AnimatedBuilder(
              animation: pages,
              builder: (context, child) {
                final page = pages.hasClients && pages.position.haveDimensions
                    ? pages.page ?? 0
                    : index.toDouble();
                final w = MediaQuery.sizeOf(context).width;
                return ClipRect(
                  child: Transform.translate(
                    offset: Offset((page - index) * w * .4, 0),
                    child: child,
                  ),
                );
              },
              child: BrewScene(
                method: r.method,
                animate: animate,
                wide: true,
                alignment: alignment,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [
                    0,
                    .12,
                    .2,
                    math.max(.2, (textTop - 60) / h),
                    math.max(.2, (textTop + 14) / h),
                    1,
                  ],
                  colors: [
                    t.canvas.withValues(alpha: day ? dayVeil(r.method).$1 : .8),
                    t.canvas.withValues(alpha: day ? dayVeil(r.method).$2 : .4),
                    t.canvas.withValues(alpha: 0),
                    t.canvas.withValues(alpha: 0),
                    t.canvas.withValues(alpha: .9),
                    t.canvas,
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.gutter,
                0,
                AppTokens.gutter,
                AppTokens.s8,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Uzun ad ikinci satıra taşıp sahneye binmesin.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      methodName(r.method),
                      maxLines: 1,
                      style: t.display(size: 38),
                    ),
                  ),
                  const SizedBox(height: AppTokens.s1),
                  Text(
                    '${r.name} · ${r.steps.length} adım',
                    style: t.bodyMuted,
                  ),
                  const SizedBox(height: AppTokens.s4),
                  Wrap(
                    spacing: AppTokens.s8,
                    runSpacing: AppTokens.s2,
                    children: [
                      for (final (name, value) in readouts)
                        MergeSemantics(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(value, style: t.readout(size: 24)),
                              MicroLabel(name),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.s4),
                  Tooltip(
                    message: label,
                    // test: rehberle demle: sıradaki tarif
                    child: TactileButton(
                      label: 'Demlemeye başla',
                      icon: LucideIcons300.play,
                      kind: TactileButtonKind.accent,
                      expand: true,
                      onPressed: () => context.push(
                        '/brew?recipe=${r.id}'
                        '${people == null ? '' : '&people=$people'}',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Tarif satırı: yöntem fotoğrafı, ad, ölçüler; favoride tek dokunuşla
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
                  SceneThumb(r.method),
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
          shape: AppTokens.shape(radius: AppTokens.radiusPrimary),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s3),
          child: Row(
            children: [
              SceneThumb(brew.recipe.method, size: 48),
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
