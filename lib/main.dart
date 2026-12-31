import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/firebase_bootstrap.dart';
import 'core/audio/background_music.dart';
import 'app/router.dart';
import 'app/session.dart';
import 'features/together/together_providers.dart';
import 'features/together/world/music_transfer.dart';
import 'core/settings/app_settings.dart';
import 'core/widget/home_widget_service.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/responsive/responsive.dart';
import 'core/theme/theme_controller.dart';
import 'data/auth/firebase_auth_repository.dart';
import 'data/firestore/firestore_profile_repository.dart';
import 'data/unconfigured_repositories.dart';
import 'data/firestore/firestore_connection_repository.dart';
import 'domain/repositories/auth_repository.dart';
import 'data/firestore/firestore_film_music_repository.dart';
import 'data/firestore/firestore_huss_repository.dart';
import 'data/firestore/firestore_location_repository.dart';
import 'data/firestore/firestore_presence_repository.dart';
import 'domain/repositories/connection_repository.dart';
import 'domain/repositories/huss_repository.dart';
import 'domain/repositories/profile_repository.dart';
import 'data/firestore/firestore_moments_repository.dart';
import 'data/firestore/firestore_space_repository.dart';
import 'data/firestore/firestore_streak_repository.dart';
import 'domain/repositories/space_repository.dart';

/// Entry point of the headless engine started by the home-screen widget's HUSS
/// button (see HussWidgetSendReceiver.kt).
@pragma('vm:entry-point')
Future<void> widgetMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  await sendFromWidget();
}

/// Sends crashes of released builds to Firebase, so a bug on someone's phone is
/// heard about. Nothing about people or their HUSSes is attached.
Future<void> _reportCrashes() async {
  final crash = FirebaseCrashlytics.instance;
  try {
    await crash.setCrashlyticsCollectionEnabled(kReleaseMode);
  } catch (e) {
    debugPrint('HUSS crash reports are off: $e');
    return;
  }
  if (!kReleaseMode) return;
  final show = FlutterError.onError;
  FlutterError.onError = (details) {
    show?.call(details);
    unawaited(crash.recordFlutterError(details));
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(crash.recordError(error, stack, fatal: true));
    return true;
  };
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(systemNavigationBarColor: Colors.transparent),
  );
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  final firebase = await initFirebase();
  if (firebase == FirebaseStatus.ready) await _reportCrashes();
  final settings = await AppSettings.load();
  await BackgroundMusic.instance.load();
  final themeController = await ThemeController.load();
  final configured = firebase == FirebaseStatus.ready;
  final AuthRepository auth = configured
      ? FirebaseAuthRepository()
      : UnconfiguredAuthRepository();
  final ProfileRepository profiles = configured
      ? FirestoreProfileRepository()
      : UnconfiguredProfileRepository();
  final ConnectionRepository connections = configured
      ? FirestoreConnectionRepository(profiles)
      : UnconfiguredConnectionRepository();
  final HussRepository huss = configured
      ? FirestoreHussRepository(profiles)
      : UnconfiguredHussRepository();
  final SpaceRepository spaces = configured
      ? FirestoreSpaceRepository()
      : UnconfiguredSpaceRepository();
  final session = SessionController(auth: auth, profiles: profiles);
  runApp(
    ProviderScope(
      overrides: [
        firebaseStatusProvider.overrideWithValue(firebase),
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profiles),
        connectionRepositoryProvider.overrideWithValue(connections),
        hussRepositoryProvider.overrideWithValue(huss),
        spaceRepositoryProvider.overrideWithValue(spaces),
        if (configured)
          filmMusicRepositoryProvider.overrideWithValue(
            FirestoreFilmMusicRepository(),
          ),
        if (configured)
          momentsRepositoryProvider.overrideWithValue(
            FirestoreMomentsRepository(),
          ),
        if (configured)
          streakRepositoryProvider.overrideWithValue(
            FirestoreStreakRepository(),
          ),
        if (firebase == FirebaseStatus.ready) ...[
          presenceRepositoryProvider.overrideWithValue(
            FirestorePresenceRepository(),
          ),
          locationRepositoryProvider.overrideWithValue(
            FirestoreLocationRepository(),
          ),
        ],
        sessionProvider.overrideWithValue(session),
        appSettingsProvider.overrideWithValue(settings),
        themeControllerProvider.overrideWithValue(themeController),
      ],
      child: const HussApp(),
    ),
  );
}

class HussApp extends ConsumerStatefulWidget {
  const HussApp({super.key});

  @override
  ConsumerState<HussApp> createState() => _HussAppState();
}

class _HussAppState extends ConsumerState<HussApp> with WidgetsBindingObserver {
  late final GoRouter _router = createRouter(ref.read(sessionProvider));
  late final ThemeController _theme = ref.read(themeControllerProvider);
  late final SessionController _session = ref.read(sessionProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _theme.addListener(_themeChanged);
    _session.addListener(_whoIsIt);
    _whoIsIt();
  }

  /// The next opening shows whoever is signed in now.
  void _whoIsIt() {
    if (_session.status == SessionStatus.loading) return;
    ref.read(appSettingsProvider).rememberLook(_session.profile?.avatar);
  }

  @override
  void didChangePlatformBrightness() => _themeChanged();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _theme.newDay();
  }

  /// Repaints everything with the new palette (many widgets read
  /// [AppColors] directly, so a new ThemeData alone is not enough).
  void _themeChanged() {
    if (!mounted) return;
    setState(() {});
    rebuildEverything(context as Element);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _theme.removeListener(_themeChanged);
    _session.removeListener(_whoIsIt);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final platform = MediaQuery.platformBrightnessOf(context);
    _theme.applyTo(platform);
    final dark = AppPalette.current.dark;
    final theme = AppTheme.build();
    return MaterialApp.router(
      title: 'HUSS',
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: theme,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      routerConfig: _router,
      builder: (context, child) {
        // Large text is honoured up to 1.6x (past that layouts break), and on
        // tablets and landscape phones the app stays a centred column instead
        // of stretching edge to edge.
        final mq = MediaQuery.of(context);
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
            statusBarBrightness: dark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: dark
                ? Brightness.light
                : Brightness.dark,
          ),
          child: MediaQuery(
            data: mq.copyWith(
              // Text follows the system setting, but never so small that it
              // cannot be read, nor so large that layouts break.
              textScaler: mq.textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: 1.6,
              ),
            ),
            child: ColoredBox(
              color: AppColors.background,
              // Full-screen places (the 3D room, the map) use the whole
              // display; everything else is a column that suits the width.
              child: TopRouteBuilder(
                router: _router,
                builder: (context, path) {
                  if (child == null) return const SizedBox.shrink();
                  return isFullBleedPath(path)
                      ? child
                      : ContentColumn(child: child);
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
