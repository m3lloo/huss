// The whole app with two people in it, for tests that use it like a person.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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
import 'package:huss/domain/models/presence.dart';
import 'package:huss/domain/models/shared_location.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/domain/repositories/location_repository.dart';
import 'package:huss/domain/repositories/moments_repository.dart';
import 'package:huss/domain/repositories/presence_repository.dart';
import 'package:huss/features/together/together_providers.dart';
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/features/together/world/music_transfer.dart';
import 'package:huss/features/together/world/booth_talk.dart';
import 'package:huss/features/together/world/snaps.dart';
import 'package:huss/features/together/world/steps.dart';
import 'package:huss/features/together/world/world_painter.dart';
import 'package:huss/features/together/world/world_screen.dart';
import 'package:huss/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_film_music.dart';
import 'fake_snaps.dart';
import 'fakes.dart';

const mello = UserProfile(
  uid: 'u1',
  username: 'mello',
  displayName: 'Mello',
  hussCode: '482917',
  avatar: AvatarConfig(skin: 2, hairColor: 1, top: 1, accessory: 3),
);
const bobby = UserProfile(
  uid: 'u2',
  username: 'bobby',
  displayName: 'Bobby',
  hussCode: '222222',
  avatar: AvatarConfig(skin: 4, hair: 5, hairColor: 6, shirt: 2, body: 1),
);

class Here extends NoLocationRepository {
  @override
  Stream<SharedLocation?> watch(String uid) => Stream.value(
    SharedLocation(lat: 14.6, lng: 121.0, updatedAt: DateTime.now()),
  );
}

/// Bobby has the app open.
class Online extends NoPresenceRepository {
  @override
  Stream<Presence?> watch(String uid) =>
      Stream.value(Presence(online: true, lastSeen: DateTime.now()));
}

final makingShots = Platform.environment['SHOTS'] != null;

/// The phone's own services, which do not exist in a test.
void fakePhone() {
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
  m.setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/geolocator_updates'),
    (_) async => null,
  );
  // Every audio player opens a channel with a name of its own.
  m.allMessagesHandler = (channel, handler, message) async =>
      channel.startsWith('xyz.luan/audioplayers')
      ? const StandardMethodCodec().encodeSuccessEnvelope(null)
      : await handler?.call(message);
}

Future<void> loadFonts() async {
  BackgroundMusic.instance.disabledForTests = true;
  if (!makingShots) return;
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
}

/// Everything the app talks to, to look into afterwards.
class Huss {
  Huss({FakeSpaceRepository? space}) : space = space ?? FakeSpaceRepository();

  final FakeSpaceRepository space;
  final music = FakeFilmMusic();
  final snaps = FakeSnaps();
  final settings = AppSettings()..soundEnabled = false;
  final profiles = FakeProfileRepository(existing: [mello, bobby]);
  late final conns = FakeConnectionRepository(profiles);

  /// The time it is where the HUSSes are kept, when it is not now.
  DateTime? now;
  late final huss = FakeHussRepository(
    profiles,
    conns,
    clock: () => now ?? DateTime.now(),
  );

  /// What Bobby's phone would have written. Without [at] they are where they
  /// were.
  Future<void> bobbyIn(
    String level, {
    Offset? at,
    String doing = '',
    Offset speed = Offset.zero,
    List<Offset> way = const [],
    int ride = 0,
    BoothTalk? booth,
    CarryNote? carry,
    int later = 0,
  }) {
    final was = Footstep.decode(space.live['where']?.data, 'u2');
    return space.setLive(
      '',
      'where',
      Footstep(
        level: level,
        at: math.max(SharedClock.ms + later, (was?.at ?? 0) + 1),
        pos: at ?? was?.pos,
        busy: at == null ? was?.busy ?? '' : doing,
        speed: speed,
        way: way,
        ride: ride,
        booth: booth,
        carry: carry,
      ).encode('u2'),
    );
  }

