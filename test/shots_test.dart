// Renders the real screens with fake data to PNGs in test/goldens/shots, so the
// design can be reviewed by eye. Run with --update-goldens.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Size, SizedBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:huss/app/firebase_bootstrap.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/audio/background_music.dart';
import 'package:huss/core/settings/app_settings.dart';
import 'package:huss/core/theme/theme_controller.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/features/together/together_providers.dart';
import 'package:huss/main.dart';
import 'package:material_ui/material_ui.dart'
    show Scaffold, Scrollable, ThemeMode;

import 'fakes/fakes.dart';

/// These render PNGs for design review. Run with SHOTS=1.
final _skip = Platform.environment['SHOTS'] == null;

Future<void> _fonts() async {
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.view(
          Uint8List.fromList(
            File(
              r'C:/src/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
            ).readAsBytesSync(),
          ).buffer,
        ),
      ),
    );
  await icons.load();
  for (final f in {
    'Jakarta': 'assets/fonts/PlusJakartaSans.ttf',
    'Bricolage': 'assets/fonts/Bricolage.ttf',
  }.entries) {
    final l = FontLoader(f.key)
      ..addFont(
        Future.value(
          ByteData.view(
            Uint8List.fromList(File(f.value).readAsBytesSync()).buffer,
          ),
        ),
      );
    await l.load();
  }
}

const _me = UserProfile(
  uid: 'u1',
  username: 'mello',
  displayName: 'Mello',
  hussCode: '482917',
  status: 'Making noise',
  avatar: AvatarConfig(
    skin: 2,
    hair: 0,
    hairColor: 1,
    shirt: 0,
    top: 1,
    body: 0,
    face: 1,
    accessory: 3,
  ),
);
const _people = [
  UserProfile(
    uid: 'u2',
    username: 'bobby',
    displayName: 'Bobby',
    hussCode: '222222',
    status: 'Can we fix it?',
    avatar: AvatarConfig(
      skin: 4,
      hair: 8,
      hairColor: 6,
      shirt: 2,
      top: 2,
      body: 0,
      face: 2,
      accessory: 2,
      shoes: 1,
    ),
  ),
  UserProfile(
    uid: 'u3',
    username: 'luna.k',
    displayName: 'Luna',
    hussCode: '333333',
    status: 'Coffee first',
    avatar: AvatarConfig(
      skin: 1,
      hair: 5,
      hairColor: 3,
      shirt: 10,
      top: 5,
      body: 1,
      face: 5,
      accessory: 7,
      shoes: 3,
    ),
  ),
  UserProfile(
    uid: 'u4',
    username: 'kai',
    displayName: 'Kai',
    hussCode: '444444',
    avatar: AvatarConfig(
      skin: 6,
      hair: 7,
      hairColor: 1,
      shirt: 8,
      top: 3,
      bottom: 1,
      body: 2,
      face: 3,
      accessory: 5,
    ),
  ),
  UserProfile(
    uid: 'u5',
    username: 'rae',
    displayName: 'Rae',
    hussCode: '555555',
    avatar: AvatarConfig(
      skin: 3,
      hair: 2,
      hairColor: 7,
      shirt: 4,
      top: 0,
      bottom: 2,
      body: 1,
      face: 0,
      accessory: 4,
    ),
  ),
];

