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

  testWidgets('dokunsal parçalar: düğme kesik köşeli, en az 52 dp; birincil '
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
      isA<BeveledRectangleBorder>(),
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
    expect(find.text('İKİ'), findsOneWidget);
    await tester.tap(find.text('İKİ'));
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
}
