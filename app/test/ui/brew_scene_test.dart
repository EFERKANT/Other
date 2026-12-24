import 'dart:io';

import 'package:ev_kahvesi/ui/brew_scene.dart';
import 'package:ev_kahvesi/ui/guided_brew.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// Fotogerçekçi sahneler (KB-047).
void main() {
  test('her yöntemin sahnesi, küçük resmi ve seviye kareleri pakette '
      '(KB-047, KHV-NFR-001)', () {
    for (final m in BrewMethod.values) {
      for (final part in [
        '',
        '_thumb',
        if (scenePours.contains(m)) '_pour',
        if (sceneRegions.containsKey(m))
          for (var i = 0; i < sceneFrames; i++) '_$i',
      ]) {
        final f = File(sceneAsset(m, part));
        expect(f.existsSync(), isTrue, reason: f.path);
      }
    }
  });

  test('sahneler toplamda 12 MB altında (KHV-NFR-032)', () {
    final total = Directory('assets/scenes')
        .listSync()
        .whereType<File>()
        .fold(0, (n, f) => n + f.lengthSync());
    expect(total, lessThan(12 * 1024 * 1024));
  });

  test('seviye karelerinin yeri üretim aracıyla aynı (KB-047)', () {
    final src = File('../tool/scenes/build.py').readAsStringSync();
    expect(src, contains('FRAMES = $sceneFrames;'));
    for (final MapEntry(key: m, value: r) in sceneRegions.entries) {
      final found = RegExp('"${m.name}": \\(([^)]*)\\)')
          .firstMatch(src)!
          .group(1)!;
      final values = [for (final p in found.split(',')) double.parse(p.trim())];
      expect(values, [r.$1, r.$2, r.$3, r.$4], reason: m.name);
    }
  });

  testWidgets('rehber modda süre geçtikçe sahnedeki kahve yükselir, tempo '
      'yazar (KB-047, KHV-HMI-001)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await tapRecipe(tester, 'V60 başlangıç');
    await tester.tap(find.text('Rehberle demle'));
    await settle(tester);
    await tapStart(tester);
    await settle(tester, 4);
    BrewScene scene() => tester.widget<BrewScene>(
      find.descendant(
        of: find.byType(GuidedBrewScreen),
        matching: find.byType(BrewScene),
      ),
    );
    final first = scene().level!;
    expect(find.textContaining('Tempo: şu an'), findsOneWidget);
    env.clock.advance(const Duration(seconds: 5));
    await settle(tester, 6);
    expect(scene().level, greaterThan(first));
    expect(scene().decorative, isTrue, reason: 'adım metni okunur');
  });

  testWidgets('sahne sözlü tarifiyle okunur; hareketi azaltta kare sabit '
      '(KHV-HMI-031, KHV-HMI-024.1)', (tester) async {
    final h = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: BrewScene(method: BrewMethod.turkish, level: .5),
        ),
      ),
    );
    expect(
      find.bySemanticsLabel(sceneLabel(BrewMethod.turkish)),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    h.dispose();
  });
}
