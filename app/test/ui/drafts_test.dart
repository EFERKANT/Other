// Arka plana alınan ve sistemce kapatılan uygulamada açık formun ve
// sayfanın korunması (KHV-HMI-040).
import 'package:ev_kahvesi/data/database.dart';
import 'package:ev_kahvesi/state/drafts.dart';
import 'package:ev_kahvesi/ui/taste.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

Future<void> toBackground(WidgetTester tester) async {
  for (final s in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
    await settle(tester, 4);
  }
}

Future<void> toForeground(WidgetTester tester) async {
  for (final s in [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
    await settle(tester, 2);
  }
}

/// Sistem uygulamayı arka planda kapatır: o anda diskte olan taslaklar
/// kalır (sayfalar yok edilmez), sonra uygulama aynı veriyle açılır.
Future<void> killAndRelaunch(
  WidgetTester tester,
  TestEnv env,
  List<String> keys,
) async {
  final disk = {for (final k in keys) k: await env.db.readJson(k)};
  for (final MapEntry(:key, :value) in disk.entries) {
    expect(value, isNotNull, reason: '$key arka planda yazılmalı');
  }
  await tester.pumpWidget(const SizedBox());
  await settle(tester, 4);
  // Sökülen sayfaların silme işlemleri bitsin; gerçek kapanmada hiç
  // çalışmazlar, disk kapanma anındaki haline döndürülür.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  for (final MapEntry(:key, :value) in disk.entries) {
    await env.db.writeJson(key, value!);
  }
  await tester.pumpWidget(env.app());
  await toForeground(tester);
  await settle(tester, 30);
}

