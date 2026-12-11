import 'package:flutter/widgets.dart' show Size;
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
import 'package:material_ui/material_ui.dart' show Scaffold;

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

const _routes = [
  '/home',
  '/connections',
  '/activity',
  '/settings',
  '/account/edit-profile',
  '/account/notifications',
  '/account/privacy',
  '/account/about',
  '/person/u2',
];

void main() {
  setUpAll(() => BackgroundMusic.instance.disabledForTests = true);

  testWidgets('main screens meet tap-target size and labelling guidelines', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    tester.view.physicalSize = const Size(393, 851);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final auth = FakeAuthRepository(
      signedIn: const AuthUser(uid: 'u1', email: 'm@x.co', emailVerified: true),
    );
    final profiles = FakeProfileRepository(existing: [_me, _bob]);
    final conns = FakeConnectionRepository(profiles);
    await conns.sendRequest(myUid: 'u2', target: _me);
    await conns.accept(myUid: 'u1', connectionId: 'u1_u2');
    final huss = FakeHussRepository(profiles, conns);
    await huss.send(myUid: 'u2', toUid: 'u1', key: 'k1');
    final session = SessionController(auth: auth, profiles: profiles);
    addTearDown(session.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          firebaseStatusProvider.overrideWithValue(FirebaseStatus.ready),
          authRepositoryProvider.overrideWithValue(auth),
          profileRepositoryProvider.overrideWithValue(profiles),
          connectionRepositoryProvider.overrideWithValue(conns),
          hussRepositoryProvider.overrideWithValue(huss),
          sessionProvider.overrideWithValue(session),
          appSettingsProvider.overrideWithValue(AppSettings()),
        ],
        child: const HussApp(),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    for (final route in _routes) {
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      await expectLater(
        tester,
        meetsGuideline(androidTapTargetGuideline),
        reason: route,
      );
      await expectLater(
        tester,
        meetsGuideline(labeledTapTargetGuideline),
        reason: route,
      );
    }
    semantics.dispose();
  });
}
