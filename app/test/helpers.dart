import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:ev_kahvesi/app.dart';
import 'package:ev_kahvesi/data/database.dart';
import 'package:ev_kahvesi/services/ads.dart';
import 'package:ev_kahvesi/services/ble.dart';
import 'package:ev_kahvesi/services/platform.dart';
import 'package:ev_kahvesi/state/community.dart';
import 'package:ev_kahvesi/state/providers.dart';
import 'package:ev_kahvesi/state/settings.dart';
import 'package:ev_kahvesi/ui/tactile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

final bundle = ContentBundle.fromJson(
  (jsonDecode(File('assets/content/bundle.json').readAsStringSync()) as Map)
      .cast<String, Object?>(),
);

/// Testte kontrol edilen monotonik saat.
class FakeClock {
  int ms = 0;
  DateTime wall = DateTime(2026, 11, 24, 8);
  void advance(Duration d) {
    ms += d.inMilliseconds;
    wall = wall.add(d);
  }
}

class FakeNotifications implements AppNotifications {
  final scheduled = <int, (String, String, DateTime)>{};
  final shown = <int, String>{};
  final ongoing = <int, (String, DateTime?)>{};
  var permissionRequests = 0;

  @override
  Future<void> init() async {}
  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return true;
  }

  @override
  Future<void> schedule(int id, String title, String body, DateTime at) async =>
      scheduled[id] = (title, body, at);
  @override
  Future<void> show(int id, String title, String body) async =>
      shown[id] = body;
  @override
  Future<void> showOngoing(
    int id,
    String title,
    String body, {
    DateTime? endsAt,
  }) async => ongoing[id] = (body, endsAt);
  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
    ongoing.remove(id);
  }
}

class FakeSpeaker implements Speaker {
  FakeSpeaker({this.available = true});
  bool available;
  final spoken = <String>[];
  @override
  Future<bool> turkishAvailable() async => available;
  @override
  Future<void> speak(String text) async => spoken.add(text);
  @override
  Future<void> stop() async {}
  bool? throughSilent;
  @override
  Future<void> playThroughSilentSwitch({required bool enabled}) async =>
      throughSilent = enabled;
}

class FakeSharer implements Sharer {
  final texts = <String>[];
  final files = <(String, Uint8List, String?)>[];
  @override
  Future<void> shareText(String text, {String? subject}) async =>
      texts.add('$subject|$text');
  @override
  Future<void> shareFile(
    Uint8List bytes, {
    required String name,
    required String mimeType,
    String? text,
  }) async => files.add((name, bytes, text));
}

class FakeFilePick implements FilePick {
  String? next;
  @override
  Future<String?> pickJson() async => next;
}

class FakeDeviceInfo implements DeviceInfo {
  @override
  Future<String> describe() async => 'Uygulama 0.1.0+1 · Test cihazı';
}

class FakeLinks implements IncomingLinks {
  Uri? first;
  final controller = StreamController<Uri>.broadcast();
  @override
  Future<Uri?> initial() async => first;
  @override
  Stream<Uri> get stream => controller.stream;
}

/// Sahte Bluetooth bağlantısı (KB-028).
class FakeBleLink implements BleLink {
  final connectedCtrl = StreamController<bool>.broadcast();
  final packets = StreamController<List<int>>.broadcast();
  final writes = <List<int>>[];
  var connects = 0;

  @override
  Stream<bool> get connected => connectedCtrl.stream;

  @override
  Future<void> connect() async => connects++;

  @override
  Stream<List<int>> notifications(String service, String characteristic) =>
      packets.stream;

  @override
  Future<void> write(
    String service,
    String characteristic,
    List<int> v,
  ) async => writes.add(v);

  @override
  Future<void> disconnect() async {}
}

/// Sahte Bluetooth servisi: durum, izin, tarama ve bağlantılar.
class FakeBleCentral implements BleCentral {
  BleState current = BleState.unauthorized;
  bool grant = true;
  var permissionRequests = 0;
  final scanCtrl = StreamController<FoundDevice>.broadcast();
  final links = <String, FakeBleLink>{};

  @override
  Future<BleState> state() async => current;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    if (grant) current = BleState.ready;
    return grant;
  }

  @override
  Stream<FoundDevice> scan() => scanCtrl.stream;

  @override
  BleLink link(String deviceId) => links.putIfAbsent(deviceId, FakeBleLink.new);
}