void main() {
  testWidgets('tat formu arka planda kapatılan uygulamada korunur, açılışta '
      'kaldığı yerden devam eder (KHV-HMI-040, '
      'KHV-HMI-040.1, 040.2)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await tester.tap(find.text('ANILAR').last);
    await settle(tester);
    await tester.tap(find.text('Elle kaydet'));
    await settle(tester);
    await tester.tap(find.text('Kaydet ve tadı değerlendir'));
    await settle(tester);
    final id = (await tester.runAsync(() => env.db.watchBrews().first))!
        .single
        .id;
    await tester.tap(find.widgetWithText(ChoiceChip, 'Ekşi'));
    await settle(tester);
    final notes = find.widgetWithText(
      TextField,
      'Aklında kalan (isteğe bağlı)',
    );
    await tester.scrollUntilVisible(
      notes,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(notes, 'Yarım kaldı');
    await settle(tester);

    await toBackground(tester);
    await killAndRelaunch(tester, env, [lastRouteKey, 'draft:taste:$id']);

    expect(find.text('Tadı nasıldı?'), findsOneWidget, reason: 'sayfa açıldı');
    // Sayfa yazı alanının olduğu yerde açılır.
    expect(find.text('Yarım kaldı'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(ChoiceChip, 'Ekşi'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Ekşi'))
          .selected,
      isTrue,
    );
  });

  testWidgets('yeni çekirdek formu ve tarifteki kaydedilmemiş değişiklik '
      'arka planda korunur (KHV-HMI-040, '
      'KHV-HMI-040.1, 040.2)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await tester.tap(find.text('ANILAR').last);
    await settle(tester);
    await tester.tap(find.text('Çekirdekler'));
    await settle(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Ad'),
      'Yarım çekirdek',
    );
    await toBackground(tester);
    await killAndRelaunch(tester, env, [lastRouteKey, 'draft:bean:new']);
    expect(find.text('Yarım çekirdek'), findsOneWidget);

    // Tarif düzenlemesi.
    await tester.binding.handlePopRoute();
    await settle(tester);
    await tester.tap(find.text('BUGÜN'));
    await settle(tester);
    await tapRecipe(tester, 'V60 başlangıç');
    await tester.tap(find.byTooltip('Kahve artır'));
    await settle(tester);
    expect(find.text('15,5 g'), findsOneWidget);
    await toBackground(tester);
    await killAndRelaunch(tester, env, [lastRouteKey, 'draft:recipe:sys-v60']);
    expect(find.text('15,5 g'), findsOneWidget);
    expect(find.text('Sıfırla'), findsOneWidget, reason: 'değişiklik açık');
  });

  testWidgets('kapatılmadan dönülünce ekran olduğu gibi durur; form '
      'bilerek kapatılınca taslak silinir (KHV-HMI-040, '
      'KHV-HMI-040.1, 040.2)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await tester.tap(find.text('AYARLAR'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Hata bildir veya öneri gönder'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Hata bildir veya öneri gönder'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Yazıyordum');
    await toBackground(tester);
    expect(await env.db.readJson('draft:feedback'), isNotNull);
    await toForeground(tester);
    expect(find.text('Yazıyordum'), findsOneWidget, reason: 'ekran duruyor');
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(await env.db.readJson('draft:feedback'), isNull);
    await tester.tap(find.text('Hata bildir veya öneri gönder'));
    await settle(tester);
    expect(find.text('Yazıyordum'), findsNothing);
  });

  test('rehberli demleme, kurulum ve içe aktarma sayfa konumundan geri '
      'yüklenmez; kendi akışları var (KHV-HMI-040, KHV-HMI-023)', () {
    expect(restorableRoute('/taste/a'), isTrue);
    expect(restorableRoute('/beans/new'), isTrue);
    expect(restorableRoute('/'), isFalse);
    expect(restorableRoute('/brew?recipe=x'), isFalse);
    expect(restorableRoute('/onboarding'), isFalse);
    expect(restorableRoute('/import/abc'), isFalse);
  });

  testWidgets('elle kayıt taslağı yöntem ve çekirdeği korur; taslaktaki '
      'çekirdek silinmişse seçili kalmaz (KHV-HMI-040, KHV-HMI-040.1, 040.2, '
      'KB-036)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await env.db.saveBean(
      BeansCompanion.insert(id: 'k1', name: 'Kenya', createdAt: DateTime(2026)),
    );
    await tester.tap(find.text('ANILAR').last);
    await settle(tester);
    await tester.tap(find.text('Elle kaydet'));
    await settle(tester);
    await tester.tap(find.byType(DropdownButtonFormField<BrewMethod>));
    await settle(tester);
    await tester.tap(find.text('Chemex').last);
    await settle(tester);
    await tester.tap(find.byType(DropdownButtonFormField<String?>));
    await settle(tester);
    await tester.tap(find.text('Kenya').last);
    await settle(tester);
    await toBackground(tester);
    await killAndRelaunch(tester, env, [lastRouteKey, 'draft:manual']);
    expect(find.text('Elle kaydet'), findsOneWidget);
    expect(find.text('Chemex'), findsOneWidget);
    expect(find.text('Kenya'), findsOneWidget);

    // Çekirdek silinmiş, eski taslak yine açılır.
    await toBackground(tester);
    final disk = await env.db.readJson('draft:manual');
    await tester.pumpWidget(const SizedBox());
    await settle(tester, 4);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await env.db.deleteBean('k1');
    await env.db.writeJson('draft:manual', disk!);
    await env.db.writeJson(lastRouteKey, {'location': '/log/new'});
    await tester.pumpWidget(env.app());
    await toForeground(tester);
    await settle(tester, 30);
    expect(find.text('Elle kaydet'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'çökme yok');
    expect(find.text('Kenya'), findsNothing);
    await tester.tap(find.text('Kaydet ve tadı değerlendir'));
    await settle(tester);
    final brew = (await tester.runAsync(() => env.db.watchBrews().first))!;
    expect(brew.single.beanId, isNull, reason: 'silinmiş çekirdek yazılmaz');
    expect(brew.single.methodId, 'chemex');
  });

  testWidgets('kayıtlı çekirdeğin düzenlemesi ve hesaplayıcı arka planda '
      'korunur (KHV-HMI-040, KHV-HMI-040.1, 040.2)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await env.db.saveBean(
      BeansCompanion.insert(id: 'k1', name: 'Kenya', createdAt: DateTime(2026)),
    );
    await tester.tap(find.text('ANILAR').last);
    await settle(tester);
    await tester.tap(find.text('Çekirdekler'));
    await settle(tester);
    await tester.tap(find.text('Kenya'));
    await settle(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Menşe'), 'Nyeri');
    await toBackground(tester);
    await killAndRelaunch(tester, env, [lastRouteKey, 'draft:bean:k1']);
    expect(find.text('Nyeri'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    await tester.tap(find.text('BUGÜN'));
    await settle(tester);
    await tester.tap(find.byTooltip('Hesaplayıcı'));
    await settle(tester);
    await tester.tap(find.byTooltip('Kahve artır'));
    await settle(tester);
    expect(find.text('248 g su'), findsOneWidget);
    await toBackground(tester);
    await killAndRelaunch(tester, env, [lastRouteKey, 'draft:calculator']);
    expect(find.text('248 g su'), findsOneWidget);
  });

  testWidgets('açılışta geri dönülmeyen formun bayat taslağı silinir '
      '(KHV-HMI-040, KHV-HMI-040.2, KB-036)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await env.db.writeJson('draft:feedback', {'text': 'eski', 'bug': true});
    await env.db.writeJson('draft:bean:new', {'name': 'eski'});
    await env.db.writeJson(lastRouteKey, {'location': '/feedback'});
    await tester.pumpWidget(const SizedBox());
    await settle(tester, 4);
    await tester.pumpWidget(env.app());
    await settle(tester, 30);
    expect(find.text('eski'), findsOneWidget, reason: 'açılan form');
    expect(await env.db.readJson('draft:bean:new'), isNull, reason: 'bayat');
  });

  testWidgets('paylaşılan tarif bağlantısıyla açılışta kayıtlı sayfa geri '
      'yüklenmez; bağlantı önde (KB-036, KHV-ARC-003)', (tester) async {
    final source = bundle.recipes.firstWhere((r) => r.id == 'sys-chemex');
    final env = await setUpEnv(tester, settings: v60User);
    await env.db.writeJson(lastRouteKey, {'location': '/help'});
    await tester.pumpWidget(const SizedBox());
    await settle(tester, 4);
    env.links.first = Uri.parse('evkahvesi://r/${encodeSharedRecipe(source)}');
    await tester.pumpWidget(env.app());
    await settle(tester, 30);
    expect(find.text('Paylaşılan tarif'), findsOneWidget);
    expect(find.text('Yardım ve sözlük'), findsNothing);
  });

  testWidgets('bulunamayan kaydın tat sayfasından çıkış hata vermez '
      '(KB-036, KHV-HMI-040)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await env.db.writeJson(lastRouteKey, {'location': '/taste/yok'});
    await tester.pumpWidget(const SizedBox());
    await settle(tester, 4);
    await tester.pumpWidget(env.app());
    await settle(tester, 30);
    expect(find.byType(TasteScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester, 10);
    expect(tester.takeException(), isNull);
    expect(find.text('Ne demliyoruz?'), findsOneWidget);
  });
}
