// Sayfa düzeyi izlenebilirlik: uygulamanın her sayfası (app.dart'taki her
// rota) burada bir kez, kendi gereksinimiyle kayıtlıdır ve aynı ortak
// denetimden geçer. tool/ui_audit.py app.dart'ta olup burada olmayan rotayı
// reddeder.
import 'package:ev_kahvesi/app.dart';
import 'package:ev_kahvesi/state/community.dart';
import 'package:ev_kahvesi/state/settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ev_kahvesi/ui/tactile.dart';

import '../helpers.dart';
import 'crud_test.dart' show seedBrews;

/// Bir sayfa: rota şablonu, açılacak örnek yol, başlığı ve sayfanın kendi
/// gereksinimleri.
typedef AppPage = ({String route, String path, String title, String reqs});

/// Uygulamanın tüm sayfaları (`app.dart` rotaları).
final List<AppPage> appPages = [
  (
    route: '/onboarding',
    path: '/onboarding',
    title: 'Hangi demleme araçlarınız var?',
    reqs: 'UC-01, KHV-FR-ONB-001, ONB-005, KHV-HMI-016, HMI-038',
  ),
  (
    route: '/',
    path: '/',
    title: 'Ne demliyoruz?',
    reqs: 'UC-07, KHV-FR-RCP-011, RCP-012',
  ),
  (
    route: '/recipe/:id',
    path: '/recipe/sys-v60',
    title: 'V60 başlangıç',
    reqs: 'KHV-FR-RCP-002, RCP-004, KHV-HMI-011',
  ),
  (
    route: '/calculator',
    path: '/calculator',
    title: 'Hesaplayıcı',
    reqs: 'KHV-FR-RCP-002, RCP-003',
  ),
  (
    route: '/log',
    path: '/log',
    title: 'Anılar',
    reqs: 'UC-06, KHV-FR-LOG-001, LOG-002',
  ),
  (
    route: '/log/new',
    path: '/log/new',
    title: 'Elle kaydet',
    reqs: 'KHV-FR-LOG-006',
  ),
  (
    route: '/log/:id',
    path: '/log/b1',
    title: 'V60 başlangıç',
    reqs: 'KHV-FR-LOG-001, LOG-003',
  ),
  (
    route: '/beans/new',
    path: '/beans/new',
    title: 'Çekirdek ekle',
    reqs: 'KHV-FR-LOG-004',
  ),
  (
    route: '/beans/:id',
    path: '/beans/k1',
    title: 'Çekirdek',
    reqs: 'KHV-FR-LOG-004, LOG-008',
  ),
  (
    route: '/corner',
    path: '/corner',
    title: 'Köşem',
    reqs: 'KB-041, UC-05, KHV-FR-EQP-001',
  ),
  (
    route: '/corner/edit',
    path: '/corner/edit',
    title: 'Ekipman profili',
    reqs: 'KB-041, KHV-FR-ONB-003, ONB-004',
  ),
  (
    route: '/corner/discover',
    path: '/corner/discover',
    title: 'Keşfet',
    reqs: 'KB-041, KHV-FR-EQP-002, EQP-004, EQP-006',
  ),
  (
    route: '/corner/gear/:id',
    path: '/corner/gear/brewer%3Av60',
    title: 'V60 / Pour over',
    reqs: 'KB-041, KHV-FR-EQP-002',
  ),
  (
    route: '/settings',
    path: '/settings',
    title: 'Ayarlar',
    reqs: 'KHV-FR-SET-001, SET-002',
  ),
  (
    route: '/settings/equipment',
    path: '/settings/equipment',
    title: 'Ekipman profili',
    reqs: 'KHV-FR-ONB-003, ONB-004',
  ),
  (
    route: '/settings/maintenance',
    path: '/settings/maintenance',
    title: 'Bakım',
    reqs: 'KHV-FR-ENG-001, ENG-002',
  ),
  (
    route: '/settings/scale',
    path: '/settings/scale',
    title: 'Terazi',
    reqs: 'KHV-FR-SCL-002, SCL-007',
  ),
  (
    route: '/brew',
    path: '/brew?recipe=sys-v60',
    title: 'Hazırlık · V60 başlangıç',
    reqs: 'UC-02, KHV-FR-BRW-001, BRW-002',
  ),
  (
    route: '/taste/:id',
    path: '/taste/b1',
    title: 'Tadı nasıldı?',
    reqs: 'UC-03, KHV-FR-DIA-001, KHV-HMI-013',
  ),
  (
    route: '/help',
    path: '/help',
    title: 'Yardım ve sözlük',
    reqs: 'KHV-FR-HLP-001, HLP-002',
  ),
  (
    route: '/import/:payload',
    path:
        '/import/${encodeSharedRecipe(bundle.recipes.firstWhere((r) => r.id == 'sys-chemex'))}',
    title: 'Paylaşılan tarif',
    reqs: 'KHV-ARC-003, KHV-FR-SOC-003',
  ),
  (
    route: '/community',
    path: '/community',
    title: 'Topluluk',
    reqs: 'KB-043, KHV-FR-FED-015, FED-017, FED-018',
  ),
  (
    route: '/community/new',
    path: '/community/new',
    title: 'Yeni paylaşım',
    reqs: 'KB-043, KHV-FR-FED-001, FED-014',
  ),
  (
    route: '/community/post/:id',
    path: '/community/post/p0',
    title: 'Paylaşım',
    reqs: 'KB-043, KHV-FR-FED-024, FED-027',
  ),
  (
    route: '/feedback',
    path: '/feedback',
    title: 'Geri bildirim',
    reqs: 'KHV-FR-HLP-003',
  ),
  (
    route: '/legal',
    path: '/legal',
    title: 'Koşullar ve emniyet',
    reqs: 'KHV-NFR-037',
  ),
];

