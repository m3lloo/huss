import 'package:huss/features/onboarding/splash_stage.dart';
import 'package:material_ui/material_ui.dart' show Scrollable, TextFormField;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:huss/app/firebase_bootstrap.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/audio/background_music.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/main.dart';

import 'fakes/fakes.dart';

const _me = UserProfile(
  uid: 'u1',
  username: 'mello',
  displayName: 'Mello',
  hussCode: '482917',
);

/// Builds the app over fakes. [signedIn] simulates a restored session.
Future<({FakeAuthRepository auth, FakeProfileRepository profiles})> _openApp(
  WidgetTester tester, {
  bool signedIn = false,
  bool hasProfile = false,
}) async {
  final auth = FakeAuthRepository(
    signedIn: signedIn
        ? const AuthUser(uid: 'u1', email: 'm@x.co', emailVerified: true)
        : null,
  );
  final profiles = FakeProfileRepository(
    existing: hasProfile ? [_me] : const [],
  );
  final connections = FakeConnectionRepository(profiles);
  final session = SessionController(auth: auth, profiles: profiles);
  addTearDown(session.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        firebaseStatusProvider.overrideWithValue(FirebaseStatus.ready),
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profiles),
        connectionRepositoryProvider.overrideWithValue(connections),
        hussRepositoryProvider.overrideWithValue(
          FakeHussRepository(profiles, connections),
        ),
        sessionProvider.overrideWithValue(session),
      ],
      child: const HussApp(),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  return (auth: auth, profiles: profiles);
}

/// Steps through the splash, its hold and the fade-out. The idle character
/// animates forever, so time is stepped rather than settled.
Future<void> _pastSplash(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

Future<void> _tick(WidgetTester tester, [int seconds = 1]) async {
  for (var i = 0; i < seconds; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

void main() {
  setUpAll(() => BackgroundMusic.instance.disabledForTests = true);

  testWidgets(
    'splash plays, then signed-out users land on the welcome screen',
    (tester) async {
      await _openApp(tester);
      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.byType(SplashStage), findsOneWidget);

      await _pastSplash(tester);
      expect(find.text('Get started'), findsOneWidget);
      expect(find.text('I already have an account'), findsOneWidget);
    },
  );

  testWidgets(
    'a returning user skips the welcome screen and lands in the app',
    (tester) async {
      await _openApp(tester, signedIn: true, hasProfile: true);
      await _pastSplash(tester);

      expect(find.text('Get started'), findsNothing);
      expect(find.text('Nobody to HUSS yet'), findsOneWidget);
      expect(find.textContaining('Mello'), findsWidgets);
    },
  );

  testWidgets('app shell shows four tabs, the HUSS code and signs out', (
    tester,
  ) async {
    await _openApp(tester, signedIn: true, hasProfile: true);
    await _pastSplash(tester);

    final semantics = tester.ensureSemantics();
    for (final label in ['Home', 'People', 'Activity', 'Settings']) {
      expect(find.bySemanticsLabel(label), findsWidgets, reason: 'tab $label');
    }

    await tester.tap(find.bySemanticsLabel('Activity').last);
    await _tick(tester);
    await _tick(tester);
    expect(find.text('Nothing yet'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('People').last);
    await _tick(tester, 2);
    await tester.tap(find.text('Add someone'));
    await _tick(tester, 2);
    expect(find.text('Enter their HUSS code'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Settings').last);
    await _tick(tester, 2);
    semantics.dispose();
    expect(find.text('482 917'), findsOneWidget);
    expect(find.text('@mello'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Background music'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.scrollUntilVisible(
      find.text('Sign out'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await tester.pump();
    await tester.tap(find.text('Sign out'));
    await _tick(tester);
    await tester.tap(find.text('Sign out').last);
    await _tick(tester, 2);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets(
    'new user: register, build a character, pick a username, reach home',
    (tester) async {
      final repos = await _openApp(tester);
      await _pastSplash(tester);

      await tester.ensureVisible(find.text('Get started'));
      await tester.pump();
      await tester.tap(find.text('Get started'));
      await _tick(tester, 3);
      expect(find.text('Join HUSS'), findsOneWidget);

      // Validation blocks an empty form.
      await tester.tap(find.text('Create account'));
      await _tick(tester);
      expect(find.text('Enter your email'), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'new@user.co');
      await tester.enterText(fields.at(1), 'abc12345');
      await tester.enterText(fields.at(2), 'abc12345');
      await tester.tap(find.text('Create account'));
      await _tick(tester, 2);

      // No profile yet, so the router sends them to setup.
      expect(find.text('First, who are you?'), findsOneWidget);
      expect(repos.auth.verificationsSent, 1);
      await tester.tap(find.text('Girl'));
      await _tick(tester);
      await tester.tap(find.text('Continue'));
      await _tick(tester);
      expect(find.text('Make your character'), findsOneWidget);
      await tester.tap(find.text('Looks good'));
      await _tick(tester);

      final setup = find.byType(TextFormField);
      await tester.enterText(setup.at(0), 'Newbie');
      await tester.enterText(setup.at(1), 'NewbieOne');
      await _tick(tester); // lets the availability check finish
      await tester.tap(find.text("Let's go"));
      await _tick(tester, 2);

      expect(find.text('Nobody to HUSS yet'), findsOneWidget);
      expect(await repos.profiles.isUsernameAvailable('newbieone'), isFalse);
    },
  );

  testWidgets('wrong password shows a friendly error and stays on sign in', (
    tester,
  ) async {
    await _openApp(tester);
    await _pastSplash(tester);

    await tester.ensureVisible(find.text('I already have an account'));
    await tester.pump();
    await tester.tap(find.text('I already have an account'));
    await _tick(tester, 3);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'who@x.co');
    await tester.enterText(fields.at(1), 'wrongpass1');
    await tester.tap(find.text('Sign in'));
    await _tick(tester);

    expect(find.text('Email or password is incorrect.'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
