import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import '../state/providers.dart';
import '../state/settings.dart';
import 'brew_scene.dart';
import 'common.dart';
import 'labels.dart';
import 'line_icons.dart';
import 'tactile.dart';

/// Eşya sayfasının yolu; kimlikteki `:` kodlanır.
String gearPath(Gear g) => '/corner/gear/${Uri.encodeComponent(g.id)}';

/// Kahve köşem (KB-041 K-3): kullanıcının elindeki eşyalar, köşesine özel
/// püf noktası, yalnız elindekiyle yapılabilecekler ve Keşfet. Marka,
/// model, fiyat ve satın alma bağlantısı yoktur (KHV-FR-EQP-006, KB-017).
class CornerScreen extends ConsumerWidget {
  const CornerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider).value ?? const AppSettings();
    final e = s.equipment;
    final owned = ownedGear(e);
    final tips = cornerTips(e, s.coffee);
    final top = topContribution(e);
    return Scaffold(
      appBar: HudBar(
        title: const Text('Köşem'),
        actions: [
          // test: köşem: eşyalar, püf ve bugün
          IconButton(
            tooltip: 'Köşemi düzenle',
            icon: const Icon(LucideIcons300.pencil),
            onPressed: () => context.push('/corner/edit'),
          ),
        ],
      ),
      body: ContentGate(
        builder: (context, content) {
          final today = [
            for (final m in BrewMethod.values)
              if (e.brewers.contains(m))
                content.recipes.firstWhere((r) => r.method == m),
          ];
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              if (owned.isEmpty)
                EmptyState(
                  icon: LucideIcons300.armchair,
                  title: 'Köşeniz henüz boş',
                  message:
                      'Elinizdeki demleme araçlarını ekleyin; her şeyi onlara '
                      'göre anlatalım.',
                  actionLabel: 'Köşemi kur',
                  onAction: () => context.push('/corner/edit'),
                ),
              if (tips.isNotEmpty) _TipCard(text: cornerTipText(tips.first)),
              if (owned.isNotEmpty) const SectionTitle('Elimdekiler'),
              for (final g in owned)
                _GearTile(
                  gear: g,
                  kettle: e.kettle,
                  subtitle: content.gearContent(g)?.summary,
                ),
              if (today.isNotEmpty) const SectionTitle('Bugün ne yapalım?'),
              for (final r in today)
                // test: köşem: eşyalar, püf ve bugün
                HudTile(
                  leading: SceneThumb(r.method, size: 48),
                  title: Text(r.name),
                  subtitle: Text(methodName(r.method)),
                  trailing: const Icon(LucideIcons300.chevronRight),
                  onTap: () => context.push('/recipe/${r.id}'),
                ),
              const SectionTitle('Keşfet'),
              HudPanel(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                // test: köşem: keşfet
                child: HudTile(
                  leading: const LineIcon(LineGlyph.discover),
                  title: Text(
                    top == null
                        ? 'Başka neler var?'
                        : 'Köşenize en çok katkı: ${gearName(top, owned: e)}',
                  ),
                  subtitle: const Text(
                    'Köşenizde olmayan araçlar, ne işe yaradıkları',
                  ),
                  trailing: const Icon(LucideIcons300.chevronRight),
                  onTap: () => context.push('/corner/discover'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Keşfet (KB-041 K-5, UC-05, KHV-FR-EQP-001, EQP-004): köşede olmayan
/// eşyalar, köşeye en çok katkısı olan başta. Marka ve model önerilmez,
/// fiyat ve satın alma bağlantısı yok (KHV-FR-EQP-006, KB-017).
class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider).value ?? const AppSettings();
    final e = s.equipment;
    final beans = ref.watch(beansProvider).value ?? const [];
    final usesFresh = beans.any((b) => b.roastDate != null && !b.archived);
    final next = nextPurchase(e, usesFreshBeans: usesFresh);
    final top = topContribution(e);
    final list = discoverGear(e);
    return Scaffold(
      appBar: HudBar(title: const Text('Keşfet')),
      body: ContentGate(
        builder: (context, content) => ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (next != null)
              HudPanel(
                margin: const EdgeInsets.all(16),
                child: HudTile(
                  leading: const Icon(LucideIcons300.trendingUp),
                  title: const Text('Sıradaki önerimiz'),
                  subtitle: Text(purchaseName(next)),
                ),
              ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Tadı en çok iyileştiren yatırım demleme aracı değil, '
                'öğütücüdür. Marka önermiyoruz; neye bakacağınızı anlatıyoruz.',
              ),
            ),
            const SizedBox(height: 8),
            for (final g in list)
              _GearTile(
                gear: g,
                owned: e,
                highlight: g == top,
                subtitle: content.gearContent(g)?.contribution,
              ),
          ],
        ),
      ),
    );
  }
}