/// iOS'un en büyük erişilebilirlik yazı ölçeği (AX5: 53 / 17 pt).
const maxTextScale = 3.12;

/// Dar iPhone: 375 x 667 pt, çentik ve ev çubuğu payı (KHV-HMI-026).
const _size = Size(375, 667);
const _safeTop = 47.0;
const _safeBottom = 34.0;

Future<TestEnv> openPage(WidgetTester tester, AppPage p) async {
  // Topluluk sayfaları sunucu ve bayrak ister (KB-043); bellekte çalışan
  // depo ve tek paylaşımla açılır.
  final community = p.route.startsWith('/community');
  final feed = community
      ? InMemoryFeedRepository(
          clock: () => DateTime.utc(2026, 12, 1, 9),
          newId: () => 'p0',
        )
      : null;
  await feed?.publish(
    authorId: 'ayse',
    nickname: 'Ayşe',
    draft: const PostDraft(text: 'Sabah V60'),
  );
  final env = await setUpEnv(
    tester,
    settings: p.route == '/onboarding' ? const AppSettings() : v60User,
    configure: community
        ? (e) => e
            ..flags = const {'community': true}
            ..feed = feed
            ..communityUser = const CommunityUser(id: 'me', nickname: 'Demci')
        : null,
  );
  tester.view.physicalSize = _size * 3;
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(
    top: _safeTop * 3,
    bottom: _safeBottom * 3,
  );
  tester.view.viewPadding = tester.view.padding;
  addTearDown(tester.view.resetPadding);
  addTearDown(tester.view.resetViewPadding);
  await seedBrews(env);
  await settle(tester);
  if (p.route != '/onboarding' && p.path != '/') {
    final router = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(routerProvider);
    const tabs = {'/corner', '/log', '/settings'};
    if (tabs.contains(p.path)) {
      router.go(p.path);
    } else {
      router.push(p.path);
    }
    await settle(tester, 30);
  }
  return env;
}

/// Kaydırılmayan (sabit yerleşimli) etkileşimli ögeler.
Iterable<Element> fixedInteractive() => find
    .byWidgetPredicate(
      (w) =>
          w is ButtonStyleButton ||
          w is IconButton ||
          w is FloatingActionButton ||
          w is PressScale ||
          w is SearchBar,
    )
    .hitTestable()
    .evaluate()
    .where(
      (e) =>
          e.findAncestorWidgetOfExactType<Scrollable>() == null ||
          e.findAncestorWidgetOfExactType<AppBar>() != null,
    );

