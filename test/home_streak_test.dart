import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:huss/app/firebase_bootstrap.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/audio/background_music.dart';
import 'package:huss/core/settings/app_settings.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/main.dart';
import 'package:material_ui/material_ui.dart' show FilledButton, Scaffold, Size;

import 'fakes/fake_streak.dart';
import 'fakes/fakes.dart';

const _me = UserProfile(
  uid: 'u1',
  username: 'mello',
  displayName: 'Mello',
  hussCode: '482917',
);
const _bob = UserProfile(
  uid: 'u2',
  username: 'bobby',
  displayName: 'Bobby',
  hussCode: '222222',
);

Future<void> _openHome(
  WidgetTester tester, {
  required List<int> daysAgo,
  Map<String, Set<int>>? restored,
  Size size = const Size(800, 2400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = FakeAuthRepository(
    signedIn: const AuthUser(uid: 'u1', email: 'm@x.co', emailVerified: true),
  );
  final profiles = FakeProfileRepository(existing: [_me, _bob]);
  final conns = FakeConnectionRepository(profiles);
  await conns.sendRequest(myUid: 'u2', target: _me);
  await conns.accept(myUid: 'u1', connectionId: 'u1_u2');
  var now = DateTime.now();
  final huss = FakeHussRepository(profiles, conns, clock: () => now);
  final noon = DateTime.now().toUtc();
  for (final d in daysAgo) {
    now = DateTime.utc(
      noon.year,
      noon.month,
      noon.day,
      12 + 0,
    ).subtract(Duration(days: d));
    await huss.send(myUid: 'u1', toUid: 'u2', key: 'a$d');
    await huss.send(myUid: 'u2', toUid: 'u1', key: 'b$d');
  }
  now = DateTime.now();
  final session = SessionController(auth: auth, profiles: profiles);
  addTearDown(session.dispose);
  final streaks = FakeStreakRepository(restored);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        firebaseStatusProvider.overrideWithValue(FirebaseStatus.ready),
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profiles),
        connectionRepositoryProvider.overrideWithValue(conns),
        hussRepositoryProvider.overrideWithValue(huss),
        streakRepositoryProvider.overrideWithValue(streaks),
        sessionProvider.overrideWithValue(session),
        appSettingsProvider.overrideWithValue(AppSettings()),
      ],
      child: const HussApp(),
    ),
  );
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/home');
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  setUpAll(() => BackgroundMusic.instance.disabledForTests = true);

  testWidgets('a missed day offers a restore, and restoring revives it', (
    tester,
  ) async {
    await _openHome(tester, daysAgo: [4, 3, 2]);
    expect(find.text('Your 3 day streak ended'), findsOneWidget);
    expect(find.text('3 of 3 restores left'), findsOneWidget);
    await tester.tap(find.text('Restore streak'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(find.text('Your 3 day streak ended'), findsNothing);
    expect(find.text('Streak restored. Keep it going today!'), findsOneWidget);
  });

  testWidgets('Let it go keeps the streak ended and asks only once', (
    tester,
  ) async {
    await _openHome(tester, daysAgo: [4, 3, 2]);
    await tester.tap(find.text('Let it go'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(find.text('Your 3 day streak ended'), findsNothing);
    expect(
      find.textContaining('The streak ended after a missed day'),
      findsOneWidget,
    );
  });

  testWidgets('with every restore used the dialog says it cannot restore', (
    tester,
  ) async {
    await _openHome(
      tester,
      daysAgo: [4, 3, 2],
      restored: {
        'u1_u2': {1, 2, 3},
      },
    );
    expect(find.text('0 of 3 restores left'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('a live streak shows no dialog and nudges to HUSS today', (
    tester,
  ) async {
    await _openHome(tester, daysAgo: [3, 2, 1]);
    expect(find.text('Your 3 day streak ended'), findsNothing);
    expect(
      find.text('Both of you HUSS today to keep it going.'),
      findsOneWidget,
    );
  });

  for (final size in const [
    Size(360, 640),
    Size(320, 520),
    Size(844, 390),
    Size(1024, 768),
  ]) {
    testWidgets('home fits at ${size.width.toInt()}x${size.height.toInt()}', (
      tester,
    ) async {
      await _openHome(tester, daysAgo: [3, 2, 1], size: size);
      expect(tester.takeException(), isNull);
      expect(find.text('day streak'), findsWidgets);
    });
  }
}
