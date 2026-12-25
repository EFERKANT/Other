import 'package:drift_flutter/drift_flutter.dart';
import 'package:ev_kahvesi/app.dart';
import 'package:ev_kahvesi/data/database.dart';
import 'package:ev_kahvesi/state/providers.dart';
import 'package:ev_kahvesi/state/settings.dart';
import 'package:ev_kahvesi/ui/tactile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

/// Fiziksel cihazda performans ölçümü (KHV-NFR-001, NFR-023, NFR-024).
///
/// Emülatörde veya debug derlemede çalıştırılmaz:
///   flutter drive --profile \
///     --driver=test_driver/performans_driver.dart \
///     --target=integration_test/performans_test.dart -d CIHAZ_KIMLIGI
/// Sonuç build/ altında *.timeline_summary.json olarak yazılır.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ilk kare 1,5 sn içinde; rehber mod ve günlük kare süreleri '
      '(KHV-NFR-001, KHV-NFR-023)', (tester) async {
    await initializeDateFormatting('tr_TR');
    // pumpAndSettle sürekli süs hareketlerini beklemesin (KB-046).
    AmbientMotion.enabled = false;
    final db = AppDatabase(
      driftDatabase(name: 'perf_${DateTime.now().millisecondsSinceEpoch}'),
    );
    await db.writeJson(
      'settings',
      const AppSettings(
        onboardingDone: true,
        notificationPermissionAsked: true,
        ttsHelpShown: true,
        equipment: EquipmentProfile(brewers: {BrewMethod.v60}),
      ).toJson(),
    );
    // KHV-NFR-001: uygulama ağacından ilk çizilen kareye kadar. Motorun
    // süreç açılışı dahil TTID cihazda `flutter run --profile
    // --trace-startup` ile ölçülür (manuel senaryo).
    final firstFrame = Stopwatch()..start();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const EvKahvesiApp(),
      ),
    );
    await binding.waitUntilFirstFrameRasterized;
    firstFrame.stop();
    binding.reportData = {'ilk_kare_ms': firstFrame.elapsedMilliseconds};
    expect(firstFrame.elapsedMilliseconds, lessThan(1500));
    await tester.pumpAndSettle();

    await binding.traceAction(() async {
      await tester.scrollUntilVisible(
        find.text('V60 başlangıç'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('V60 başlangıç'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rehberle demle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Demlemeyi başlat'));
      await tester.pump(const Duration(milliseconds: 500));
      // Hazırlık hatırlatıcısı (KB-029).
      if (find.text('Yine de başlat').evaluate().isNotEmpty) {
        await tester.tap(find.text('Yine de başlat'));
      }
      // Rehber modda 15 sn gerçek zaman: geri sayım ve geçiş animasyonları.
      for (var i = 0; i < 150; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }, reportKey: 'rehber_mod');

    await binding.traceAction(() async {
      // Demlemeyi kaydetmeden kapat (KB-029); "Bitir" artık kaydeder.
      await tester.tap(find.byTooltip('Diğer işlemler'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç, kaydetme'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaydetmeden çık'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anılar'));
      await tester.pumpAndSettle();
      final list = find.byType(Scrollable).first;
      for (var i = 0; i < 10; i++) {
        await tester.fling(list, const Offset(0, -800), 3000);
        await tester.pumpAndSettle();
      }
    }, reportKey: 'gunluk_kaydirma');
  });
}
