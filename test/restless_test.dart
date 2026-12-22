import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:huss/app/firebase_bootstrap.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/audio/background_music.dart';
import 'package:huss/core/settings/app_settings.dart';
import 'package:huss/core/theme/theme_controller.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/features/together/together_providers.dart';
import 'package:huss/main.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/fakes.dart';

/// Someone impatient: everything is tapped before the last animation is done,
/// on a phone with navigation buttons, with several friends and some history.
UserProfile _person(int i, String name) => UserProfile(
  uid: 'u$i',
  username: name.toLowerCase(),
  displayName: name,
  hussCode: '$i$i$i$i$i$i',
);

final _me = _person(1, 'Mello');
final _friends = [
  _person(2, 'Bobby'),
  _person(3, 'Cara'),
  _person(4, 'Dan'),
  _person(5, 'Eve'),
];

late ThemeController _theme;

Future<void> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(384, 832);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 36, bottom: 48);
  tester.view.viewPadding = const FakeViewPadding(top: 36, bottom: 48);
  addTearDown(tester.view.reset);
  final auth = FakeAuthRepository(
    signedIn: const AuthUser(uid: 'u1', email: 'm@x.co', emailVerified: true),
  );
  final profiles = FakeProfileRepository(existing: [_me, ..._friends]);
  final conns = FakeConnectionRepository(profiles);
  final huss = FakeHussRepository(profiles, conns);
  for (final f in _friends) {
    await conns.sendRequest(myUid: f.uid, target: _me);
    await conns.accept(myUid: 'u1', connectionId: 'u1_${f.uid}');
  }
  // A streak with one person and none with the others.
  await huss.send(myUid: 'u2', toUid: 'u1', key: 'a');
  await huss.send(myUid: 'u1', toUid: 'u2', key: 'b');
  await huss.send(myUid: 'u3', toUid: 'u1', key: 'c');
  final session = SessionController(auth: auth, profiles: profiles);
  addTearDown(session.dispose);
  _theme = ThemeController()..mode = ThemeMode.dark;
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
        themeControllerProvider.overrideWithValue(_theme),
      ],
      child: const HussApp(),
    ),
  );
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

/// Lets [n] frames pass and fails on the first error, saying what led to it.
Future<void> _frames(WidgetTester tester, int n, String after) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.takeException(), isNull, reason: 'after $after, frame $i');
  }
}

GoRouter _router(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first));

void main() {
  setUpAll(() => BackgroundMusic.instance.disabledForTests = true);

  testWidgets('switching friends fast, turning the phone, changing colours', (
    tester,
  ) async {
    await _open(tester);
    const names = ['Cara', 'Bobby', 'Dan', 'Bobby', 'Cara', 'Bobby'];
    for (final gap in [1, 3, 7, 12]) {
      for (final (i, name) in names.indexed) {
        await tester.tap(find.text(name).last);
        await _frames(tester, gap, 'choosing $name');
        if (i == 2) {
          _theme.setAccent(gap % 8);
          await _frames(tester, 2, 'a new colour');
        }
      }
      tester.view.physicalSize = const Size(832, 384);
      await _frames(tester, 3, 'turning sideways');
      tester.view.physicalSize = const Size(384, 832);
      await _frames(tester, 3, 'turning back');
    }
    await _frames(tester, 40, 'settling');
  });

  testWidgets('jumping between tabs and filters before they finish', (
    tester,
  ) async {
    await _open(tester);
    for (final gap in [2, 6, 14]) {
      for (final tab in ['People', 'Home', 'Activity', 'People', 'Settings']) {
        await tester.tap(find.bySemanticsLabel(tab).last);
        await _frames(tester, gap, 'opening $tab');
      }
      await tester.tap(find.bySemanticsLabel('People').last);
      await _frames(tester, 30, 'opening People');
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.text(i.isEven ? 'Add someone' : 'My people'));
        await _frames(tester, gap, 'the People switch');
      }
    }
    await _frames(tester, 40, 'settling');
  });

  testWidgets('opening pages and leaving at once', (tester) async {
    await _open(tester);
    for (final page in [
      '/person/u2',
      '/received/u2',
      '/together/u2',
      '/together/u2/dates',
      '/together/u2/photos',
      '/together/u2/home',
      '/account/edit-profile',
      '/account/notifications',
    ]) {
      for (final stay in [3, 30]) {
        unawaited(_router(tester).push(page));
        await _frames(tester, stay, 'opening $page');
        _router(tester).pop();
        await _frames(tester, stay, 'leaving $page');
      }
    }
    await _frames(tester, 40, 'settling');
  });

  testWidgets('the last line of Settings ends above the tab bar', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(find.bySemanticsLabel('Settings').last);
    await _frames(tester, 30, 'opening Settings');
    for (var i = 0; i < 4; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -900));
      await _frames(tester, 40, 'scrolling Settings');
    }
    final last = tester.getBottomLeft(find.text('Connected to Firebase')).dy;
    final bar = tester.getTopLeft(find.bySemanticsLabel('Settings').last).dy;
    expect(last, lessThan(bar));
  });
}