/// Belgedeki biçimde 20 baytlık BOOKOO ağırlık paketi (KB-028).
List<int> bookooPacket(double grams) {
  final hundredths = (grams.abs() * 100).round();
  final p = [
    0x03, 0x0B, 0x00, 0x10, 0x00, 0x01, //
    if (grams < 0) 0x2D else 0x2B,
    hundredths >> 16 & 0xFF, hundredths >> 8 & 0xFF, hundredths & 0xFF,
    0x2B, 0x00, 0x00, 0x50, 0x00, 0x96, 0x02, 0x01, 0x00,
  ];
  return [...p, p.fold(0, (a, b) => a ^ b)];
}

/// Reklam servisinin sahtesi (KB-037): SDK'ya gitmez, çağrıları sayar.
class FakeAds implements AdsService {
  /// Google'ın rıza akışı reklama izin veriyor mu.
  bool canRequest = true;

  /// Bölgede Google reklam tercihleri formu gerekli mi.
  bool privacyRequired = false;

  /// Kişiselleştirme onayını Google mı soruyor (AB); `false` Türkiye gibi.
  bool regionalConsent = false;

  /// Her reklam isteğinin kişiselleştirme durumu.
  final requestedPersonalized = <bool>[];

  /// Reklam yüklenemesin (ör. çevrimdışı).
  bool failLoad = false;
  var prepareCalls = 0;
  var loadCalls = 0;
  var privacyShown = 0;

  @override
  Future<AdsReadiness> prepare() async {
    prepareCalls++;
    return AdsReadiness(
      canRequest: canRequest,
      regionalConsent: regionalConsent,
    );
  }

  @override
  Future<bool> privacyOptionsRequired() async => privacyRequired;

  @override
  Future<void> showPrivacyOptions() async => privacyShown++;

  @override
  Future<AdBanner?> loadBanner({
    required double width,
    required bool personalized,
  }) async {
    loadCalls++;
    requestedPersonalized.add(personalized);
    return failLoad ? null : _FakeBanner();
  }
}

class _FakeBanner implements AdBanner {
  @override
  Widget get widget => const Center(child: Text('TEST REKLAM'));

  @override
  double get height => 50;

  @override
  void dispose() {}
}

class TestEnv {
  final clock = FakeClock();
  late final AppDatabase db = AppDatabase(
    NativeDatabase.memory(),
    clock: () => clock.wall,
  );
  final notifications = FakeNotifications();
  final speaker = FakeSpeaker();
  final sharer = FakeSharer();
  final ble = FakeBleCentral();
  final ads = FakeAds();

  /// Verilirse içerik paketinin özellik bayrakları bunlarla değiştirilir
  /// (KHV-ARC-006).
  Map<String, bool>? flags;
  final filePick = FakeFilePick();
  final links = FakeLinks();

  /// İçerik yüklenemiyormuş gibi davran (KHV-HMI-042).
  bool contentError = false;

  /// Topluluk deposu ve hesabı (KB-043); verilmezse topluluk kapalıdır.
  FeedRepository? feed;
  CommunityUser? communityUser;

  /// Terazi (KHV-ARC-007); verilmezse elle giriş kullanılır.
  Scale Function()? scaleFactory;
  var _id = 0;

  Future<void> seedSettings(AppSettings s) =>
      db.writeJson('settings', s.toJson());

  Widget app() => ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      contentProvider.overrideWith((ref) async {
        if (contentError) throw const FormatException('içerik bozuk');
        if (flags == null) return bundle;
        final json = jsonDecode(
          File('assets/content/bundle.json').readAsStringSync(),
        ) as Map<String, Object?>;
        json['flags'] = flags;
        return ContentBundle.fromJson(json);
      }),
      clockProvider.overrideWithValue(() => clock.wall),
      monotonicMsProvider.overrideWithValue(() => clock.ms),
      idProvider.overrideWithValue(() => 'id-${_id++}'),
      notificationsProvider.overrideWithValue(notifications),
      speakerProvider.overrideWithValue(speaker),
      sharerProvider.overrideWithValue(sharer),
      bleCentralProvider.overrideWithValue(ble),
      adsServiceProvider.overrideWithValue(ads),
      filePickProvider.overrideWithValue(filePick),
      deviceInfoProvider.overrideWithValue(FakeDeviceInfo()),
      incomingLinksProvider.overrideWithValue(links),
      if (scaleFactory != null)
        scaleFactoryProvider.overrideWithValue(scaleFactory!),
      feedRepositoryProvider.overrideWithValue(feed),
      communityUserProvider.overrideWithValue(communityUser),
    ],
    child: const EvKahvesiApp(),
  );
}

Future<TestEnv> setUpEnv(
  WidgetTester tester, {
  AppSettings? settings,
  void Function(TestEnv env)? configure,
}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  await initializeDateFormatting('tr_TR');
  final env = TestEnv();
  configure?.call(env);
  if (settings != null) await env.seedSettings(settings);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(env.db.close);
  });
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(env.app());
  await settle(tester);
  return env;
}

