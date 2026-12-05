// Yarı otomatik MVP gereksinimlerinin otomatik kısmı (KB-035). Cihazda
// yapılacak kısım docs/kalite/manuel-senaryolar.md'dedir.
import 'dart:io';

import 'package:ev_kahvesi/state/settings.dart';
import 'package:ev_kahvesi/ui/guided_brew.dart' show guidedReadableSp;
import 'package:ev_kahvesi/ui/tactile.dart';
import 'package:ev_kahvesi/ui/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// Platform kanalına giden ses ve titreşim çağrıları.
List<MethodCall> recordPlatformCalls(WidgetTester tester) {
  final calls = <MethodCall>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      calls.add(call);
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return calls;
}

bool _sound(MethodCall c) => c.method == 'SystemSound.play';
bool _haptic(MethodCall c) => c.method == 'HapticFeedback.vibrate';

Future<void> advance(WidgetTester tester, TestEnv env, int seconds) async {
  for (var i = 0; i < seconds; i++) {
    env.clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> startV60(WidgetTester tester) async {
  await tapRecipe(tester, 'V60 başlangıç');
  await tester.tap(find.text('Rehberle demle'));
  await settle(tester);
  await tapStart(tester);
  await settle(tester, 6);
}

/// Ağ bağlantısı açılmaya çalışılırsa sayar ve reddeder.
class _NoNetwork extends HttpOverrides {
  var attempts = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    attempts++;
    throw const SocketException('çevrimdışı');
  }
}

void main() {
  testWidgets('adım geçişinde ses ve titreşim verilir; demleme bitince de '
      '(KHV-FR-BRW-003, KHV-HMI-030; KHV-FR-BRW-003.1, 003.2, KHV-HMI-030.1, '
      'KHV-HMI-005.1)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    final calls = recordPlatformCalls(tester);
    await startV60(tester);
    calls.clear();
    await advance(tester, env, 10);
    expect(find.text('Adım 2/6'), findsOneWidget);
    // Adım geçişinin güçlü uyarısı; adım öncesi tık sesi sayılmaz (KB-036).
    expect(
      calls.where((c) => _sound(c) && c.arguments == 'SystemSoundType.alert'),
      isNotEmpty,
      reason: 'adım geçişinde uyarı sesi',
    );
    expect(
      calls.where(
        (c) => _haptic(c) && c.arguments == 'HapticFeedbackType.heavyImpact',
      ),
      isNotEmpty,
      reason: 'adım geçişinde haptik',
    );
    await advance(tester, env, 140);
    calls.clear();
    await tester.tap(find.textContaining('Adım '));
    await settle(tester);
    expect(find.text('Tadı nasıldı?'), findsOneWidget);
    expect(calls.where(_haptic), isNotEmpty, reason: 'bitişte haptik');
  });

  for (final (off, check, name) in [
    (AlertChannel.sound, _sound, 'ses'),
    (AlertChannel.vibration, _haptic, 'titreşim'),
  ]) {
    testWidgets('$name uyarısı ayarlardan ayrı kapatılır, adım geçişinde '
        'verilmez (KHV-FR-BRW-003, KHV-HMI-005; '
        'KHV-FR-BRW-003.3)', (tester) async {
      final env = await setUpEnv(
        tester,
        settings: v60User.copyWith(
          alerts: {...AlertChannel.values}..remove(off),
        ),
      );
      final calls = recordPlatformCalls(tester);
      await startV60(tester);
      calls.clear();
      await advance(tester, env, 10);
      expect(find.text('Adım 2/6'), findsOneWidget);
      expect(calls.where(check), isEmpty, reason: '$name kapalı');
    });
  }

  testWidgets('internet olmadan tarif, hesaplayıcı, rehber mod, sorun '
      'giderme ve günlük çalışır; hiçbir ağ bağlantısı açılmaz, veri '
      'gönderilmez (KHV-NFR-004, KHV-NFR-034)', (tester) async {
    final net = _NoNetwork();
    HttpOverrides.global = net;
    addTearDown(() => HttpOverrides.global = null);
    final env = await setUpEnv(tester, settings: v60User);
    await tester.tap(find.byTooltip('Hesaplayıcı'));
    await settle(tester);
    expect(find.text('240 g su'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    await startV60(tester);
    await advance(tester, env, 150);
    await tester.tap(find.textContaining('Adım '));
    await settle(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Ekşi'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Öneriyi göster'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Öneriyi göster'));
    await settle(tester);
    expect(find.text('Öğütmeyi bir kademe incelt'), findsOneWidget);
    await tester.ensureVisible(find.text('Öneriyi tarife uygula'));
    await settle(tester);
    await tester.tap(find.text('Öneriyi tarife uygula'));
    await settle(tester);
    await tester.tap(find.text('ANILAR').last);
    await settle(tester);
    expect(find.text('V60 başlangıç'), findsWidgets);
    expect(net.attempts, 0, reason: 'ağ bağlantısı denenmedi');
  });

  testWidgets(
    'iOS ve Android: kurulumdan rehber moda aynı akış çalışır; platform '
    'projeleri ve uygulama kimliği yerinde (KHV-NFR-006, KHV-NFR-006.1, 006.2)',
    (tester) async {
      await setUpEnv(tester);
      await quickOnboarding(tester);
      await tester.tap(find.text('Rehberle demle'));
      await settle(tester);
      expect(find.text('Demlemeyi başlat'), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(
        File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync(),
        contains('PRODUCT_BUNDLE_IDENTIFIER = com.evkahvesi.evKahvesi;'),
      );
      expect(
        File('android/app/build.gradle.kts').readAsStringSync(),
        contains('applicationId = "com.evkahvesi.ev_kahvesi"'),
      );
    },
    variant: TargetPlatformVariant(const {
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('rehber modda hedef ağırlık ve kalan süre 1 m\'den okunur '
      '(≥ 45 sp), dokunulan her öge ≥ 48 dp (KHV-NFR-007, '
      'KHV-NFR-007.1, 007.2)', (tester) async {
    final semantics = tester.ensureSemantics();
    await setUpEnv(tester, settings: v60User);
    await startV60(tester);
    double sizeOf(Finder f) => tester.widget<Text>(f).style!.fontSize!;
    expect(sizeOf(find.text('30 g')), greaterThanOrEqualTo(45));
    final remaining = find.byWidgetPredicate(
      (w) => w is Text && RegExp(r'^\d+:\d\d$').hasMatch(w.data ?? ''),
    );
    expect(remaining, findsOneWidget, reason: 'kalan süre');
    expect(sizeOf(remaining), greaterThanOrEqualTo(45));
    expect(guidedReadableSp, greaterThanOrEqualTo(45));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });

  test('sunucuyla iletişim yalnız TLS: kodda ve içerikte "http://" yok, '
      'ağ istemcisi paketi yok (KHV-NFR-015, KHV-NFR-015.1)', () {
    final offenders = <String>[];
    for (final f in [
      ...Directory('lib').listSync(recursive: true).whereType<File>(),
      File('assets/content/bundle.json'),
    ]) {
      if (!f.path.endsWith('.dart') && !f.path.endsWith('.json')) continue;
      if (f.readAsStringSync().contains('http://')) offenders.add(f.path);
    }
    expect(offenders, isEmpty);
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final p in ['http:', 'dio:', 'web_socket_channel:', 'grpc:']) {
      expect(pubspec, isNot(contains('\n  $p')), reason: p);
    }
  });

  testWidgets('alt gezinme 4 hedefli, her hedef ikonlu ve etiketli; iOS\'ta '
      'kenardan geri kaydırmalı platform geçişi (KHV-HMI-027, '
      'KHV-HMI-027.1, 027.2, 027.4, KB-041)', (tester) async {
    await setUpEnv(tester, settings: v60User);
    final bar = tester.widget<TactileNavBar>(find.byType(TactileNavBar));
    expect(bar.items, hasLength(4));
    expect(bar.items.map((d) => d.label), [
      'Bugün',
      'Köşem',
      'Anılar',
      'Ayarlar',
    ], reason: 'KB-041 K-8');
    for (final d in bar.items) {
      expect(d.icon, isA<Icon>());
      expect(
        find.descendant(
          of: find.byType(TactileNavBar),
          matching: find.text(trUpper(d.label)),
        ),
        findsOneWidget,
      );
    }
    // Hedefe dokunmak sekmeyi değiştirir; etkin hedef seçili bildirilir.
    await tester.tap(find.text('KÖŞEM'));
    await settle(tester);
    expect(
      tester.widget<TactileNavBar>(find.byType(TactileNavBar)).selectedIndex,
      1,
    );
    final theme = buildTheme(Brightness.light).pageTransitionsTheme;
    expect(
      theme.builders[TargetPlatform.iOS],
      isA<IosPageTransitions>(),
      reason: 'Cupertino geçişi kenardan geri kaydırmayı sağlar',
    );
    expect(
      theme.builders[TargetPlatform.android],
      isA<AndroidPageTransitions>(),
    );
  });

  for (final (flags, expected) in [
    (null, 'toplamaz'),
    (const {'analytics': true, 'crashReports': true}, 'açık rıza'),
  ]) {
    testWidgets('aydınlatma metni gerçek davranışı söyler: servis yokken '
        'veri toplanmadığını, servis açılınca yalnız açık rızayla '
        'toplandığını (KHV-NFR-034, KHV-NFR-034.1, KB-036) '
        '[$expected]', (tester) async {
      await setUpEnv(
        tester,
        settings: v60User,
        configure: (e) => e.flags = flags == null
            ? null
            : {'maintenance': true, 'share': true, 'backup': true, ...flags},
      );
      await tester.tap(find.text('AYARLAR'));
      await settle(tester);
      await tester.scrollUntilVisible(
        find.text('Kullanım koşulları ve emniyet beyanı'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Kullanım koşulları ve emniyet beyanı'));
      await settle(tester);
      expect(find.textContaining('6698 sayılı KVKK'), findsOneWidget);
      expect(find.textContaining(expected), findsOneWidget);
    });
  }

  testWidgets(
    'iOS ve Android sayfa geçişi 400 ms\'yi aşmaz (KHV-HMI-029, KHV-HMI-029.3)',
    (tester) async {
      await setUpEnv(tester, settings: v60User);
      await tester.tap(find.byTooltip('Yardım ve sözlük'));
      await settle(tester);
      final route = ModalRoute.of(
        tester.element(find.text('Yardım ve sözlük').first),
      )!;
      expect(
        route.transitionDuration,
        lessThanOrEqualTo(const Duration(milliseconds: 400)),
      );
      expect(
        route.reverseTransitionDuration,
        lessThanOrEqualTo(const Duration(milliseconds: 400)),
      );
    },
    variant: TargetPlatformVariant(const {
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  test('mikro etkileşim animasyonları 300 ms\'yi aşmaz; istisnalar '
      'gerekçeli (KHV-HMI-029, KHV-HMI-029.2)', () {
    // Animasyon olmayan süreler: sürekli demleme çizimi döngüsü (KB-027),
    // basılı tutma onayı (KHV-HMI-009), bildirim gösterim süresi.
    const allowed = {
      'scene.dart': 'sürekli demleme çizimi döngüsü',
      'common.dart': 'basılı tutma onay süresi',
      'theme.dart': 'ekran geçişi; sınırı 400 ms, ayrıca testli',
    };
    final pattern = RegExp(r'Duration\(milliseconds: (\d+)\)');
    final offenders = <String>[];
    for (final f in Directory('lib/ui').listSync().whereType<File>()) {
      final name = f.uri.pathSegments.last;
      for (final m in pattern.allMatches(f.readAsStringSync())) {
        final ms = int.parse(m.group(1)!);
        if (ms > 300 && !allowed.containsKey(name)) {
          offenders.add('$name: $ms ms');
        }
      }
    }
    expect(offenders, isEmpty);
    final t = buildTheme(Brightness.light);
    // Mürekkep dalgası yerine basınca küçülme (KB-045); geri bildirim
    // dokunma anında başlar, bırakınca en geç 300 ms'de yerine oturur.
    expect(t.splashFactory, NoSplash.splashFactory);
    final settle = AppTokens.tactileSpring;
    final sim = SpringSimulation(settle, 0.97, 1, 0);
    // 300 ms'de kalan sapma ölçeğin binde birinden az (60 px'te 0,06 px).
    expect((sim.x(0.3) - 1).abs(), lessThan(0.001), reason: 'yay oturur');
  });

  testWidgets('sistem gündüz modundayken açık tema ve sabah sahnesi, gece '
      'modundayken gün batımı; koyu zemin eski karanlıkta değil (KB-040, '
      'KHV-NFR-009, KHV-HMI-036; KHV-NFR-009.1, 009.2, '
      'KHV-HMI-036.1)', (tester) async {
    for (final (b, dayScene) in [
      (Brightness.light, true),
      (Brightness.dark, false),
    ]) {
      tester.platformDispatcher.platformBrightnessTestValue = b;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await setUpEnv(tester, settings: v60User);
      final ctx = tester.element(find.text('Ne demliyoruz?'));
      final theme = Theme.of(ctx);
      expect(theme.brightness, b, reason: 'sistemi izler');
      final scene = theme.extension<SceneColors>()!;
      expect(
        scene.sky.first.computeLuminance() > 0.4,
        dayScene,
        reason: 'gökyüzü ${b.name}',
      );
      expect(
        scene.text.computeLuminance() < 0.2,
        dayScene,
        reason: 'sahne yazısı gündüz koyu, gece açık',
      );
      await tester.pumpWidget(const SizedBox());
      await settle(tester, 4);
    }
    final dark = buildTheme(Brightness.dark).colorScheme;
    // Eski koyu zemin #2B1E2F ≈ 0,016; ürün sahibi "çok karanlık" dedi.
    expect(dark.surface.computeLuminance(), greaterThan(0.025));
    expect(
      dark.surface.computeLuminance(),
      lessThan(0.06),
      reason: 'yine koyu',
    );
  });
}
