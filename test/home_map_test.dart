// The shared home and the map, driven the way a person uses them. With SHOTS=1
// it also saves pictures of them for design review.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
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
import 'package:huss/domain/models/shared_location.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/domain/repositories/location_repository.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/together_providers.dart';
import 'package:huss/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes/fakes.dart';

const _me = UserProfile(
  uid: 'u1',
  username: 'mello',
  displayName: 'Mello',
  hussCode: '482917',
  avatar: AvatarConfig(skin: 2, hairColor: 1, top: 1, accessory: 3),
);
const _bob = UserProfile(
  uid: 'u2',
  username: 'bobby',
  displayName: 'Bobby',
  hussCode: '222222',
  avatar: AvatarConfig(skin: 4, hair: 5, hairColor: 6, shirt: 2, body: 1),
);

class _Here extends NoLocationRepository {
  @override
  Stream<SharedLocation?> watch(String uid) => Stream.value(
    SharedLocation(lat: 14.6, lng: 121.0, updatedAt: DateTime.now()),
  );
}

Future<void> _open(
  WidgetTester tester,
  String route,
  Size size, {
  bool dark = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = FakeAuthRepository(
    signedIn: const AuthUser(uid: 'u1', email: 'm@x.co', emailVerified: true),
  );
  final profiles = FakeProfileRepository(existing: [_me, _bob]);
  final conns = FakeConnectionRepository(profiles);
  await conns.sendRequest(myUid: 'u2', target: _me);
  await conns.accept(myUid: 'u1', connectionId: 'u1_u2');
  final session = SessionController(auth: auth, profiles: profiles);
  addTearDown(session.dispose);
  await tester.pumpWidget(
    RepaintBoundary(
      key: const ValueKey('shot'),
      child: ProviderScope(
        overrides: [
          firebaseStatusProvider.overrideWithValue(FirebaseStatus.ready),
          authRepositoryProvider.overrideWithValue(auth),
          profileRepositoryProvider.overrideWithValue(profiles),
          connectionRepositoryProvider.overrideWithValue(conns),
          hussRepositoryProvider.overrideWithValue(
            FakeHussRepository(profiles, conns),
          ),
          spaceRepositoryProvider.overrideWithValue(FakeSpaceRepository()),
          locationRepositoryProvider.overrideWithValue(_Here()),
          sessionProvider.overrideWithValue(session),
          appSettingsProvider.overrideWithValue(AppSettings()),
          themeControllerProvider.overrideWithValue(
            ThemeController()..mode = dark ? ThemeMode.dark : ThemeMode.light,
          ),
        ],
        child: const HussApp(),
      ),
    ),
  );
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
  await _wait(tester, 4);
  // The splash screen's sound has no player to talk to here.
  await tester.pump();
  tester.takeException();
}

Future<void> _wait(WidgetTester tester, double seconds) async {
  for (var i = 0; i < seconds * 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  final dir = Platform.environment['SHOT_DIR'];
  if (Platform.environment['SHOTS'] == null || dir == null) return;
  await tester.runAsync(() async {
    final b = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('shot')),
    );
    final d = await (await b.toImage()).toByteData(
      format: ui.ImageByteFormat.png,
    );
    File('$dir/$name.png').writeAsBytesSync(d!.buffer.asUint8List());
  });
  // Real time passed for the picture, so the missing audio player complained.
  tester.takeException();
}

