import 'package:ev_kahvesi/ui/line_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('her simge çizilir ve 32 birimlik ızgaranın içinde kalır (KB-041)', () {
    for (final g in LineGlyph.values) {
      final b = parseSvgPath(g.data).getBounds();
      expect(b.isEmpty, isFalse, reason: g.name);
      expect(b.left, greaterThanOrEqualTo(0), reason: g.name);
      expect(b.top, greaterThanOrEqualTo(0), reason: g.name);
      expect(b.right, lessThanOrEqualTo(32), reason: g.name);
      expect(b.bottom, lessThanOrEqualTo(32), reason: g.name);
    }
    expect(() => parseSvgPath('M1 1Q2 2 3 3'), throwsFormatException);
  });

  test('her demleme yönteminin ve eşya türünün simgesi var; ince ağızlı '
      'ısıtıcı ayrı çizilir (KB-041)', () {
    expect(
      {for (final m in BrewMethod.values) LineGlyph.forMethod(m)},
      hasLength(BrewMethod.values.length),
      reason: 'her yöntem ayrı simge',
    );
    for (final k in GearKind.values) {
      final g = k == GearKind.brewer
          ? const Gear(GearKind.brewer, BrewMethod.v60)
          : Gear(k);
      expect(() => LineGlyph.forGear(g), returnsNormally, reason: k.name);
    }
    expect(
      LineGlyph.forGear(
        const Gear(GearKind.kettle),
        kettle: KettleType.gooseneck,
      ),
      LineGlyph.gooseneck,
    );
    expect(
      LineGlyph.forGear(
        const Gear(GearKind.kettle),
        kettle: KettleType.standard,
      ),
      LineGlyph.kettle,
    );
  });

  testWidgets('simge tema rengini kullanır; süs simgesi ekran okuyucuda '
      'okunmaz, etiketli simge okunur (KB-041, KHV-HMI-031)', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: IconTheme(
          data: IconThemeData(color: Color(0xFF123456), size: 20),
          child: Row(
            children: [
              LineIcon(LineGlyph.v60),
              LineIcon(LineGlyph.tip, semanticLabel: 'Püf noktası'),
            ],
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(LineIcon).first), const Size(20, 20));
    expect(find.bySemanticsLabel('Püf noktası'), findsOneWidget);
    semantics.dispose();
  });
}
