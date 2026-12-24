import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/app/firebase_bootstrap.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/audio/background_music.dart';
import 'package:huss/core/settings/app_settings.dart';
import 'package:huss/core/theme/theme_controller.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/reaction.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/features/together/together_providers.dart';
import 'package:huss/main.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/fakes.dart';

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
late FakeHussRepository _huss;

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
  final huss = _huss = FakeHussRepository(profiles, conns);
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
      child: const RepaintBoundary(key: ValueKey('shot'), child: HussApp()),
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

Future<void> _shot(WidgetTester tester, String name) async {
  final dir = Platform.environment['SHOT_DIR'];
  if (Platform.environment['SHOTS'] == null || dir == null) return;
  await tester.runAsync(() async {
    final b = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('shot')),
    );
    final d = await (await b.toImage(pixelRatio: 2))
        .toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(d!.buffer.asUint8List());
  });
  // Real time passed for the picture, so the missing audio player complained.
  await tester.pump();
  tester.takeException();
}

final _button = find.bySemanticsLabel('React to Bobby');
Finder _option(String n) => find.bySemanticsLabel('React $n');

Future<void> _activity(WidgetTester tester) async {
  await _open(tester);
  await tester.tap(find.bySemanticsLabel('Activity').last);
  await _frames(tester, 60, 'opening Activity');
  await tester.tap(find.text('Received').first);
  await _frames(tester, 40, 'choosing Received');
}

Future<List<Reaction>> _mine() async => [
  for (final r in await _huss.watchReactions('u1').first)
    if (r.fromUid == 'u1') r,
];

void main() {
  setUp(() {
    // The phone's own audio player, which does not exist in a test.
    for (final n in [
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers.global/events',
    ]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(n), (_) async => null);
    }
  });
  setUpAll(() async {
    BackgroundMusic.instance.disabledForTests = true;
    if (Platform.environment['SHOTS'] == null) return;
    for (final (name, path) in [
      (
        'MaterialIcons',
        'C:/src/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
      ),
      ('Jakarta', 'assets/fonts/PlusJakartaSans.ttf'),
      ('Bricolage', 'assets/fonts/Bricolage.ttf'),
    ]) {
      final data = ByteData.view(File(path).readAsBytesSync().buffer);
      await (FontLoader(name)..addFont(Future.value(data))).load();
    }
  });

  testWidgets('reactions stay in one menu until it is opened', (tester) async {
    await _activity(tester);
    expect(_option('Fire'), findsNothing);
    await _shot(tester, 'react_closed');
    await tester.tap(_button);
    await _frames(tester, 30, 'opening the menu');
    for (final k in ReactionKind.values) {
      final r = tester.getRect(_option(k.label));
      expect(r.left >= 0 && r.right <= 384 && r.top >= 36, isTrue);
    }
    await _shot(tester, 'react_open');
    await tester.tap(_option('Fire'));
    await _frames(tester, 40, 'choosing');
    expect((await _mine()).single.kind, ReactionKind.fire);
    expect(_option('Haha'), findsNothing);
    expect(_button, findsNothing);
  });

  testWidgets('the menu opens in a very narrow window too', (tester) async {
    await _activity(tester);
    tester.view.physicalSize = const Size(280, 653);
    await _frames(tester, 10, 'narrow');
    await tester.tap(_button);
    await _frames(tester, 30, 'opening the menu');
    for (final k in ReactionKind.values) {
      final r = tester.getRect(_option(k.label));
      expect(r.left >= 0 && r.right <= 280, isTrue);
    }
  });

  testWidgets('hold, slide to a reaction and let go', (tester) async {
    await _activity(tester);
    final g = await tester.startGesture(tester.getCenter(_button));
    await tester.pump(const Duration(milliseconds: 600));
    await _frames(tester, 30, 'holding');
    await g.moveTo(tester.getCenter(_option('Seen')));
    await _frames(tester, 15, 'sliding');
    expect(find.text('Seen'), findsOneWidget);
    await _shot(tester, 'react_slide');
    await g.up();
    await _frames(tester, 40, 'letting go');
    expect((await _mine()).single.kind, ReactionKind.eyes);
  });

  testWidgets('tapping outside or going back closes it, sending nothing', (
    tester,
  ) async {
    await _activity(tester);
    await tester.tap(_button);
    await _frames(tester, 30, 'opening');
    await tester.tapAt(const Offset(370, 60));
    await _frames(tester, 30, 'tapping outside');
    expect(_option('Fire'), findsNothing);
    await tester.tap(_button);
    await _frames(tester, 30, 'opening again');
    await tester.binding.handlePopRoute();
    await _frames(tester, 30, 'going back');
    expect(_option('Fire'), findsNothing);
    expect(_button, findsOneWidget);
    expect(await _mine(), isEmpty);
  });
}
