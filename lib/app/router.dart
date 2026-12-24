import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/motion/motion.dart';
import '../features/activity/activity_screen.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/connections/connections_screen.dart';
import '../features/connections/person_screen.dart';
import '../features/connections/qr_screens.dart';
import '../features/home/home_screen.dart';
import '../features/map/map_screen.dart';
import '../features/huss/huss_received_screen.dart';
import '../features/settings/about_screen.dart';
import '../features/settings/blocked_users_screen.dart';
import '../features/settings/edit_profile_screen.dart';
import '../features/settings/notification_settings_screen.dart';
import '../features/settings/privacy_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/profile/profile_setup_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/together/photo_strips_screen.dart';
import '../features/together/photo_wall_screen.dart';
import '../features/together/daily_question_screen.dart';
import '../features/together/date_calendar_screen.dart';
import '../features/together/date_detail_screen.dart';
import '../features/together/games/ttt_screen.dart';
import '../features/together/games/memory_screen.dart';
import '../features/together/games/doodle_screen.dart';
import '../features/together/games/quiz_screen.dart';
import '../features/together/games/roulette_screen.dart';
import '../features/together/games/solo/solo_screens.dart';
import '../features/together/sync_tap_screen.dart';
import '../features/together/together_screen.dart';
import '../features/together/world/world_screen.dart';
import 'app_shell.dart';
import 'session.dart';

/// Route paths, in one place.
abstract final class Routes {
  static const splash = '/';
  static const welcome = '/welcome';
  static const signIn = '/sign-in';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const profileSetup = '/profile-setup';
  static const home = '/home';
  static const connections = '/connections';
  static const activity = '/activity';
  static const settings = '/settings';
  static const editProfile = '/account/edit-profile';
  static const notifications = '/account/notifications';
  static const privacy = '/account/privacy';
  static const blocked = '/account/blocked';
  static const about = '/account/about';
  static const legal = '/account/legal';
  static const received = '/received';
  static const person = '/person';
  static const together = '/together';
  static const map = '/map';
  static const myQr = '/account/my-qr';
  static const scanQr = '/account/scan-qr';
}

/// Sends people to the right place for their session state: signed-out users
/// stay on the public screens, users without a profile go to setup, and
/// finished users never see the sign-in screens.
String? sessionRedirect(SessionController session, String location) {
  if (location == Routes.splash) return null;
  const publicRoutes = {
    Routes.welcome,
    Routes.signIn,
    Routes.register,
    Routes.forgotPassword,
  };
  final isPublic = publicRoutes.contains(location);
  switch (session.status) {
    case SessionStatus.loading:
      return null;
    case SessionStatus.signedOut:
      return isPublic ? null : Routes.welcome;
    case SessionStatus.needsProfile:
      return location == Routes.profileSetup ? null : Routes.profileSetup;
    case SessionStatus.ready:
      return (isPublic || location == Routes.profileSetup) ? Routes.home : null;
  }
}

