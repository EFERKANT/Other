import 'package:ev_kahvesi/state/settings.dart';
import 'package:ev_kahvesi/ui/common.dart';
import 'package:ev_kahvesi/ui/labels.dart';
import 'package:ev_kahvesi/ui/recipe_detail.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kahve_core/kahve_core.dart';

import '../helpers.dart';

const _beginner = AppSettings(
  onboardingDone: true,
  notificationPermissionAsked: true,
  ttsHelpShown: true,
  equipment: EquipmentProfile(
    brewers: {BrewMethod.v60},
    grinder: GrinderType.none,
    hasScale: false,
    kettle: KettleType.standard,
  ),
  coffee: CoffeeProfile(roast: RoastPreference.dark),
);

void main() {
  testWidgets('yeni başlayana kaşık ve su bardağı, öğütme benzetmeyle; gram '
      'isteğe bağlı açılır (KB-041, KHV-FR-RCP-004)', (tester) async {
    await setUpEnv(tester, settings: _beginner);
    await tapRecipe(tester, 'V60 başlangıç');
    expect(find.text('Yaklaşık 2,5 yemek kaşığı'), findsOneWidget);
    await stepTo(tester, find.textContaining('1¼'));
    expect(find.text('Yaklaşık 1¼ su bardağı (250 ml)'), findsOneWidget);
    expect(find.text('Kum şekeri gibi'), findsOneWidget);
    expect(find.byType(NumberStepper), findsNothing);
    await stepTo(tester, find.text('Gramla göster'));
    await tester.tap(find.text('Gramla göster'));
    await settle(tester);
    expect(find.byType(NumberStepper), findsWidgets);
    expect(find.text('Kum şekeri gibi'), findsNothing);
    await scrollIn(tester, RecipeDetailScreen, find.text('Kaşıkla göster'));
    await settle(tester);
    await tester.tap(find.text('Kaşıkla göster'));
    await settle(tester);
    expect(find.text('Kaşıkla göster', skipOffstage: false), findsNothing);
    expect(find.text('Gramla göster', skipOffstage: false), findsOneWidget);
    expect(find.byType(NumberStepper), findsNothing);
  });

  testWidgets('ilerlemiş kullanıcıya gram, oran ve sıcaklık; kaşık düğmesi '
      'yok (KB-041, KHV-FR-ONB-002)', (tester) async {
    await setUpEnv(tester, settings: v60User);
    await tapRecipe(tester, 'V60 başlangıç');
    expect(find.byType(NumberStepper), findsWidgets);
    expect(find.text('Gramla göster'), findsNothing);
    expect(find.text('Kaşıkla göster'), findsNothing);
  });

  testWidgets('bu demlemeye size özel püf: ince ağızlı ısıtıcı yok, koyu '
      'kavrum (KB-041)', (tester) async {
    await setUpEnv(tester, settings: _beginner);
    await tapRecipe(tester, 'V60 başlangıç');
    await tester.scrollUntilVisible(find.text('Size özel'), 200);
    for (final t in [
      CornerTip.pourOverWithoutGooseneck,
      CornerTip.darkRoastCooler,
    ]) {
      await tester.scrollUntilVisible(find.text(cornerTipText(t)), 100);
      expect(find.text(cornerTipText(t)), findsOneWidget);
    }
  });

  test('çeyrek kesirli sayı ve her yöntemin öğütme benzetmesi (KB-041)', () {
    expect(quarterText(1.25), '1¼');
    expect(quarterText(0.5), '½');
    expect(quarterText(2), '2');
    expect(quarterText(0.75), '¾');
    expect(
      {for (final m in BrewMethod.values) grindAnalogy(m)}.length,
      greaterThan(4),
    );
  });
}
