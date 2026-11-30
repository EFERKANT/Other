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
import 'scene.dart';
import 'theme.dart';

final _memoryDate = DateFormat('d MMMM', 'tr_TR');

class _Flag {
  bool done = false;
}

/// Uygulama oturumu başına bir kez aktif demleme kontrolü.
final _resumeCheckProvider = Provider((ref) => _Flag());

/// Ana ekran: gün batımı sahnesi, yöntem seçimi, favoriler, ekipmana uygun
/// tarifler, arama, aktif uzun demlemeler (UC-01, UC-07, KHV-FR-RCP-011,
/// RCP-012, BRW-010; "Sohbet" görünümü KB-026).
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
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final recipes = ref.watch(allRecipesProvider);
    final longBrews = ref.watch(longBrewsProvider).value ?? const [];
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
    // Sahnedeki takım: seçilen yöntem, yoksa ilk favori, yoksa ilk araç.
    final sceneMethod =
        _method ??
        recipes.where((r) => r.favorite).firstOrNull?.method ??
        (owned.isEmpty ? BrewMethod.v60 : owned.first);
    final methods = [
      ...BrewMethod.values.where(owned.contains),
      ...BrewMethod.values.where((m) => !owned.contains(m)),
    ];
    final sceneText = Theme.of(context).extension<SceneColors>()!.text;
    final favorites = filtered.where((r) => r.favorite).toList();
    final mine = filtered
        .where((r) => !r.favorite && owned.contains(r.method))
        .toList();
    final others = filtered
        .where((r) => !r.favorite && !owned.contains(r.method))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Demle'),
        actions: [
          if (ref.watch(communityEnabledProvider))
            // test: topluluk: akış hesapsız okunur
            IconButton(
              tooltip: 'Topluluk',
              icon: const Icon(Icons.forum_outlined),
              onPressed: () => context.push('/community'),
            ),
          IconButton(
            tooltip: 'Hesaplayıcı',
            icon: const Icon(Icons.calculate_outlined),
            onPressed: () => context.push('/calculator'),
          ),
          // test: yardım: sözlük araması
          IconButton(
            tooltip: 'Yardım ve sözlük',
            icon: const Icon(Icons.help_outline),
            onPressed: () => context.push('/help'),
          ),
        ],
      ),
      body: ContentGate(
        builder: (context, content) => ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Stack(
              children: [
                CoffeeScene(method: sceneMethod),
                Positioned(
                  left: 20,
                  top: 18,
                  right: 20,
                  child: ExcludeSemantics(
                    child: Text(
                      'Bir fincan kahvenin\nkırk yıl hatırı vardır.',
                      style: handwriting(context, size: 28, color: sceneText),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                'Bugün kiminle?',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            // Üç seçenek dar ekranda da görünür kalsın diye kaydırma yerine
            // alt satıra geçer.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final (label, n) in const [
                    ('Kendimle', 1),
                    ('Bir arkadaşla', 2),
                    ('Kalabalık', 4),
                  ])
                    // test: kalabalıkta araç sınırı
                    ChoiceChip(
                      label: Text(label),
                      selected: _people == n,
                      // Yeniden dokunmak seçimi kaldırır.
                      onSelected: (on) =>
                          setState(() => _people = on ? n : null),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                'Ne demliyoruz?',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final m in [null, ...methods])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      // test: ne demliyoruz: yöntem seçimi
                      child: ChoiceChip(
                        label: Text(m == null ? 'Tümü' : methodName(m)),
                        selected: _method == m,
                        onSelected: (_) => setState(() => _method = m),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              // test: arama Türkçe karakterlere duyarsız
              child: SearchBar(
                hintText: 'Tarif veya yöntem ara',
                leading: const Icon(Icons.search),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            for (final b in longBrews) _LongBrewCard(brew: b),
            if (memories.isNotEmpty) ...[
              const SectionTitle('Son anılar'),
              for (final b in memories)
                // test: ana ekranda son iki anı
                ListTile(
                  leading: const Icon(Icons.chat_bubble_outline),
                  title: Text(memoryLine(b)!),
                  subtitle: Text(
                    '${brewRecipe(b).name} · ${_memoryDate.format(b.brewedAt)}',
                  ),
                  onTap: () => context.go('/log/${b.id}'),
                ),
            ],
            if (favorites.isNotEmpty) ...[
              const SectionTitle('Favoriler'),
              for (final r in favorites)
                _RecipeTile(r, quickStart: true, people: _people),
            ],
            if (mine.isNotEmpty) ...[
              const SectionTitle('Ekipmanınızla'),
              for (final r in mine) _RecipeTile(r, people: _people),
            ],
            if (others.isNotEmpty) ...[
              SectionTitle(owned.isEmpty ? 'Tüm yöntemler' : 'Diğer yöntemler'),
              for (final r in others) _RecipeTile(r, people: _people),
            ],
            if (filtered.isEmpty)
              const EmptyState(
                icon: Icons.search_off,
                title: 'Sonuç yok',
                message: 'Farklı bir kelimeyle aramayı deneyin.',
              ),
            // Liste sonunda tek reklam alanı (KB-037).
            const AdSlot(placement: AdPlacement.home),
          ],
        ),
      ),
    );
  }
}

