import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:huss/app/firebase_bootstrap.dart';
import 'package:huss/app/router.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/audio/background_music.dart';
import 'package:huss/core/notifications/push_service.dart';
import 'package:huss/core/settings/app_settings.dart';
import 'package:huss/core/theme/app_colors.dart';
import 'package:huss/core/theme/new_year.dart';
import 'package:huss/core/theme/theme_controller.dart';
import 'package:huss/core/update/update_checker.dart';
import 'package:huss/core/update/update_installer.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/features/connections/person_screen.dart';
import 'package:huss/features/home/home_screen.dart';
import 'package:huss/features/home/streak_restore_dialog.dart';
import 'package:huss/features/settings/about_screen.dart';
import 'package:huss/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes/fakes.dart';
import 'fakes/open_app.dart';

// Found around the app in the scan of 2026-12-31, and never again.

const _cara = UserProfile(
  uid: 'u3',
  username: 'cara',
  displayName: 'Cara',
  hussCode: '333333',
);

/// On a connection that takes its time: until [sent] is there.
class _SlowHuss extends FakeHussRepository {
  _SlowHuss(super.profiles, super.connections);

  final sent = Completer<void>();

  @override
  Future<void> send({
    required String myUid,
    required String toUid,
    required String key,
    String? note,
  }) => sent.future;
}

void _onChannel(String name, Future<Object?>? Function(MethodCall c) answer) {
  final channel = MethodChannel(name);
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(channel, answer);
  addTearDown(() => m.setMockMethodCallHandler(channel, null));
}

/// Home, with Bobby and Cara as friends.
Future<_SlowHuss> _home(WidgetTester tester, {ThemeController? theme}) async {
  tester.view.physicalSize = const Size(400, 860);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = FakeAuthRepository(
    signedIn: const AuthUser(uid: 'u1', email: 'm@x.co', emailVerified: true),
  );
  final profiles = FakeProfileRepository(existing: [mello, bobby, _cara]);
  final conns = FakeConnectionRepository(profiles);
  for (final uid in ['u2', 'u3']) {
    await conns.sendRequest(myUid: uid, target: mello);
    await conns.accept(myUid: 'u1', connectionId: 'u1_$uid');
  }
  final huss = _SlowHuss(profiles, conns);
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
        appSettingsProvider.overrideWithValue(
          AppSettings()..soundEnabled = false,
        ),
        if (theme != null) themeControllerProvider.overrideWithValue(theme),
      ],
      child: const HussApp(),
    ),
  );
  await wait(tester, 9);
  // The splash screen's sound has no player to talk to here.
  tester.takeException();
  return huss;
}

