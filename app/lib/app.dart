import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:async';

import 'services/platform.dart';
import 'state/community.dart';
import 'state/drafts.dart';
import 'state/engagement.dart';
import 'state/maintenance_state.dart';
import 'state/providers.dart';
import 'state/settings.dart';
import 'ui/feedback.dart';
import 'ui/import_recipe.dart';
import 'ui/maintenance.dart';
import 'ui/calculator.dart';
import 'ui/community.dart';
import 'ui/corner.dart';
import 'ui/guided_brew.dart';
import 'ui/help.dart';
import 'ui/home.dart';
import 'ui/log.dart';
import 'ui/onboarding.dart';
import 'ui/recipe_detail.dart';
import 'ui/scale_screen.dart';
import 'ui/settings_screen.dart';
import 'ui/taste.dart';
import 'ui/tactile.dart';
import 'ui/theme.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// Uygulama yönlendirmesi. Ana gezinme 4 hedefli alt çubuktur
/// (KHV-HMI-027).
GoRouter buildRouter(Ref ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/',
    redirect: (context, state) {
      final s = ref.read(settingsProvider);
      if (s.isLoading) return null;
      final done = s.value?.onboardingDone ?? false;
      final onOnboarding = state.matchedLocation == '/onboarding';
      if (!done && !onOnboarding) return '/onboarding';
      // Sunucu bağlı ve bayrak açık değilse topluluk sayfaları açılmaz.
      if (state.matchedLocation.startsWith('/community') &&
          !ref.read(communityEnabledProvider)) {
        return '/';
      }
      return null;
    },
    refreshListenable: _SettingsListenable(ref),
    routes: [
      GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (c, s, shell) => _Shell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (c, s) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'recipe/:id',
                    builder: (c, s) => RecipeDetailScreen(
                      recipeId: s.pathParameters['id']!,
                      people: int.tryParse(
                        s.uri.queryParameters['people'] ?? '',
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'calculator',
                    builder: (c, s) => const CalculatorScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/corner',
                builder: (c, s) => const CornerScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (c, s) => const EquipmentProfileScreen(),
                  ),
                  GoRoute(
                    path: 'discover',
                    builder: (c, s) => const DiscoverScreen(),
                  ),
                  GoRoute(
                    path: 'gear/:id',
                    builder: (c, s) =>
                        GearScreen(gearId: s.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/log',
                builder: (c, s) => const LogScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (c, s) => const ManualBrewScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (c, s) =>
                        BrewDetailScreen(brewId: s.pathParameters['id']!),
                  ),
                ],
              ),
              GoRoute(
                path: '/beans/new',
                builder: (c, s) => const BeanEditScreen(),
              ),
              GoRoute(
                path: '/beans/:id',
                builder: (c, s) =>
                    BeanEditScreen(beanId: s.pathParameters['id']),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (c, s) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'equipment',
                    builder: (c, s) => const EquipmentProfileScreen(),
                  ),
                  GoRoute(
                    path: 'maintenance',
                    builder: (c, s) => const MaintenanceScreen(),
                  ),
                  GoRoute(
                    path: 'scale',
                    builder: (c, s) => const ScaleScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      // Rehber mod ve tat ekranı tam ekran açılır.
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/brew',
        builder: (c, s) => GuidedBrewScreen(
          launch: BrewLaunch(
            recipe: s.extra is Recipe ? s.extra! as Recipe : null,
            recipeId: s.uri.queryParameters['recipe'],
            quick: s.uri.queryParameters['quick'] == '1',
            longBrewId: s.uri.queryParameters['long'],
            people: int.tryParse(s.uri.queryParameters['people'] ?? ''),
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/taste/:id',
        builder: (c, s) => TasteScreen(brewId: s.pathParameters['id']!),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/help',
        builder: (c, s) => const HelpScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/import/:payload',
        builder: (c, s) =>
            ImportRecipeScreen(payload: s.pathParameters['payload']!),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/community',
        builder: (c, s) => const CommunityScreen(),
        routes: [
          GoRoute(
            parentNavigatorKey: _rootKey,
            path: 'new',
            builder: (c, s) => const ComposePostScreen(),
          ),
          GoRoute(
            parentNavigatorKey: _rootKey,
            path: 'post/:id',
            builder: (c, s) => PostScreen(postId: s.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/feedback',
        builder: (c, s) => const FeedbackScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/legal',
        builder: (c, s) => const LegalScreen(),
      ),
    ],
  );
}

class _SettingsListenable extends ChangeNotifier {
  _SettingsListenable(Ref ref) {
    ref.listen(settingsProvider, (_, _) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final r = buildRouter(ref);
  ref.onDispose(r.dispose);
  return r;
});

/// Sekmeli kabuk: dokunsal alt gezinme (KHV-HMI-027, KB-041 K-8, KB-045).
class _Shell extends StatelessWidget {
  const _Shell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    // Bugün · Köşem · Anılar · Ayarlar (KB-041 K-8, KHV-HMI-027).
    // test: alt gezinme 4 hedefli
    bottomNavigationBar: TactileNavBar(
      selectedIndex: shell.currentIndex,
      onSelected: (i) =>
          shell.goBranch(i, initialLocation: i == shell.currentIndex),
      items: const [
        TactileNavItem(label: 'Bugün', icon: Icon(LucideIcons300.coffee)),
        TactileNavItem(label: 'Köşem', icon: Icon(LucideIcons300.armchair)),
        // "Günlük" anı defterine dönüştü (KB-032).
        TactileNavItem(label: 'Anılar', icon: Icon(LucideIcons300.notebookPen)),
        TactileNavItem(label: 'Ayarlar', icon: Icon(LucideIcons300.settings)),
      ],
    ),
  );
}

class EvKahvesiApp extends ConsumerStatefulWidget {
  const EvKahvesiApp({super.key});

  @override
  ConsumerState<EvKahvesiApp> createState() => _EvKahvesiAppState();
}

class _EvKahvesiAppState extends ConsumerState<EvKahvesiApp>
    with WidgetsBindingObserver {
  StreamSubscription<Uri>? _links;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_reminders());
    unawaited(_startup());
  }

  /// Paylaşılan bağlantıyla açılış önceliklidir; kaldığı sayfa ancak
  /// bağlantı yoksa geri yüklenir (KB-036).
  Future<void> _startup() async {
    final openedLink = await _listenLinks();
    await _restoreRoute(skip: openedLink);
  }

  /// Uygulama arka planda kapatıldıysa kaldığı sayfaya döner; açık formun
  /// taslağını sayfa kendisi yükler (KHV-HMI-040).
  Future<void> _restoreRoute({required bool skip}) async {
    final db = ref.read(databaseProvider);
    final saved = await db.readJson(lastRouteKey);
    await db.deleteKey(lastRouteKey);
    final location = skip ? null : saved?['location'] as String?;
    final restore =
        location != null &&
        restorableRoute(location) &&
        (await ref.read(settingsProvider.future)).onboardingDone;
    // Geri dönülmeyen formun taslağı bayattır; ileride beklenmedik anda
    // geri gelmesin (KB-036).
    await db.clearDrafts(keep: restore ? draftKeyFor(location) : null);
    if (!restore || !mounted) return;
    final router = ref.read(routerProvider);
    // Sekme kökü seçilir; alt sayfa sekmenin üstüne açılır, geri hareketi
    // çalışır.
    if (const {'/corner', '/log', '/settings'}.contains(location)) {
      router.go(location);
    } else {
      unawaited(router.push(location));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_links?.cancel());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final db = ref.read(databaseProvider);
    if (state == AppLifecycleState.resumed) {
      unawaited(_reminders());
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      // Her arka plana geçişte (iOS uygulama değiştiricisi için `inactive`
      // dahil) üzerine yazılır; yalnız soğuk açılışta okunur ve silinir
      // (_restoreRoute). Sıcak dönüşte sayfa zaten açık.
      // En üstteki sayfa (üste itilenler dahil).
      final location = ref.read(routerProvider).state.uri.toString();
      unawaited(db.writeJson(lastRouteKey, {'location': location}));
    }
  }

  /// Paylaşılan tarif bağlantılarını içe aktarma ekranına yönlendirir
  /// (KHV-ARC-003, KHV-FR-SOC-003).
  ///
  /// Uygulamayı açan bağlantı içe aktarma ekranını açtıysa `true` döner.
  Future<bool> _listenLinks() async {
    final links = ref.read(incomingLinksProvider);
    bool open(Uri uri) {
      final payload = sharePayloadFromUri(uri);
      if (payload == null) return false;
      unawaited(ref.read(routerProvider).push('/import/$payload'));
      return true;
    }

    try {
      final first = await links.initial();
      final opened = first != null && open(first);
      _links = links.stream.listen(open);
      return opened;
    } on Object {
      // Bağlantı desteği olmayan ortamlarda yok sayılır.
      return false;
    }
  }

  /// Stok, tazelik ve bakım hatırlatıcıları (KHV-FR-ENG-001..008).
  Future<void> _reminders() async {
    try {
      final settings = await ref.read(settingsProvider.future);
      if (!settings.onboardingDone || !settings.notificationPermissionAsked) {
        return;
      }
      final db = ref.read(databaseProvider);
      final now = ref.read(clockProvider)();
      final reminders = collectReminders(
        beans: await db.watchBeans().first,
        brews: await db.watchBrews().first,
        tasks: await ref.read(maintenanceProvider.future),
        settings: settings,
        now: now,
      );
      await scheduleReminders(
        db: db,
        notifications: ref.read(notificationsProvider),
        reminders: reminders,
        prefs: settings.notifications,
        now: now,
      );
    } on Object {
      // Hatırlatıcı hatası uygulamayı etkilemez.
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode =
        ref.watch(settingsProvider).value?.themeMode ?? ThemeMode.system;
    return MaterialApp.router(
      title: 'Ev Kahvesi',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeMode,
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(routerProvider),
      // Saat ve pil simgeleri zeminle karşıt (KHV-HMI-034, KB-048).
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: child!,
      ),
    );
  }
}