RoomPainter _room(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((c) => c.painter)
    .whereType<RoomPainter>()
    .single;

void main() {
  setUp(() {
    // The phone's own services, which do not exist in a test.
    SharedPreferences.setMockInitialValues({});
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/geolocator'),
      (c) async => c.method == 'isLocationServiceEnabled' ? false : null,
    );
    m.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => Directory.systemTemp.path,
    );
    for (final n in [
      'flutter.baseflow.com/geolocator_updates',
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers.global/events',
    ]) {
      m.setMockMethodCallHandler(MethodChannel(n), (_) async => null);
    }
  });
  setUpAll(() async {
    BackgroundMusic.instance.disabledForTests = true;
    if (Platform.environment['SHOTS'] == null) return;
    Future<ByteData> file(String p) async =>
        ByteData.view(File(p).readAsBytesSync().buffer);
    for (final (name, path) in [
      (
        'MaterialIcons',
        'C:/src/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
      ),
      ('Jakarta', 'assets/fonts/PlusJakartaSans.ttf'),
      ('Bricolage', 'assets/fonts/Bricolage.ttf'),
    ]) {
      await (FontLoader(name)..addFont(file(path))).load();
    }
  });

  const wide = Size(851, 393);

  testWidgets('home: a hug brings you together and the camera in close', (
    tester,
  ) async {
    await _open(tester, '/together/u2/home', wide);
    await _shot(tester, 'home_day');
    final before = _room(tester);
    final apart = (before.actors[0].pos - before.actors[1].pos).length;
    final far = before.camera.dist;
    await tester.tap(find.bySemanticsLabel('Hug'));
    await _wait(tester, 3);
    final hug = _room(tester);
    expect((hug.actors[0].pos - hug.actors[1].pos).length, lessThan(apart / 2));
    expect(hug.camera.dist, lessThan(far - 1));
    await _shot(tester, 'home_hug');
    await _wait(tester, 6);
    expect(_room(tester).camera.dist, closeTo(far, .3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('home: tap the floor to walk there, facing the way you go', (
    tester,
  ) async {
    await _open(tester, '/together/u2/home', wide, dark: true);
    final from = _room(tester).actors.first.pos;
    await tester.tapAt(const Offset(330, 190));
    await _wait(tester, .3);
    expect(_room(tester).goal, isNotNull);
    await _wait(tester, 4);
    expect((_room(tester).actors.first.pos - from).length, greaterThan(.5));
    expect(_room(tester).goal, isNull);
    await tester.tap(find.bySemanticsLabel('More'));
    await _wait(tester, 1);
    await _shot(tester, 'home_menu');
    await tester.tap(find.bySemanticsLabel('Close'));
    await _wait(tester, .5);
    await tester.tap(find.bySemanticsLabel('Decorate'));
    await _wait(tester, 1);
    await _shot(tester, 'home_decorate');
    expect(tester.takeException(), isNull);
  });

  testWidgets('map: says so when Android only gives a rough location', (
    tester,
  ) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter.baseflow.com/geolocator'),
          (c) async => switch (c.method) {
            'isLocationServiceEnabled' => true,
            'checkPermission' => 2,
            'getLocationAccuracy' => 0,
            _ => null,
          },
        );
    await _open(tester, '/map', const Size(384, 832), dark: true);
    await _wait(tester, 1);
    expect(find.textContaining('Precise location is off'), findsOneWidget);
    expect(find.text('Turn on'), findsOneWidget);
    await _shot(tester, 'map_rough');
  });

  for (final (name, size, dark) in [
    ('map', const Size(393, 851), false),
    ('map_dark', const Size(393, 851), true),
    ('map_small', const Size(280, 653), false),
    ('map_wide', const Size(740, 360), false),
  ]) {
    testWidgets('$name: tapping a face flies to them', (tester) async {
      await _open(tester, '/map', size, dark: dark);
      MapCamera camera() =>
          MapCamera.of(tester.element(find.byType(MarkerLayer).first));
      await tester.drag(find.byType(FlutterMap), const Offset(60, 90));
      await _wait(tester, 1);
      expect((camera().center.latitude - 14.6).abs(), greaterThan(.001));
      await tester.tap(find.bySemanticsLabel(RegExp('^Go to Bobby')));
      await _wait(tester, 2);
      expect(camera().center.latitude, closeTo(14.6, .0001));
      expect(camera().zoom, closeTo(16, .01));
      await _shot(tester, name);
      expect(tester.takeException(), isNull);
    });
  }
}