class _RecipeTile extends ConsumerWidget {
  const _RecipeTile(this.recipe, {this.quickStart = false, this.people});

  final Recipe recipe;
  final bool quickStart;

  /// "Bugün kiminle?" kişi sayısı; tarife ve hızlı başlatmaya taşınır.
  final int? people;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = recipe;
    final subtitle = r.method.isCupBased
        ? '${r.cups ?? 1} fincan · ${formatNumber(r.coffeeG)} g kahve'
        : r.method.isEspresso
        ? '${formatNumber(r.coffeeG)} g → ${formatNumber(r.waterG)} g'
        : '${formatNumber(r.coffeeG)} g · ${formatNumber(r.waterG)} g su · '
              '${formatRatio(r.ratio)}';
    // test: tarif: doz değişince su ölçeklenir
    return ListTile(
      leading: MethodGlyph(r.method),
      title: Text(r.name),
      subtitle: Text(
        '${methodName(r.method)}${r.owner == RecipeOwner.user ? ' · Benim' : ''}'
        '\n$subtitle',
      ),
      isThreeLine: true,
      onTap: () => context.push(
        '/recipe/${r.id}${people == null ? '' : '?people=$people'}',
      ),
      // Tek dokunuşla favori tarifi başlat (UC-07).
      trailing: quickStart
          // test: favori ana ekranda, tek dokunuşla başlar
          ? IconButton.filled(
              tooltip: '${r.name} hemen başlat',
              icon: const Icon(Icons.play_arrow),
              onPressed: () => context.push(
                '/brew?recipe=${r.id}&quick=1'
                '${people == null ? '' : '&people=$people'}',
              ),
            )
          : const Icon(Icons.chevron_right),
    );
  }
}

/// Aktif uzun demleme kartı: bitince "Aç" ile kalan adımlara geçer
/// (KHV-FR-BRW-010).
class _LongBrewCard extends ConsumerWidget {
  const _LongBrewCard({required this.brew});

  final LongBrew brew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final done = !now.isBefore(brew.endsAt);
    final fmt = DateFormat('d MMM HH:mm', 'tr_TR');
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      // test: uzun demleme bitmeden açılınca
      child: ListTile(
        leading: MethodGlyph(brew.recipe.method),
        title: Text(brew.recipe.name),
        subtitle: Text(done ? 'Hazır' : 'Bitiş: ${fmt.format(brew.endsAt)}'),
        // test: uzun demleme bitmeden açılınca
        trailing: FilledButton.tonal(
          onPressed: () =>
              context.push('/brew?long=${Uri.encodeComponent(brew.id)}'),
          child: Text(done ? 'Tamamla' : 'Aç'),
        ),
      ),
    );
  }
}