/// "Demlemeyi başlat"a basar; hazırlık hatırlatıcısı çıkarsa yine de
/// başlatır (KB-029).
Future<void> tapStart(WidgetTester tester) async {
  await tester.tap(find.text('Demlemeyi başlat'));
  await settle(tester, 4);
  final confirm = find.text('Yine de başlat');
  if (confirm.evaluate().isNotEmpty) await tester.tap(confirm);
}

/// Periyodik zamanlayıcılar nedeniyle pumpAndSettle yerine sınırlı pompa.
/// Ana ekrandaki tarife kaydırıp dokunur; tarif listesi seçimlerin
/// altında olduğundan küçük test ekranında görünmeyebilir.
Future<void> tapRecipe(WidgetTester tester, String name) async {
  final f = find.text(name);
  if (f.hitTestable().evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(f);
  await settle(tester);
  await tester.tap(f);
  await settle(tester);
}

Future<void> settle(WidgetTester tester, [int frames = 20]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

const v60User = AppSettings(
  onboardingDone: true,
  notificationPermissionAsked: true,
  ttsHelpShown: true,
  equipment: EquipmentProfile(
    brewers: {BrewMethod.v60, BrewMethod.espresso},
    grinder: GrinderType.handBurr,
    hasScale: true,
    kettle: KettleType.gooseneck,
  ),
);

/// Tanışmayı [brewer] ile, yardımcı ekipman ve kahve adımlarını boş
/// geçerek bitirir (KB-041); ilk tarife gelir.
Future<void> quickOnboarding(
  WidgetTester tester, [
  String brewer = 'V60 / Pour over',
]) async {
  await tester.tap(find.text(brewer));
  await settle(tester);
  for (final b in ['Devam', 'Devam', 'Köşemi kur']) {
    await tester.tap(find.text(b));
    await settle(tester);
  }
}

/// Üst üste duran sayfalardan yalnız [screen] içindeki listeyi kaydırarak
/// [finder] görünene kadar ilerler.
Future<void> scrollIn(
  WidgetTester tester,
  Type screen,
  Finder finder, [
  double delta = 200,
]) => tester.scrollUntilVisible(
  finder,
  delta,
  scrollable: find
      .descendant(of: find.byType(screen), matching: find.byType(Scrollable))
      .first,
);

/// Dokunsal seçim sırasındaki seçenek (KB-045); etiket büyük harfe
/// çevrilmeden önceki hâliyle verilir.
Finder choice(String label) =>
    find.byWidgetPredicate((w) => w is TactileChoiceItem && w.label == label);

/// Listeyi savurmadan (fling) adım adım kaydırıp [finder] ekrana gelince
/// görünür yapar. Sürükleme ile kaydırma kısa bölümleri atlayabilir.
Future<void> stepTo(
  WidgetTester tester,
  Finder finder, {
  double by = 300,
  Finder? scrollable,
  bool wrap = true,
}) async {
  final pos = tester
      .state<ScrollableState>(scrollable ?? find.byType(Scrollable).first)
      .position;
  for (var i = 0; i < 80 && finder.evaluate().isEmpty; i++) {
    final next = (pos.pixels + by).clamp(
      pos.minScrollExtent,
      pos.maxScrollExtent,
    );
    if (next == pos.pixels) break;
    pos.jumpTo(next);
    await tester.pump();
  }
  // Liste önceki kaydırmadan aşağıda kalmış olabilir: baştan ara.
  if (finder.evaluate().isEmpty && pos.pixels > pos.minScrollExtent) {
    pos.jumpTo(pos.minScrollExtent);
    await tester.pump();
    if (wrap && by > 0) {
      return stepTo(
        tester,
        finder,
        by: by,
        scrollable: scrollable,
        wrap: false,
      );
    }
  }
  await tester.ensureVisible(finder.first);
  await settle(tester, 4);
}

/// Alt gezinme hedefi; ekran başlığı aynı metni taşıyabilir (KB-047).
Finder tab(String label) =>
    find.descendant(of: find.byType(TactileNavBar), matching: find.text(label));

/// Ekrandaki görsellerin yüklenmesini bekler: altın görüntüler yükleme
/// sırasına bağlı kalmaz.
Future<void> loadImages(WidgetTester tester) async {
  for (final e in find.byType(Image, skipOffstage: false).evaluate().toList()) {
    await tester.runAsync(
      () => precacheImage((e.widget as Image).image, e, onError: (_, _) {}),
    );
  }
  await settle(tester, 6);
}
