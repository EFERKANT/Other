// Reklam (KB-037..039): bayrak, Google'ın bölgesel rıza akışı, Google'ın
// sormadığı bölgede kişiselleştirme rızası, yerleşim kuralları, çevrimdışı
// davranış ve aydınlatma. Gerçek SDK testte çağrılmaz.
import 'package:ev_kahvesi/state/settings.dart';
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

  testWidgets('Google\'ın sormadığı bölgede (ör. Türkiye) reklam '
      'kişiselleştirilmeden başlar ve kişiselleştirme bir kez sorulur; reklam '
      'yalnız ana ekran ve Anılar liste sonunda, etiketli (KB-037, KB-039)', (
    tester,
  ) async {
    final env = await setUpEnv(
      tester,
      settings: v60User,
      configure: (e) => e.flags = _adsOn,
    );
    await toListEnd(tester);
    expect(env.ads.prepareCalls, 1);
    expect(find.byType(AdPersonalizationCard), findsOneWidget);
    expect(find.text('TEST REKLAM'), findsOneWidget);
    expect(find.text('Reklam · kişiselleştirilmemiş'), findsOneWidget);
    expect(env.ads.requestedPersonalized, [false], reason: 'rıza yok');
    // Boş Anılar'da liste yerine ilk adım gösterilir, reklam olmaz.
    await seedBrews(env);
    await tester.tap(find.text('Anılar').last);
    await settle(tester, 10);
    await toListEnd(tester);
    expect(find.text('TEST REKLAM'), findsWidgets);
    expect(env.ads.prepareCalls, 1, reason: 'akış bir kez çalışır');
  });

  testWidgets('kişiselleştirme sorusunda "Hayır" seçilince soru kalkar, '
      'reklam kişiselleştirilmeden sürer; iki seçenek eşit ağırlıkta '
      '(KB-039, KHV-HMI-039)', (tester) async {
    final env = await setUpEnv(
      tester,
      settings: v60User,
      configure: (e) => e.flags = _adsOn,
    );
    await toListEnd(tester);
    final yes = find.widgetWithText(OutlinedButton, 'Evet');
    final no = find.widgetWithText(OutlinedButton, 'Hayır');
    expect(tester.getSize(yes).height, tester.getSize(no).height);
    await tester.tap(no);
    await settle(tester, 6);
    expect(
      AppSettings.fromJson((await env.db.readJson('settings'))!)
          .adsPersonalized,
      isFalse,
    );
    expect(find.byType(AdPersonalizationCard), findsNothing);
    expect(find.text('Reklam · kişiselleştirilmemiş'), findsOneWidget);
    expect(env.ads.requestedPersonalized.every((p) => !p), isTrue);
  });

  testWidgets('kişiselleştirme sorusunda "Evet" seçilince reklam '
      'kişiselleştirilmiş olarak yeniden yüklenir (KB-039)', (tester) async {
    final env = await setUpEnv(
      tester,
      settings: v60User,
      configure: (e) => e.flags = _adsOn,
    );
    await toListEnd(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Evet'));
    await settle(tester, 10);
    expect(env.ads.requestedPersonalized, [false, true]);
    expect(find.text('Reklam'), findsOneWidget);
    expect(find.byType(AdPersonalizationCard), findsNothing);
  });

  testWidgets('AB gibi Google\'ın sorduğu bölgede uygulama ayrıca sormaz; '
      'kişiselleştirme Google onayına bırakılır (KB-038, KB-039)', (
    tester,
  ) async {
    final env = await setUpEnv(
      tester,
      settings: v60User,
      configure: (e) {
        e.flags = _adsOn;
        e.ads.regionalConsent = true;
      },
    );
    await toListEnd(tester);
    expect(find.byType(AdPersonalizationCard), findsNothing);
    expect(env.ads.requestedPersonalized, [true]);
  });

  testWidgets('Türkiye\'de kişiselleştirme Ayarlar > Gizlilik\'ten kapatılır; '
      'reklam kişiselleştirilmeden yeniden yüklenir (KB-039, KHV-HMI-039)', (
    tester,
  ) async {
    final env = await setUpEnv(
      tester,
      settings: v60User.copyWith(adsPersonalized: true),
      configure: (e) => e.flags = _adsOn,
    );
    await tester.tap(find.text('Ayarlar'));
    await settle(tester);
    final sw = find.text('Kişiselleştirilmiş reklam', skipOffstage: false);
    await tester.scrollUntilVisible(
      find.text('Verimi dışa aktar'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(sw);
    await settle(tester);
    expect(find.text('Google reklam tercihleri'), findsNothing);
    await tester.tap(find.text('Kişiselleştirilmiş reklam'));
    await settle(tester);
    expect(
      AppSettings.fromJson((await env.db.readJson('settings'))!)
          .adsPersonalized,
      isFalse,
    );
    await tester.tap(find.text('Demle'));
    await settle(tester);
    await toListEnd(tester);
    expect(env.ads.requestedPersonalized.last, isFalse);
    expect(find.byType(AdPersonalizationCard), findsNothing);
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
          e.ads.regionalConsent = true;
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
    expect(find.textContaining('yalnız izninizle'), findsOneWidget);
    expect(find.textContaining('kişiselleştirilmemiş'), findsOneWidget);
    expect(find.textContaining('Google '), findsWidgets);
    expect(find.textContaining('İzleme'), findsOneWidget);
    expect(
      find.textContaining('satın alma bağlantısı göstermez'),
      findsNothing,
    );
    expect(find.textContaining('"Reklam" etiketiyle'), findsOneWidget);
  });
}