Future<void> _leaveAndComeBack(WidgetTester tester) async {
  for (final s in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
  await wait(tester, .5);
}

Finder _buttonFor(String name) =>
    find.bySemanticsLabel(RegExp('Send a HUSS to $name'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  setUp(fakePhone);

  group('an update', () {
    late Directory dir;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('huss_update');
      addTearDown(() => dir.deleteSync(recursive: true));
      _onChannel(
        'huss/updater',
        (c) async => c.method == 'updatesDir' ? dir.path : true,
      );
    });
    const info = UpdateInfo(
      version: '9.9.9',
      notes: '',
      apkUrl: 'https://example.com/huss.apk',
      pageUrl: '',
    );

    test('from a server that never answers gives up', () async {
      final outcome = await installUpdate(
        info,
        onProgress: (_) {},
        client: MockClient.streaming(
          (_, _) => Completer<http.StreamedResponse>().future,
        ),
        answerWithin: const Duration(milliseconds: 50),
      ).timeout(const Duration(seconds: 5));
      expect(outcome, UpdateOutcome.failed);
    });

    test('from one that does is handed to Android', () async {
      final seen = <double?>[];
      final outcome = await installUpdate(
        info,
        onProgress: seen.add,
        client: MockClient((_) async => http.Response('apk', 200)),
      );
      expect(outcome, UpdateOutcome.installerOpened);
      expect(seen.last, 1);
      expect(File('${dir.path}/huss-update.apk').readAsStringSync(), 'apk');
    });
  });

  test('who signs out before the phone was registered again leaves no '
      'notifications behind for the next person', () async {
    await PushService.instance.unregister();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('pushTokenStale'), isTrue);
  });

  testWidgets('HUSS starts with the person on the widget, not another one', (
    tester,
  ) async {
    _onChannel(
      'huss/widget',
      (c) async =>
          c.method == 'getTarget' ? {'uid': 'u3', 'name': 'Cara'} : null,
    );
    await _home(tester);
    expect(_buttonFor('Cara'), findsOneWidget);
  });

  testWidgets('or with the first one when that friend is gone', (tester) async {
    _onChannel(
      'huss/widget',
      (c) async =>
          c.method == 'getTarget' ? {'uid': 'u9', 'name': 'Dan'} : null,
    );
    final huss = await _home(tester);
    expect(_buttonFor('Bobby'), findsOneWidget);
    // And he is the one on the screen, so there is no need to name him.
    await tester.tap(_buttonFor('Bobby'));
    huss.sent.complete();
    await wait(tester, .5);
    expect(find.text('HUSS SENT! You just made some noise.'), findsOneWidget);
  });

  testWidgets('"Open HUSS to check" goes from the widget when you do', (
    tester,
  ) async {
    final named = <Object?>[];
    _onChannel('huss/widget', (c) async {
      if (c.method == 'getTarget') return {'uid': 'u2', 'name': 'Bobby'};
      if (c.method == 'setTarget') named.add((c.arguments as Map)['uid']);
      return null;
    });
    await _home(tester);
    BackgroundMusic.instance.disabledForTests = false;
    addTearDown(() => BackgroundMusic.instance.disabledForTests = true);
    await _leaveAndComeBack(tester);
    expect(named, isNotEmpty);
    named.clear();
    // The same person as before, but the widget wrote on itself meanwhile.
    await _leaveAndComeBack(tester);
    expect(named, ['u2']);
  });

  testWidgets(
    'a HUSS that took a while does not seem to be for somebody else',
    (tester) async {
      final huss = await _home(tester);
      await tester.tap(_buttonFor('Bobby'));
      await wait(tester, .3);
      await tester.tap(find.text('Cara').last);
      await wait(tester, .5);
      huss.sent.complete();
      await wait(tester, .5);
      expect(_buttonFor('Cara'), findsOneWidget);
      expect(
        find.text('To Bobby: HUSS SENT! You just made some noise.'),
        findsOneWidget,
      );
      // Back at Bobby it is over, and his next one is not ready yet.
      await tester.tap(find.text('Bobby').last);
      await wait(tester, .5);
      expect(find.textContaining('Easy there'), findsOneWidget);
    },
  );

  group('left while it was still being saved, it closes nothing else:', () {
    testWidgets('a removed friend', (tester) async {
      final h = await openApp(tester, Routes.home, const Size(400, 860));
      final router = GoRouter.of(tester.element(find.byType(HomeScreen)));
      // As from the map: there is a page in between to lose.
      unawaited(router.push(Routes.about));
      await wait(tester, 1);
      unawaited(router.push('${Routes.person}/u2'));
      await wait(tester, 1);
      final removing = h.conns.slow = Completer();
      await tester.scrollUntilVisible(
        find.text('Remove connection'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Remove connection'));
      await wait(tester, .5);
      await tester.tap(find.text('Remove'));
      await wait(tester, .5);
      unawaited(tester.binding.handlePopRoute());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(find.byType(PersonScreen), findsOneWidget);
      removing.complete();
      await wait(tester, 1.5);
      expect(find.byType(PersonScreen), findsNothing);
      expect(find.byType(AboutScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a restored streak', (tester) async {
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(navigatorKey: nav, home: const Text('Home')),
      );
      unawaited(
        nav.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const Text('A page')),
        ),
      );
      await tester.pumpAndSettle();
      final restoring = Completer<void>();
      unawaited(
        showStreakRestore(
          tester.element(find.text('A page')),
          name: 'Bobby',
          lost: 5,
          restoresLeft: 3,
          online: true,
          onRestore: () => restoring.future,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restore streak'));
      await tester.pump();
      await tester.tapAt(const Offset(5, 5));
      await tester.pump();
      restoring.complete();
      await tester.pumpAndSettle();
      expect(find.byType(StreakRestoreDialog), findsNothing);
      expect(find.text('A page'), findsOneWidget);
    });
  });

  testWidgets('the New Year colours come and go with HUSS still open', (
    tester,
  ) async {
    final summer = NewYear.today;
    addTearDown(() => NewYear.today = summer);
    SharedPreferences.setMockInitialValues({'accent': 4});
    NewYear.today = DateTime(2026, 12, 19, 22);
    final theme = await ThemeController.load();
    await _home(tester, theme: theme);
    expect(theme.accent, 4);
    NewYear.today = DateTime(2026, 12, 20, 8);
    await _leaveAndComeBack(tester);
    expect(theme.accent, newYearAccent);
    expect(AppPalette.current.newYear, isTrue);
    // The turn of the year itself changes nothing.
    NewYear.today = DateTime(2027);
    await _leaveAndComeBack(tester);
    expect(theme.accent, newYearAccent);
    NewYear.today = DateTime(2027, 1, 11, 8);
    await _leaveAndComeBack(tester);
    expect(theme.accent, 4);
    expect(AppPalette.current.newYear, isFalse);
  });
}