/// Eşya sayfası (KB-041 K-4): ne işe yarar, püf noktaları, sık hatalar,
/// bakım, neler yapılır. Köşede değilse neye bakılacağı ve "Köşeme ekle"
/// (KHV-FR-EQP-002).
class GearScreen extends ConsumerWidget {
  const GearScreen({super.key, required this.gearId});

  final String gearId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider).value ?? const AppSettings();
    final e = s.equipment;
    final g = Gear.tryParse(gearId);
    if (g == null) {
      return Scaffold(
        appBar: HudBar(),
        body: const EmptyState(
          icon: LucideIcons300.searchX,
          title: 'Bu eşya bulunamadı',
          message: 'Köşem sayfasından yeniden seçin.',
        ),
      );
    }
    final isOwned = ownedGear(e).contains(g);
    final name = gearName(g, owned: isOwned ? null : e);
    return Scaffold(
      appBar: HudBar(title: Text(name)),
      body: ContentGate(
        builder: (context, content) {
          final c = content.gearContent(g);
          final method = g.method;
          final tips = [
            if (method != null)
              for (final t in cornerTips(e, s.coffee, method: method))
                cornerTipText(t),
            if (method != null) ...content.method(method).tips,
            ...?c?.tips,
          ];
          final guides = [
            for (final id in _guideIds(g))
              ...content.guides.where((x) => x.id == id),
          ];
          final recipe = method == null
              ? null
              : content.recipes.firstWhere((r) => r.method == method);
          final t = Theme.of(context).textTheme;
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              if (method != null)
                SizedBox(
                  height: 240,
                  child: BrewScene(
                    method: method,
                    wide: true,
                    alignment: const Alignment(0, -.28),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  children: [
                    if (method == null) ...[
                      LineIcon(
                        LineGlyph.forGear(g, kettle: e.kettle),
                        size: 48,
                      ),
                      const SizedBox(width: 16),
                    ],
                    Expanded(child: Text(c?.summary ?? '', style: t.bodyLarge)),
                  ],
                ),
              ),
              if (!isOwned && c != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text(c.contribution),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (isOwned && recipe != null)
                      FilledButton.icon(
                        onPressed: () => context.push('/recipe/${recipe.id}'),
                        icon: const Icon(LucideIcons300.play),
                        label: const Text('Bununla demle'),
                      ),
                    if (!isOwned)
                      FilledButton.icon(
                        onPressed: () => _add(context, ref, g),
                        icon: const LineIcon(LineGlyph.add, size: 18),
                        label: const Text('Köşeme ekle'),
                      ),
                  ],
                ),
              ),
              if (tips.isNotEmpty) ...[
                const _Heading(LineGlyph.tip, 'Püf noktaları'),
                for (final x in tips) _Bullet(x),
              ],
              if (c != null && c.mistakes.isNotEmpty) ...[
                const _Heading(LineGlyph.mistake, 'Sık hatalar'),
                for (final x in c.mistakes) _Bullet(x),
              ],
              if (c != null && c.care.isNotEmpty) ...[
                const _Heading(LineGlyph.care, 'Bakım'),
                for (final x in c.care) _Bullet(x),
              ],
              if (c != null && c.makes.isNotEmpty) ...[
                const _Heading(LineGlyph.cup, 'Neler yapılır'),
                for (final x in c.makes) _Bullet(x),
              ],
              if (!isOwned)
                for (final guide in guides) ...[
                  _Heading(LineGlyph.discover, 'Alırken: ${guide.name}'),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                    child: Text('Dikkat edin', style: t.labelLarge),
                  ),
                  for (final l in guide.lookFor) _Bullet(l),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text('Kaçının', style: t.labelLarge),
                  ),
                  for (final a in guide.avoid) _Bullet(a),
                ],
            ],
          );
        },
      ),
    );
  }

  /// Demleme aracı doğrudan köşeye eklenir; yardımcı eşyanın türü (ör.
  /// öğütücü çeşidi) ekipman profilinde seçilir.
  Future<void> _add(BuildContext context, WidgetRef ref, Gear g) async {
    if (g.kind != GearKind.brewer) {
      await context.push('/corner/edit');
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    await ref
        .read(settingsProvider.notifier)
        .change(
          (s) => s.copyWith(
            equipment: s.equipment.copyWith(
              brewers: {...s.equipment.brewers, g.method!},
            ),
          ),
        );
    messenger.showSnackBar(
      SnackBar(content: Text('${methodName(g.method!)} köşenize eklendi')),
    );
  }

  /// Eşyanın seçim rehberleri (içerik paketindeki `guides`).
  static List<String> _guideIds(Gear g) => switch (g.kind) {
    GearKind.brewer => switch (g.method!) {
      BrewMethod.espresso => ['espresso_machine', 'espresso_grinder'],
      BrewMethod.dripMachine => ['drip_machine'],
      BrewMethod.turkish => ['turkish'],
      _ => ['brewer'],
    },
    GearKind.grinder => ['hand_grinder', 'electric_grinder'],
    GearKind.scale => ['scale'],
    GearKind.kettle => ['kettle'],
    GearKind.milkFrother => const [],
  };
}