GoRouter createRouter(SessionController session) {
  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: session,
    redirect: (context, state) =>
        sessionRedirect(session, state.matchedLocation),
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.welcome,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 600),
          child: const WelcomeScreen(),
          transitionsBuilder: (context, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(
        path: Routes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: Routes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: Routes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: Routes.profileSetup,
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: Routes.editProfile,
        pageBuilder: (c, s) =>
            hussPage(key: s.pageKey, child: const EditProfileScreen()),
      ),
      GoRoute(
        path: Routes.notifications,
        pageBuilder: (c, s) =>
            hussPage(key: s.pageKey, child: const NotificationSettingsScreen()),
      ),
      GoRoute(
        path: Routes.map,
        pageBuilder: (c, s) =>
            hussPage(key: s.pageKey, child: const MapScreen()),
      ),
      GoRoute(
        path: Routes.myQr,
        pageBuilder: (c, s) =>
            hussPage(key: s.pageKey, child: const MyQrScreen()),
      ),
      GoRoute(
        path: Routes.scanQr,
        pageBuilder: (c, s) =>
            hussPage(key: s.pageKey, child: const ScanQrScreen()),
      ),
      GoRoute(
        path: Routes.privacy,
        pageBuilder: (c, s) =>
            hussPage(key: s.pageKey, child: const PrivacyScreen()),
      ),
      GoRoute(
        path: Routes.blocked,
        pageBuilder: (c, s) =>
            hussPage(key: s.pageKey, child: const BlockedUsersScreen()),
      ),
      GoRoute(
        path: Routes.about,
        pageBuilder: (c, s) =>
            hussPage(key: s.pageKey, child: const AboutScreen()),
      ),
      GoRoute(
        path: '${Routes.legal}/:doc',
        pageBuilder: (c, s) => hussPage(
          key: s.pageKey,
          child: LegalScreen(doc: s.pathParameters['doc'] ?? 'terms'),
        ),
      ),
      GoRoute(
        path: '${Routes.person}/:uid',
        pageBuilder: (c, s) => hussPage(
          key: s.pageKey,
          child: PersonScreen(uid: s.pathParameters['uid'] ?? ''),
        ),
      ),
      GoRoute(
        path: '${Routes.together}/:uid',
        pageBuilder: (c, s) => hussPage(
          key: s.pageKey,
          child: TogetherScreen(uid: s.pathParameters['uid'] ?? ''),
        ),
      ),
      GoRoute(
        path: '${Routes.together}/:uid/daily',
        pageBuilder: (c, s) => hussPage(
          key: s.pageKey,
          child: DailyQuestionScreen(uid: s.pathParameters['uid'] ?? ''),
        ),
      ),
      GoRoute(
        path: '${Routes.together}/:uid/home',
        pageBuilder: (c, s) => hussPage(
          key: s.pageKey,
          child: WorldScreen(
            uid: s.pathParameters['uid'] ?? '',
            join: s.uri.queryParameters['join'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: '${Routes.together}/:uid/sync',
        pageBuilder: (c, s) => gamePage(
          key: s.pageKey,
          child: SyncTapScreen(uid: s.pathParameters['uid'] ?? ''),
        ),
      ),
      GoRoute(
        path: '${Routes.together}/:uid/ttt',
        pageBuilder: (c, s) => gamePage(
          key: s.pageKey,
          child: TttScreen(uid: s.pathParameters['uid'] ?? ''),
        ),
      ),
      GoRoute(
        path: '${Routes.together}/:uid/memory',
        pageBuilder: (c, s) => gamePage(
          key: s.pageKey,
          child: MemoryScreen(uid: s.pathParameters['uid'] ?? ''),
        ),
      ),
      GoRoute(
        path: '${Routes.together}/:uid/doodle',
        pageBuilder: (c, s) => gamePage(
          key: s.pageKey,
          child: DoodleScreen(uid: s.pathParameters['uid'] ?? ''),
        ),
      ),
      GoRoute(
        path: '${Routes.together}/:uid/quiz',
        pageBuilder: (c, s) => gamePage(
          key: s.pageKey,
          child: QuizScreen(uid: s.pathParameters['uid'] ?? ''),
        ),
      ),
      GoRoute(
        path: '${Routes.together}/:uid/roulette',
        pageBuilder: (c, s) => gamePage(
          key: s.pageKey,
          child: RouletteScreen(uid: s.pathParameters['uid'] ?? ''),
        ),
      ),
      for (final solo in soloRoutes)
        GoRoute(
          path: '${Routes.together}/:uid/solo/${solo.path}',
          pageBuilder: (c, s) => gamePage(
            key: s.pageKey,
            child: solo.build(s.pathParameters['uid'] ?? ''),
          ),
        ),
      GoRoute(
        path: '${Routes.together}/:uid/photos',
        pageBuilder: (c, s) => hussPage(
          key: s.pageKey,
          child: PhotoWallScreen(uid: s.pathParameters['uid'] ?? ''),
        ),
      ),
      GoRoute(
        path: '${Routes.together}/:uid/strips',
        pageBuilder: (c, s) => hussPage(
          key: s.pageKey,
          child: PhotoStripsScreen(uid: s.pathParameters['uid'] ?? ''),
        ),
      ),
      GoRoute(
        path: '${Routes.together}/:uid/dates',
        pageBuilder: (c, s) => hussPage(
          key: s.pageKey,
          child: DateCalendarScreen(uid: s.pathParameters['uid'] ?? ''),
        ),
      ),
      GoRoute(
        path: '${Routes.together}/:uid/dates/:day',
        pageBuilder: (c, s) => hussPage(
          key: s.pageKey,
          child: DateDetailScreen(
            uid: s.pathParameters['uid'] ?? '',
            day: s.pathParameters['day'] ?? '',
            idea: s.uri.queryParameters['idea'],
          ),
        ),
      ),
      GoRoute(
        path: '${Routes.received}/:from',
        pageBuilder: (c, s) => hussPage(
          key: s.pageKey,
          child: HussReceivedScreen(fromUid: s.pathParameters['from'] ?? ''),
        ),
      ),
      StatefulShellRoute(
        builder: (context, state, shell) => AppShell(shell: shell),
        navigatorContainerBuilder: (context, shell, children) => FadingBranches(
          currentIndex: shell.currentIndex,
          children: children,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) =>
                    HomeScreen(initialTo: state.uri.queryParameters['to']),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.connections,
                builder: (context, state) => const ConnectionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.activity,
                builder: (context, state) => const ActivityScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