void main() {
  for (final p in appPages) {
    testWidgets('sayfa ${p.route}: açılır, başlığı görünür; dar ekranda ve '
        'en büyük yazıda taşmaz; sabit ögeler güvenli alanda; dokunulan '
        'her öge etiketli ve en az 48 dp; çekmece menü yok; geçiş ≤ 400 ms '
        '(${p.reqs}; KHV-HMI-025, HMI-026, HMI-027, HMI-028, HMI-029, '
        'HMI-031, KHV-NFR-008; KHV-HMI-025.1, KHV-HMI-026.1, 026.4, '
        'KHV-HMI-027.3, KHV-HMI-028.4, KHV-HMI-029.3, '
        'KHV-NFR-008.1)', (tester) async {
      final semantics = tester.ensureSemantics();
      await openPage(tester, p);
      expect(find.text(p.title), findsWidgets, reason: 'başlık');
      expect(tester.takeException(), isNull, reason: '375 pt');

      // HMI-029: sayfa geçişi 400 ms'yi aşmaz.
      final route = ModalRoute.of(tester.element(find.text(p.title).first))!;
      expect(
        route.transitionDuration,
        lessThanOrEqualTo(const Duration(milliseconds: 400)),
      );

      // HMI-027: hamburger menü yok.
      expect(find.byType(Drawer), findsNothing);
      for (final s in tester.widgetList<Scaffold>(find.byType(Scaffold))) {
        expect(s.drawer, isNull);
        expect(s.endDrawer, isNull);
      }

      // HMI-026: sabit yerleşimli ögeler sistem güvenli alanının içinde.
      final fixed = fixedInteractive().toList();
      expect(fixed, isNotEmpty, reason: 'en az geri/sekme düğmesi');
      for (final e in fixed) {
        final r =
            (e.renderObject! as RenderBox).localToGlobal(Offset.zero) &
            (e.renderObject! as RenderBox).size;
        expect(r.top, greaterThanOrEqualTo(_safeTop - 0.5), reason: '$e üst');
        expect(
          r.bottom,
          lessThanOrEqualTo(_size.height - _safeBottom + 0.5),
          reason: '$e alt',
        );
      }

      // HMI-025, HMI-031, NFR-008: dokunma hedefi ve ekran okuyucu etiketi.
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // HMI-028, NFR-008: sistemin en büyük yazı boyutunda taşma yok. iOS
      // AX5 gövde yazısı 53 pt / 17 pt ≈ 3,12; Android en çok 2. Liste
      // yalnız görünen kısmı çizer; sayfa baştan sona kaydırılarak her
      // konumda denetlenir (KB-036).
      tester.platformDispatcher.textScaleFactorTestValue = maxTextScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await settle(tester, 10);
      expect(tester.takeException(), isNull, reason: 'en büyük yazı, üst');
      final vertical = find.byWidgetPredicate(
        (w) =>
            w is Scrollable &&
            axisDirectionToAxis(w.axisDirection) == Axis.vertical,
      );
      // Yazı alanlarının iç kaydırıcısı sayfa değildir.
      final pages = vertical
          .evaluate()
          .where((e) => e.findAncestorWidgetOfExactType<EditableText>() == null)
          .toList();
      for (final e in pages) {
        if (!e.mounted) continue;
        final pos = (e as StatefulElement).state as ScrollableState;
        var guard = 0;
        while (e.mounted &&
            pos.position.pixels < pos.position.maxScrollExtent &&
            guard++ < 60) {
          pos.position.jumpTo(
            (pos.position.pixels + 300).clamp(0, pos.position.maxScrollExtent),
          );
          await settle(tester, 2);
          expect(
            tester.takeException(),
            isNull,
            reason: 'en büyük yazı, ${pos.position.pixels.round()} px',
          );
        }
      }
      semantics.dispose();
    });
  }
}