/// Köşe veya Keşfet satırı; dokununca eşya sayfası açılır (KB-041).
class _GearTile extends StatelessWidget {
  const _GearTile({
    required this.gear,
    this.owned,
    this.kettle,
    this.subtitle,
    this.highlight = false,
  });

  final Gear gear;

  /// Keşfet'te kullanıcının köşesi (eşyanın adı buna göre).
  final EquipmentProfile? owned;
  final KettleType? kettle;
  final String? subtitle;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return HudPanel(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      highlight: highlight,
      // test: köşem: eşyalar, püf ve bugün
      child: HudTile(
        // Demleme aracı fotoğrafıyla, yardımcı eşya çizgi simgeyle.
        leading: switch (gear.method) {
          final m? => SceneThumb(m, size: 56),
          null => SizedBox(
            width: 56,
            child: Center(
              child: LineIcon(
                LineGlyph.forGear(gear, kettle: kettle),
                size: 32,
              ),
            ),
          ),
        },
        title: Text(gearName(gear, owned: owned)),
        subtitle: Text(
          [if (highlight) 'Köşenize en çok katkısı olan', ?subtitle].join('\n'),
        ),
        trailing: const Icon(LucideIcons300.chevronRight),
        onTap: () => context.push(gearPath(gear)),
      ),
    );
  }
}

/// Köşeye özel püf: nötr kutu, kırmızı veya parlak renk yok (K-9).
class _TipCard extends StatelessWidget {
  const _TipCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return HudPanel(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LineIcon(LineGlyph.tip, color: scheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Köşenize özel',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(text),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.glyph, this.text);

  final LineGlyph glyph;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
    child: Semantics(
      header: true,
      child: Row(
        children: [
          LineIcon(
            glyph,
            size: 22,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.titleMedium),
          ),
        ],
      ),
    ),
  );
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 3, 16, 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('·  '),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
