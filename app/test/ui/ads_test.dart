// Reklam altyapısı (KB-037): bayrak, açık rıza, yerleşim kuralları,
// çevrimdışı davranış ve aydınlatma. Gerçek SDK testte çağrılmaz.
import 'package:ev_kahvesi/state/settings.dart';
import 'package:ev_kahvesi/ui/ad_slot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import 'crud_test.dart' show seedBrews;

const _adsOn = {'ads': true, 'share': true, 'backup': true, 'tts': true};

Future<AppSettings> stored(TestEnv env) async =>
    AppSettings.fromJson((await env.db.readJson('settings'))!);

/// Ana ekranın sonuna kaydırır (reklam alanı liste sonundadır).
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
  s.position.jumpTo(s.position.maxScrollExtent);
  await settle(tester, 6);
  s.position.jumpTo(s.position.maxScrollExtent);
  await settle(tester, 6);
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
  testWidgets('bayrak kapalıyken reklam, rıza sorusu ve reklam ayarı yok; '
      'SDK hazırlanmaz (KB-037, KHV-ARC-006)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await toListEnd(tester);
    expect(find.byType(AdConsentCard), findsNothing);
    expect(find.text('TEST REKLAM'), findsNothing);
    await tester.tap(find.text('Anılar').last);
    await settle(tester);
    expect(find.byType(AdConsentCard), findsNothing);
    await openLegal(tester);
    expect(find.textContaining('satın alma bağlantısı göstermez'), findsOne);
    expect(find.text('Reklam'), findsNothing);
    expect(env.ads.prepareCalls, 0);
    expect(env.ads.loadCalls, 0);
  });

  testWidgets('ilk açılışta rıza sorulmaz; kurulumdan rehber moda 3 ekran '
      'reklamsız (KB-037, KHV-HMI-038)', (tester) async {
    final env = await setUpEnv(tester, configure: (e) => e.flags = _adsOn);
    expect(find.byType(AdConsentCard), findsNothing);
    await tester.tap(find.text('V60 / Pour over'));
    await settle(tester);
    await tester.tap(find.text('Devam'));
    await settle(tester);
    expect(find.byType(AdConsentCard), findsNothing);
    await tester.tap(find.text('Rehberle demle'));
    await settle(tester);
    expect(find.text('Demlemeyi başlat'), findsOneWidget);
    expect(find.byType(AdSlot), findsNothing);
    expect(env.ads.prepareCalls, 0);
  });

  testWidgets('rıza kartında "İzin verme" seçilince reklam istenmez ve kart '
      'kaybolur; iki seçenek eşit ağırlıkta (KB-037, KHV-NFR-034, '
      'KHV-HMI-039)', (tester) async {
    final env = await setUpEnv(
      tester,
      settings: v60User,
      configure: (e) => e.flags = _adsOn,
    );
    await toListEnd(tester);
    expect(find.byType(AdConsentCard), findsOneWidget);
    final yes = find.widgetWithText(OutlinedButton, 'İzin ver');
    final no = find.widgetWithText(OutlinedButton, 'İzin verme');
    expect(yes, findsOneWidget);
    expect(no, findsOneWidget, reason: 'aynı bileşen, aynı vurgu');
    expect(tester.getSize(yes).height, tester.getSize(no).height);
    await tester.tap(no);
    await settle(tester);
    expect((await stored(env)).adsConsent, isFalse);
    expect(find.byType(AdConsentCard), findsNothing);
    expect(env.ads.prepareCalls, 0, reason: 'rızasız SDK çalışmaz');
    expect(env.ads.loadCalls, 0);
  });

  testWidgets('"İzin ver" sonrası Google rıza akışı çalışır; reklam yalnız '
      'ana ekran ve Anılar liste sonunda, "Reklam" etiketiyle (KB-037)', (
    tester,
  ) async {
    final env = await setUpEnv(
      tester,
      settings: v60User,
      configure: (e) => e.flags = _adsOn,
    );
    await toListEnd(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'İzin ver'));
    await settle(tester, 10);
    await toListEnd(tester);
    expect(env.ads.prepareCalls, 1);
    expect(find.text('TEST REKLAM'), findsOneWidget);
    expect(find.text('Reklam'), findsOneWidget);
    // Boş Anılar'da liste yerine ilk adım gösterilir, reklam olmaz.
    await seedBrews(env);
    await tester.tap(find.text('Anılar').last);
    await settle(tester, 10);
    await toListEnd(tester);
    expect(find.text('TEST REKLAM'), findsWidgets);
  });

  testWidgets('rehberli demleme, tat, tarif, kurulum ve ayarlar reklamsız '
      '(KB-037: dikkat ve emniyet)', (tester) async {
    await setUpEnv(
      tester,
      settings: v60User.copyWith(adsConsent: true),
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
    for (var i = 0; i < 160; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  });

  testWidgets('Google rıza akışı reklama izin vermezse reklam yüklenmez '
      '(KB-037, KHV-NFR-034)', (tester) async {
    final env = await setUpEnv(
      tester,
      settings: v60User.copyWith(adsConsent: true),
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
      settings: v60User.copyWith(adsConsent: true),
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

  testWidgets('reklam izni ayarlardan geri alınır, reklam kalkar; Google '
      'tercihleri gerektiği bölgede açılır (KB-037, KHV-HMI-039)', (
    tester,
  ) async {
    final env = await setUpEnv(
      tester,
      settings: v60User.copyWith(adsConsent: true),
      configure: (e) {
        e.flags = _adsOn;
        e.ads.privacyRequired = true;
      },
    );
    await tester.tap(find.text('Ayarlar'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Google reklam tercihleri'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Google reklam tercihleri'));
    await settle(tester);
    expect(env.ads.privacyShown, 1);
    await tester.ensureVisible(find.text('Reklam izni', skipOffstage: false));
    await settle(tester);
    await tester.tap(find.text('Reklam izni'));
    await settle(tester);
    expect((await stored(env)).adsConsent, isFalse);
    expect(find.text('Google reklam tercihleri'), findsNothing);
    await tester.tap(find.text('Demle'));
    await settle(tester);
    await toListEnd(tester);
    expect(find.text('TEST REKLAM'), findsNothing);
    expect(find.byType(AdConsentCard), findsNothing, reason: 'tekrar sorulmaz');
  });

  testWidgets('reklam açıkken aydınlatma metni Google\'a aktarımı, işlenen '
      'veriyi ve geri alma yolunu söyler (KB-037, KHV-NFR-034)', (
    tester,
  ) async {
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
    expect(find.textContaining('Reklam izni ile'), findsOneWidget);
    expect(
      find.textContaining('satın alma bağlantısı göstermez'),
      findsNothing,
    );
    expect(find.textContaining('"Reklam" etiketiyle'), findsOneWidget);
  });

  test('rıza yedekte taşınır; sorulmadıysa yazılmaz (KB-037)', () {
    expect(const AppSettings().toJson().containsKey('adsConsent'), isFalse);
    final s = AppSettings.fromJson(
      const AppSettings(adsConsent: false).toJson(),
    );
    expect(s.adsConsent, isFalse);
    expect(
      const AppSettings(equipment: EquipmentProfile(brewers: {BrewMethod.v60}))
          .adsConsent,
      isNull,
    );
  });
}
