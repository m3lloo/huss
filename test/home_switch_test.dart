import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/app/firebase_bootstrap.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/audio/background_music.dart';
import 'package:huss/core/settings/app_settings.dart';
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
const _friends = [
  UserProfile(
    uid: 'u2',
    username: 'bobby',
    displayName: 'Bobby',
    hussCode: '222222',
  ),
  UserProfile(
    uid: 'u3',
    username: 'cara',
    displayName: 'Cara',
    hussCode: '333333',
  ),
];

void main() {
  setUpAll(() => BackgroundMusic.instance.disabledForTests = true);

  // The fade once ran on the bouncy curve, which goes past 1. That threw in
  // the middle of layout and left Home stuck, with an error on every frame.
  testWidgets('switching between friends on Home animates without errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(384, 832);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final auth = FakeAuthRepository(
      signedIn: const AuthUser(uid: 'u1', email: 'm@x.co', emailVerified: true),
    );
    final profiles = FakeProfileRepository(existing: [_me, ..._friends]);
    final conns = FakeConnectionRepository(profiles);
    for (final f in _friends) {
      await conns.sendRequest(myUid: f.uid, target: _me);
      await conns.accept(myUid: 'u1', connectionId: 'u1_${f.uid}');
    }
    final session = SessionController(auth: auth, profiles: profiles);
    addTearDown(session.dispose);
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
          sessionProvider.overrideWithValue(session),
          appSettingsProvider.overrideWithValue(AppSettings()),
        ],
        child: const HussApp(),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(seconds: 1));
    }

    // Slowly, then again before the last change has finished.
    for (final frames in [40, 6, 3, 40]) {
      for (final name in ['Cara', 'Bobby']) {
        await tester.tap(find.text(name).last);
        for (var i = 0; i < frames; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(tester.takeException(), isNull, reason: 'to $name, frame $i');
        }
      }
    }
    expect(
      find.bySemanticsLabel(RegExp('Send a HUSS to Bobby')),
      findsOneWidget,
    );
  });
}
