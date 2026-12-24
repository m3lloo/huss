import 'package:flutter/widgets.dart' show SizedBox, Size;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:huss/app/firebase_bootstrap.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/audio/background_music.dart';
import 'package:huss/core/settings/app_settings.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/couple_games.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/features/together/together_providers.dart';
import 'package:huss/main.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import 'fakes/fakes.dart';

const _me = UserProfile(
  uid: 'u1',
  username: 'a_rather_long_username',
  displayName: 'Someone With A Really Long Display Name',
  hussCode: '482917',
  status: 'A fairly long status line that should wrap or truncate nicely',
);
const _bob = UserProfile(
  uid: 'u2',
  username: 'bobby_the_builder_2000',
  displayName: 'Bobby The Builder Of Things',
  hussCode: '222222',
  status: 'Can we fix it? Yes we can!',
);

/// Screen sizes and text scales people really use.
const _configs = <({String name, Size size, double text})>[
  (name: 'small phone', size: Size(320, 568), text: 1.0),
  (name: 'small phone, large text', size: Size(320, 568), text: 1.6),
  (name: 'phone, large text', size: Size(393, 851), text: 1.6),
  (name: 'phone landscape', size: Size(851, 393), text: 1.0),
  (name: 'phone landscape, large text', size: Size(740, 360), text: 1.3),
  (name: 'tablet', size: Size(1024, 768), text: 1.0),
  (name: 'narrow foldable', size: Size(280, 653), text: 1.0),
  (name: 'tablet portrait', size: Size(768, 1024), text: 1.0),
  (name: 'large tablet, large text', size: Size(1280, 800), text: 1.3),
  (name: 'short landscape phone', size: Size(640, 320), text: 1.0),
];

const _signedInRoutes = [
  '/home',
  '/connections',
  '/activity',
  '/settings',
  '/account/edit-profile',
  '/account/notifications',
  '/account/privacy',
  '/account/blocked',
  '/account/about',
  '/account/legal/terms',
  '/account/legal/privacy',
  '/account/my-qr',
  '/person/u2',
  '/received/u2',
  '/together/u2',
  '/together/u2/home',
  '/together/u2/sync',
  '/together/u2/ttt',
  '/together/u2/memory',
  '/together/u2/doodle',
  '/together/u2/quiz',
  '/together/u2/roulette',
  '/together/u2/strips',
  '/together/u2/dates',
  '/together/u2/dates/__today__',
];

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUpAll(() => BackgroundMusic.instance.disabledForTests = true);

  for (final c in _configs) {
    testWidgets('signed-in screens fit: ${c.name}', (tester) async {
      tester.view.physicalSize = c.size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = c.text;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final auth = FakeAuthRepository(
        signedIn: const AuthUser(
          uid: 'u1',
          email: 'm@x.co',
          emailVerified: false,
        ),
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
            spaceRepositoryProvider.overrideWithValue(
              FakeSpaceRepository()
                ..live['ttt'] = LiveDoc(
                  v: 1,
                  data: TttState.fresh('u1', 'u2').play(4, 'u1').encode(),
                )
                ..live['memory'] = LiveDoc(
                  v: 1,
                  data: MemoryState.fresh('u1').encode(),
                )
                ..live['quiz'] = LiveDoc(
                  v: 1,
                  data: QuizState.fresh().answer('u2', 0, 'u1').encode(),
                )
                ..live['doodle'] = LiveDoc(
                  v: 1,
                  data: const DoodleState([
                    Stroke(
                      color: 1,
                      width: 6,
                      by: 'u2',
                      points: [10, 10, 500, 600, 900, 100],
                    ),
                  ]).encode(),
                ),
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

      final problems = <String>[];
      for (final route in _signedInRoutes) {
        final ctx = tester.element(find.byType(Scaffold).first);
        GoRouter.of(ctx)
            .go(route.replaceAll('__today__', DatePlan.dayKey(DateTime.now())));
        await _settle(tester);
        final e = tester.takeException();
        if (e != null) {
          final where =
              RegExp(r'lib/[a-z_/]+\.dart:\d+')
                  .firstMatch(e.toString())
                  ?.group(0) ??
              '';
          problems.add('$route: ${e.toString().split('\n').first} $where');
        }
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }

  for (final c in _configs) {
    testWidgets('signed-out and setup screens fit: ${c.name}', (tester) async {
      tester.view.physicalSize = c.size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = c.text;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      Future<List<String>> visit(AuthUser? user, List<String> routes) async {
        final auth = FakeAuthRepository(signedIn: user);
        final profiles = FakeProfileRepository();
        final conns = FakeConnectionRepository(profiles);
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
        final problems = <String>[];
        // The splash itself.
        for (var i = 0; i < 3; i++) {
          await tester.pump(const Duration(milliseconds: 500));
          final e = tester.takeException();
          if (e != null) {
            problems.add('splash: ${e.toString().split('\n').first}');
          }
        }
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(seconds: 1));
        }
        for (final route in routes) {
          final ctx = tester.element(find.byType(Scaffold).first);
          GoRouter.of(
            ctx,
          ).go(route.replaceAll('__today__', DatePlan.dayKey(DateTime.now())));
          await _settle(tester);
          final e = tester.takeException();
          if (e != null) {
            final where =
                RegExp(r'lib/[a-z_/]+\.dart:\d+')
                    .firstMatch(e.toString())
                    ?.group(0) ??
                '';
            problems.add('$route: ${e.toString().split('\n').first} $where');
          }
        }
        await tester.pumpWidget(const SizedBox());
        return problems;
      }

      final out = await visit(null, [
        '/welcome',
        '/sign-in',
        '/register',
        '/forgot-password',
      ]);
      final setup = await visit(
        const AuthUser(uid: 'u9', email: 'n@x.co', emailVerified: true),
        ['/profile-setup'],
      );
      expect(
        [...out, ...setup],
        isEmpty,
        reason: [...out, ...setup].join('\n'),
      );
    });
  }
}
