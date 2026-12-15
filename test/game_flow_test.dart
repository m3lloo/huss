import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:huss/app/firebase_bootstrap.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/audio/background_music.dart';
import 'package:huss/core/settings/app_settings.dart';
import 'package:huss/domain/couple_games.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/features/together/together_providers.dart';
import 'package:huss/main.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import 'fakes/fakes.dart';

const _me = UserProfile(
  uid: 'u1',
  username: 'me_x',
  displayName: 'Me',
  hussCode: '111111',
);
const _bob = UserProfile(
  uid: 'u2',
  username: 'bob_x',
  displayName: 'Bob',
  hussCode: '222222',
);

/// Opens a game on an empty shared document and returns the fake store.
Future<FakeSpaceRepository> _open(WidgetTester tester, String route) async {
  tester.view.physicalSize = const Size(600, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = FakeAuthRepository(
    signedIn: const AuthUser(uid: 'u1', email: 'm@x.co', emailVerified: false),
  );
  final profiles = FakeProfileRepository(existing: [_me, _bob]);
  final conns = FakeConnectionRepository(profiles);
  await conns.sendRequest(myUid: 'u2', target: _me);
  await conns.accept(myUid: 'u1', connectionId: 'u1_u2');
  final session = SessionController(auth: auth, profiles: profiles);
  addTearDown(session.dispose);
  final space = FakeSpaceRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        firebaseStatusProvider.overrideWithValue(FirebaseStatus.ready),
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profiles),
        connectionRepositoryProvider.overrideWithValue(conns),
        hussRepositoryProvider.overrideWithValue(
          FakeHussRepository(profiles, conns),
        ),
        spaceRepositoryProvider.overrideWithValue(space),
        sessionProvider.overrideWithValue(session),
        appSettingsProvider.overrideWithValue(AppSettings()),
      ],
      child: const HussApp(),
    ),
  );
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
  return space;
}

void main() {
  setUpAll(() => BackgroundMusic.instance.disabledForTests = true);

  testWidgets('Hearts & Stars: opens, lets you play a heart', (tester) async {
    final space = await _open(tester, '/together/u2/ttt');
    expect(tester.takeException(), isNull);
    expect(
      space.live['ttt'],
      isNotNull,
      reason: 'the game should create itself',
    );
    await tester.tap(find.bySemanticsLabel('Empty square').at(4));
    await tester.pump(const Duration(milliseconds: 500));
    final s = TttState.decode(space.live['ttt']!.data)!;
    expect(s.board[4], 'X');
    expect(s.turn, 'u2');
  });

  testWidgets('Memory Match: opens, flips a card', (tester) async {
    final space = await _open(tester, '/together/u2/memory');
    expect(tester.takeException(), isNull);
    expect(space.live['memory'], isNotNull);
    await tester.tap(find.bySemanticsLabel('Face down card').first);
    await tester.pump(const Duration(milliseconds: 500));
    final s = MemoryState.decode(space.live['memory']!.data)!;
    expect(s.flips, 1);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Match Me: opens, answers a question', (tester) async {
    final space = await _open(tester, '/together/u2/quiz');
    expect(tester.takeException(), isNull);
    expect(space.live['quiz'], isNotNull);
    final s0 = QuizState.decode(space.live['quiz']!.data)!;
    await tester.tap(find.text(s0.question.options[1]));
    await tester.pump(const Duration(milliseconds: 500));
    final s = QuizState.decode(space.live['quiz']!.data)!;
    expect(s.answers['u1'], 1);
  });
}
