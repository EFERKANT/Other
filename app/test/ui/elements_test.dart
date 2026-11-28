// Ekran ögesi denetiminde (tool/ui_audit.py, KB-034) testsiz çıkan
// etkileşimli ögelerin testleri. Her test ögenin davranışını ve kalıcı
// sonucunu doğrular; yalnız görünmesiyle yetinmez.
import 'dart:convert';

import 'package:ev_kahvesi/data/database.dart';
import 'package:ev_kahvesi/services/ble.dart';
import 'package:ev_kahvesi/state/settings.dart';
import 'package:ev_kahvesi/ui/labels.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import 'crud_test.dart' show seedBrews;

Future<void> reveal(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(f);
  await settle(tester);
}

Future<void> tapShown(WidgetTester tester, Finder f) async {
  await reveal(tester, f);
  await tester.tap(f);
  await settle(tester);
}

Future<AppSettings> storedSettings(TestEnv env) async =>
    AppSettings.fromJson((await env.db.readJson('settings'))!);

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.text('Ayarlar'));
  await settle(tester);
}

/// Tat ekranını elle kayıtla açar.
Future<TestEnv> openTaste(WidgetTester tester) async {
  final env = await setUpEnv(tester, settings: v60User);
  await tester.tap(find.text('Anılar').last);
  await settle(tester);
  await tester.tap(find.text('Elle kaydet'));
  await settle(tester);
  await tester.tap(find.text('Kaydet ve tadı değerlendir'));
  await settle(tester);
  return env;
}

Future<Brew> onlyBrew(WidgetTester tester, TestEnv env) async =>
    (await tester.runAsync(() => env.db.watchBrews().first))!.single;