  Future<void> bobbyDoes(Map<String, Object?> what) => space.editLive(
    '',
    'room',
    (_) => jsonEncode({
      'n': DateTime.now().millisecondsSinceEpoch,
      ...what,
      'by': 'u2',
    }),
  );
}

Future<Huss> openApp(
  WidgetTester tester,
  String route,
  Size size, {
  bool dark = false,
  bool online = false,
  bool story = false,
  bool opening = false,
  int accent = 0,
  double text = 1,
  FakeSpaceRepository? space,
  MomentsRepository? moments,
  Future<void> Function(Huss h)? before,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final h = Huss(space: space);
  if (!story) {
    h.settings.seenScenes = {
      'welcome',
      for (final l in [
        'home2',
        'town',
        'cafe',
        'hiromitsu',
        'mall',
        'mall2',
        'cinema',
        'beach',
        'fair',
        'home',
      ])
        'at:$l',
    };
  }
  final auth = FakeAuthRepository(
    signedIn: const AuthUser(uid: 'u1', email: 'm@x.co', emailVerified: true),
  );
  final conns = h.conns;
  await conns.sendRequest(myUid: 'u2', target: mello);
  await conns.accept(myUid: 'u1', connectionId: 'u1_u2');
  await before?.call(h);
  final session = SessionController(auth: auth, profiles: h.profiles);
  addTearDown(session.dispose);
  await tester.pumpWidget(
    RepaintBoundary(
      key: const ValueKey('shot'),
      child: ProviderScope(
        overrides: [
          firebaseStatusProvider.overrideWithValue(FirebaseStatus.ready),
          authRepositoryProvider.overrideWithValue(auth),
          profileRepositoryProvider.overrideWithValue(h.profiles),
          connectionRepositoryProvider.overrideWithValue(conns),
          hussRepositoryProvider.overrideWithValue(h.huss),
          if (online) presenceRepositoryProvider.overrideWithValue(Online()),
          spaceRepositoryProvider.overrideWithValue(h.space),
          if (moments != null)
            momentsRepositoryProvider.overrideWithValue(moments),
          filmMusicRepositoryProvider.overrideWithValue(h.music),
          snapStoreProvider.overrideWithValue(h.snaps),
          locationRepositoryProvider.overrideWithValue(Here()),
          sessionProvider.overrideWithValue(session),
          appSettingsProvider.overrideWithValue(h.settings),
          themeControllerProvider.overrideWithValue(
            ThemeController()
              ..mode = dark ? ThemeMode.dark : ThemeMode.light
              ..accent = accent,
          ),
        ],
        child: const HussApp(),
      ),
    ),
  );
  // The test is about the opening itself.
  if (opening) return h;
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
  await wait(tester, 4);
  // The splash screen's sound has no player to talk to here.
  await tester.pump();
  tester.takeException();
  return h;
}

Future<void> wait(WidgetTester tester, double seconds) async {
  for (var i = 0; i < seconds * 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// The same, with the clock that both phones share going along: the camera in
/// the photobooth goes by that one.
Future<void> pass(WidgetTester tester, double seconds) async {
  addTearDown(() => SharedClock.skew = Duration.zero);
  for (var i = 0; i < seconds * 20; i++) {
    SharedClock.skew += const Duration(milliseconds: 50);
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> shot(WidgetTester tester, String name) async {
  final dir = Platform.environment['SHOT_DIR'];
  if (!makingShots || dir == null) return;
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

WorldPainter worldOf(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((c) => c.painter)
    .whereType<WorldPainter>()
    .single;

WorldScreenState screenOf(WidgetTester tester) =>
    tester.state<WorldScreenState>(find.byType(WorldScreen));

extension Travelling on WorldScreenState {
  Future<void> travelTo(WidgetTester tester, String id) async {
    travel(id);
    await wait(tester, 1.4);
    story.finish();
    await wait(tester, .2);
  }
}
