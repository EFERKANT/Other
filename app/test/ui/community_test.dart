import 'package:ev_kahvesi/ui/tactile.dart';
import 'package:ev_kahvesi/app.dart';
import 'package:ev_kahvesi/state/community.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ev_kahvesi/ui/community.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import 'crud_test.dart' show seedBrews;

const _me = CommunityUser(id: 'me', nickname: 'Demci');
const _on = {'community': true};

/// Topluluk açık, bellekte çalışan depo ve iki hazır paylaşım.
Future<(TestEnv, InMemoryFeedRepository)> _setUp(
  WidgetTester tester, {
  CommunityUser? user = _me,
}) async {
  var n = 0;
  var minute = 0;
  final repo = InMemoryFeedRepository(
    clock: () => DateTime.utc(2026, 12, 1, 9, minute++),
    newId: () => 'p${n++}',
  );
  await repo.publish(
    authorId: 'ayse',
    nickname: 'Ayşe',
    draft: const PostDraft(
      text: 'Sabah V60',
      coffeeName: 'Etiyopya',
      brew: BrewSummary(
        method: BrewMethod.v60,
        coffeeG: 15,
        waterG: 250,
        grind: 'Orta-ince',
      ),
    ),
  );
  await repo.publish(
    authorId: 'mehmet',
    nickname: 'Mehmet',
    draft: const PostDraft(text: 'Cezvede köpük tuttu'),
  );
  final env = await setUpEnv(
    tester,
    settings: v60User,
    configure: (e) => e
      ..flags = _on
      ..feed = repo
      ..communityUser = user,
  );
  return (env, repo);
}

Future<void> _openFeed(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Topluluk'));
  await settle(tester);
}

