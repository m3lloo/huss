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
Future<FakeSpaceRepository> openRoute(WidgetTester tester, String route) async {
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

  testWidgets('Photo wall lists photos from your dates and opens one', (
    tester,
  ) async {
    await openRoute(tester, '/together/u2/photos');
    expect(tester.takeException(), isNull);
    expect(find.text('Photo wall'), findsOneWidget);
    expect(find.text('Add a photo of the day'), findsOneWidget);
    expect(find.bySemanticsLabel('Open photo'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Open photo'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
  });
}
