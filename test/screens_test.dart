import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/app/firebase_bootstrap.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/audio/background_music.dart';
import 'package:huss/core/settings/app_settings.dart';
import 'package:huss/core/widgets/offline_banner.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/main.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart'
    show Scaffold, Size, TextField, TextFormField;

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
const _cara = UserProfile(
  uid: 'u3',
  username: 'cara',
  displayName: 'Cara',
  hussCode: '333333',
);

Future<
  ({
    AppSettings settings,
    FakeProfileRepository profiles,
    FakeConnectionRepository conns,
  })
>
_open(
  WidgetTester tester, {
  bool friends = false,
  String tab = 'Settings',
  bool offline = false,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = FakeAuthRepository(
    signedIn: const AuthUser(uid: 'u1', email: 'm@x.co', emailVerified: true),
  );
  final profiles = FakeProfileRepository(
    existing: [
      _me,
      if (friends) ...[_bob, _cara],
    ],
  );
  final connections = FakeConnectionRepository(profiles);
  if (friends) {
    for (final f in [_bob, _cara]) {
      await connections.sendRequest(myUid: f.uid, target: _me);
      await connections.accept(myUid: 'u1', connectionId: 'u1_${f.uid}');
    }
  }
  final session = SessionController(auth: auth, profiles: profiles);
  addTearDown(session.dispose);
  final settings = AppSettings();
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
        appSettingsProvider.overrideWithValue(settings),
        if (offline) onlineProvider.overrideWith((ref) => Stream.value(false)),
      ],
      child: const HussApp(),
    ),
  );
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  final route = {
    'Home': '/home',
    'Connections': '/connections',
    'Settings': '/settings',
    'Activity': '/activity',
  }[tab]!;
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
  return (settings: settings, profiles: profiles, conns: connections);
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final f = find.text(text);
  await tester.ensureVisible(f.first);
  await tester.pump();
  await tester.tap(f.first);
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  setUpAll(() => BackgroundMusic.instance.disabledForTests = true);

  testWidgets('notification settings: muting sound is saved', (tester) async {
    final o = await _open(tester);
    await _tapText(tester, 'Notifications and sound');
    expect(find.text('HUSS sound'), findsOneWidget);
    expect(find.text('Quiet hours'), findsOneWidget);
    await tester.tap(find.text('HUSS sound'));
    await tester.pump();
    expect(o.settings.soundEnabled, isFalse);
    await tester.tap(find.text('Quiet hours'));
    await tester.pump();
    expect(find.text('From'), findsOneWidget);
    expect(o.settings.quietEnabled, isTrue);
  });

  testWidgets('privacy leads to an empty blocked list', (tester) async {
    await _open(tester);
    await _tapText(tester, 'Privacy');
    expect(find.text('Blocked people'), findsOneWidget);
    expect(find.text('Delete my account'), findsOneWidget);
    await _tapText(tester, 'Blocked people');
    expect(find.text('Nobody is blocked'), findsOneWidget);
  });

  testWidgets('edit profile saves a new display name', (tester) async {
    final o = await _open(tester);
    await _tapText(tester, 'Edit look');
    expect(find.text('Edit profile'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Mello 2');
    await _tapText(tester, 'Save changes');
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect((await o.profiles.getProfile('u1'))!.displayName, 'Mello 2');
  });

  testWidgets('about shows the terms and the privacy policy', (tester) async {
    await _open(tester);
    await _tapText(tester, 'About HUSS');
    await _tapText(tester, 'Privacy Policy');
    expect(find.text('What we never show'), findsOneWidget);
  });

  testWidgets('connections can be searched and opened', (tester) async {
    await _open(tester, friends: true, tab: 'Connections');
    expect(find.text('Bobby'), findsOneWidget);
    expect(find.text('Cara'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'car');
    await tester.pump();
    expect(find.text('Bobby'), findsNothing);
    expect(find.text('Cara'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('No matches'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await _tapText(tester, 'Bobby');
    expect(find.text('HUSS Bobby'), findsOneWidget);
    expect(find.text('TOGETHER'), findsOneWidget);
  });

  testWidgets('offline: the HUSS button is off and says why', (tester) async {
    await _open(tester, friends: true, tab: 'Home', offline: true);
    expect(find.text('OFFLINE'), findsOneWidget);
    expect(find.textContaining('Reconnect to send a HUSS'), findsOneWidget);
    expect(find.text('HUSS'), findsNothing);
  });

  testWidgets('online: the HUSS button is ready', (tester) async {
    await _open(tester, friends: true, tab: 'Home');
    expect(find.text('HUSS'), findsOneWidget);
    expect(find.text('OFFLINE'), findsNothing);
  });

  testWidgets('offline: people actions that need the network are off', (
    tester,
  ) async {
    await _open(tester, friends: true, tab: 'Connections', offline: true);
    await _tapText(tester, 'Add someone');
    expect(
      find.textContaining('need a connection to find people'),
      findsOneWidget,
    );
  });
}
