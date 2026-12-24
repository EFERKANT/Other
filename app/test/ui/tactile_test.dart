import 'package:ev_kahvesi/ui/tactile.dart';
import 'package:ev_kahvesi/ui/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child, {bool reduceMotion = false}) => MaterialApp(
  theme: buildTheme(Brightness.light),
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Scaffold(body: Center(child: child)),
  ),
);

/// Ortak dokunsal parçalar (KB-045).
void main() {
  List<MethodCall> haptics(WidgetTester tester) {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (c) async {
        if (c.method == 'HapticFeedback.vibrate') calls.add(c);
        return null;
      },
    );
    return calls;
  }

  // Dönüşüm boyamaya uygulanır: ekrandaki genişlik / yerleşim genişliği.
  double scaleOf(WidgetTester tester) =>
      tester.getRect(find.byKey(const Key('k'))).width / 60;

  testWidgets('dokunsal parçalar: basınca küçülür, bırakınca yayla döner; '
      '"hareketi azalt" açıkken ölçek değişmez (KB-045, KHV-HMI-024.1)', (
    tester,
  ) async {
    var taps = 0;
    final calls = haptics(tester);
    await tester.pumpWidget(
      _host(
        PressScale(
          onPressed: () => taps++,
          child: const SizedBox.square(key: Key('k'), dimension: 60),
        ),
      ),
    );
    final g = await tester.startGesture(
      tester.getCenter(find.byType(PressScale)),
    );
    // Dokunma, basma zaman aşımından (100 ms) sonra başlar; yay oturur.
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(scaleOf(tester), closeTo(0.97, 0.005));
    await g.up();
    await tester.pumpAndSettle();
    expect(scaleOf(tester), closeTo(1, 0.001));
    expect(taps, 1);
    expect(calls.single.arguments, 'HapticFeedbackType.lightImpact');

    await tester.pumpWidget(
      _host(
        PressScale(
          onPressed: () => taps++,
          child: const SizedBox.square(key: Key('k'), dimension: 60),
        ),
        reduceMotion: true,
      ),
    );
    final g2 = await tester.startGesture(
      tester.getCenter(find.byType(PressScale)),
    );
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(scaleOf(tester), 1);
    await g2.up();
    await tester.pump();
    expect(taps, 2);
  });

  testWidgets('dokunsal parçalar: simge düğmesi 48 dp, ipucu ekran okuyucu '
      'etiketi; devre dışıyken dokunulmaz (KB-045, KHV-HMI-025.1)', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TactileIconButton(
              icon: LucideIcons300.calculator,
              tooltip: 'Hesap',
              onPressed: () => taps++,
            ),
            const TactileIconButton(
              icon: LucideIcons300.play,
              tooltip: 'Kapalı',
              onPressed: null,
            ),
          ],
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(TactileIconButton).first),
      const Size(48, 48),
    );
    expect(find.byTooltip('Hesap'), findsOneWidget);
    await tester.tap(find.byTooltip('Hesap'));
    await tester.tap(find.byTooltip('Kapalı'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('dokunsal parçalar: düğme yumuşak köşeli, en az 52 dp; birincil '
      'basış orta titreşim verir (KB-045, KB-046, KHV-HMI-025.1)', (
    tester,
  ) async {
    final calls = haptics(tester);
    var taps = 0;
    await tester.pumpWidget(
      _host(
        TactileButton(
          label: 'Başla',
          kind: TactileButtonKind.accent,
          onPressed: () => taps++,
        ),
      ),
    );
    final box = tester.widget<Container>(
      find.descendant(
        of: find.byType(TactileButton),
        matching: find.byType(Container),
      ),
    );
    expect(
      (box.decoration! as ShapeDecoration).shape,
      isA<RoundedSuperellipseBorder>(),
    );
    expect(
      tester.getSize(find.byType(TactileButton)).height,
      greaterThanOrEqualTo(52),
    );
    await tester.tap(find.text('Başla'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(calls.single.arguments, 'HapticFeedbackType.mediumImpact');
  });

  testWidgets('dokunsal parçalar: seçim tek değer seçer, seçili olan '
      'ekran okuyucuya bildirilir (KB-045, KHV-HMI-025.1)', (tester) async {
    int? picked;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => TactileChoice<int>(
            options: const {1: 'Bir', 2: 'İki'},
            selected: picked,
            onSelected: (v) => setState(() => picked = v),
          ),
        ),
      ),
    );
    // Etiket Türkçe kurala göre büyük harf: i → İ.
    expect(find.text('İki'), findsOneWidget);
    await tester.tap(find.text('İki'));
    await tester.pumpAndSettle();
    expect(picked, 2);
    final item = tester.widget<TactileChoiceItem>(
      find.byWidgetPredicate((w) => w is TactileChoiceItem && w.label == 'İki'),
    );
    expect(item.selected, isTrue);
    expect(
      tester.getSize(find.byType(TactileChoiceItem).first).height,
      greaterThanOrEqualTo(AppTokens.minTouch),
    );
  });

  testWidgets('HUD kromu: alt sayfa başlığı geri döner; başlık ekran '
      'okuyucuya başlık olarak bildirilir (KB-046, KHV-HMI-026.1)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.dark),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TactileButton(
                label: 'Aç',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar: HudBar(title: const Text('Alt sayfa')),
                      body: const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Aç'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Alt sayfa')),
      matchesSemantics(label: 'Alt sayfa', isHeader: true),
    );
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(find.text('Alt sayfa'), findsNothing);
    expect(find.text('Aç'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('HUD kromu: HUD satırı, HUD anahtarı ve onay kutulu satır '
      'tüm satırdan değişir; durum ekran okuyucuya bildirilir; açılır soru '
      'dokununca açılır (KB-046, KHV-HMI-025.1)', (tester) async {
    final handle = tester.ensureSemantics();
    var on = false;
    bool? checked = false;
    var taps = 0;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => ListView(
            shrinkWrap: true,
            children: [
              HudTile(title: const Text('Satır'), onTap: () => taps++),
              HudSwitchTile(
                title: const Text('Anahtar'),
                value: on,
                onChanged: (v) => setState(() => on = v),
              ),
              HudCheckTile(
                title: const Text('Kutu'),
                value: checked,
                onChanged: (v) => setState(() => checked = v),
              ),
              const HudExpansion(title: 'Soru', child: Text('Cevap')),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Satır'));
    await tester.tap(find.text('Anahtar'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(on, isTrue);
    expect(
      tester.getSemantics(find.byType(HudSwitch)),
      isSemantics(isToggled: true, hasToggledState: true),
    );
    await tester.tap(find.byType(HudSwitch));
    await tester.pumpAndSettle();
    expect(on, isFalse);
    await tester.tap(find.text('Kutu'));
    await tester.pumpAndSettle();
    expect(checked, isTrue);
    expect(find.text('Cevap'), findsNothing);
    await tester.tap(find.text('Soru'));
    await tester.pumpAndSettle();
    expect(find.text('Cevap'), findsOneWidget);
    expect(
      tester.getSize(find.byType(HudSwitch)).height,
      greaterThanOrEqualTo(AppTokens.minTouch),
    );
    handle.dispose();
  });

  testWidgets('HUD kromu: onay penceresi ortada değil alttan açılır, '
      'sonucu döndürür; panel yumuşak köşeli (KB-047, KHV-HMI-009)', (
    tester,
  ) async {
    bool? result;
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => TactileButton(
            label: 'Sor',
            onPressed: () async {
              result = await showHudDialog<bool>(
                context: context,
                builder: (c) => HudDialog(
                  title: const Text('Emin misiniz?'),
                  content: const Text('Bu işlem geri alınamaz.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Vazgeç'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Evet'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Sor'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(
      tester.widget<BottomSheet>(find.byType(BottomSheet)).shape,
      isA<RoundedSuperellipseBorder>(),
    );
    await tester.tap(find.text('Evet'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(find.text('Emin misiniz?'), findsNothing);
  });

  testWidgets('HUD kromu: panel ve kaydırıcı tutamağı yumuşak köşeli, '
      'hap yok (KB-047, KHV-HMI-033)', (tester) async {
    await tester.pumpWidget(
      _host(
        const HudPanel(highlight: true, child: SizedBox.square(dimension: 40)),
      ),
    );
    final box = tester.widget<Container>(
      find.descendant(
        of: find.byType(HudPanel),
        matching: find.byType(Container),
      ),
    );
    expect(
      (box.decoration! as ShapeDecoration).shape,
      isA<RoundedSuperellipseBorder>(),
    );
    final theme = buildTheme(Brightness.dark);
    expect(theme.sliderTheme.thumbShape, isNot(isA<RoundSliderThumbShape>()));
    expect(theme.colorScheme.primary, AppTokens.dark.accentFill);
  });
}
