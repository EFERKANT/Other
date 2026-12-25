import 'package:ev_kahvesi/app.dart';
import 'package:ev_kahvesi/state/settings.dart';
import 'package:ev_kahvesi/ui/corner.dart';
import 'package:ev_kahvesi/ui/settings_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

const _user = AppSettings(
  onboardingDone: true,
  notificationPermissionAsked: true,
  ttsHelpShown: true,
  equipment: EquipmentProfile(
    brewers: {BrewMethod.v60, BrewMethod.turkish},
    grinder: GrinderType.handBurr,
    hasScale: false,
    kettle: KettleType.standard,
  ),
);

Future<AppSettings> _saved(TestEnv env) async =>
    AppSettings.fromJson((await env.db.readJson('settings'))!);

Future<void> _openCorner(WidgetTester tester) async {
  await tester.tap(tab('Köşem'));
  await settle(tester);
}

void main() {
  testWidgets('köşem: eşyalar, püf ve bugün; yalnız elindekiyle yapılanlar, '
      'olmayan eşya görünmez (KB-041, KHV-HMI-027)', (tester) async {
    await setUpEnv(tester, settings: _user);
    // Alt gezinme: Bugün · Köşem · Anılar · Ayarlar (K-8).
    for (final l in ['Bugün', 'Köşem', 'Anılar', 'Ayarlar']) {
      expect(tab(l), findsOneWidget, reason: l);
    }
    await _openCorner(tester);
    expect(find.text('Köşenize özel'), findsOneWidget);
    expect(find.textContaining('kaşığın sırtından'), findsOneWidget);
    expect(find.text('Elimdekiler'), findsOneWidget);
    for (final n in ['V60 / Pour over', 'Türk kahvesi', 'Öğütücü']) {
      expect(find.text(n), findsOneWidget, reason: n);
    }
    await tester.scrollUntilVisible(find.text('Bugün ne yapalım?'), 200);
    expect(find.text('Terazi', skipOffstage: false), findsNothing);
    expect(find.text('Espresso 1:2', skipOffstage: false), findsNothing);
    await tester.scrollUntilVisible(find.text('V60 başlangıç'), 200);
    await tapRecipe(tester, 'V60 başlangıç');
    await settle(tester);
    expect(find.text('Rehberle demle'), findsOneWidget);
    await _openCorner(tester);
    await tester.scrollUntilVisible(find.text('Elimdekiler'), -200);
    await tester.tap(find.byTooltip('Köşemi düzenle'));
    await settle(tester);
    expect(find.text('Ekipman profili'), findsOneWidget);
  });

  testWidgets('köşem: keşfet; en çok katkı başta, sahip olunan yok; araç '
      'köşeye eklenir (KB-041, KHV-FR-EQP-004)', (tester) async {
    final env = await setUpEnv(tester, settings: _user);
    await _openCorner(tester);
    await tester.scrollUntilVisible(
      find.text('Köşenize en çok katkı: Terazi'),
      200,
    );
    await tester.ensureVisible(find.text('Köşenize en çok katkı: Terazi'));
    await settle(tester);
    await tester.tap(find.text('Köşenize en çok katkı: Terazi'));
    await settle(tester);
    expect(find.text('Keşfet'), findsOneWidget);
    final first = tester.getTopLeft(find.text('Terazi')).dy;
    expect(find.textContaining('Köşenize en çok katkısı olan'), findsOneWidget);
    expect(find.text('İnce ağızlı su ısıtıcı'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(DiscoverScreen),
        matching: find.text('V60 / Pour over', skipOffstage: false),
      ),
      findsNothing,
    );
    await tester.scrollUntilVisible(find.text('Moka pot'), 200);
    expect(tester.getTopLeft(find.text('Moka pot')).dy, greaterThan(first));
    await tester.ensureVisible(find.text('Moka pot'));
    await settle(tester, 4);
    await tester.tap(find.text('Moka pot'));
    await settle(tester);
    await stepTo(
      tester,
      find.text('Köşeme ekle'),
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Köşeme ekle'));
    await settle(tester);
    expect(find.text('Moka pot köşenize eklendi'), findsOneWidget);
    expect((await _saved(env)).equipment.brewers, contains(BrewMethod.mokaPot));
    await stepTo(
      tester,
      find.text('Bununla demle'),
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Bununla demle'), findsOneWidget);
    expect(find.text('Köşeme ekle'), findsNothing);
  });

  testWidgets('eşya sayfası: püf noktaları köşeye özel, sık hatalar, bakım, '
      'neler yapılır; bununla demle (KB-041)', (tester) async {
    await setUpEnv(tester, settings: _user);
    await _openCorner(tester);
    await tester.tap(find.text('V60 / Pour over'));
    await settle(tester);
    expect(find.text('Püf noktaları'), findsOneWidget);
    expect(find.textContaining('kaşığın sırtından'), findsOneWidget);
    for (final h in ['Sık hatalar', 'Bakım', 'Neler yapılır']) {
      await tester.scrollUntilVisible(find.text(h), 200);
      expect(find.text(h), findsOneWidget, reason: h);
    }
    // Sahip olunan araçta satın alma rehberi gösterilmez.
    expect(find.textContaining('Alırken', skipOffstage: false), findsNothing);
    await tester.scrollUntilVisible(find.text('Bununla demle'), -200);
    await tester.tap(find.text('Bununla demle'));
    await settle(tester);
    expect(find.text('Rehberle demle'), findsOneWidget);
  });

  testWidgets('yardımcı eşya ekleme ekipman profilini açar; süt köpürtücü '
      'köşeye eklenir (KB-041, KHV-FR-ONB-003)', (tester) async {
    final env = await setUpEnv(tester, settings: _user);
    await _openCorner(tester);
    await tester.scrollUntilVisible(find.text('Keşfet'), 200);
    await tester.ensureVisible(find.text('Köşenize en çok katkı: Terazi'));
    await settle(tester);
    await tester.tap(find.text('Köşenize en çok katkı: Terazi'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Süt köpürtücü'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(DiscoverScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Süt köpürtücü'));
    await settle(tester);
    await stepTo(
      tester,
      find.text('Köşeme ekle'),
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Köşeme ekle'));
    await settle(tester);
    expect(find.text('Ekipman profili'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Süt köpürtücüm var'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(EquipmentProfileScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Süt köpürtücüm var'));
    await settle(tester);
    expect((await _saved(env)).equipment.hasMilkFrother, isTrue);
  });

  testWidgets('boş köşe kurulmaya çağırır; geçersiz eşya bağlantısı sade '
      'mesaj gösterir (KB-041, KHV-HMI-032)', (tester) async {
    await setUpEnv(
      tester,
      settings: const AppSettings(
        onboardingDone: true,
        onboardingSkipped: true,
      ),
    );
    await _openCorner(tester);
    expect(find.text('Köşeniz henüz boş'), findsOneWidget);
    await tester.tap(find.text('Köşemi kur'));
    await settle(tester);
    expect(find.text('Ekipman profili'), findsOneWidget);
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
        .read(routerProvider)
        .go('/corner/gear/zil');
    await settle(tester);
    expect(find.text('Bu eşya bulunamadı'), findsOneWidget);
  });
}