Future<void> _settle(WidgetTester t, [int n = 8]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUpAll(() => BackgroundMusic.instance.disabledForTests = true);
  // The splash plays a sound; there is no audio plugin in tests.
  setUp(() {
    for (final n in [
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers.global/events',
    ]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(n), (_) async => null);
    }
  });
  _more();

  for (final dark in [true, false]) {
    testWidgets('screens ${dark ? 'dark' : 'light'}', skip: _skip, (
      tester,
    ) async {
      await _fonts();
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final auth = FakeAuthRepository(
        signedIn: const AuthUser(
          uid: 'u1',
          email: 'm@x.co',
          emailVerified: true,
        ),
      );
      final profiles = FakeProfileRepository(existing: [_me, ..._people]);
      final conns = FakeConnectionRepository(profiles);
      for (final p in _people.take(3)) {
        await conns.sendRequest(myUid: p.uid, target: _me);
        await conns.accept(
          myUid: 'u1',
          connectionId: connectionPair('u1', p.uid),
        );
      }
      await conns.sendRequest(myUid: 'u5', target: _me);
      final huss = FakeHussRepository(profiles, conns);
      await huss.send(myUid: 'u2', toUid: 'u1', key: 'a');
      await huss.send(myUid: 'u1', toUid: 'u2', key: 'b');
      await huss.send(myUid: 'u3', toUid: 'u1', key: 'c');
      final session = SessionController(auth: auth, profiles: profiles);
      addTearDown(session.dispose);
      final theme = ThemeController()
        ..mode = dark ? ThemeMode.dark : ThemeMode.light;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            firebaseStatusProvider.overrideWithValue(FirebaseStatus.ready),
            authRepositoryProvider.overrideWithValue(auth),
            profileRepositoryProvider.overrideWithValue(profiles),
            connectionRepositoryProvider.overrideWithValue(conns),
            hussRepositoryProvider.overrideWithValue(huss),
            spaceRepositoryProvider.overrideWithValue(FakeSpaceRepository()),
            sessionProvider.overrideWithValue(session),
            appSettingsProvider.overrideWithValue(AppSettings()),
            themeControllerProvider.overrideWithValue(theme),
          ],
          child: const HussApp(),
        ),
      );
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      tester.takeException();
      const routes = [
        '/home',
        '/connections',
        '/activity',
        '/settings',
        '/account/edit-profile',
        '/account/notifications',
        '/account/privacy',
        '/account/about',
        '/account/blocked',
        '/account/my-qr',
        '/person/u2',
        '/received/u2',
        '/together/u2',
      ];
      for (final r in routes) {
        GoRouter.of(tester.element(find.byType(Scaffold).first)).go(r);
        await _settle(tester);
        tester.takeException();
        await expectLater(
          find.byType(HussApp),
          matchesGoldenFile(
            'goldens/shots/${dark ? 'd' : 'l'}${r.replaceAll('/', '_')}.png',
          ),
        );
      }
      if (dark) {
        tester.view.physicalSize = const Size(844 * 2, 390 * 2);
        for (final r in ['/home', '/connections']) {
          GoRouter.of(tester.element(find.byType(Scaffold).first)).go(r);
          await _settle(tester);
          tester.takeException();
          await expectLater(
            find.byType(HussApp),
            matchesGoldenFile(
              'goldens/shots/wide${r.replaceAll('/', '_')}.png',
            ),
          );
        }
        tester.view.physicalSize = const Size(390 * 2, 844 * 2);
        GoRouter.of(tester.element(find.byType(Scaffold).first))
            .go('/settings');
        await _settle(tester);
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -3000),
        );
        await _settle(tester, 3);
        tester.takeException();
        await expectLater(
          find.byType(HussApp),
          matchesGoldenFile('goldens/shots/settings_bottom.png'),
        );
        GoRouter.of(tester.element(find.byType(Scaffold).first))
            .go('/account/edit-profile');
        await _settle(tester);
        for (final tab in ['Hair', 'Top', 'Bottom', 'Extras']) {
          final f = find.text(tab);
          await tester.ensureVisible(f);
          await tester.pump();
          await tester.tap(f);
          await _settle(tester, 3);
          tester.takeException();
          await expectLater(
            find.byType(HussApp),
            matchesGoldenFile('goldens/shots/builder_${tab.toLowerCase()}.png'),
          );
        }
      }
    });
  }
}

void _more() {
  testWidgets('signed out and setup', skip: _skip, (tester) async {
    await _fonts();
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    Future<void> run(
      AuthUser? user,
      List<String> routes,
      String tag, {
      bool dark = true,
    }) async {
      final auth = FakeAuthRepository(signedIn: user);
      final profiles = FakeProfileRepository();
      final conns = FakeConnectionRepository(profiles);
      final session = SessionController(auth: auth, profiles: profiles);
      final theme = ThemeController()
        ..mode = dark ? ThemeMode.dark : ThemeMode.light;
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
            themeControllerProvider.overrideWithValue(theme),
          ],
          child: const HussApp(),
        ),
      );
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      tester.takeException();
      for (final r in routes) {
        GoRouter.of(tester.element(find.byType(Scaffold).first)).go(r);
        await _settle(tester);
        tester.takeException();
        await expectLater(
          find.byType(HussApp),
          matchesGoldenFile('goldens/shots/$tag${r.replaceAll('/', '_')}.png'),
        );
      }
      await tester.pumpWidget(const SizedBox());
      tester.takeException(); // the splash sound has no player to stop
      session.dispose();
    }

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final auth0 = FakeAuthRepository(signedIn: null);
    final p0 = FakeProfileRepository();
    final c0 = FakeConnectionRepository(p0);
    final s0 = SessionController(auth: auth0, profiles: p0);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          firebaseStatusProvider.overrideWithValue(FirebaseStatus.ready),
          authRepositoryProvider.overrideWithValue(auth0),
          profileRepositoryProvider.overrideWithValue(p0),
          connectionRepositoryProvider.overrideWithValue(c0),
          hussRepositoryProvider.overrideWithValue(FakeHussRepository(p0, c0)),
          sessionProvider.overrideWithValue(s0),
          appSettingsProvider.overrideWithValue(AppSettings()),
          themeControllerProvider.overrideWithValue(
            ThemeController()..mode = ThemeMode.dark,
          ),
        ],
        child: const HussApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    tester.takeException();
    await expectLater(
      find.byType(HussApp),
      matchesGoldenFile('goldens/shots/splash.png'),
    );
    await tester.pumpWidget(const SizedBox());
    tester.takeException();
    s0.dispose();
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await run(null, const ['/welcome', '/sign-in', '/register'], 'out_d');
    await run(null, const ['/welcome'], 'out_l', dark: false);
    await run(
      const AuthUser(uid: 'u9', email: 'n@x.co', emailVerified: true),
      const ['/profile-setup'],
      'setup_d',
    );
  });
}

String connectionPair(String a, String b) =>
    a.compareTo(b) < 0 ? '${a}_$b' : '${b}_$a';
