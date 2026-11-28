// Reklam (KB-037, KB-038): bayrak, Google'ın bölgesel rıza akışı,
// yerleşim kuralları, çevrimdışı davranış ve aydınlatma. Gerçek SDK testte
// çağrılmaz; ayrı bir uygulama rızası sorulmaz (ürün sahibi kararı).
import 'package:ev_kahvesi/ui/ad_slot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import 'crud_test.dart' show seedBrews;

const _adsOn = {'ads': true, 'share': true, 'backup': true, 'tts': true};

/// Dikey listenin sonuna kaydırır (reklam alanı liste sonundadır).
Future<void> toListEnd(WidgetTester tester) async {
  // Anılar'da önce yatay sekme sayfası gelir; dikey listeyi seç.
  final s = tester.state<ScrollableState>(
    find
        .byWidgetPredicate(
          (w) =>
              w is Scrollable &&
              axisDirectionToAxis(w.axisDirection) == Axis.vertical,
        )
        .first,
  );
  for (var i = 0; i < 2; i++) {
    s.position.jumpTo(s.position.maxScrollExtent);
    await settle(tester, 6);
  }
}

Future<void> openLegal(WidgetTester tester) async {
  await tester.tap(find.text('Ayarlar'));
  await settle(tester);
  await tester.scrollUntilVisible(
    find.text('Kullanım koşulları ve emniyet beyanı'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.text('Kullanım koşulları ve emniyet beyanı'));
  await settle(tester);
}

void main() {
  testWidgets('bayrak kapalıyken reklam ve reklam ayarı yok; SDK '
      'hazırlanmaz (KB-037, KHV-ARC-006)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await toListEnd(tester);
    expect(find.text('TEST REKLAM'), findsNothing);
    await openLegal(tester);
    expect(find.textContaining('satın alma bağlantısı göstermez'), findsOne);
    expect(find.text('Reklam'), findsNothing);
    expect(env.ads.prepareCalls, 0);
    expect(env.ads.loadCalls, 0);
  });

  testWidgets('ilk açılışta Google rıza akışı çalışmaz; kurulumdan rehber '
      'moda 3 ekran reklamsız (KB-038, KHV-HMI-038)', (tester) async {
    final env = await setUpEnv(tester, configure: (e) => e.flags = _adsOn);
    await tester.tap(find.text('V60 / Pour over'));
    await settle(tester);
    await tester.tap(find.text('Devam'));
    await settle(tester);
    await tester.tap(find.text('Rehberle demle'));
    await settle(tester);
    expect(find.text('Demlemeyi başlat'), findsOneWidget);
    expect(find.byType(AdSlot), findsNothing);
    expect(env.ads.prepareCalls, 0, reason: 'izin penceresi yok');
  });

  testWidgets('kurulumdan sonra ayrı bir uygulama rızası sorulmadan Google '
      'rıza akışı çalışır; reklam yalnız ana ekran ve Anılar liste sonunda, '
      '"Reklam" etiketiyle (KB-037, KB-038)', (tester) async {
    final env = await setUpEnv(
      tester,
      settings: v60User,
      configure: (e) => e.flags = _adsOn,
    );
    await toListEnd(tester);
    expect(find.widgetWithText(OutlinedButton, 'İzin ver'), findsNothing);
    expect(env.ads.prepareCalls, 1);
    expect(find.text('TEST REKLAM'), findsOneWidget);
    expect(find.text('Reklam'), findsOneWidget);
    // Boş Anılar'da liste yerine ilk adım gösterilir, reklam olmaz.
    await seedBrews(env);
    await tester.tap(find.text('Anılar').last);
    await settle(tester, 10);
    await toListEnd(tester);
    expect(find.text('TEST REKLAM'), findsWidgets);
    expect(env.ads.prepareCalls, 1, reason: 'akış bir kez çalışır');
  });

  testWidgets('rehberli demleme, tarif ve hazırlık reklamsız (KB-037: '
      'dikkat ve emniyet)', (tester) async {
    await setUpEnv(
      tester,
      settings: v60User,
      configure: (e) => e.flags = _adsOn,
    );
    await tapRecipe(tester, 'V60 başlangıç');
    expect(find.byType(AdSlot), findsNothing, reason: 'tarif');
    await tester.tap(find.text('Rehberle demle'));
    await settle(tester);
    expect(find.byType(AdSlot), findsNothing, reason: 'hazırlık');
    await tapStart(tester);
    await settle(tester, 6);
    expect(find.byType(AdSlot), findsNothing, reason: 'rehber mod');
  });

  testWidgets('Google rıza akışı reklama izin vermezse reklam yüklenmez '
      '(KB-038)', (tester) async {
    final env = await setUpEnv(
      tester,
      settings: v60User,
      configure: (e) {
        e.flags = _adsOn;
        e.ads.canRequest = false;
      },
    );
    await toListEnd(tester);
    expect(env.ads.prepareCalls, 1);
    expect(env.ads.loadCalls, 0);
    expect(find.text('TEST REKLAM'), findsNothing);
  });

  testWidgets('çevrimdışıyken reklam alanı yer kaplamaz, hata yok '
      '(KB-037, KHV-NFR-004)', (tester) async {
    final env = await setUpEnv(
      tester,
      settings: v60User,
      configure: (e) {
        e.flags = _adsOn;
        e.ads.failLoad = true;
      },
    );
    await toListEnd(tester);
    expect(env.ads.loadCalls, 1);
    expect(find.text('Reklam'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final required in [true, false]) {
    testWidgets('Google reklam tercihleri yalnız gerektiği bölgede '
        'Ayarlar\'da açılır (KB-038) [gerekli: $required]', (tester) async {
      final env = await setUpEnv(
        tester,
        settings: v60User,
        configure: (e) {
          e.flags = _adsOn;
          e.ads.privacyRequired = required;
        },
      );
      await tester.tap(find.text('Ayarlar'));
      await settle(tester);
      await tester.scrollUntilVisible(
        find.text('Verimi dışa aktar'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      final tile = find.text('Google reklam tercihleri', skipOffstage: false);
      if (!required) {
        expect(tile, findsNothing);
        return;
      }
      await tester.ensureVisible(tile);
      await settle(tester);
      await tester.tap(find.text('Google reklam tercihleri'));
      await settle(tester);
      expect(env.ads.privacyShown, 1);
    });
  }

  testWidgets('reklam açıkken aydınlatma metni Google\'a aktarımı, işlenen '
      'veriyi ve kişiselleştirmeyi kapatma yollarını söyler (KB-038, '
      'KHV-NFR-034)', (tester) async {
    await setUpEnv(
      tester,
      settings: v60User,
      configure: (e) => e.flags = _adsOn,
    );
    await openLegal(tester);
    await tester.scrollUntilVisible(
      find.textContaining('yurtdışına aktarır'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('reklam kimliği, IP adresi'), findsOneWidget);
    expect(find.textContaining('Google reklam tercihleri'), findsOneWidget);
    expect(find.textContaining('İzleme'), findsOneWidget);
    expect(
      find.textContaining('satın alma bağlantısı göstermez'),
      findsNothing,
    );
    expect(find.textContaining('"Reklam" etiketiyle'), findsOneWidget);
  });
}
