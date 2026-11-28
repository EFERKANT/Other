// Yarı otomatik MVP gereksinimlerinin otomatik kısmı (KB-035). Cihazda
// yapılacak kısım docs/kalite/manuel-senaryolar.md'dedir.
import 'dart:io';

import 'package:ev_kahvesi/state/settings.dart';
import 'package:ev_kahvesi/ui/guided_brew.dart' show guidedReadableSp;
import 'package:ev_kahvesi/ui/theme.dart';
import 'package:flutter/services.dart';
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
      '(KHV-FR-BRW-003, KHV-HMI-030)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    final calls = recordPlatformCalls(tester);
    await startV60(tester);
    calls.clear();
    await advance(tester, env, 10);
    expect(find.text('Adım 2/6'), findsOneWidget);
    expect(calls.where(_sound), isNotEmpty, reason: 'ses');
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
        'verilmez (KHV-FR-BRW-003, KHV-HMI-005)', (tester) async {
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
    await tester.tap(find.text('Anılar').last);
    await settle(tester);
    expect(find.text('V60 başlangıç'), findsWidgets);
    expect(net.attempts, 0, reason: 'ağ bağlantısı denenmedi');
  });

  testWidgets(
    'iOS ve Android: kurulumdan rehber moda aynı akış çalışır; platform '
    'projeleri ve uygulama kimliği yerinde (KHV-NFR-006)',
    (tester) async {
      await setUpEnv(tester);
      await tester.tap(find.text('V60 / Pour over'));
      await settle(tester);
      await tester.tap(find.text('Devam'));
      await settle(tester);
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
      '(≥ 45 sp), dokunulan her öge ≥ 48 dp (KHV-NFR-007)', (tester) async {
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
      'ağ istemcisi paketi yok (KHV-NFR-015)', () {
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
      'kenardan geri kaydırmalı platform geçişi (KHV-HMI-027)', (tester) async {
    await setUpEnv(tester, settings: v60User);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.destinations, hasLength(4));
    for (final d in bar.destinations.cast<NavigationDestination>()) {
      expect(d.label, isNotEmpty);
      expect(d.icon, isA<Icon>());
    }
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
}
