import 'package:ev_kahvesi/state/settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  testWidgets('ilk açılış: araçlar sorulur, sonraki adımlar boş geçilir, '
      'hesap istenmez, en fazla 3 ekranda rehber moda (UC-01, KHV-FR-ONB-001, '
      'KHV-HMI-038, KHV-NFR-012, KB-041; KHV-FR-ONB-001.1, 001.4, '
      'KHV-NFR-012.1)', (tester) async {
    final env = await setUpEnv(tester);
    // Ekran 1: tanışma (üç adım aynı ekranda).
    expect(find.text('Hangi demleme araçlarınız var?'), findsOneWidget);
    expect(find.text('Adım 1 / 3'), findsOneWidget);
    await tester.tap(find.text('V60 / Pour over'));
    await settle(tester);
    await tester.tap(find.text('Devam'));
    await settle(tester);
    expect(find.text('Yanında neler var?'), findsOneWidget);
    await tester.tap(find.text('Devam'));
    await settle(tester);
    expect(find.text('Kahveniz ve alışkanlığınız'), findsOneWidget);
    await tester.tap(find.text('Köşemi kur'));
    await settle(tester);
    // Ekran 2: tarif.
    expect(find.text('V60 başlangıç'), findsWidgets);
    expect(find.text('Rehberle demle'), findsOneWidget);
    // HMI-016: terazi ve öğütücü ilk kullanımda sorulur.
    expect(find.text('Teraziniz var mı?'), findsOneWidget);
    final s = AppSettings.fromJson((await env.db.readJson('settings'))!);
    expect(s.onboardingDone, isTrue);
    expect(s.equipment.brewers, {BrewMethod.v60});
    expect(s.profile, UserProfile.beginner);
    // Ekran 3: rehber mod (hazırlık listesi).
    await tester.tap(find.text('Rehberle demle'));
    await settle(tester);
    expect(find.text('Demlemeyi başlat'), findsOneWidget);
  });

  testWidgets('kurulum atlanabilir, P1 atanır (KHV-FR-ONB-005, '
      'KHV-FR-ONB-005.1, 005.2)', (tester) async {
    final env = await setUpEnv(tester);
    await tester.tap(find.text('Şimdilik atla'));
    await settle(tester);
    await stepTo(tester, find.text('Tüm yöntemler'));
    expect(find.text('Tüm yöntemler'), findsOneWidget);
    final s = AppSettings.fromJson((await env.db.readJson('settings'))!);
    expect(s.profile, UserProfile.beginner);
  });

  testWidgets('tanışma: yardımcı ekipman ve kahve sorulur; seçim kaldırılır, '
      'geri dönülür, seviye ekipmandan tahmin edilir (KB-041, KHV-FR-ONB-002, '
      'KHV-HMI-016)', (tester) async {
    final env = await setUpEnv(tester);
    await tester.tap(find.text('French Press'));
    await settle(tester);
    await tester.tap(find.text('Devam'));
    await settle(tester);
    await tester.tap(find.text('Elektrikli'));
    await tester.tap(find.text('İnce ağızlı'));
    await settle(tester);
    // Terazi: Var, yeniden dokunup kaldır, Yok, sonra yine Var.
    await tester.tap(find.text('Var').first);
    await settle(tester);
    await tester.tap(find.text('Var').first);
    await settle(tester);
    await tester.tap(find.text('Yok').at(1));
    await settle(tester);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Yok').at(1))
          .selected,
      isTrue,
    );
    await tester.tap(find.text('Var').first);
    await settle(tester);
    await tester.tap(find.text('Var').last);
    await settle(tester);
    // Geri, sonra yeniden ileri: seçimler korunur.
    await tester.tap(find.text('Geri'));
    await settle(tester);
    expect(find.text('Hangi demleme araçlarınız var?'), findsOneWidget);
    await tester.tap(find.text('Devam'));
    await settle(tester);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Elektrikli'))
          .selected,
      isTrue,
    );
    await tester.tap(find.text('Devam'));
    await settle(tester);
    await tester.tap(find.text('Çekirdek'));
    await tester.tap(find.text('Koyu'));
    await tester.tap(find.text('Sütlü'));
    await tester.tap(find.text('3-4'));
    await settle(tester);
    await tester.tap(find.text('3-4'));
    await tester.tap(find.text('Aceleyle, işe giderken'));
    await settle(tester);
    await tester.tap(find.text('Köşemi kur'));
    await settle(tester);
    final s = AppSettings.fromJson((await env.db.readJson('settings'))!);
    expect(s.equipment.brewers, {BrewMethod.frenchPress});
    expect(s.equipment.grinder, GrinderType.electricBurr);
    expect(s.equipment.kettle, KettleType.gooseneck);
    expect(s.equipment.hasScale, isTrue);
    expect(s.equipment.hasMilkFrother, isTrue);
    expect(
      s.coffee,
      const CoffeeProfile(
        form: CoffeeForm.beans,
        roast: RoastPreference.dark,
        taste: TastePreference.milky,
        routine: CoffeeRoutine.rushed,
      ),
    );
    expect(s.profile, UserProfile.enthusiast);
    // Terazi tanışmada cevaplandı: tarifte yeniden sorulmaz (KHV-HMI-016).
    expect(find.text('Teraziniz var mı?'), findsNothing);
  });
}