void main() {
  testWidgets('topluluk sunucu olmadan görünmez; adresi açılmaz '
      '(KB-043, KB-034)', (tester) async {
    await setUpEnv(tester, settings: v60User, configure: (e) => e.flags = _on);
    expect(find.byTooltip('Topluluk'), findsNothing);
    await goTo(tester, '/community');
    expect(find.text('Ne demliyoruz?'), findsOneWidget);
  });

  testWidgets('topluluk bayrak kapalıyken görünmez (KB-043, KB-034)', (
    tester,
  ) async {
    await setUpEnv(
      tester,
      settings: v60User,
      configure: (e) => e.feed = InMemoryFeedRepository(clock: DateTime.now),
    );
    expect(find.byTooltip('Topluluk'), findsNothing);
  });

  testWidgets('topluluk: akış hesapsız okunur; yeniden eskiye; takma ad, '
      'kahve ve demleme özeti görünür; paylaş ve beğeni hesap ister '
      '(KHV-FR-FED-006, FED-015, FED-018, FED-038)', (tester) async {
    await _setUp(tester, user: null);
    await _openFeed(tester);
    final mehmet = tester.getTopLeft(find.text('Mehmet')).dy;
    final ayse = tester.getTopLeft(find.text('Ayşe')).dy;
    expect(mehmet, lessThan(ayse), reason: 'yeni olan üstte');
    expect(find.text('Kahve: Etiyopya'), findsOneWidget);
    expect(
      find.text('V60 / Pour over · 15 g kahve · 250 g su · Orta-ince'),
      findsOneWidget,
    );
    expect(find.text('Paylaş'), findsNothing);
    final like = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, LucideIcons300.heart).first,
    );
    expect(like.onPressed, isNull);
  });

  testWidgets('topluluk: yönteme göre süzülür (KHV-FR-FED-017)', (
    tester,
  ) async {
    await _setUp(tester);
    await _openFeed(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'V60 / Pour over'));
    await settle(tester);
    expect(find.text('Ayşe'), findsOneWidget);
    expect(find.text('Mehmet'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Tümü'));
    await settle(tester);
    expect(find.text('Mehmet'), findsOneWidget);
  });

  testWidgets('topluluk: beğeni sayısı artar ve geri alınır '
      '(KHV-FR-FED-020, FED-022, FED-023)', (tester) async {
    final (_, repo) = await _setUp(tester);
    await _openFeed(tester);
    await tester.tap(find.byTooltip('Beğen').first);
    await settle(tester);
    expect(find.byTooltip('Beğeniyi geri al'), findsOneWidget);
    expect((await repo.post('p1'))!.likeCount, 1);
    await tester.tap(find.byTooltip('Beğeniyi geri al'));
    await settle(tester);
    expect((await repo.post('p1'))!.likeCount, 0);
  });

  testWidgets('topluluk: paylaşım yayımlanır; bağlantılı metin nedeniyle '
      'reddedilir; demleme kaydı eklenir (KHV-FR-FED-001, FED-005, FED-012, '
      'FED-013, FED-014)', (tester) async {
    final (env, repo) = await _setUp(tester);
    await seedBrews(env);
    await settle(tester);
    await _openFeed(tester);
    await tester.tap(find.text('Paylaş'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Bugün ne demlediniz?'),
      'Ayrıntı www.ornek.com',
    );
    await tester.tap(find.text('Yayımla'));
    await settle(tester);
    expect(find.text('Web adresi paylaşılamaz.'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Bugün ne demlediniz?'),
      'Bugün çok dengeli oldu',
    );
    await tester.tap(find.text('Son demlememi ekle'));
    await tester.tap(find.text('Yayımla'));
    await settle(tester);
    expect(find.text('Topluluk'), findsOneWidget);
    expect(find.text('Bugün çok dengeli oldu'), findsOneWidget);
    final mine = (await repo.feed(const FeedQuery())).posts.first;
    expect(mine.authorNickname, 'Demci');
    expect(mine.brew, isNotNull);
  });

  testWidgets('topluluk: yorum yazılır, bağlantılı yorum reddedilir, '
      'yazarı siler (KHV-FR-FED-024, FED-026, FED-027, FED-029)', (
    tester,
  ) async {
    final (_, repo) = await _setUp(tester);
    await _openFeed(tester);
    await tester.tap(find.text('0 yorum').first);
    await settle(tester);
    expect(find.text('İlk yorumu siz yazın.'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Yorum yaz'),
      'a@b.com yaz',
    );
    await tester.tap(find.byTooltip('Gönder'));
    await settle(tester);
    expect(find.text('E-posta adresi paylaşılamaz.'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Yorum yaz'),
      'Ellerine sağlık',
    );
    await tester.tap(find.byTooltip('Gönder'));
    await settle(tester);
    expect(find.text('Ellerine sağlık'), findsOneWidget);
    expect(await repo.comments('p1'), hasLength(1));
    await tester.tap(find.byTooltip('Yorumu sil'));
    await settle(tester);
    expect(await repo.comments('p1'), isEmpty);
  });

  testWidgets('topluluk: paylaşım menüsü: şikayet, takip, engelle; kendi '
      'paylaşımında yalnız sil (KHV-FR-FED-030, FED-032, FED-039, '
      'FED-041, KHV-FR-EVT-008.3, KHV-FR-FED-019)', (tester) async {
    final (_, repo) = await _setUp(tester);
    await repo.publish(
      authorId: 'me',
      nickname: 'Demci',
      draft: const PostDraft(text: 'Benim paylaşımım'),
    );
    await _openFeed(tester);
    // Kendi paylaşımı: yalnız Sil.
    await tester.tap(find.byTooltip('Paylaşım işlemleri').first);
    await settle(tester);
    expect(find.text('Şikayet et'), findsNothing);
    await tester.tap(find.text('Sil'));
    await settle(tester);
    expect(find.text('Benim paylaşımım'), findsNothing);
    // Mehmet: takip et → takip görünümünde yalnız o.
    await tester.tap(find.byTooltip('Paylaşım işlemleri').first);
    await settle(tester);
    await tester.tap(find.text('Takip et'));
    await settle(tester);
    await tester.tap(find.text('Takip ettiklerim'));
    await settle(tester);
    expect(find.text('Mehmet'), findsOneWidget);
    expect(find.text('Ayşe'), findsNothing);
    await tester.tap(find.text('Herkes'));
    await settle(tester);
    // Ayşe: şikayet et, sonra engelle → akıştan kalkar.
    await tester.tap(find.byTooltip('Paylaşım işlemleri').last);
    await settle(tester);
    await tester.tap(find.text('Şikayet et'));
    await settle(tester);
    await tester.tap(find.text('Uygunsuz içerik'));
    await settle(tester);
    expect(find.text('Şikayetiniz alındı'), findsOneWidget);
    await tester.tap(find.byTooltip('Paylaşım işlemleri').last);
    await settle(tester);
    await tester.tap(find.text('Engelle'));
    await settle(tester);
    expect(find.text('Ayşe'), findsNothing);
  });

  testWidgets('topluluk: sayfa sayfa yüklenir (KHV-FR-FED-016)', (
    tester,
  ) async {
    final (_, repo) = await _setUp(tester);
    for (var i = 0; i < 9; i++) {
      for (final a in ['a', 'b', 'c']) {
        await repo.publish(
          authorId: '$a$i',
          nickname: 'K$a$i',
          draft: PostDraft(text: 't$a$i'),
        );
      }
    }
    await _openFeed(tester);
    await scrollIn(tester, CommunityScreen, find.text('Daha fazla'), 400);
    // İlk sayfa 20 paylaşım: en eski ikisi (Ayşe, Mehmet) henüz yok.
    expect(find.text('Ayşe', skipOffstage: false), findsNothing);
    await tester.ensureVisible(find.text('Daha fazla'));
    await settle(tester);
    await tester.tap(find.text('Daha fazla'));
    await settle(tester);
    await scrollIn(tester, CommunityScreen, find.text('Ayşe'), 400);
    expect(find.text('Ayşe'), findsOneWidget);
    expect(find.text('Daha fazla', skipOffstage: false), findsNothing);
  });
}

Future<void> goTo(WidgetTester tester, String path) async {
  ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
      .read(routerProvider)
      .go(path);
  await settle(tester);
}