void main() {
  // --- Ortak bileşenler ---

  testWidgets('sayı alanı: değere dokununca klavyeyle girilir, Vazgeç '
      'değiştirmez, kaydırıcı değeri değiştirir (KB-034, KHV-HMI-011)', (
    tester,
  ) async {
    await setUpEnv(tester, settings: v60User);
    await tapRecipe(tester, 'V60 başlangıç');
    await tester.tap(find.text('15 g'));
    await settle(tester);
    expect(find.widgetWithText(AlertDialog, 'Kahve'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '20');
    await tester.tap(find.text('Tamam'));
    await settle(tester);
    expect(find.text('20 g'), findsOneWidget);
    await tester.tap(find.text('20 g'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '30');
    await tester.tap(find.text('Vazgeç'));
    await settle(tester);
    expect(find.text('20 g'), findsOneWidget, reason: 'Vazgeç değiştirmez');
    await tester.drag(find.byType(Slider).first, const Offset(-120, 0));
    await settle(tester);
    expect(find.text('20 g'), findsNothing, reason: 'kaydırıcı değiştirir');
  });

  testWidgets('boş anılarda "İlk demlemeyi başlat" ana ekrana götürür '
      '(KHV-HMI-032)', (tester) async {
    await setUpEnv(tester, settings: v60User);
    await tester.tap(find.text('Anılar').last);
    await settle(tester);
    await tester.tap(find.text('İlk demlemeyi başlat'));
    await settle(tester);
    expect(find.text('Ne demliyoruz?'), findsOneWidget);
  });

  // --- Ekipman rehberi ---

  testWidgets('ekipman rehberinde yöntem seçimi kartları süzer '
      '(KHV-FR-EQP-001, EQP-002)', (tester) async {
    await setUpEnv(tester, settings: v60User);
    await tester.tap(find.text('Ekipman'));
    await settle(tester);
    expect(find.text('Kettle', skipOffstage: false), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Espresso'));
    await settle(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Espresso'));
    await settle(tester);
    expect(find.text('Kettle', skipOffstage: false), findsNothing);
    expect(find.text('Espresso makinesi', skipOffstage: false), findsOneWidget);
    expect(find.text('Terazi', skipOffstage: false), findsOneWidget);
    await tester.ensureVisible(
      find.widgetWithText(ChoiceChip, 'Tüm yöntemler'),
    );
    await settle(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Tüm yöntemler'));
    await settle(tester);
    expect(find.text('Kettle', skipOffstage: false), findsOneWidget);
  });

  // --- Rehberli demleme ---

  testWidgets('elle ağırlık girişinde Vazgeç değer yazmaz (KHV-ARC-007, '
      'SCL-009)', (tester) async {
    await setUpEnv(tester, settings: v60User);
    await tapRecipe(tester, 'Espresso 1:2');
    await tester.tap(find.text('Rehberle demle'));
    await settle(tester);
    await tapStart(tester);
    await settle(tester, 6);
    await tester.tap(find.textContaining('Adım '));
    await settle(tester, 4);
    await tester.tap(find.text('Terazideki değeri gir'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '40');
    await tester.tap(find.text('Vazgeç'));
    await settle(tester);
    expect(find.text('Terazideki değeri gir'), findsOneWidget);
    expect(find.text('Terazi: 40 g'), findsNothing);
  });

  // --- Anılar: kayıt ayrıntısı ve çekirdek ---

  testWidgets('anı notu düzenlenir; Vazgeç değiştirmez (KHV-FR-LOG-001)', (
    tester,
  ) async {
    final env = await setUpEnv(tester, settings: v60User);
    await seedBrews(env);
    await tester.tap(find.text('Anılar').last);
    await settle(tester);
    await tester.tap(find.text('5/5'));
    await settle(tester);
    await tester.tap(find.byTooltip('Notu düzenle'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Pazar sabahı');
    await tester.tap(find.widgetWithText(FilledButton, 'Kaydet'));
    await settle(tester);
    expect((await env.db.brewById('b1'))!.notes, 'Pazar sabahı');
    await tester.tap(find.byTooltip('Notu düzenle'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'silinsin');
    await tester.tap(find.text('Vazgeç'));
    await settle(tester);
    expect((await env.db.brewById('b1'))!.notes, 'Pazar sabahı');
  });

  testWidgets('değerlendirilmemiş anıda "Tadı değerlendir" tat ekranını '
      'açar (KHV-FR-DIA-001, LOG-001)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    final v60 = bundle.recipes.firstWhere((r) => r.id == 'sys-v60');
    await env.db.insertBrew(
      BrewsCompanion.insert(
        id: 'u1',
        brewedAt: DateTime(2026, 11, 20),
        recipeId: v60.id,
        lineageId: v60.id,
        methodId: 'v60',
        recipeJson: jsonEncode(v60.toJson()),
      ),
    );
    await tester.tap(find.text('Anılar').last);
    await settle(tester);
    await tester.tap(find.text('Değerlendirilmedi'));
    await settle(tester);
    await tapShown(tester, find.text('Tadı değerlendir'));
    expect(find.text('Tadı nasıldı?'), findsOneWidget);
  });

  testWidgets('çekirdek formunda kavurmacı, menşe ve kavurma tarihi '
      'kaydedilir (KHV-FR-LOG-004)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await tester.tap(find.text('Anılar').last);
    await settle(tester);
    await tester.tap(find.text('Çekirdekler'));
    await settle(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Ad'), 'Huila');
    await tester.enterText(
      find.widgetWithText(TextField, 'Kavurmacı'),
      'Mahalle kavurmacısı',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Menşe'),
      'Kolombiya',
    );
    await tapShown(tester, find.text('Kavurma tarihi'));
    await tester.tap(find.text('20'));
    await tester.tap(find.text('Tamam'));
    await settle(tester);
    expect(find.textContaining('4 gün önce'), findsOneWidget);
    await tapShown(tester, find.widgetWithText(FilledButton, 'Kaydet'));
    final b = (await tester.runAsync(() => env.db.watchBeans().first))!.single;
    expect(b.name, 'Huila');
    expect(b.roaster, 'Mahalle kavurmacısı');
    expect(b.origin, 'Kolombiya');
    expect(b.roastDate, DateTime(2026, 11, 20));
  });

  // --- Bakım ---

  testWidgets('bakım görevi kapatılır; ekleme penceresinde Vazgeç görev '
      'eklemez (KHV-FR-ENG-002, ENG-009)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await openSettings(tester);
    await tapShown(tester, find.text('Bakım hatırlatıcıları'));
    final before = find.byType(Switch).evaluate().length;
    await tester.tap(find.byType(Switch).first);
    await settle(tester);
    final stored = await env.db.readJson('maintenance');
    final items = (stored!['items']! as List).cast<Map<String, Object?>>();
    expect(items.first['enabled'], isFalse);
    await tester.tap(find.text('Bakım ekle'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Vazgeçilecek');
    await tester.tap(find.text('Vazgeç'));
    await settle(tester);
    expect(find.text('Vazgeçilecek'), findsNothing);
    expect(find.byType(Switch).evaluate().length, before);
  });

  // --- Tarif ---

  testWidgets('tarif adı ve silme pencerelerinde Vazgeç değiştirmez '
      '(KHV-FR-RCP-013, KHV-HMI-009)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await tapRecipe(tester, 'V60 başlangıç');
    await tester.tap(find.byTooltip('Diğer işlemler'));
    await settle(tester);
    await tester.tap(find.text('Kendi tarifim olarak kaydet'));
    await settle(tester);
    await tester.tap(find.text('Kaydet'));
    await settle(tester);
    Future<List<Recipe>> mine() async =>
        (await tester.runAsync(() => env.db.watchUserRecipes().first))!;
    final name = (await mine()).single.name;
    await tester.tap(find.byTooltip('Diğer işlemler'));
    await settle(tester);
    await tester.tap(find.text('Yeniden adlandır'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Başka ad');
    await tester.tap(find.text('Vazgeç'));
    await settle(tester);
    expect((await mine()).single.name, name);
    await tester.tap(find.byTooltip('Diğer işlemler'));
    await settle(tester);
    await tester.tap(find.text('Sil'));
    await settle(tester);
    await tester.tap(find.text('Vazgeç'));
    await settle(tester);
    expect(await mine(), hasLength(1));
  });

  testWidgets('eksik ekipman soruları cevaplanınca profile yazılır ve soru '
      'kaybolur (KHV-HMI-016)', (tester) async {
    final env = await setUpEnv(
      tester,
      settings: const AppSettings(
        onboardingDone: true,
        equipment: EquipmentProfile(brewers: {BrewMethod.v60}),
      ),
    );
    await tapRecipe(tester, 'V60 başlangıç');
    await tapShown(tester, find.widgetWithText(OutlinedButton, 'Var'));
    expect(find.text('Teraziniz var mı?'), findsNothing);
    final grinder = grinderName(GrinderType.electricBurr);
    await tapShown(tester, find.widgetWithText(OutlinedButton, grinder));
    expect(find.text('Öğütücünüz hangisi?'), findsNothing);
    await tapShown(
      tester,
      find.widgetWithText(OutlinedButton, kettleName(KettleType.gooseneck)),
    );
    expect(find.text('Kettle tipiniz?'), findsNothing);
    final e = (await storedSettings(env)).equipment;
    expect(e.hasScale, isTrue);
    expect(e.grinder, GrinderType.electricBurr);
    expect(e.kettle, KettleType.gooseneck);
  });

  // --- Terazi ---

  testWidgets('terazi: izin yoksa Yeniden dene izni yeniden sorar; eşleştirme '
      'kaldırılır (KHV-FR-SCL-007, SCL-002)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    env.ble.grant = false;
    await openSettings(tester);
    await tester.tap(find.text('Terazi'));
    await settle(tester);
    await tester.tap(find.text('Bluetooth ile terazi ara'));
    await settle(tester);
    expect(find.textContaining('Bluetooth izni verilmedi'), findsOneWidget);
    env.ble.grant = true;
    await tester.tap(find.text('Yeniden dene'));
    await settle(tester);
    expect(env.ble.permissionRequests, 2);
    env.ble.scanCtrl.add(
      const FoundDevice('d1', BleAdvertisement(name: 'BOOKOO_SC 1A2B')),
    );
    await settle(tester);
    await tester.tap(find.text('BOOKOO_SC 1A2B'));
    await settle(tester);
    expect((await storedSettings(env)).pairedScale, isNotNull);
    await tester.tap(find.text('Eşleştirmeyi kaldır'));
    await settle(tester);
    expect((await storedSettings(env)).pairedScale, isNull);
    expect(find.text('Bluetooth ile terazi ara'), findsOneWidget);
  });

  testWidgets('terazi: dinleme modunda "Okunmuyor, vazgeç" tanınmadı '
      'ekranına geçer; "Başka cihaz ara" aramayı yeniden başlatır '
      '(KHV-FR-SCL-003, SCL-006)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    env.ble.current = BleState.ready;
    await openSettings(tester);
    await tester.tap(find.text('Terazi'));
    await settle(tester);
    await tester.tap(find.text('Bluetooth ile terazi ara'));
    await settle(tester);
    env.ble.scanCtrl.add(
      const FoundDevice('d3', BleAdvertisement(name: 'Sessiz Terazi')),
    );
    await settle(tester);
    await tester.tap(find.text('Sessiz Terazi'));
    await settle(tester);
    await tester.tap(find.text('Okunmuyor, vazgeç'));
    await settle(tester);
    expect(find.text('Bu teraziyi tanıyamadık'), findsOneWidget);
    expect(env.ble.links['d3']!.writes, isEmpty);
    await tester.tap(find.text('Başka cihaz ara'));
    await settle(tester);
    expect(find.textContaining('Aranıyor'), findsOneWidget);
    expect((await storedSettings(env)).pairedScale, isNull);
  });

  // --- Ayarlar ---

  testWidgets('görsel uyarı ve bildirim türleri kapatılınca kaydedilir '
      '(KHV-HMI-005, KHV-FR-ENG-008)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await openSettings(tester);
    await tester.tap(find.text('Görsel (ekran rengi)'));
    await settle(tester);
    expect(
      (await storedSettings(env)).alerts,
      isNot(contains(AlertChannel.visual)),
    );
    await tapShown(tester, find.text('Uzun demleme bitişi'));
    final n = (await storedSettings(env)).notifications;
    expect(n.enabled, isNot(contains(NotificationType.longBrewDone)));
    expect(
      scheduleNotification(NotificationType.longBrewDone, DateTime(2026), n),
      isNull,
      reason: 'kapalı tür planlanmaz',
    );
  });

  testWidgets('sessiz saatler: başlangıç saati seçilir, kapatılınca saat '
      'düğmeleri gizlenir (KHV-FR-ENG-008)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await openSettings(tester);
    await tapShown(tester, find.textContaining('Başlangıç '));
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await settle(tester);
    final fields = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), '21');
    await tester.enterText(fields.at(1), '30');
    await tester.tap(find.text('Tamam'));
    await settle(tester);
    expect(
      (await storedSettings(env)).notifications.quietStartMin,
      21 * 60 + 30,
    );
    expect(find.text('Başlangıç 21:30'), findsOneWidget);
    await tapShown(tester, find.textContaining('Bitiş '));
    await tester.tap(find.text('İptal'));
    await settle(tester);
    // Saat düğmeleri listenin aşağısında; anahtar yukarıda kaldı.
    await tester.scrollUntilVisible(
      find.text('Sessiz saatler'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapShown(tester, find.text('Sessiz saatler'));
    expect(
      (await storedSettings(env)).notifications.quietHoursEnabled,
      isFalse,
    );
    expect(find.textContaining('Başlangıç '), findsNothing);
  });

  testWidgets('ölçüm ve çökme raporu anahtarları servis yokken görünmez, '
      'yerine toplanmadığı yazar (KB-034, KHV-NFR-017)', (tester) async {
    await setUpEnv(tester, settings: v60User);
    await openSettings(tester);
    // Liste yalnız görünen satırları çizer: Gizlilik bölümünün üst
    // komşusuna kaydırılır; alt komşu da çizilmişse aradaki satırlar
    // varsa bulunurdu.
    await tester.scrollUntilVisible(
      find.text('Tazelik uyarısı'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    expect(
      find.text('Verimi dışa aktar', skipOffstage: false),
      findsOneWidget,
      reason: 'alt komşu çizildi',
    );
    expect(
      find.text(
        'Kullanım verisi ve çökme raporu toplanmaz',
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    for (final t in ['Anonim kullanım ölçümü', 'Çökme raporu']) {
      expect(find.text(t, skipOffstage: false), findsNothing, reason: t);
    }
  });

  testWidgets('bayrakla açılan rıza anahtarları eşit ağırlıkta, kapalı '
      'başlar ve kaydedilir (KB-034, KHV-HMI-039, KHV-NFR-017)', (
    tester,
  ) async {
    final env = await setUpEnv(
      tester,
      settings: v60User,
      configure: (e) =>
          e.flags = const {'analytics': true, 'crashReports': true},
    );
    await openSettings(tester);
    await reveal(tester, find.text('Anonim kullanım ölçümü'));
    final a = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Anonim kullanım ölçümü'),
    );
    final c = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Çökme raporu'),
    );
    expect(a.value, isFalse);
    expect(c.value, isFalse);
    // Eşit görsel ağırlık: aynı bileşen, vurgusuz (KHV-HMI-039).
    await tester.tap(find.text('Anonim kullanım ölçümü'));
    await settle(tester);
    await tester.tap(find.text('Çökme raporu'));
    await settle(tester);
    final s = await storedSettings(env);
    expect(s.analyticsConsent, isTrue);
    expect(s.crashReportConsent, isTrue);
  });

  testWidgets('ayarlardan yardım ve kullanım koşulları açılır '
      '(KHV-FR-HLP-001, KHV-NFR-037)', (tester) async {
    await setUpEnv(tester, settings: v60User);
    await openSettings(tester);
    await tapShown(tester, find.widgetWithText(ListTile, 'Yardım ve sözlük'));
    expect(find.byType(SearchBar), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    await tapShown(tester, find.text('Kullanım koşulları ve emniyet beyanı'));
    expect(find.text('Koşullar ve emniyet'), findsOneWidget);
  });

  testWidgets('yedek geri yüklemede Vazgeç veriyi değiştirmez '
      '(KHV-NFR-030)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await openSettings(tester);
    await tapShown(tester, find.text('Verimi dışa aktar'));
    final (_, bytes, _) = env.sharer.files.single;
    await env.db.setFavorite('sys-v60', favorite: true);
    env.filePick.next = utf8.decode(bytes);
    await tester.tap(find.text('Yedekten geri yükle'));
    await settle(tester);
    await tester.tap(find.text('Vazgeç'));
    await settle(tester);
    expect(await tester.runAsync(() => env.db.watchFavorites().first), {
      'sys-v60',
    });
  });

  testWidgets('tüm verimi sil onay ister; Vazgeç silmez, Kalıcı olarak sil '
      'siler ve kuruluma döner (KHV-FR-SET-003)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await seedBrews(env);
    await openSettings(tester);
    await tapShown(tester, find.text('Tüm verimi sil'));
    expect(find.text('Bu işlem geri alınamaz.'), findsOneWidget);
    await tester.tap(find.text('Vazgeç'));
    await settle(tester);
    expect(
      await tester.runAsync(() => env.db.watchBrews().first),
      hasLength(3),
    );
    await tester.tap(find.text('Tüm verimi sil'));
    await settle(tester);
    await tester.tap(find.text('Kalıcı olarak sil'));
    await settle(tester, 30);
    expect(await tester.runAsync(() => env.db.watchBrews().first), isEmpty);
    expect(find.text('Hangi demleme araçlarınız var?'), findsOneWidget);
  });

  testWidgets('ekipman profilinde terazi ve su filtresi kaydedilir '
      '(KHV-FR-ONB-003)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await openSettings(tester);
    await tester.tap(find.text('Demleme araçları'));
    await settle(tester);
    final scaleBefore = (await storedSettings(env)).equipment.hasScale;
    await tapShown(tester, find.text('Terazim var'));
    await tapShown(
      tester,
      find.text('Su filtresi veya uygun şişe suyu kullanıyorum'),
    );
    final e = (await storedSettings(env)).equipment;
    expect(e.hasScale, scaleBefore == true ? isFalse : isTrue);
    expect(e.hasWaterFilter, isTrue);
  });

  // --- Tat ekranı ---

  testWidgets('kişi ekleme penceresinde Vazgeç kişi eklemez (KB-032)', (
    tester,
  ) async {
    final env = await openTaste(tester);
    await tapShown(tester, find.text('Kişi ekle'));
    await tester.enterText(find.widgetWithText(TextField, 'Ad'), 'Deniz');
    await tester.tap(find.text('Vazgeç'));
    await settle(tester);
    expect(find.text('Deniz'), findsNothing);
    await tapShown(tester, find.text('Öneriyi göster'));
    await tapShown(tester, find.text('Kaydet'));
    expect((await onlyBrew(tester, env)).companionsJson, '[]');
  });

  testWidgets('"Emin değilim" üç soruyla tadı belirler (KHV-HMI-015)', (
    tester,
  ) async {
    await openTaste(tester);
    await tapShown(tester, find.text('Emin değilim'));
    for (var i = 0; i < 3; i++) {
      expect(find.text('Soru ${i + 1}/3'), findsOneWidget);
      await tester.tap(
        find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(OutlinedButton),
            )
            .first,
      );
      await settle(tester);
    }
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(Chip), findsWidgets, reason: 'tat notu seçildi');
  });

  testWidgets('"Hem ekşi hem acı", "Düz" ve gözlem kutuları ile not kayda '
      'girer (KHV-FR-DIA-001, DIA-002, DIA-003)', (tester) async {
    final env = await openTaste(tester);
    await tapShown(tester, find.text('Hem ekşi hem acı'));
    await tapShown(
      tester,
      find.widgetWithText(CheckboxListTile, tasteNoteName(TasteNote.flat)),
    );
    final obs = find.byType(CheckboxListTile).at(2);
    await reveal(tester, obs);
    await tester.tap(obs);
    await settle(tester);
    await reveal(
      tester,
      find.widgetWithText(TextField, 'Aklında kalan (isteğe bağlı)'),
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Aklında kalan (isteğe bağlı)'),
      'Biraz sert',
    );
    await tapShown(tester, find.text('Öneriyi göster'));
    final skip = find.widgetWithText(
      OutlinedButton,
      'Öneriyi uygulamadan kaydet',
    );
    await tapShown(
      tester,
      skip.evaluate().isEmpty ? find.text('Kaydet') : skip,
    );
    final b = await onlyBrew(tester, env);
    final a = TasteAssessment.fromJson(
      jsonDecode(b.assessmentJson!) as Map<String, Object?>,
    );
    expect(a.sourAndBitter, isTrue);
    expect(a.flat, isTrue);
    expect(a.observations, isNotEmpty);
    expect(b.notes, 'Biraz sert');
  });

  // --- Denetçi bulguları (KB-036) ---

  testWidgets('bildirim izni reddedilince rehber mod uygulama içi uyarılarla '
      'sürer (KHV-HMI-037)', (tester) async {
    final env = await setUpEnv(
      tester,
      settings: const AppSettings(
        onboardingDone: true,
        ttsHelpShown: true,
        equipment: EquipmentProfile(brewers: {BrewMethod.v60}),
      ),
    );
    await tapRecipe(tester, 'V60 başlangıç');
    await tester.tap(find.text('Rehberle demle'));
    await settle(tester);
    await tapStart(tester);
    await settle(tester);
    await tester.tap(find.text('Şimdi değil'));
    await settle(tester, 6);
    expect(env.notifications.permissionRequests, 0);
    expect(find.text('Adım 1/6'), findsOneWidget);
    expect((await storedSettings(env)).notificationPermissionAsked, isTrue);
  });

  testWidgets('ses uyarısı kapalı ve Türkçe ses yokken hiçbir ses çalmaz '
      '(KB-036, KHV-FR-BRW-003, BRW-013)', (tester) async {
    final env = await setUpEnv(
      tester,
      settings: v60User.copyWith(
        alerts: {AlertChannel.visual, AlertChannel.vibration},
      ),
      configure: (e) => e.speaker.available = false,
    );
    final sounds = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemSound.play') sounds.add('${call.arguments}');
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tapRecipe(tester, 'V60 başlangıç');
    await tester.tap(find.text('Rehberle demle'));
    await settle(tester);
    await tapStart(tester);
    await settle(tester, 6);
    // Dokunuşların sistem tık sesi (Android "dokunma sesleri") uygulamanın
    // uyarısı değildir; yalnız dokunuşsuz adım ilerlemesi sayılır.
    sounds.clear();
    for (var i = 0; i < 12; i++) {
      env.clock.advance(const Duration(seconds: 1));
      await settle(tester, 2);
    }
    expect(find.text('Adım 2/6'), findsOneWidget);
    expect(sounds, isEmpty);
  });

  testWidgets('hesaplayıcıda hesaplanacak değer seçilir; oran seçilince '
      'kahve ve sudan oran bulunur (KHV-FR-RCP-002, RCP-003)', (tester) async {
    await setUpEnv(tester, settings: v60User);
    await tester.tap(find.byTooltip('Hesaplayıcı'));
    await settle(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<CalcTarget>),
        matching: find.text('Oran'),
      ),
    );
    await settle(tester);
    expect(find.textContaining('1:'), findsWidgets);
    expect(find.text('240 g su'), findsNothing);
  });

  testWidgets('geri bildirimde "Öneri" seçilince öneri olarak gönderilir '
      '(KHV-FR-HLP-003)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await openSettings(tester);
    await tapShown(tester, find.text('Hata bildir veya öneri gönder'));
    await tester.tap(find.text('Öneri'));
    await settle(tester);
    expect(find.text('Neyi daha iyi yapabiliriz?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Gece modu');
    await tester.tap(find.text('Gönder'));
    await settle(tester);
    expect(env.sharer.texts.single, startsWith('Ev Kahvesi önerisi|'));
  });

  testWidgets('tema seçimi kaydedilir ve uygulanır (KHV-NFR-009)', (
    tester,
  ) async {
    final env = await setUpEnv(tester, settings: v60User);
    await openSettings(tester);
    await tapShown(tester, find.text('Koyu'));
    expect((await storedSettings(env)).themeMode, ThemeMode.dark);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    await tapShown(tester, find.text('Sistem'));
    expect((await storedSettings(env)).themeMode, ThemeMode.system);
  });

  testWidgets('profil seviyesinde "Otomatik" elle seçimi kaldırır '
      '(KHV-FR-SET-002)', (tester) async {
    final env = await setUpEnv(
      tester,
      settings: v60User.copyWith(profileOverride: UserProfile.espresso),
    );
    await openSettings(tester);
    await tapShown(tester, find.text('Profil seviyesi'));
    await tester.tap(find.text('Otomatik (ekipmana göre)'));
    await settle(tester);
    expect((await storedSettings(env)).profileOverride, isNull);
  });

  testWidgets('ekipman profilinde öğütücü ve kettle seçimi kaydedilir '
      '(KHV-FR-ONB-003)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await openSettings(tester);
    await tester.tap(find.text('Demleme araçları'));
    await settle(tester);
    await tapShown(
      tester,
      find.widgetWithText(RadioListTile<GrinderType>, 'El burr grinder'),
    );
    await tapShown(
      tester,
      find.widgetWithText(RadioListTile<KettleType>, 'Kettle: Gooseneck'),
    );
    final e = (await storedSettings(env)).equipment;
    expect(e.grinder, GrinderType.handBurr);
    expect(e.kettle, KettleType.gooseneck);
  });

  testWidgets('çekirdekte kavurma derecesi seçilir ve kaydedilir '
      '(KHV-FR-LOG-004)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await tester.tap(find.text('Anılar').last);
    await settle(tester);
    await tester.tap(find.text('Çekirdekler'));
    await settle(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Ad'), 'Sumatra');
    await tapShown(tester, find.text('Koyu'));
    await tapShown(tester, find.widgetWithText(FilledButton, 'Kaydet'));
    final b = (await tester.runAsync(() => env.db.watchBeans().first))!.single;
    expect(b.roastLevel, 'dark');
  });

  testWidgets('tarifte "Sıfırla" kaydedilmemiş değişikliği geri alır '
      '(KHV-FR-RCP-013)', (tester) async {
    await setUpEnv(tester, settings: v60User);
    await tapRecipe(tester, 'V60 başlangıç');
    await tester.tap(find.byTooltip('Kahve artır'));
    await settle(tester);
    expect(find.text('15,5 g'), findsOneWidget);
    await tester.tap(find.text('Sıfırla'));
    await settle(tester);
    expect(find.text('15 g'), findsOneWidget);
    expect(find.text('Sıfırla'), findsNothing);
  });

  testWidgets('ayarlardan açık kaynak lisansları açılır (KHV-NFR-036)', (
    tester,
  ) async {
    await setUpEnv(tester, settings: v60User);
    await openSettings(tester);
    await tapShown(tester, find.text('Açık kaynak lisansları'));
    await settle(tester, 30);
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('sesli rehber ve sessiz modda sesli rehber anahtarları '
      'kaydedilir; kapalı rehber konuşmaz (KHV-HMI-007, KHV-FR-BRW-012)', (
    tester,
  ) async {
    final env = await setUpEnv(tester, settings: v60User);
    await openSettings(tester);
    await tapShown(tester, find.text('Sessiz modda da sesli rehber'));
    expect((await storedSettings(env)).soundInSilentMode, isTrue);
    await tapShown(tester, find.text('Sesli adım komutu'));
    expect((await storedSettings(env)).voiceGuidance, isFalse);
    await tester.tap(find.text('Demle'));
    await settle(tester);
    await tapRecipe(tester, 'V60 başlangıç');
    await tester.tap(find.text('Rehberle demle'));
    await settle(tester);
    await tapStart(tester);
    await settle(tester, 6);
    expect(env.speaker.spoken, isEmpty);
  });
}
