import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/offline_banner.dart';
import '../../../app/router.dart';
import '../../../app/session.dart';
import '../../../core/audio/background_music.dart';
import '../../../core/graphics/solid.dart' show Poly, addBox;
import '../../../core/motion/motion.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/new_year.dart';
import '../../../core/utils/shared_clock.dart';
import '../../../core/widgets/blocky_character.dart';
import '../../../core/widgets/presence.dart';
import '../../../core/widgets/states.dart';
import '../../../domain/models/auth_user.dart';
import '../../../domain/models/avatar_config.dart';
import '../../../domain/models/connection.dart';
import '../../../domain/models/space.dart';
import '../../../domain/models/user_profile.dart';
import '../../../domain/repositories/film_music_repository.dart';
import '../../../domain/repositories/space_repository.dart';
import '../../../domain/world_life.dart';
import '../../huss/double_huss.dart' show doubleHussMoveOf;
import '../../settings/sub_screen.dart' show showSnack;
import '../room/room3d.dart';
import '../room/room_choreo.dart';
import '../room_catalog.dart';
import '../together_providers.dart';
import '../together_screen.dart' show PartnerGate;
import 'booth_talk.dart';
import 'cinema.dart';
import 'cutscene.dart';
import 'eating.dart';
import 'films.dart';
import 'food.dart';
import 'music_transfer.dart';
import 'level.dart';
import 'panels.dart';
import 'photo_poses.dart';
import 'photobooth.dart';
import 'snaps.dart';
import 'places.dart';
import 'prize_game.dart';
import 'rides.dart';
import 'sounds.dart';
import 'steps.dart';
import 'story.dart';
import 'uses.dart';
import 'weather.dart';
import 'whereabouts.dart';
import 'world_map.dart';
import 'world_painter.dart';
import 'world_ui.dart';

part 'world_meals.dart';
part 'world_rides.dart';
part 'world_weather.dart';

/// Busy with a thing: sitting on it, playing it, lying in it.
class Busy {
  const Busy(this.on, this.use, this.seat);
  final Standing on;
  final Use use;
  final int seat;

  String get code => '${on.key}|$seat';
}

/// Somebody walking about.
class Walker {
  Offset pos = Offset.zero;
  double face = 0, stride = 0, walked = 0;
  Offset speed = Offset.zero;

  /// How they mean to walk, before the legs have caught up.
  Offset wish = Offset.zero;

  /// The corners still to walk past.
  var way = <Offset>[];
  Busy? busy;
  double since = 0;

  /// How far each arm is folded in, see [tuckOn].
  double tuckLeft = 0, tuckRight = 0;

  /// How far the head is turned to the other one, whether it is meant to be,
  /// and for how long the feet have been still.
  double glance = 0, rest = 0;
  bool looks = false;

  /// What they carry, what they are eating of it, how many bites it has lost,
  /// and how far each hand is up to hold it.
  final hands = Hands();
  Eating? eating;

  /// When the go of the ride they are on began, in milliseconds on the shared
  /// clock; 0 while it waits.
  int began = 0;
  int bites = 0;
  double holdLeft = 0, holdRight = 0;

  /// Which hand has an umbrella in it (0 right, 1 left), and how far it is open.
  int? umbrella;
  double opened = 0;

  void stop() {
    way = [];
    speed = wish = Offset.zero;
    stride = 0;
  }

  void stepTo(Offset next, double dt) {
    final went = (next - pos).distance;
    walked += went;
    rest = 0;
    pos = next;
  }
}

/// Where my partner is, as far as this phone knows.
enum Partner { asleep, home, away, here }

/// Something close enough to use or talk to.
class Prompt {
  const Prompt(this.key, this.label, this.icon, this.go, this.above);
  final String key, label;
  final IconData icon;
  final VoidCallback go;

  /// Where its marker floats.
  final V3 above;
}

class _Act {
  _Act(
    this.kind,
    this.start,
    this.me,
    this.you,
    this.meFace,
    this.youFace,
    this.seats,
    this.meet, {
    this.swap = false,
    this.view = 0,
    this.room = 0,
    this.at = 0,
    this.heard = false,
  });

  /// When it was pressed, on the shared clock: the same on both phones. And
  /// whether that was on the other one.
  final int at;
  final bool heard;
  final Interaction kind;
  final double start, meFace, youFace;
  final Offset me, you, meet;
  final ({Seat me, Seat partner})? seats;

  /// Whether my partner is the one who kisses, lifts or carries; where the
  /// camera looked from; how much farther apart they stand for what they wear.
  final bool swap;
  final double view, room;
}

/// One of us has the other in their arms or on their back, until put down.
class _Carry {
  _Carry(
    this.kind,
    this.start, {
    required this.at,
    required this.mine,
    required this.mirror,
    required this.known,
  });

  /// When it was pressed, on the shared clock, and whether my partner's phone
  /// knows of it.
  final int at;
  bool known;
  final Interaction kind;
  final double start;

  /// Whether I am the one who carries, and on which arm the head is.
  final bool mine, mirror;

  /// When putting down began, and which way there is room for it.
  double? down;
  double turnTo = 0;
}

enum _Full { none, map, cinema, booth, prize }

/// "Our little world": a house with two floors, a town and everything in it,
/// for two people to walk around in together.
class WorldScreen extends ConsumerStatefulWidget {
  const WorldScreen({super.key, required this.uid, this.join = false});

  final String uid;

  /// Start next to my partner instead of at home.
  final bool join;

  @override
  ConsumerState<WorldScreen> createState() => WorldScreenState();
}

class WorldScreenState extends ConsumerState<WorldScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final camera = RoomCamera(yaw: .35, pitch: .62, dist: 12.5);
  final _clock = ValueNotifier<double>(0);
  late final Ticker _ticker;
  final story = StoryPlayer();
  late final WorldSounds _sounds;

  final _scenes = <String, WorldScene>{};
  late WorldScene scene;
  Mover? _mover;
  var _moving = const <Body>[];
  final _swings = Swings();

  final me = Walker(), you = Walker();
  Partner _partner = Partner.asleep;
  String _theirLevel = bedroomLevel;

  // Where the camera is heading. It glides there instead of jumping.
  double _yaw = .35, _pitch = .62, _dist = 12.5, _yawSpeed = 0, _zoomBase = 12;
  Size _size = Size.zero;

  /// Holds the camera on something while people talk or eat.
  Shot? _frame;

  /// What walls get out of the way for.
  Offset _focus = Offset.zero;

  double _lastTick = 0, _lastNear = 0;
  bool _armed = false;

  /// Where I came in, to tell walking away from the door from hanging about.
  Offset _arrivedAt = Offset.zero;
  Offset _stick = Offset.zero;
  VoidCallback? _then;

  /// Only the two of us on the screen, no buttons.
  bool _bare = false;

  /// The two buttons there are then come back for a moment after a touch.
  bool _bareButtons = true;
  Timer? _bareTimer;

  /// A picture is being taken.
  bool _snapping = false, _flash = false;

  _Act? _act;
  _Carry? _carry;

  /// They were put down before they were even up.
  bool _downSoon = false;

  /// Nothing else fits in our hands.
  bool get _close => _act != null || _carry != null;

  /// Whether my stick moves the two of us: when I carry, or when my partner is
  /// not really here to do it.
  bool get _iSteer => _carry != null && (_carry!.mine || !together);
  Interaction? _waiting;
  final _near = ValueNotifier<List<Prompt>>(const []);

  /// The dish on the table, how the camera looks at it, and whoever is
  /// bringing it.
  Meal? _dinner;
  Shot? _served;
  Waiter? _waiter;

  /// Food that is being handed over.
  _Gift? _gift;

  /// What is mine but does not fit in my hands yet.
  final _later = <String>[];

  /// A gift of mine that took so long that I have it back, while nobody knows
  /// yet whether it did get there.
  _Gift? _slow;

  /// The gifts of my partner that I have had, by when they were given.
  final _had = <int>{};
  String? _taskSoon;

  /// The rides I went on today, how wild it was a moment ago, and the ride my
  /// partner was on when they last wrote.
  final _rode = <String>{};
  double _lastThrill = 0;

  /// How much of the fireworks has been heard, and which picture of them is on.
  double _heard = 0;
  int _picture = 0;
  String? _theirRideWas;

  void _update(VoidCallback change) => setState(change);

  bool _decorating = false, _moved = false, _menuOpen = false;
  String? _selected, _dragging;
  List<PlacedItem>? _draft;

  Panel? _panel;
  bool _tasksOpen = false, _busy = false;
  _Full _full = _Full.none;
  Stall _stall = Stall.claw;
  Ticket? _showing;

  String? _toast;
  Timer? _toastTimer, _heart, _curtainTimer, _fallbackTimer, _joinTimer;
  int? _lastLiveV;

  // Turning the phone: a curtain hides the rotation going in and out.
  bool _curtain = true, _leaving = false, _allowPop = false, _started = false;
  final _opened = Stopwatch()..start();

  /// Black between two places.
  bool _veil = false, _travelling = false;

  /// What it is like outside, the same on both phones.
  Weather _weather = Weather.sunny;
  Weather get _weatherNow => Weather.at(_pair, SharedClock.now());
  double _lastSky = 0;

  /// How much we share one umbrella, 0 to 1.
  double _under = 0;

  // Kept, because the last message is sent while the screen is going away.
  late final SpaceRepository _repo;
  late final String _pair, _me;

  WorldLife _life = const WorldLife();
  bool _lifeKnown = false;

  /// Who we are is known, so time may start.
  bool _ready = false;

  /// Go to my partner as soon as it is known where they are.
  late bool _wantJoin = widget.join;
  Space _space = const Space();
  late AvatarConfig _mine = AvatarConfig.defaults;
  late UserProfile _them;

  AppSettings get _settings => ref.read(appSettingsProvider);
  bool get _free =>
      !story.playing &&
      !_travelling &&
      !_decorating &&
      _act == null &&
      _carry == null &&
      _gift == null &&
      _dinner?.course != Course.coming &&
      _full == _Full.none;
  bool get together => _partner == Partner.here;

  /// They can take part: really here, or at least awake in the same place.
  bool get _withMe =>
      together || (_partner == Partner.home && scene.level.id == bedroomLevel);

  @override
  void initState() {
    super.initState();
    final session = ref.read(sessionProvider);
    _me = session.user?.uid ?? '';
    _pair = pairIdFor(session, widget.uid);
    _repo = ref.read(spaceRepositoryProvider);
    _sounds = WorldSounds(() => _settings.soundEnabled);
    WidgetsBinding.instance.addObserver(this);
    _landscape();
    _enter(bedroomLevel);
    _fallback();
    _heart = Timer.periodic(Whereabouts.beat, (_) {
      // Android lets this run on for a while after HUSS was left.
      final app = WidgetsBinding.instance.lifecycleState;
      if (app != AppLifecycleState.paused) unawaited(_sendPosition());
    });
    story.addListener(_onStory);
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _bareTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    // A notification opened another screen, right over the film.
    if (_full == _Full.cinema) unawaited(_holdMine());
    unawaited(_sendPosition(gone: true));
    _ticker.dispose();
    _clock.dispose();
    _near.dispose();
    story
      ..removeListener(_onStory)
      ..dispose();
    _sounds.dispose();
    for (final t in [
      _toastTimer,
      _heart,
      _curtainTimer,
      _fallbackTimer,
      _joinTimer,
      _boothTimer,
    ]) {
      t?.cancel();
    }
    _theirBooth.dispose();
    _chapterList.dispose();
    // Give the phone back its normal rotation and bars.
    SystemChrome.setPreferredOrientations(const []);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // For the other phone I am gone, and so out of their arms.
      if (_close) setState(_letGo);
      unawaited(_sendPosition(gone: true));
    }
    if (state == AppLifecycleState.resumed) unawaited(_sendPosition());
  }

  void _onStory() {
    if (mounted) setState(() {});
  }

  // --- the phone ----------------------------------------------------------------

  void _landscape() {
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  /// Never leave the curtain up if the world cannot load.
  void _fallback() {
    _fallbackTimer?.cancel();
    _fallbackTimer = Timer(const Duration(milliseconds: 3000), () {
      if (mounted && !_leaving) _lift();
    });
  }

  /// Lifts the curtain once the phone really is sideways, but not so fast that
  /// the turn cannot be seen.
  void _maybeLift(bool landscape) {
    if (!_curtain || _leaving || _curtainTimer != null || !landscape) return;
    final wait = 900 - _opened.elapsedMilliseconds;
    _curtainTimer = Timer(Duration(milliseconds: wait.clamp(0, 900)), () {
      if (mounted && !_leaving) _lift();
    });
  }

  void _lift() {
    if (!_curtain) return;
    setState(() => _curtain = false);
    if (!_started && _ready) unawaited(_begin());
  }

  /// The first moment inside.
  Future<void> _begin() async {
    _started = true;
    if (_partner == Partner.here) _wantJoin = false;
    if (_wantJoin && _partner == Partner.away) {
      _wantJoin = false;
      await _goToThem();
    } else {
      unawaited(_sendPosition());
      _visited();
    }
    if (!mounted) return;
    // Walking about by yourself for a while means you are not waiting for them.
    _joinTimer = Timer(const Duration(seconds: 8), () => _wantJoin = false);
    if (scene.level.id == bedroomLevel &&
        !_settings.seenScenes.contains('welcome')) {
      _settings.markSeen('welcome');
      await story.play(welcome);
    }
    final wish = 'newYear:${NewYear.year()}:${NewYear.here() ? 'new' : 'old'}';
    if (mounted &&
        NewYear.season() &&
        scene.level.id == bedroomLevel &&
        !_settings.seenScenes.contains(wish)) {
      _settings.markSeen(wish);
      await story.play(newYearScene(NewYear.year(), here: NewYear.here()));
    } else if (mounted && NewYear.season()) {
      _say(NewYear.greeting());
    }
    _awake = true;
    if (mounted) await _readNotes();
  }

  Future<void> _portrait() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 650));
  }

  /// Turns the phone back upright behind the curtain, then leaves.
  Future<void> _exit() async {
    if (_leaving) return;
    setState(() {
      _leaving = true;
      _curtain = true;
      _menuOpen = false;
    });
    _stick = Offset.zero;
    await _portrait();
    if (!mounted) return;
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  /// The list of chapters over the film.
  final _chapterList = ValueNotifier(false);

  /// The back button closes what is open first.
  void _back() {
    // Nobody leaves while the camera counts.
    if (_full == _Full.booth && _posing) return;
    if (_bare) {
      _showAll();
    } else if (_full == _Full.cinema && _chapterList.value) {
      _chapterList.value = false;
    } else if (_full == _Full.cinema) {
      _leaveFilm();
    } else if (_full != _Full.none) {
      setState(() => _full = _Full.none);
    } else if (story.playing) {
      story.finish();
    } else if (_panel != null || _tasksOpen || _menuOpen) {
      setState(() {
        _panel = null;
        _tasksOpen = _menuOpen = false;
      });
    } else if (_decorating) {
      _decorate(false);
    } else {
      _exit();
    }
  }

  /// Takes everything off the screen but the world.
  void _showBare() {
    setState(() {
      _bare = true;
      _menuOpen = _tasksOpen = false;
      _panel = null;
    });
    _stick = Offset.zero;
    _touchBare();
  }

  void _showAll() {
    _bareTimer?.cancel();
    setState(() => _bare = false);
  }

  void _touchBare() {
    _bareTimer?.cancel();
    if (!_bareButtons) setState(() => _bareButtons = true);
    _bareTimer = Timer(const Duration(milliseconds: 3500), () {
      if (mounted && _bare) setState(() => _bareButtons = false);
    });
  }

  /// A picture of what is on the screen, without the buttons, for the gallery
  /// in Our space.
  Future<void> _snap() async {
    if (_snapping || _size.isEmpty) return;
    _snapping = true;
    HapticFeedback.mediumImpact();
    final store = ref.read(snapStoreProvider);
    final painter = _painter(
      _outside.sky.night || scene.level.dim,
      reducedMotion(context),
      plain: true,
    );
    setState(() => _flash = true);
    var note = 'Could not take the picture. Please try again.';
    try {
      final png = await snapOf(painter, _size);
      await store.add(
        widget.uid,
        Snap(DateTime.now().millisecondsSinceEpoch, png),
      );
      note = 'Saved in Photo strips, in Our space';
    } catch (_) {}
    _snapping = false;
    if (!mounted) return;
    ref.invalidate(snapsProvider(widget.uid));
    setState(() => _flash = false);
    _say(note);
    if (_bare) _touchBare();
  }

  /// What there is in the full view: a camera and the way back.
  Widget _bareTools() => SafeArea(
    minimum: const EdgeInsets.all(14),
    child: Align(
      alignment: Alignment.bottomRight,
      child: IgnorePointer(
        ignoring: !_bareButtons,
        child: AnimatedOpacity(
          opacity: _bareButtons ? 1 : 0,
          duration: reducedMotion(context) ? Duration.zero : Motion.base,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RoundButton(
                icon: Icons.photo_camera_rounded,
                label: 'Take a picture',
                onTap: () => unawaited(_snap()),
              ),
              const SizedBox(width: 10),
              RoundButton(
                icon: Icons.fullscreen_exit_rounded,
                label: 'Leave full view',
                onTap: _showAll,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  /// The arcade machines run the solo games, which are played upright.
  Future<void> _playGame(String path) async {
    setState(() {
      _panel = null;
      _curtain = true;
    });
    await _portrait();
    if (!mounted) return;
    await context.push('${Routes.together}/${widget.uid}/$path');
    if (!mounted) return;
    _landscape();
    _curtainTimer = null;
    _opened.reset();
    _fallback();
    setState(() {});
  }

  void _fail(Object e) {
    if (!mounted) return;
    showSnack(
      context,
      e is AppFailure ? e.message : 'Something went wrong. Please try again.',
    );
  }

  void _say(String text) {
    _toastTimer?.cancel();
    setState(() => _toast = text);
    _toastTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  // --- places -------------------------------------------------------------------

  WorldScene _sceneOf(String id) => _scenes[id] ??= WorldScene(placeById(id));

  /// Puts me in [level], at [at] or where one comes in.
  void _enter(
    String level, {
    Offset? at,
    double facing = math.pi,
    double? yaw,
  }) {
    // What was on its way from hand to hand arrives first.
    if (_gift case final g?) _given(g);
    // My dish comes along, unless my partner still sits there with it.
    if (_untouched case final m? when !(together && _atTable(you))) {
      _hold(m.dish);
    }
    scene = _sceneOf(level);
    _weather = _weatherNow;
    // The house stays, other places are built again when needed.
    if (_scenes.length > 5) {
      _scenes.removeWhere((k, s) => s != scene && !k.startsWith('home'));
    }
    final l = scene.level;
    _mover = l.motion?.call();
    _moving = const [];
    _swings.clear();
    scene.furnish(_draft ?? _space.placed);
    me
      ..stop()
      ..busy = null
      ..pos = scene.walk.nearest(at ?? l.start)
      ..face = facing;
    _armed = false;
    _arrivedAt = me.pos;
    _sceneNo++;
    _frame = null;
    _clearTable();
    _gift = null;
    _then = null;
    // Whatever the two of you were doing was somewhere else.
    _letGo();
    _waiting = null;
    _yaw = yaw ?? (l.outdoors || l.dim ? 0 : .35);
    _pitch = l.pitch;
    _dist = l.distance;
    _before = null;
    _yawSpeed = 0;
    _focus = me.pos;
    camera
      ..yaw = _yaw
      ..pitch = _pitch
      ..dist = _dist
      ..target = V3(me.pos.dx, 1.3, me.pos.dy);
    for (final w in scene.lines) {
      w.aim(camera.eye, _focus, 1);
    }
    scene.clearView(camera.eye, _focus, 1);
    _near.value = const [];
    _placePartner();
  }

  /// Through a door, or over the map: fades out, builds the place in the dark
  /// and fades in again, so nothing stutters while it can be seen.
  ///
  /// [yaw] is where the camera looks from then; its usual place without.
  Future<void> travel(
    String to, {
    Offset? at,
    double? facing,
    double? yaw,
  }) async {
    if (_travelling) return;
    if (to == scene.level.id) {
      setState(() {
        _panel = null;
        _tasksOpen = _menuOpen = false;
        _full = _Full.none;
      });
      _say('You are already there');
      return;
    }
    story.finish();
    setState(() {
      _travelling = true;
      _veil = true;
      _panel = null;
      _tasksOpen = _menuOpen = false;
      _full = _Full.none;
      if (_decorating) _leaveDecorating();
    });
    me.stop();
    _stick = Offset.zero;
    unawaited(_sounds.play('door', volume: .4));
    final still = reducedMotion(context);
    await Future<void>.delayed(Duration(milliseconds: still ? 40 : 260));
    if (!mounted) return;
    final next = _sceneOf(to)..furnish(_space.placed);
    for (final a in next.areas) {
      for (final _ in a.prepare()) {
        await Future<void>.delayed(Duration.zero);
        if (!mounted) return;
      }
    }
    setState(() {
      _enter(to, at: at, facing: facing ?? math.pi, yaw: yaw);
      _veil = false;
    });
    unawaited(_sendPosition());
    await Future<void>.delayed(Duration(milliseconds: still ? 0 : 200));
    if (!mounted) return;
    setState(() => _travelling = false);
    _visited();
    if (to == 'cinema') unawaited(FilmReady.posters());
    final beats = arrivals[to];
    if (beats != null && !_settings.seenScenes.contains('at:$to')) {
      _settings.markSeen('at:$to');
      await story.play(beats);
    } else {
      _say('${scene.level.name} · ${_weather.title}');
    }
  }

  /// The song that belongs to a place. It plays when you walk in; after it the
  /// others take turns again.
  String? _songOf(String level) {
    final night = _weather.sky.night;
    // Outside it is the weather one listens to, and what year is coming.
    final out = _sceneOf(level).level.outdoors;
    if (out && _weather.song != null) return _weather.song;
    if (NewYear.season() && (level == 'town' || level == 'home')) {
      return 'song_auld';
    }
    return switch (level) {
      'home' || 'home2' => night ? 'song_lamps' : 'song_picnic',
      'town' => night ? 'song_lamps' : 'song_stroll',
      'cafe' => 'song_cafe',
      'hiromitsu' => 'song_garden',
      'mall' => 'song_sunny',
      'mall2' => 'song_arcade',
      'cinema' => 'song_stars',
      'beach' => 'song_waves',
      'fair' => 'song_carousel',
      _ => null,
    };
  }

  void _visited() {
    final id = scene.level.id;
    final song = _songOf(id);
    if (song != null) unawaited(BackgroundMusic.instance.suit(song));
    if (_lifeKnown && !_life.places.contains(id)) {
      unawaited(_change((w, _) => Life.visit(w, todayKey(), id), quiet: true));
    }
  }

  Future<void> _goToThem() async {
    final spot = _theirSpot;
    final level = _theirLevel;
    if (level == scene.level.id) {
      final bed = _partner == Partner.asleep ? you.busy?.on : null;
      _walkTo(bed == null ? _beside(you.pos) : _frontOf(bed, from: me.pos));
      return;
    }
    final s = _sceneOf(level);
    await travel(
      level,
      at: spot == null
          ? null
          : s.walk.nearest(spot + const Offset(1.4, .6), from: s.level.start),
    );
  }

  Offset _beside(Offset p) {
    final d = me.pos - p;
    final by = d.distance < .1 ? const Offset(0, 1) : d / d.distance;
    return scene.walk.nearest(p + by * 1.5, from: me.pos);
  }

  // --- the two of us ----------------------------------------------------------------

  /// The last I heard of them, and who walks the way it says.
  Footstep? _theirs;
  final _steps = StepSender(), _ghost = StepFollower();

  /// The photobooth is counting down.
  bool _posing = false;

  /// What we have each chosen in the photobooth; null outside of it.
  BoothTalk? _boothTalk;
  final _theirBooth = ValueNotifier<BoothTalk?>(null);
  Timer? _boothTimer;

  /// The last photos of us both that I was asked to, and the last strip that
  /// was printed of us, as far as this phone knows.
  int _shootSeen = 0, _printSeen = 0;

  /// Tells my partner what I chose, a few choices at a time.
  void _tellBooth(BoothTalk? t) {
    if (t == _boothTalk) return;
    _boothTalk = t;
    _shootSeen = math.max(_shootSeen, t?.shoot?.id ?? 0);
    _boothTimer ??= Timer(const Duration(milliseconds: 150), () {
      _boothTimer = null;
      if (mounted) unawaited(_sendPosition());
    });
  }

  /// What my partner says about the booth, if they are in it where I am.
  void _hearBooth(Footstep s) {
    final was = _theirBooth.value;
    final now = s.level == scene.level.id ? s.booth : null;
    _theirBooth.value = now;
    if (now?.shoot case final shoot? when !now!.solo) _joinShoot(shoot);
    if (was != null || now == null || _full == _Full.booth) return;
    if (together && _free) _say('${_them.displayName} is in the photobooth');
  }

  /// My partner is in the photobooth: straight in with them.
  (double, Prompt)? _joinBooth() {
    if (!together || _theirBooth.value == null) return null;
    final s = scene.uses.where((u) => u.$2.panel == Panel.booth).firstOrNull;
    if (s == null) return null;
    return (
      -2,
      Prompt(
        'join/booth',
        'Photos with ${_them.displayName}',
        Icons.photo_camera_rounded,
        () => _enterBooth(s.$1),
        s.$1.pos + const V3(0, 3, 0),
      ),
    );
  }

  void _enterBooth(Standing s) {
    if (!_free) return;
    HapticFeedback.selectionClick();
    me
      ..stop()
      ..pos = _frontOf(s, from: me.pos)
      ..face = headingOf(me.pos, Offset(s.pos.x, s.pos.z));
    setState(() => _full = _Full.booth);
  }

  /// My partner began to take photos of us both: here too. Once for each strip,
  /// so whoever walks out in the middle is not pulled back in.
  void _joinShoot(BoothShoot shoot) {
    if (shoot.id <= _shootSeen || !_started || !together) return;
    _shootSeen = shoot.id;
    if (_full == _Full.booth) return;
    if (_free && _panel == null && !_tasksOpen && !_menuOpen) {
      setState(() => _full = _Full.booth);
    } else {
      _say('${_them.displayName} is taking photos of you two');
    }
  }

  /// A strip of us both came out while I was somewhere else.
  void _heardPrint(StripCard card) {
    if (card.at <= _printSeen) return;
    _printSeen = card.at;
    if (_full != _Full.booth && _started) {
      _say('A new strip of you two is in Photo strips');
    }
  }

  Offset? get _theirSpot {
    final s = _theirs;
    return s?.level == _theirLevel ? s?.pos : null;
  }

  /// Follows what the providers say about my partner.
  void _follow(String? where, bool online) {
    final level = where ?? bedroomLevel;
    final next = where != null
        ? (level == scene.level.id ? Partner.here : Partner.away)
        : online
        ? Partner.home
        : Partner.asleep;
    if (next == _partner && level == _theirLevel) return;
    final came = next == Partner.here && _partner != Partner.here && _started;
    _partner = next;
    _theirLevel = level;
    _placePartner();
    if (came) unawaited(_sendPosition());
    if (_wantJoin && next == Partner.away && _started) {
      // The news of where they are came in after the doors had opened.
      _wantJoin = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_goToThem());
      });
    }
    if (came) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _free) _say('${_them.displayName} is here');
      });
    }
  }

  /// Puts them where they are, without walking there.
  void _placePartner() {
    you
      ..stop()
      ..busy = null;
    _theirFood();
    if (_theirLevel != scene.level.id) return;
    switch (_partner) {
      case Partner.asleep:
        final bed = scene
            .areaNamed(bedroomRoom)
            ?.all
            .where((s) => s.id == bedId)
            .firstOrNull;
        if (bed == null) return;
        // On the side of the bed that is free.
        final mine = me.busy;
        final taken = mine?.on.key == bed.key ? mine!.seat : 0;
        you
          ..busy = Busy(bed, usesOf[bedId]!, taken == 1 ? 0 : 1)
          ..pos = Offset(bed.pos.x, bed.pos.z);
      case Partner.home:
        you
          ..pos = scene.walk.nearest(const Offset(6.4, -5.2))
          ..face = .3;
      case Partner.here || Partner.away:
        final p = _theirSpot;
        you.pos = p == null
            ? scene.walk.nearest(scene.level.start + const Offset(1.4, 0))
            : scene.walk.nearest(p);
        _theirBusy();
    }
  }

  /// What they hold, and how far they are with eating it.
  void _theirFood() {
    final s = _theirs;
    if (s == null || (_partner != Partner.here && _partner != Partner.away)) {
      you
        ..hands.clear()
        ..eating = null;
      return;
    }
    // Something is on its way between us: the next message knows about it.
    if (_gift != null) return;
    you.hands.copy(Hands.of(s.hands));
    final hand = you.hands.toEat, dish = you.hands[hand];
    final since = s.eats == 0 ? -1.0 : (SharedClock.ms - s.eats) / 1000;
    if (dish == null || since < 0 && s.eats == 0) {
      you.eating = null;
      return;
    }
    final start = _clock.value - math.max(0, since);
    final was = you.eating;
    if (since >= Eating.secondsOf(dish)) {
      you.eating = null;
    } else if (was == null || (was.start - start).abs() > .5) {
      you.eating = Eating(dish, start, hand: hand);
    }
  }

  void _theirBusy() {
    final code = _theirs?.busy ?? '';
    you.busy = null;
    if (!code.contains('|')) return;
    final cut = code.lastIndexOf('|');
    final on = scene.find(code.substring(0, cut));
    final use = on == null ? null : usesOf[on.id];
    if (on == null || use == null) return;
    final seat = int.tryParse(code.substring(cut + 1)) ?? 0;
    // Without a seat they are where they said, not where they had got to here.
    final at = use.seats.isEmpty ? _theirSpot : null;
    if (at != null) you.pos = at;
    you
      ..busy = Busy(on, use, seat)
      ..way = []
      ..since = _clock.value;
    you
      ..face = _theirs!.face
      ..began = _theirs!.ride;
    _theirRide();
  }

  /// Where my partner says they are.
  void _onPosition(LiveDoc doc) {
    final s = Footstep.decode(doc.data, widget.uid);
    if (s == null) return;
    final last = _theirs;
    _theirs = s;
    _hearBooth(s);
    _theirFood();
    if (_partner == Partner.here) _hearCarry(s);
    if (_partner != Partner.here) return;
    // They are where I am.
    if (_act != null || _gift != null || (_carry != null && _iSteer)) {
      if (s.carry == null) _missed = s;
      return;
    }
    _missed = null;
    if (_theirSpot == null || s.at == last?.at) return;
    _putThere(s, jump: last == null);
  }

  /// My partner is where [s] says.
  void _putThere(Footstep s, {bool jump = false}) {
    if (jump || (_theirSpot! - you.pos).distance > 11) {
      _placePartner();
    } else {
      _theirBusy();
    }
    if (you.busy == null) {
      _ghost.hear(s, scene.walk);
      _left = you.pos;
    }
    _makeRoom();
  }

  /// What they told while we were in the middle of something.
  Footstep? _missed;

  /// We are done with that. On a slow connection they were earlier, and may be
  /// on a seat by now: nothing would tell it again for a minute. What is from
  /// before [end], on the shared clock, is about the time before.
  void _catchUp([int end = 0]) {
    if (_close || _gift != null) return;
    final s = _missed;
    _missed = null;
    if (s == null ||
        s.at < end ||
        !identical(s, _theirs) ||
        !together ||
        _theirSpot == null) {
      return;
    }
    _putThere(s);
  }

  /// Which one of our moves was the last that is over, and the last one of
  /// theirs that I cannot join.
  int _ended = 0, _refused = 0;

  /// When I began what we are doing, as long as I am not sure that my partner's
  /// phone knows of it: only then can it cross with something of theirs.
  int? get _unheard => switch ((_carry, _act)) {
    (final c?, _) => c.known ? null : c.at,
    (_, final a?) => a.heard ? null : a.at,
    _ => null,
  };

  /// We are apart again, at once.
  void _letGo() {
    _ended = math.max(_ended, _carry?.at ?? _act?.at ?? 0);
    _act = null;
    _carry = null;
    _downSoon = false;
    me.pos = scene.walk.nearest(me.pos);
  }

  /// What I tell about who carries whom.
  CarryNote? get _carryNote {
    if (_carry case final c?) {
      return c.down != null
          ? null
          : CarryNote(c.kind.name, c.at, mine: c.mine, mirror: c.mirror);
    }
    final a = _act;
    return a == null || !a.kind.carries || _downSoon
        ? null
        : CarryNote(a.kind.name, a.at, mine: !a.swap);
  }

  /// Compares who carries whom with what their phone says, so that nobody ever
  /// hangs in the arms of somebody who put them down.
  void _hearCarry(Footstep s) {
    final note = s.carry, c = _carry;
    if (note == null) {
      if (c == null || c.down != null) return;
      if (s.at > c.at + (c.known ? 0 : CarryNote.grace)) _putDown(tell: false);
      return;
    }
    if (note.at == (c?.at ?? _act?.at)) {
      c?.known = true;
      return;
    }
    if (note.at <= _ended) return;
    final mine = _unheard, first = widget.uid.compareTo(_me) < 0;
    if (mine != null && !CarryNote.yields(mine, note.at, first: first)) return;
    final kind = Interaction.values
        .where((k) => k.name == note.kind && k.carries)
        .firstOrNull;
    final age = (SharedClock.ms - note.at) / 1000, at = s.pos;
    // They are still being lifted: it is told again when they are up.
    if (kind == null || at == null || age < carriedAt) return;
    if (_decorating || _travelling || riding || _full != _Full.none) {
      // I cannot. Their phone hears that, and puts me down.
      if (_refused != note.at && s.at > note.at + CarryNote.grace) {
        _refused = note.at;
        unawaited(_sendPosition());
      }
      return;
    }
    story.finish();
    _standUp(tell: false);
    setState(() {
      _panel = null;
      _menuOpen = false;
      _act = null;
      _then = null;
      _downSoon = false;
      _stick = Offset.zero;
      _carry = _Carry(
        kind,
        _clock.value - age,
        at: note.at,
        mine: !note.mine,
        mirror: note.mirror,
        known: true,
      );
      me.stop();
      you
        ..stop()
        ..busy = null;
      me.pos = you.pos = scene.walk.nearest(at);
      me.face = you.face = s.face;
      me.glance = you.glance = 0;
    });
    unawaited(_sendPosition());
  }

  /// We both sat down on the same seat before hearing of each other: one of the
  /// two phones, always the same one, moves over.
  void _makeRoom() {
    final b = me.busy;
    if (b == null || you.busy?.code != b.code) return;
    final seats = _rideOf(me)?.seats ?? b.use.seats.length;
    if (seats == 0 || _me.compareTo(widget.uid) > 0) return;
    if (seats > 1) {
      me
        ..busy = Busy(b.on, b.use, b.seat ^ 1)
        ..since = _clock.value;
      unawaited(_sendPosition());
    } else if (_freeSeat(b.on) case final other when other.key != b.on.key) {
      // The film goes on from the seat beside.
      me
        ..busy = Busy(other, b.use, 0)
        ..since = _clock.value;
      unawaited(_sendPosition());
    } else {
      _standUp();
      _say('${_them.displayName} was first');
    }
  }

  /// Messages on their way, and whether there is something newer to tell. On a
  /// slow connection the steps in between are left out, never the last one.
  int _onTheWay = 0;
  bool _owed = false, _gone = false;

  /// Tells where I am and where I am walking, or that I am [gone]. Once a
  /// minute as well, because an old message means that somebody left.
  Future<void> _sendPosition({bool gone = false}) async {
    if (_me.isEmpty || (!_started && !gone)) return;
    _gone = gone;
    if (_onTheWay > 2 && !gone) {
      _owed = true;
      return;
    }
    final way = me.way, walking = me.busy == null && _act == null;
    final eats = me.eating;
    final step = Footstep(
      level: gone ? '' : scene.level.id,
      at: SharedClock.ms,
      pos: me.pos,
      face: me.face % (2 * math.pi),
      busy: me.busy?.code ?? '',
      hands: me.hands.code,
      eats: eats == null
          ? 0
          : SharedClock.ms - ((_clock.value - eats.start) * 1000).round(),
      ride: riding ? me.began : 0,
      booth: _boothTalk,
      carry: _carryNote,
      way: walking ? [...way] : const [],
      speed: walking && way.isEmpty ? me.wish : Offset.zero,
    );
    _onTheWay++;
    try {
      await _repo.setLive(
        _pair,
        Footstep.docOf(_me, widget.uid),
        step.encode(_me),
      );
    } catch (_) {
      // Walking should never show an error.
    }
    _onTheWay--;
    if (_owed && mounted && !_gone) {
      _owed = false;
      unawaited(_sendPosition());
    }
  }

  /// Tells the other phone what happened here, at [at]. Whether that worked.
  Future<bool> _tell(Map<String, Object?> what, {int? at}) async {
    try {
      await _repo.editLive(
        _pair,
        'room',
        (cur) => jsonEncode({
          ...what,
          'by': _me,
          'l': scene.level.id,
          'n': at ?? SharedClock.ms,
          'gifts': ?_giftsIn(cur),
        }),
      );
      return true;
    } catch (e) {
      _fail(e);
      return false;
    }
  }

  /// The last few gifts that [data] knows of, as who gave it, when and what. A
  /// phone only hears the last message, so what was given goes along with the
  /// next ones: else it is lost when they come close after each other.
  static List<List<Object>>? _giftsIn(String? data) {
    try {
      final m = jsonDecode(data!) as Map;
      final all = [
        if (m['gifts'] case final List before)
          for (final g in before)
            if (g case [final String by, final int at, final String dish])
              <Object>[by, at, dish],
        if (m case {
          'k': 'give',
          'by': final String by,
          'n': final int at,
          'd': final String dish,
        })
          <Object>[by, at, dish],
      ];
      return all.isEmpty ? null : all.sublist(math.max(0, all.length - 6));
    } catch (_) {
      return null;
    }
  }

  /// The gifts to me in [data] that I have not had. With [old] they are from
  /// before I came in.
  void _hearGifts(String data, {required bool old}) {
    for (final g in _giftsIn(data) ?? const <List<Object>>[]) {
      if (g[0] != widget.uid || !_had.add(g[1] as int) || old) continue;
      final m = jsonDecode(data) as Map<String, dynamic>;
      // The newest is handed over; one from before is simply mine.
      _receive(m['k'] == 'give' && m['n'] == g[1] ? m : {'d': g[2]});
    }
  }

  static const _notes = {
    'kissed': 'kissed your forehead while you were asleep.',
    'tucked': 'tucked you in while you were asleep. Snug.',
  };

  /// I am in and the welcome is over; and telling what happened while I slept.
  bool _awake = false, _waking = false;

  /// The notes I have told already, also when that could not be saved.
  final _toldNotes = <int>{};

  /// What my partner did while I was asleep. Looked for again whenever news of
  /// us comes in, because that can take longer than coming through the door.
  Future<void> _readNotes() async {
    if (!_awake || _waking || !_free || _curtain) return;
    final news = [
      for (final n in _life.notes)
        if (n.by == widget.uid &&
            _notes.containsKey(n.kind) &&
            !_toldNotes.contains(n.at))
          n,
    ];
    if (news.isEmpty) return;
    _toldNotes.addAll([for (final n in news) n.at]);
    _waking = true;
    try {
      _hearts = _clock.value;
      _heartsAt = V3(me.pos.dx, 1.8, me.pos.dy);
      await story.play([
        for (final n in news) Beat.say('', '{you} ${_notes[n.kind]}'),
      ]);
      if (!mounted) return;
      // Not the ones that came in while I was reading.
      await _change(
        (w, _) => Life.readNotes(w, todayKey(), _me, told: _toldNotes),
        quiet: true,
      );
    } finally {
      _waking = false;
    }
    if (mounted) await _readNotes();
  }

  /// My partner did something while I am here: play it too.
  void _onLive(LiveDoc next) {
    final first = _lastLiveV == null, same = _lastLiveV == next.v;
    _lastLiveV = next.v;
    if (same || next.data.isEmpty) return;
    // Nobody can have given me anything before I was in.
    _hearGifts(next.data, old: first || !_ready);
    if (first) return;
    try {
      final m = jsonDecode(next.data) as Map<String, dynamic>;
      if (m['by'] == _me) return;
      // Ignore old news from before I walked in.
      final began = (m['n'] as num).toInt(), age = SharedClock.ms - began;
      if (m['k'] == 'down') {
        // However late it comes, unless it was about another time.
        final at = _carry?.at ?? _act?.at;
        if (at != null && began >= at) _putDown(tell: false);
        return;
      }
      // Also when it took long to get here: it left their hands.
      if (m['k'] == 'give') return;
      if (age.abs() > 60000) return;
      final late = (age / 1000).clamp(0.0, 1.2);
      if (!together || m['l'] != scene.level.id) return;
      if (m['k'] == 'game' || m['k'] == 'wish') {
        _cheerFor(m);
        return;
      }
      if (m['k'] == 'eat' && !_atTable(me)) {
        // They begin without me: then it is not kept for later either.
        final d = _dinner;
        if (d?.table.key == m['t'] && d!.course.index <= Course.ready.index) {
          d
            ..course = Course.eating
            ..ate = late;
        }
        return;
      }
      if (_decorating || _travelling || riding || _full != _Full.none) return;
      if (m['k'] == 'meal') {
        final dish = '${m['d']}';
        if (!hasFood(dish) || !_makeRoomForMeal(began)) return;
        setState(() => _panel = null);
        final name = dishById(dish)?.name ?? _dishName(dish);
        unawaited(_meal(dish, name, treat: true, table: '${m['t']}'));
        return;
      }
      if (m['k'] == 'eat') {
        if (_dinner?.table.key == m['t'] && _atTable(me)) {
          _dig(tell: false, late: late);
        }
        return;
      }
      final k = Interaction.values.where((i) => i.name == m['k']).firstOrNull;
      if (k == null) return;
      // We both pressed something at the same moment.
      if (_unheard case final mine?
          when !CarryNote.yields(
            mine,
            began,
            first: widget.uid.compareTo(_me) < 0,
          )) {
        return;
      }
      story.finish();
      Offset? at(String a, String b) => m[a] is num && m[b] is num
          ? Offset((m[a] as num).toDouble(), (m[b] as num).toDouble())
          : null;
      final theirs = at('mx', 'mz'), mine = at('px', 'pz');
      if (theirs != null) you.pos = scene.walk.nearest(theirs);
      if (mine != null && (mine - me.pos).distance > 3.5) {
        me.pos = scene.walk.nearest(mine);
      }
      setState(() => _panel = null);
      // What is me on their phone is them on mine.
      final mineFirst = m['s'] == true;
      _play(k, swap: !mineFirst, late: late, at: began, heard: true);
      _say(
        !mineFirst
            ? '${_them.displayName} ${k.verb} you'
            : k == Interaction.piggyback
            ? '${_them.displayName} hopped on your back'
            : '${_them.displayName} is in your arms',
      );
    } catch (_) {}
  }

  /// My partner played for a prize or made a wish close by.
  void _cheerFor(Map<String, dynamic> m) {
    final who = _them.displayName;
    if (m['k'] == 'wish') {
      _say('$who made a wish');
    } else {
      final stall = Stall.values.where((s) => s.name == m['g']).firstOrNull;
      if (stall == null) return;
      final won = m['w'] == true;
      _say(won ? '$who won at: ${stall.title}!' : '$who tried: ${stall.title}');
      if (!won) return;
    }
    unawaited(_sounds.play('chime', volume: .4));
    _hearts = _clock.value;
    _heartsAt = V3(you.pos.dx, 1.8, you.pos.dy);
  }

  // --- interactions -----------------------------------------------------------------

  /// Two seats side by side to cuddle on, if there are any close by.
  ({Seat me, Seat partner})? _seats(Offset near) {
    const good = {'sofa', 'bed', 'bigbed', 'parkbench', 'boothseat', 'log'};
    Standing? best;
    var least = 7.0;
    for (final (s, _) in scene.uses) {
      if (!good.contains(s.id)) continue;
      final d = (Offset(s.pos.x, s.pos.z) - near).distance;
      if (d < least &&
          scene
              .areaAt(near)
              .rect
              .inflate(1)
              .contains(Offset(s.pos.x, s.pos.z))) {
        least = d;
        best = s;
      }
    }
    if (best == null) return null;
    // A bed is sat on at its foot, not lain in.
    final bed = best.id.contains('bed');
    final x = bed ? .62 : usesOf[best.id]!.seats.last.x;
    final y = bed ? .84 : usesOf[best.id]!.seats.last.y;
    final z = bed
        ? best.model.boxes.fold(0.0, (z, b) => math.max(z, b.z1)) - .06
        : usesOf[best.id]!.seats.last.z;
    Seat at(double sx) {
      final p = best!.world(V3(sx, 0, z));
      return Seat(p.x, p.z, y, best.angle);
    }

    final a = at(-x), b = at(x);
    final mine =
        (Offset(a.x, a.z) - me.pos).distance <=
        (Offset(b.x, b.z) - me.pos).distance;
    return mine ? (me: a, partner: b) : (me: b, partner: a);
  }

  /// Where the two of them meet for something: half way, or as near to it as
  /// there is room for both when they step back from each other.
  Offset _meeting() {
    final mid = scene.walk.nearest((me.pos + you.pos) / 2);
    final d = you.pos - me.pos;
    final way = d.distance < .2 ? const Offset(1, 0) : d / d.distance;
    bool free(Offset p) => (scene.walk.nearest(p) - p).distance < .08;
    for (var r = 0.0; r < 2.5; r += .35) {
      for (var i = 0; i < (r == 0 ? 1 : 8); i++) {
        final at = mid + Offset.fromDirection(i * math.pi / 4, r);
        if (free(at) &&
            free(at + way * .74) &&
            free(at - way * .74) &&
            (r == 0 || scene.walk.clear(mid, at))) {
          return at;
        }
      }
    }
    return mid;
  }

  /// [late] is how long ago it began on the phone of my partner: from there on
  /// it is the same moment of it on both.
  void _play(
    Interaction k, {
    required int at,
    bool swap = false,
    bool heard = false,
    double late = 0,
  }) {
    HapticFeedback.mediumImpact();
    _standUp(tell: false);
    me.stop();
    you.stop();
    if (you.busy != null) {
      you
        ..pos = _frontOf(you.busy!.on, from: you.pos)
        ..busy = null;
    }
    _then = null;
    _ended = math.max(_ended, _carry?.at ?? 0);
    _carry = null;
    _downSoon = false;
    _stick = Offset.zero;
    setState(() {
      _act = _Act(
        k,
        _clock.value - late,
        me.pos,
        you.pos,
        me.face,
        you.face,
        k == Interaction.cuddle ? _seats((me.pos + you.pos) / 2) : null,
        _meeting(),
        swap: swap,
        at: at,
        heard: heard,
        view: camera.yaw,
        room: swap
            ? roomFor(k, _them.avatar, _mine)
            : roomFor(k, _mine, _them.avatar),
      );
      _decorating = false;
      _selected = null;
    });
    _missed = null;
  }

  /// Does [k] with my partner, walking over to them first if need be.
  /// With [swap] my partner is the one who carries.
  void perform(Interaction k, {bool swap = false}) {
    if (!_free) return;
    if (riding || _theyRide) {
      _say('First off the ride');
      return;
    }
    if (_partner == Partner.asleep) {
      _say(
        scene.level.id == bedroomLevel
            ? 'Shh, ${_them.displayName} is asleep in the bedroom'
            : '${_them.displayName} is asleep at home',
      );
      return;
    }
    if (_partner == Partner.away || !_withMe) {
      _say('${_them.displayName} is ${placeText(_theirLevel)}');
      return;
    }
    final far = (me.pos - you.pos).distance;
    if (far > 3.6 || !scene.walk.clear(me.pos, you.pos)) {
      _waiting = k;
      _walkTo(
        _beside(you.pos),
        then: () {
          final w = _waiting;
          _waiting = null;
          // They may have left, or fallen asleep, while I was walking.
          if (w == null || !_withMe) return;
          if (_theyRide) {
            _say('First off the ride');
            return;
          }
          _perform(w, swap);
        },
      );
      return;
    }
    _perform(k, swap);
  }

  void _perform(Interaction k, bool swap) {
    final now = SharedClock.ms;
    _play(k, swap: swap, at: now);
    if (k == Interaction.hug) _task('hug');
    if (!together) return;
    double r(double v) => double.parse(v.toStringAsFixed(2));
    unawaited(
      _tell({
        'k': k.name,
        if (swap) 's': true,
        'mx': r(me.pos.dx),
        'mz': r(me.pos.dy),
        'px': r(you.pos.dx),
        'pz': r(you.pos.dy),
      }, at: now),
    );
  }

  ({Pose me, Pose partner}) _poses(_Act a, double local) {
    final l = camera.project(V3(a.me.dx, 0, a.me.dy), _size).at;
    final r = camera.project(V3(a.you.dx, 0, a.you.dy), _size).at;
    return posesFor(
      a.kind,
      local,
      meFrom: a.me,
      partnerFrom: a.you,
      meLeft: l.dx <= r.dx,
      seats: a.seats,
      meFacing: a.meFace,
      partnerFacing: a.youFace,
      meetAt: a.meet,
      room: a.room,
      swap: a.swap,
      view: a.view,
    );
  }

  /// They are up: from now on whoever carries walks for both.
  void _beginCarry(_Act a) {
    final p = _poses(a, carriedAt);
    final by = a.swap ? p.partner : p.me, on = a.swap ? p.me : p.partner;
    final walks = !a.swap || !together ? me : you;
    setState(() {
      _carry = _Carry(
        a.kind,
        a.start,
        at: a.at,
        mine: !a.swap,
        known: a.heard || _theirs?.carry?.at == a.at,
        mirror:
            a.kind == Interaction.bridal && math.sin(on.facing - by.facing) < 0,
      );
      me.stop();
      you.stop();
      me.pos = you.pos = Offset(by.x, by.z);
      me.face = you.face = by.facing;
      walks.walked = 0;
      me.glance = you.glance = 0;
      _act = null;
    });
    if (_downSoon) {
      _putDown(tell: false);
    } else {
      unawaited(_sendPosition());
    }
  }

  /// Puts down whoever is carried, on both phones.
  void _putDown({bool tell = true}) {
    if (tell && together) unawaited(_tell({'k': 'down'}));
    final c = _carry;
    if (c == null) {
      _downSoon = _act?.kind.carries ?? false;
      if (_downSoon) _ended = math.max(_ended, _act!.at);
      return;
    }
    if (c.down != null) return;
    _ended = math.max(_ended, c.at);
    me.stop();
    you.stop();
    _stick = Offset.zero;
    setState(() {
      c
        ..turnTo = roomToPutDown(
          c.kind,
          me.pos,
          me.face,
          (p) => (scene.walk.nearest(p) - p).distance < .08,
        )
        ..down = _clock.value;
    });
  }

  ({Pose me, Pose partner}) _carryPoses(_Carry c, double t) {
    final down = c.down, w = _iSteer ? me : you;
    final clock = carryClock(t - c.start);
    final p = down != null
        ? putDownPoses(
            c.kind,
            t - down,
            at: me.pos,
            face: me.face,
            turnTo: c.turnTo,
            clock: clock,
            mirror: c.mirror,
          )
        : carryPoses(
            c.kind,
            at: me.pos,
            face: me.face,
            t: clock,
            stride: w.stride,
            mirror: c.mirror,
            blinkMe: blinkAt(t, 0),
            blinkThem: blinkAt(t, 1),
          );
    return c.mine ? p : (me: p.partner, partner: p.me);
  }

  /// They stand again.
  void _finishCarry(_Carry c) {
    final p = _carryPoses(c, c.down! + putDownSeconds);
    setState(() {
      _carry = null;
      me
        ..pos = scene.walk.nearest(Offset(p.me.x, p.me.z))
        ..face = p.me.facing;
      you
        ..pos = scene.walk.nearest(Offset(p.partner.x, p.partner.z))
        ..face = p.partner.facing;
    });
    _stayFaced();
    _catchUp();
    unawaited(_sendPosition());
  }

  /// The last I heard of them when we were done: what it says about where they
  /// look is from before, and they are looking at me now.
  Footstep? _stale;

  /// Eye to eye, with heads straight, until one of us goes on.
  void _stayFaced() {
    _stale = _theirs;
    me.glance = you.glance = 0;
  }

  void _finishAct(_Act a) {
    final end = _poses(a, a.kind.seconds - .001);
    setState(() {
      me
        ..face = end.me.facing
        ..pos = scene.walk.nearest(Offset(end.me.x, end.me.z));
      // Unless they are in bed by now, or back on a seat.
      if (you.busy == null) {
        you
          ..face = end.partner.facing
          ..pos = scene.walk.nearest(Offset(end.partner.x, end.partner.z));
      }
      _act = null;
    });
    _stayFaced();
    _catchUp(a.at + (a.kind.seconds * 1000).round());
    unawaited(_sendPosition());
  }

  /// Chooses what you two do when a Double HUSS happens.
  Future<void> _pickDoubleHussMove() => showDialog<void>(
    context: context,
    builder: (context) => ListenableBuilder(
      listenable: _settings,
      builder: (context, _) {
        final current = doubleHussMoveOf(_settings.doubleHussMove);
        return AlertDialog(
          title: const Text('Double HUSS move'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What you two do when you HUSS each other at the same time.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final k in Interaction.values)
                      ChoiceChip(
                        avatar: Icon(k.icon, size: 18),
                        label: Text(k.label),
                        selected: k == current,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          _settings.setDoubleHussMove(k.name);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        );
      },
    ),
  );

  // --- using things -----------------------------------------------------------------

  /// The floor in front of [s], as near to [from] as it gets.
  Offset _frontOf(Standing s, {Offset? from}) =>
      scene.walk.before(s, from ?? scene.level.start);

  /// Uses [s] after walking up to it, unless something stands in between.
  void _useFrom(Standing s, Use u) {
    final walk = scene.walk;
    if (walk.gapTo(me.pos, s) < 1.7 && walk.reaches(me.pos, s)) {
      _use(s, u);
    } else {
      _say('Something is in the way');
    }
  }

  void _walkTo(Offset goal, {VoidCallback? then}) {
    if (riding) return;
    _standUp();
    final way = scene.walk.path(me.pos, goal);
    _stick = Offset.zero;
    me.way = way;
    _then = then;
    if (way.isEmpty && then != null) _arrived();
  }

  void _arrived() {
    final then = _then;
    _then = null;
    then?.call();
  }

  /// How I looked at the world before I lay down.
  ({double pitch, double dist})? _before;

  /// Back to that when I am up again.
  void _lookAgain() {
    if (_before case final was?) {
      _pitch = was.pitch;
      _dist = was.dist;
      _before = null;
    }
  }

  void _standUp({bool tell = true}) {
    final b = me.busy;
    if (b == null) return;
    _lookAgain();
    me
      ..busy = null
      ..pos = _frontOf(b.on, from: me.pos);
    if (_dinner != null) {
      final alone = _partner == Partner.home && _atTable(you);
      if (alone) {
        // Nobody is there to get them up again but me.
        you
          ..pos = _frontOf(you.busy!.on, from: scene.level.start)
          ..busy = null;
      }
      _leftTable();
    }
    _taskSoon = null;
    if (tell) unawaited(_sendPosition());
  }

  void _use(Standing s, Use u) {
    if (!_free) return;
    HapticFeedback.selectionClick();
    final p = u.panel;
    if (p == null) {
      _sit(s, u);
      return;
    }
    me.face = headingOf(me.pos, Offset(s.pos.x, s.pos.z));
    switch (p) {
      case Panel.cinema:
        unawaited(_cinema(s, u));
      case Panel.wish:
        unawaited(_wish(s));
      case Panel.booth:
        setState(() => _full = _Full.booth);
      case Panel.prize:
        setState(() {
          _full = _Full.prize;
          _stall = Stall.at(s.id);
        });
      default:
        setState(() => _panel = p);
    }
  }

  @visibleForTesting
  void useForTest(Standing s, Use u) => _use(s, u);

  /// Whether something is open that the back button closes.
  @visibleForTesting
  bool get open =>
      _panel != null || _full != _Full.none || _tasksOpen || story.playing;

  @visibleForTesting
  void backForTest() => _back();

  /// What is on our table.
  @visibleForTesting
  String? get dinnerForTest => _dinner?.dish;

  /// Whether I am the first of the two on a strip.
  @visibleForTesting
  bool get meFirstForTest => _me.compareTo(widget.uid) < 0;

  @visibleForTesting
  void standForTest(Offset at) => me
    ..stop()
    ..pos = scene.walk.nearest(at);

  /// How many seconds the interaction that plays now has been going on.
  @visibleForTesting
  double get actFor => _act == null ? -1 : _clock.value - _act!.start;

  @visibleForTesting
  void walkForTest(Offset goal) => _walkTo(goal);

  /// Why there can be no photo of the two of us now, or null when there can.
  String? get _nobodyBeside => together
      ? null
      : _partner == Partner.away
      ? '${_them.displayName} is at ${placeById(_theirLevel).name}. Meet up '
            'first for a strip of you both.'
      : '${_them.displayName} is not in Our little world right now, so there '
            'can be no strip of you both.';

  /// [s], or the nearest seat like it in the cinema when my partner is in it.
  Standing _freeSeat(Standing s) {
    if (usesOf[s.id]?.panel != Panel.cinema || you.busy?.on.key != s.key) {
      return s;
    }
    double away(Standing o) =>
        (Offset(o.pos.x, o.pos.z) - Offset(s.pos.x, s.pos.z)).distance;
    return [
          for (final area in scene.areas)
            for (final o in area.all)
              if (o.id == s.id && o.key != s.key) o,
        ].fold<Standing?>(
          null,
          (best, o) => best == null || away(o) < away(best) ? o : best,
        ) ??
        s;
  }

  /// Still in [level] after something that took a while.
  bool _stillIn(String level) =>
      mounted && !_travelling && scene.level.id == level;

  void _sit(Standing s, Use u) {
    if (u.doing == Doing.ride) {
      unawaited(_board(s, u));
      return;
    }
    final taken = you.busy?.on.key == s.key ? you.busy!.seat : -1;
    var seat = 0;
    if (u.seats.isNotEmpty) {
      final open = [
        for (var i = 0; i < u.seats.length; i++)
          if (i != taken) i,
      ];
      if (open.isEmpty) {
        _say('${_them.displayName} was first');
        return;
      }
      double away(int i) {
        final p = s.world(u.seats[i]);
        return (Offset(p.x, p.z) - me.pos).distance;
      }

      seat = open.reduce((a, b) => away(a) <= away(b) ? a : b);
    }
    me
      ..stop()
      ..busy = Busy(s, u, seat)
      ..since = _clock.value;
    if (u.seats.isEmpty) me.face = headingOf(me.pos, Offset(s.pos.x, s.pos.z));
    if (u.doing == Doing.lie) {
      // From above and from the foot of the bed the faces show best.
      _before ??= (pitch: _pitch, dist: _dist);
      _yaw = turnToward(_yaw, s.angle + .2, 1);
      _pitch = math.max(_pitch, .95);
      _dist = math.min(_dist, 8.4);
    }
    _taskSoon = u.task;
    if (u.done != null) _say(u.done!);
    unawaited(_sendPosition());
    _lastNear = 0;
  }

  /// Changes what we carry around. Says what it brought; null when it failed.
  Future<LifeChange?> _change(
    LifeChange Function(WorldLife w, int coins) change, {
    bool quiet = false,
  }) async {
    if (!quiet) setState(() => _busy = true);
    LifeChange? out;
    var was = _life;
    try {
      await _repo.editLife(_pair, (cur, coins) {
        was = WorldLife.decode(cur);
        out = change(was, coins);
        return (text: out!.life.encode(), coins: out!.coins);
      });
    } catch (e) {
      if (!quiet) _fail(e);
      out = null;
    }
    if (!mounted) return out;
    if (!quiet) setState(() => _busy = false);
    final o = out;
    if (o == null) return null;
    _life = o.life;
    final fresh = o.life.done.difference(was.on(o.life.day).done);
    if (fresh.isNotEmpty) {
      final t = dailyTasks.firstWhere((t) => t.id == fresh.first);
      final all = tasksOf(o.life.day).every((t) => o.life.done.contains(t.id));
      unawaited(_sounds.play('chime'));
      _say(
        all
            ? 'All three done today! $allTasksCoins coins more'
            : 'Done: ${t.text}, $taskCoins coins',
      );
    } else if (o.coins > 0) {
      unawaited(_sounds.play('coin'));
    }
    if (o.life.level > was.level) unawaited(_levelUp(o.life.level));
    return o;
  }

  Future<void> _levelUp(int level) async {
    // What brought it (a meal, a wish) may be about to begin its own scene.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    // Not in the middle of something else.
    for (var i = 0; i < 40 && mounted && !_free; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    if (!mounted || !_free) return;
    unawaited(_sounds.play('chime'));
    await story.play([
      Beat(
        title: 'Level $level',
        text: '${levelName(level)}. The town chipped in $levelCoins coins.',
        seconds: 3,
      ),
    ]);
  }

  void _task(String id) {
    final day = todayKey();
    if (!tasksOf(day).any((t) => t.id == id)) return;
    if (_life.on(day).done.contains(id)) return;
    unawaited(_change((w, _) => Life.task(w, day, id), quiet: true));
  }

  // --- scenes -----------------------------------------------------------------------

  /// Counts the scenes, so one that was cut short does not clear away the next.
  int _sceneNo = 0;

  Offset _spotOf(Area a, Extra e) => a.rect.center + Offset(e.x, e.z);

  Future<void> _talk(Area a, Extra e) async {
    final p = cast[e.id];
    if (p == null || !_free) return;
    final day = todayKey(), at = _spotOf(a, e);
    final heard = _life.friends[e.id] ?? 0;
    final news = heard < p.chapters.length && !_life.on(day).met.contains(e.id);
    me
      ..stop()
      ..face = headingOf(me.pos, at);
    final mid = Offset.lerp(at, me.pos, .4)!, n = ++_sceneNo;
    setState(() {
      _frame = Shot(
        mid.dx,
        mid.dy,
        e.facing + (scene.level.outdoors ? .35 : .5),
        .2,
        6.4,
        y: 1.75,
      );
    });
    final small = [...p.small, if (NewYear.season()) ...newYearTalk];
    final said = small[(heard + DateTime.now().minute) % small.length];
    await story.play(news ? p.chapters[heard] : [Beat.say(p.name, said)]);
    if (!mounted) return;
    if (n == _sceneNo) _frame = null;
    if (news) {
      final o = await _change(
        (w, _) => Life.talk(w, day, e.id, p.chapters.length),
        quiet: true,
      );
      if (o != null && o.coins >= storyCoins && mounted) {
        _say('${p.name} gave you $storyCoins coins');
      }
    }
  }

  /// My partner is fast asleep.
  Future<void> _sleeper() async {
    final b = you.busy;
    if (b == null || !_free) return;
    final head = b.on.world(V3(b.use.seats[b.seat].x, 0, -1));
    me
      ..stop()
      ..face = headingOf(me.pos, Offset(head.x, head.z));
    final n = ++_sceneNo;
    setState(() {
      _frame = Shot(head.x, head.z, b.on.angle + .7, .42, 6.2, y: 1.1);
    });
    final snug = _life.tuckedBy(_me);
    final picked = await story.play([
      Beat.say(
        '',
        snug
            ? '{you} is fast asleep, all snug under the blanket.'
            : '{you} is fast asleep. The blanket has slipped down.',
        answers: [
          if (!snug)
            const Answer('Tuck them in', [
              Beat.say('', 'You pull the blanket up to the chin...'),
            ], id: 'tucked'),
          const Answer('Kiss their forehead', [
            Beat.say('', 'Very, very softly. {you} smiles without waking up.'),
          ], id: 'kissed'),
          const Answer('Let them sleep', []),
        ],
      ),
    ]);
    if (!mounted) return;
    if (picked.isEmpty) {
      if (n == _sceneNo) _frame = null;
      return;
    }
    final kind = picked.first;
    // Kept with everything else the two of us have, so it is still there
    // whenever they wake up, and both a kiss and the blanket are told.
    final o = await _change(
      (w, _) => Life.leaveNote(w, todayKey(), _me, kind, SharedClock.ms),
    );
    if (!mounted) return;
    if (o != null) {
      if (kind == 'tucked') _tuckedAt = _clock.value;
      _hearts = _clock.value;
      _heartsAt = V3(head.x, 1.6, head.z);
      unawaited(_sounds.play('pop', volume: .5));
      _say('${_them.displayName} will read about it when they wake up');
      // Stay and look for a moment.
      await Future<void>.delayed(const Duration(milliseconds: 1800));
      if (!mounted) return;
    }
    if (n == _sceneNo) _frame = null;
  }

  /// When I pulled the blanket up.
  double _tuckedAt = -10;

  double _hearts = -10;
  V3 _heartsAt = const V3(0, 0, 0);

  Future<void> _wish(Standing s) async {
    if (_busy) return;
    if (_life.on(todayKey()).wishes.contains(_me)) {
      _say('One wish a day. Come back tomorrow!');
      return;
    }
    final n = 1 + math.Random().nextInt(8);
    final o = await _change((w, _) => Life.wish(w, todayKey(), _me, n));
    if (o == null || !mounted) return;
    _hearts = _clock.value;
    _heartsAt = V3(s.pos.x, 1, s.pos.z);
    if (together) unawaited(_tell({'k': 'wish'}));
    final words = wishTalk[math.Random().nextInt(wishTalk.length)];
    await story.play([Beat.say('', words)], n: '$n');
  }

  static const _tables = {'longtable', 'chabudai', 'roundtable'};
  static const _chairs = {
    'chair',
    'chairred',
    'chairmint',
    'zabuton',
    'boothseat',
  };

  /// A table with two places, near me or named by my partner's phone.
  ({Standing table, List<Busy> seats})? _table(String? key) {
    ({Standing table, List<Busy> seats})? best;
    var least = double.infinity;
    final all = [for (final a in scene.areas) ...a.all];
    for (final t in all) {
      if (!_tables.contains(t.id) || (key != null && t.key != key)) continue;
      final at = Offset(t.pos.x, t.pos.z);
      final d = (at - me.pos).distance;
      if (d >= least) continue;
      final seats = <(double, Busy, Offset)>[];
      for (final s in all) {
        if (!_chairs.contains(s.id)) continue;
        final u = usesOf[s.id]!;
        for (var i = 0; i < u.seats.length; i++) {
          final p = s.world(u.seats[i]);
          final o = Offset(p.x, p.z);
          if ((o - at).distance < 2.5) {
            seats.add(((o - at).distance, Busy(s, u, i), o));
          }
        }
      }
      if (seats.length < 2) continue;
      seats.sort((a, b) => a.$1.compareTo(b.$1));
      // The second place is the closest one across from the first.
      final one = seats.first;
      final two = seats
          .skip(1)
          .reduce(
            (a, b) =>
                (a.$3 - one.$3).distance - a.$1 >=
                    (b.$3 - one.$3).distance - b.$1
                ? a
                : b,
          );
      least = d;
      best = (table: t, seats: [one.$2, two.$2]);
    }
    return best;
  }

  /// What a dish from our own kitchen is called.
  static String _dishName(String dish) =>
      recipes.where((r) => r.dish == dish).firstOrNull?.name ?? 'Dinner';

  Future<void> _cook(Recipe r) async {
    final first = !_life.cooked.contains(r.id), level = scene.level.id;
    final o = await _change((w, _) => Life.cook(w, todayKey(), r));
    if (o == null || !mounted) return;
    setState(() => _panel = null);
    if (first) _say('First time making ${r.name.toLowerCase()}!');
    if (_stillIn(level)) {
      await _serve(r.dish, r.name);
    } else {
      _keep(r.dish);
    }
  }

  Future<void> _cinema(Standing s, Use u) async {
    final now = SharedClock.ms;
    final t = _life.ticket;
    if (t == null || Life.over(t, now, filmById(t.film).length)) {
      // They can be bought from the seat too; the film then begins.
      _sit(_freeSeat(s), u);
      setState(() => _panel = Panel.tickets);
      return;
    }
    if (!_settings.showOnline && filmById(t.film).forTwo) {
      // Their phone would never hear that I am here, and wait for ever.
      _say(
        'Turn on "Show when I am online" in Settings > Privacy first, so '
        '${_them.displayName} can see that you are here.',
      );
      return;
    }
    final level = scene.level.id;
    final o = await _change(
      (w, _) => Life.sitDown(
        w,
        todayKey(),
        _me,
        now,
        filmById(w.ticket?.film ?? t.film).length,
      ),
    );
    if (o == null || !_stillIn(level)) return;
    _sit(_freeSeat(s), u);
    setState(() {
      _showing = o.life.ticket;
      _full = _Full.cinema;
    });
  }

  /// The other one has a seat in the cinema, like me.
  bool get _besideMe => together && you.busy?.use.panel == Panel.cinema;

  /// The ticket of the film I am watching, as it is now: it stops and goes on,
  /// and before it begins it can become one for another film. The last I knew
  /// when the other phone has already seen the end.
  Ticket get _seen {
    final now = _life.ticket, mine = _showing!;
    if (now == null || (now.film != mine.film && !mine.idle)) return mine;
    return _showing = now;
  }

  /// I leave the cinema: the film stops for both, and waits for me. One that the
  /// other one began alone just goes on.
  void _leaveFilm() {
    final t = _seen, both = filmById(t.film).forTwo || _besideMe;
    unawaited(_holdMine());
    setState(() => _full = _Full.none);
    _standUp();
    if (Life.over(t, SharedClock.ms, filmById(t.film).length)) return;
    if (t.alone != null && t.alone != _me) return;
    if (t.at(SharedClock.ms) > 0) {
      _say(both ? 'Paused. It waits for you both' : 'Paused. It waits for you');
    }
  }

  /// Stops the film I am leaving. Without a connection it is said again until it
  /// is known, also after I left the world: nobody else stops one that I watch
  /// alone, and the ticket would run out.
  Future<void> _holdMine() async {
    final t = _seen, stays = _besideMe ? widget.uid : null;
    if (t.alone != null && t.alone != _me) return;
    final length = filmById(t.film).length, at = t.at(SharedClock.ms);
    var again = false;
    while (!Life.over(t, SharedClock.ms, length)) {
      final o = await _change(
        (w, _) => Life.holdFilm(
          w,
          todayKey(),
          t.film,
          at,
          gone: _me,
          stays: stays,
          // Not one that went on or began again in the meantime.
          showing: again ? t.start : null,
        ),
        quiet: true,
      );
      if (o != null || t.idle) return;
      again = true;
      await Future<void>.delayed(const Duration(seconds: 3));
    }
  }

  Future<void> _filmOver() async {
    final film = _showing?.film ?? '';
    final start = _showing == null ? null : _seen.start;
    setState(() => _full = _Full.none);
    // Else I would seem to be watching, for whoever goes on.
    _standUp();
    final o = await _change(
      (w, _) => Life.endFilm(w, todayKey(), film, start: start),
      quiet: true,
    );
    if (o != null && mounted && o.coins == 0) {
      _say('That was ${filmById(film).name}');
    }
  }

  // --- clothes ----------------------------------------------------------------------

  Future<void> _wear(MatchLook look, int half, {bool answer = false}) async {
    final p = ref.read(sessionProvider).profile;
    if (p == null || _busy) return;
    if (!(ref.read(onlineProvider).value ?? true)) {
      // It would wait for a connection without ever saying so.
      _say('No connection. Reconnect and try again.');
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateProfile(
            uid: p.uid,
            displayName: p.displayName,
            status: p.status,
            avatar: look.half(half, p.avatar),
          );
    } catch (e) {
      _fail(e);
      if (mounted) setState(() => _busy = false);
      return;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _hearts = _clock.value;
    _heartsAt = V3(me.pos.dx, 1.6, me.pos.dy);
    unawaited(_sounds.play('chime'));
    if (answer) {
      await _change(
        (w, _) => Life.endAsk(w, todayKey(), wore: true),
        quiet: true,
      );
      if (mounted) _say('You two match!');
      return;
    }
    final match = AvatarConfig.matchOf(look.half(half, p.avatar), _them.avatar);
    if (match != null) {
      _say('You two match!');
      return;
    }
    await _change(
      (w, _) => Life.askMatch(w, todayKey(), _me, look.name, half),
      quiet: true,
    );
    if (mounted) _say('Asked ${_them.displayName} to wear the other half');
  }

  // --- decorating -------------------------------------------------------------------

  bool get _canDecorate => scene.areas.any((a) => a.room.yours);

  void _decorate(bool on) {
    if (on) _standUp();
    setState(() {
      _decorating = on;
      _selected = null;
      _menuOpen = false;
      if (!on) _leaveDecorating();
    });
    if (on) {
      me.stop();
      _pitch = .86;
      _dist = 15;
    }
  }

  void _leaveDecorating() {
    // A piece may have landed on my toes.
    me.pos = scene.walk.nearest(me.pos);
    _decorating = false;
    _selected = null;
    _pitch = scene.level.pitch;
    _dist = scene.level.distance;
  }

  /// The room being decorated: the one I am in, or the nearest that is ours.
  Area get _room {
    final here = scene.areaAt(me.pos);
    if (here.room.yours) return here;
    return scene.areas
        .where((a) => a.room.yours)
        .reduce(
          (a, b) =>
              (a.rect.center - me.pos).distance <=
                  (b.rect.center - me.pos).distance
              ? a
              : b,
        );
  }

  /// Saves what happened to the piece [only].
  Future<void> _save(List<PlacedItem> placed, String only) async {
    setState(() => _draft = placed);
    try {
      await _repo.savePlacement(_pair, placed, only: only);
      PlacedItem? of(List<PlacedItem> all) =>
          all.where((p) => p.id == only).firstOrNull;
      final want = of(placed);
      await untilArrived(() {
        if (!mounted || !identical(_draft, placed)) return true;
        final has = of(_space.placed);
        if (has == null || want == null) return has == want;
        return has.room == want.room &&
            has.r == want.r &&
            (has.x - want.x).abs() < .01 &&
            (has.y - want.y).abs() < .01;
      });
    } catch (e) {
      _fail(e);
    } finally {
      if (mounted && identical(_draft, placed)) setState(() => _draft = null);
    }
  }

  Future<void> _buy(RoomItem item, {bool shop = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final area = shop ? _sceneOf(bedroomLevel).areaNamed(livingRoom)! : _room;
      if (shop) _sceneOf(bedroomLevel).furnish(_space.placed);
      final at = suggestSpot(area, furnitureFor(item.id));
      await _repo.buyItem(
        _pair,
        itemId: item.id,
        price: item.price,
        at: PlacedItem(id: item.id, x: at.x, y: at.y, room: _roomName(area)),
      );
      HapticFeedback.mediumImpact();
      unawaited(_sounds.play('coin'));
      if (!mounted) return;
      if (shop) {
        _say('${item.name} is in the living room at home');
      } else {
        setState(() => _selected = item.id);
      }
    } catch (e) {
      _fail(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _roomName(Area a) => a.room.id == livingRoom ? '' : a.room.id;

  Future<void> _place(RoomItem item, List<PlacedItem> placed) async {
    final area = _room;
    final spot = suggestSpot(area, furnitureFor(item.id));
    HapticFeedback.lightImpact();
    setState(() => _selected = item.id);
    await _save([
      ...placed,
      PlacedItem(id: item.id, x: spot.x, y: spot.y, room: _roomName(area)),
    ], item.id);
  }

  /// The thing of ours, or anything that passes [test], under a finger.
  Standing? _pick(Offset at, bool Function(Standing) test) {
    Standing? best;
    var bestDepth = double.infinity;
    for (final a in scene.areas) {
      for (final s in a.all) {
        if (!test(s)) continue;
        final c = camera.project(
          s.pos + V3(0, math.min(s.model.height, 2.4) / 2, 0),
          _size,
        );
        if (c.depth < 1) continue;
        final px = camera.focal(_size) / c.depth;
        final r = (math.min(s.model.radius, 1.7) + .2) * px;
        if ((c.at - at).distance < r && c.depth < bestDepth) {
          best = s;
          bestDepth = c.depth;
        }
      }
    }
    return best;
  }

  /// Whether a finger at [at] is on the person standing at [who].
  bool _touches(Offset who, Offset at) {
    final c = camera.project(V3(who.dx, 1.35, who.dy), _size);
    if (c.depth < 1) return false;
    final unit = camera.focal(_size) / c.depth;
    final d = at - c.at;
    return d.dx.abs() < unit * .8 && d.dy.abs() < unit * 1.4;
  }

  // --- fingers ----------------------------------------------------------------------

  void _scaleStart(ScaleStartDetails d) {
    _zoomBase = _dist;
    _yawSpeed = 0;
    _moved = false;
    _dragging = null;
    if (!_decorating) return;
    final hit = _pick(d.localFocalPoint, (s) => s.mine != null);
    setState(() {
      _selected = hit?.id;
      _dragging = hit?.id;
      // One that is still being saved counts too.
      if (hit != null) _draft = [...(_draft ?? _space.placed)];
    });
  }

  void _scaleUpdate(ScaleUpdateDetails d) {
    if (story.playing) return;
    if (d.pointerCount >= 2) {
      _dist = (_zoomBase / d.scale).clamp(6.5, 24.0);
      return;
    }
    final id = _dragging;
    if (id != null && _draft != null) {
      final f = camera.floorAt(d.localFocalPoint, _size);
      if (f == null) return;
      final at = Offset(f.x, f.z), area = scene.areaAt(at);
      if (!area.room.yours) return;
      _moved = true;
      final (x, y) = WorldScene.fractions(area, at);
      setState(() {
        _draft = [
          for (final p in _draft!)
            p.id == id ? p.moved(x, y, room: _roomName(area)) : p,
        ];
      });
      return;
    }
    _yaw -= d.focalPointDelta.dx * .007;
    _pitch = (_pitch + d.focalPointDelta.dy * .005).clamp(
      // Low enough outdoors to look up at the wheel.
      scene.level.outdoors ? .04 : .16,
      1.15,
    );
  }

  void _scaleEnd(ScaleEndDetails d) {
    final piece = _dragging;
    if (piece != null) {
      final draft = _draft;
      _dragging = null;
      if (_moved && draft != null) {
        unawaited(_save(draft, piece));
      } else {
        setState(() => _draft = null);
      }
    } else if (d.pointerCount == 0 && !reducedMotion(context)) {
      // A flick keeps the world turning for a moment.
      _yawSpeed = (-d.velocity.pixelsPerSecond.dx * .004).clamp(-3.0, 3.0);
    }
  }

  void _tap(Offset at) {
    if (_decorating && !story.playing) {
      final hit = _pick(at, (s) => s.mine != null);
      setState(() => _selected = hit?.id);
      return;
    }
    if (!_free) return;
    if (_theirLevel == scene.level.id && _touches(you.pos, at)) {
      HapticFeedback.selectionClick();
      final bed = you.busy;
      if (_partner == Partner.asleep) {
        if (bed != null) {
          _walkTo(_frontOf(bed.on, from: me.pos), then: _sleeper);
        }
      } else {
        setState(() => _menuOpen = true);
      }
      return;
    }
    for (final a in scene.areas) {
      for (final e in a.room.people) {
        final p = _spotOf(a, e);
        if (e == a.away || !_touches(p, at)) continue;
        final to = scene.walk.nearest(
          p + Offset(math.sin(e.facing), math.cos(e.facing)) * 2.4,
          from: me.pos,
        );
        _walkTo(to, then: () => _talk(a, e));
        return;
      }
    }
    final hit = _pick(
      at,
      (s) => usesOf.containsKey(s.id) && s.key != me.busy?.on.key,
    );
    if (hit != null) {
      _walkTo(
        _frontOf(hit, from: me.pos),
        then: () => _useFrom(hit, usesOf[hit.id]!),
      );
      return;
    }
    final f = camera.floorAt(at, _size);
    if (f != null) _walkTo(scene.walk.nearest(Offset(f.x, f.z), from: me.pos));
  }

  // --- every frame ------------------------------------------------------------------

  /// The same on both phones, for the wheel.
  double get _worldTime => (SharedClock.ms % (44000 * 100)) / 1000;

  void _onTick(Duration d) {
    final t = d.inMicroseconds / 1e6;
    final dt = (t - _lastTick).clamp(0.0, .1);
    _lastTick = t;
    // A film or the map covers everything: leave the phone some peace.
    if (_ready && _full == _Full.map && !_veil) _endRide();
    if (!_ready || dt <= 0 || _full != _Full.none || _veil) return;
    final still = reducedMotion(context);
    story.tick(dt, instant: still);
    _walkMe(dt, t);
    _walkThem(dt);
    _tickUmbrellas(dt, still);
    _tickFood(dt, t, still);
    _tickRides();
    _tickSwings(dt, still);
    final on = _actorPos(me);
    _moving =
        _mover?.at(_worldTime, dt, [Offset(on.x, on.z), you.pos]) ?? const [];
    final fold = still ? 1.0 : 1 - math.exp(-dt * 9);
    _tuck(me, you, fold);
    _tuck(you, me, fold);
    if (_carry == null) {
      _lookAt(me, you, dt, still);
      _lookAt(you, me, dt, still);
    } else {
      me.glance = you.glance = 0;
    }
    _film(dt, still);
    final open = still ? 1.0 : 1 - math.exp(-dt * 9);
    for (final w in scene.lines) {
      w.aim(camera.eye, _focus, open);
    }
    scene.clearView(
      camera.eye,
      _focus,
      open,
      // What either of us is on stays whole.
      keep: {?me.busy?.on, ?you.busy?.on},
    );
    final task = _taskSoon;
    if (task != null && me.busy != null && t - me.since > 2.5) {
      _taskSoon = null;
      _task(task);
    }
    if (t - _lastSky > 2) {
      _lastSky = t;
      if (me.busy == null) unawaited(_newWeather());
    }
    if (t - _lastNear > .2) {
      _lastNear = t;
      _lookAround();
    }
    _clock.value = t;
    final a = _act;
    if (a != null) {
      if (a.kind.carries && t - a.start >= carriedAt) {
        _beginCarry(a);
      } else if (t - a.start > a.kind.seconds) {
        _finishAct(a);
      }
    }
    if (_carry case final c?) {
      if (!_withMe) {
        // They are gone, out of my arms.
        setState(_letGo);
      } else if (c.down != null && t - c.down! > putDownSeconds) {
        _finishCarry(c);
      }
    }
  }

  void _walkMe(double dt, double t) {
    if (_act != null || _travelling || _gift != null) return;
    // In their arms I go where they go.
    if (_carry != null && (_carry!.down != null || !_iSteer)) return;
    var dir = Offset.zero;
    // Slower with the two of us.
    final carrying = _carry != null, top = carrying ? carryPace : 3.1;
    var speed = top;
    // Nobody steps off in mid-air.
    final held = story.playing || _panel != null || riding;
    if (!held && _stick != Offset.zero) {
      me.way = [];
      _then = null;
      _waiting = null;
      _standUp();
      final f = Offset(-math.sin(camera.yaw), -math.cos(camera.yaw));
      final r = Offset(math.cos(camera.yaw), -math.sin(camera.yaw));
      // The stick's up is the way the camera looks.
      final w = r * _stick.dx + f * (-_stick.dy);
      final len = w.distance;
      if (len > .05) {
        dir = w / len;
        speed *= math.min(1.0, len);
      }
    } else if (!held && me.way.isNotEmpty) {
      final d = me.way.first - me.pos;
      if (d.distance < math.max(.1, me.speed.distance * dt * 1.2)) {
        me.way.removeAt(0);
        if (me.way.isEmpty) {
          me.speed = Offset.zero;
          _arrived();
        }
      } else {
        dir = d / d.distance;
        speed = paceFor(leftOf(me.pos, me.way), carrying: carrying);
      }
    }
    me.wish = dir * speed;
    // Speeding up and slowing down takes a moment, as it does for legs.
    me.speed = Offset.lerp(
      me.speed,
      dir * speed,
      1 - math.exp(-dt * (dir == Offset.zero ? 14 : 10)),
    )!;
    var moved = false;
    if (me.busy == null && me.speed.distance > .08) {
      final next = scene.walk.step(me.pos, me.speed * dt);
      final went = (next - me.pos).distance;
      moved = went > me.speed.distance * dt * .2;
      if (moved) {
        me
          ..stepTo(next, dt)
          ..face = turnToward(
            me.face,
            headingOf(Offset.zero, me.speed),
            dt * 11,
          );
      } else if (me.way.isNotEmpty) {
        // Stuck on something: that is as near as it gets.
        me.way = [];
        _arrived();
      }
    }
    me.stride = moved
        ? strideAt(me.walked) * math.min(1, me.speed.distance / 1.8)
        : me.stride * math.exp(-dt * 16);
    if (!moved) me.wish = Offset.zero;
    if (_carry != null) {
      you
        ..pos = me.pos
        ..face = me.face;
    }
    if (together &&
        _steps.due(
          t,
          moving: moved,
          wish: me.wish,
          goal: me.way.isEmpty ? null : me.way.last,
        )) {
      unawaited(_sendPosition());
    }
    if (moved && !story.playing) _doors();
  }

  /// Walking onto a way out takes it.
  void _doors() {
    Exit? on;
    var least = double.infinity;
    for (final e in scene.level.exits) {
      final d = (e.at - me.pos).distance;
      if (d < least) {
        least = d;
        on = e;
      }
    }
    // The door I came out of works again once I have really left it.
    if (least > 1.2 && (me.pos - _arrivedAt).distance > 1.6) _armed = true;
    if (on != null && least < .8 && _armed && _panel == null) {
      final e = on;
      _armed = false;
      if (_carry case final c?) {
        _say(c.mine ? 'Put ${_them.displayName} down first' : 'Get down first');
        return;
      }
      // The camera turns the way the doorway does, so whichever way the stick
      // was pushed to go through is still the way on, and not back in.
      final turn =
          ((e.facing - me.face) / (math.pi / 2)).round() * (math.pi / 2);
      final yaw = _yaw + turn;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(travel(e.to, at: e.arrive, facing: e.facing, yaw: yaw));
        }
      });
    }
  }

  /// Where I last left them. Anything else that moves them (a hug, a seat, a
  /// door) puts the one they follow there too.
  Offset? _left;

  void _walkThem(double dt) {
    if (_act != null || _gift != null) return;
    if (_carry != null && (_carry!.down != null || _iSteer)) return;
    if (you.busy != null || _partner != Partner.here) {
      you.stride = 0;
      _left = null;
      return;
    }
    if (_left != you.pos) _ghost.jump(you.pos);
    _ghost.tick(dt, scene.walk);
    final from = you.pos, next = _ghost.chase(from, dt);
    final went = (next - from).distance;
    if (_ghost.moving || went > .25 * dt) {
      you
        ..stepTo(next, dt)
        ..stride = strideAt(you.walked + went) * math.min(1, went / dt / 1.8);
      if (went > .25 * dt) {
        you.face = turnToward(
          you.face,
          headingOf(Offset.zero, next - from),
          dt * 12,
        );
      }
    } else {
      you
        ..pos = next
        ..stride *= math.exp(-dt * 16);
      if (_theirs?.level == scene.level.id && !identical(_theirs, _stale)) {
        you.face = turnToward(you.face, _theirs!.face, dt * 8);
      }
    }
    _left = you.pos;
    if (_carry != null) {
      me
        ..pos = you.pos
        ..face = you.face;
    }
  }

  /// Folds arms in when somebody sits down beside them, and out again.
  void _tuck(Walker w, Walker other, double k) {
    final b = w.busy;
    final both =
        b != null &&
        other.busy?.on.key == b.on.key &&
        (other != you || _theirLevel == scene.level.id);
    final to = b == null
        ? (left: 0.0, right: 0.0)
        : b.use.doing == Doing.ride
        ? rides[b.on.id]!.tuck(b.seat, both: both)
        : tuckOn(b.use, b.seat, both: both);
    w
      ..tuckLeft += (to.left - w.tuckLeft) * k
      ..tuckRight += (to.right - w.tuckRight) * k;
  }

  /// How far the heads turn to each other in bed.
  static const _abed = .55;

  /// Turns the head of [w] to [other] while they stand close, and back again.
  /// Never by the swing of the legs, which pass the middle in every step.
  void _lookAt(Walker w, Walker other, double dt, bool still) {
    w.rest += dt;
    // A little more room to stop than to start, so nothing flickers there.
    w.looks =
        _theirLevel == scene.level.id &&
        w.busy == null &&
        other.busy == null &&
        w.rest > .3 &&
        (other.pos - w.pos).distance < (w.looks ? 3.7 : 3.2);
    final b = w.busy, o = other.busy;
    if (b != null &&
        o != null &&
        b.on.key == o.on.key &&
        b.use.doing == Doing.lie &&
        _theirLevel == scene.level.id) {
      // Side by side in bed they look at each other.
      final right = b.use.seats[o.seat].x > b.use.seats[b.seat].x;
      w.glance +=
          ((right ? _abed : -_abed) - w.glance) *
          (still ? 1 : 1 - math.exp(-dt * 2));
      return;
    }
    var to = w.looks ? glanceAt(w.pos, w.face, other.pos) : 0.0;
    // Behind the back both sides are as near: stay on the one it is on.
    if (to * w.glance < 0) {
      final at = turnToward(0, headingOf(w.pos, other.pos) - w.face, 1);
      if (at.abs() > 2.4) to = -to;
    }
    w.glance += (to - w.glance) * (still ? 1 : 1 - math.exp(-dt * 6));
  }

  /// Glides the camera toward where it should be.
  void _film(double dt, bool still) {
    _yaw += _yawSpeed * dt;
    _yawSpeed *= math.exp(-dt * 4);
    final cut = story.shot(still: still);
    if (cut != null) {
      camera
        ..yaw = cut.yaw
        ..pitch = cut.pitch
        ..dist = cut.dist
        ..target = V3(cut.x, cut.y, cut.z);
      _focus = Offset(cut.x, cut.z);
      return;
    }
    final at = _actorPos(me);
    var look = Offset(at.x, at.z);
    var yaw = _yaw,
        pitch = _pitch,
        dist = _dist,
        y = 1.3 + at.y * .8,
        ease = 9.0;
    final shot = _frame, a = _act, trip = _rideShot();
    final bed = me.busy;
    if (bed != null && bed.use.doing == Doing.lie) {
      // On the faces, not on the feet, and gently down to there.
      final s = bed.use.seats[bed.seat];
      final head = bed.on.world(V3(s.x * .4, 0, s.z - 1.7));
      look = Offset(head.x, head.z);
      y = 1.1;
      if (_clock.value - me.since < 1.5) ease = 2.6;
    }
    _focus = look;
    if (shot != null) {
      look = _focus = Offset(shot.x, shot.z);
      yaw = turnToward(camera.yaw, shot.yaw, 1);
      pitch = shot.pitch;
      dist = shot.dist;
      y = shot.y;
      ease = 3.2;
    } else if (trip != null) {
      look = Offset(trip.look.x, trip.look.z);
      _focus = Offset(at.x, at.z);
      y = trip.look.y;
      // Dragging the picture looks around from there.
      yaw = turnToward(camera.yaw, trip.yaw + _yaw, 1);
      pitch = (trip.pitch + _pitch - scene.level.pitch).clamp(.04, 1.3);
      dist = trip.dist * _dist / scene.level.distance;
      ease = 6;
      if (trip.cut > 0) {
        // A film of its own: exactly as it was meant.
        yaw = turnToward(camera.yaw, trip.yaw, 1);
        pitch = trip.pitch;
        dist = trip.dist;
      }
    } else if (_decorating) {
      look = _focus = _room.rect.center;
    } else if (a != null) {
      final d = a.you - a.me;
      final seats = a.seats;
      look = a.meet;
      // Side on, from whichever side the camera is nearer to already.
      var side = headingOf(Offset.zero, Offset(-d.dy, d.dx));
      if (seats != null) {
        look = Offset(
          (seats.me.x + seats.partner.x) / 2,
          (seats.me.z + seats.partner.z) / 2,
        );
        side = seats.me.facing;
      } else if (math.cos(side - _yaw) < 0) {
        side += math.pi;
      }
      _focus = look;
      yaw = turnToward(_yaw, side + .35, 1);
      pitch = .24;
      dist = math.max(6.2, math.min(d.distance * 1.5 + 3.6, 9));
      y = 1.35;
      ease = 2.6;
    } else if (_gift != null) {
      // From the side, close enough to see what it is.
      final d = you.pos - me.pos;
      look = _focus = (me.pos + you.pos) / 2;
      var side = headingOf(Offset.zero, Offset(-d.dy, d.dx));
      if (math.cos(side - _yaw) < 0) side += math.pi;
      yaw = turnToward(_yaw, side + .25, 1);
      pitch = .2;
      dist = 6;
      y = 1.5;
      ease = 3.4;
    } else if (me.eating != null && me.speed.distance < .3) {
      // Closer, on the face of whoever is eating.
      if (_theirLevel == scene.level.id && you.eating != null) {
        final d = you.pos - look;
        if (d.distance < 4) look += d * .5;
      }
      pitch = math.min(pitch, .24);
      dist = math.min(dist, 6.2);
      y += .2;
      ease = 3.2;
    } else if (_theirLevel == scene.level.id) {
      final d = you.pos - look;
      if (d.distance < 6 && _partner != Partner.asleep) look += d * .18;
    }
    final jump = trip != null && trip.cut != _picture;
    _picture = trip?.cut ?? 0;
    final f = still || jump ? 1.0 : 1 - math.exp(-dt * ease);
    final p = still || jump
        ? 1.0
        : 1 -
              math.exp(
                -dt *
                    (shot != null || a != null
                        ? 2.8
                        : trip != null
                        ? 11
                        : 5.5),
              );
    camera
      ..yaw += (turnToward(camera.yaw, yaw, 1) - camera.yaw) * f
      ..pitch += (pitch - camera.pitch) * f
      ..dist += (dist - camera.dist) * f
      ..target += (V3(look.dx, y, look.dy) - camera.target) * p;
    // Whole turns add up while the camera goes round; forget them.
    if (shot == null && a == null && trip == null) {
      final turns = ((camera.yaw - _yaw) / (2 * math.pi)).roundToDouble();
      camera.yaw -= turns * 2 * math.pi;
    }
  }

  /// What is close enough to use or talk to.
  void _lookAround() {
    final out = <Prompt>[..._foodPrompts()];
    final sat = me.busy;
    if (riding) {
      out.addAll(_ridePrompts());
    } else if (sat != null) {
      final t = _life.ticket;
      if (sat.use.panel == Panel.cinema &&
          _full == _Full.none &&
          _panel == null &&
          t != null &&
          !Life.over(t, SharedClock.ms, filmById(t.film).length)) {
        // Bought by the other one while I was sitting here already.
        out.add(
          Prompt(
            'watch',
            'Watch the film',
            Icons.movie_rounded,
            () => unawaited(_cinema(sat.on, sat.use)),
            sat.on.pos,
          ),
        );
      }
      out.add(
        Prompt(
          'up',
          'Get up',
          Icons.directions_walk_rounded,
          _standUp,
          sat.on.pos,
        ),
      );
    } else if (_free && _panel == null) {
      final near = <(double, Prompt)>[?_joinRide(), ?_joinBooth()];
      for (final a in scene.areas) {
        if (!a.rect.inflate(1).contains(me.pos)) continue;
        for (final e in a.room.people) {
          final p = cast[e.id];
          final d = (_spotOf(a, e) - me.pos).distance;
          if (p == null || d > 3.6 || e == a.away) continue;
          if (!scene.walk.sameSide(me.pos, _spotOf(a, e))) continue;
          near.add((
            d - 1.2,
            Prompt(
              'talk/${e.id}',
              'Talk to ${p.name}',
              Icons.chat_bubble_rounded,
              () => _talk(a, e),
              V3(_spotOf(a, e).dx, 3.0, _spotOf(a, e).dy),
            ),
          ));
        }
        for (final s in a.all) {
          final u = usesOf[s.id];
          if (u == null) continue;
          final d = scene.walk.gapTo(me.pos, s);
          if (d > 1.15 || !scene.walk.reaches(me.pos, s)) continue;
          near.add((
            d,
            Prompt(
              s.key,
              u.label,
              u.icon,
              () => _use(s, u),
              s.pos + V3(0, math.min(s.model.height, 3) + .2, 0),
            ),
          ));
        }
      }
      if (_partner == Partner.asleep &&
          you.busy != null &&
          _theirLevel == scene.level.id &&
          (you.pos - me.pos).distance < 3.4 &&
          scene.walk.sameSide(me.pos, you.pos)) {
        near.add((
          -1,
          Prompt(
            'sleeper',
            _them.displayName,
            Icons.bedtime_rounded,
            _sleeper,
            V3(you.pos.dx, 2.2, you.pos.dy),
          ),
        ));
      }
      near.sort((a, b) => a.$1.compareTo(b.$1));
      final labels = <String>{}, most = out.isEmpty ? 2 : 1;
      for (final (_, p) in near) {
        if (labels.length == most) break;
        // What is right here comes before what is in the hand.
        if (labels.add(p.label)) out.insert(labels.length - 1, p);
      }
    }
    final was = _near.value, stale = _nearStale;
    _nearStale = false;
    if (!stale &&
        was.length == out.length &&
        Iterable<int>.generate(was.length)
            .every((i) => was[i].key == out[i].key)) {
      return;
    }
    _near.value = out;
  }

  // --- drawing ----------------------------------------------------------------------

  V3 _actorPos(Walker w) {
    final b = w.busy;
    if (b == null) return V3(w.pos.dx, 0, w.pos.dy);
    if (_seatOn(w) case final f?) return f.o;
    if (b.use.seats.isEmpty) return V3(w.pos.dx, 0, w.pos.dy);
    return b.on.world(b.use.seats[b.seat.clamp(0, b.use.seats.length - 1)]);
  }

  Pose _pose(Walker w, double t, double seed, bool still) {
    final b = w.busy;
    if (b != null) {
      var at = _actorPos(w);
      final k = still ? 1.0 : ((t - w.since) / .35).clamp(0.0, 1.0);
      if (k < 1 && b.use.seats.isNotEmpty && w == me) {
        // A little hop onto it.
        final from = V3(w.pos.dx, 0, w.pos.dy);
        final e = Curves.easeOut.transform(k);
        at = from + (at - from) * e + V3(0, .5 * math.sin(k * math.pi), 0);
      }
      if (b.use.doing == Doing.ride) return _ridePose(w, b, t, seed, still);
      final asleep = w == you && _partner == Partner.asleep;
      return doingPose(
        asleep ? Doing.lie : b.use.doing!,
        still ? 0 : t - w.since,
        at,
        b.use.seats.isEmpty ? w.face : b.on.angle + b.use.face,
        seed: seed,
        tuckLeft: w.tuckLeft,
        tuckRight: w.tuckRight,
        glance: w.glance,
        thrill: b.use.doing == Doing.swing
            ? _swings.speed(b.on, b.seat, _worldTime)
            : 0,
      );
    }
    final breath = still ? 0.0 : (math.sin(t * 2.1 + seed) + 1) * .02;
    return Pose(
      x: w.pos.dx,
      z: w.pos.dy,
      facing: w.face,
      swing: w.stride,
      jump: w.stride.abs() * .07 + breath,
      lean: w.stride.abs() * .04,
      turn: w.glance,
      blink: still ? 0 : blinkAt(t, seed),
    );
  }

  static const _beds = {'bed', 'bigbed', 'guestbed'};

  /// Lying in a bed for a little while, [w] falls asleep.
  bool _dozes(Walker w, double t) =>
      w.busy != null &&
      w.busy!.use.doing == Doing.lie &&
      _beds.contains(w.busy!.on.id) &&
      t - w.since > 3;

  /// The blanket over whoever is asleep: down at the waist, and up to the chin
  /// once they are [tucked] in. [on] pulls it up from the feet.
  Body _blanket(Busy b, double t, {required bool tucked, double on = 1}) {
    final x = b.use.seats[b.seat].x;
    final k = !tucked
        ? 0.0
        : Curves.easeInOut.transform(
            t == 0 ? 1 : ((t - _tuckedAt) / 1.1).clamp(0.0, 1.0),
          );
    final top = 1.72 - 1.1 * Curves.easeInOut.transform(on) - .87 * k;
    final up = .03 * math.sin(t * 1.3);
    final polys = <Poly>[];
    void box(
      double x0,
      double x1,
      double y0,
      double y1,
      double z0,
      double z1,
      int c,
    ) => addBox(
      polys,
      V3(x0, y0, z0),
      V3(x1, y1, z1),
      Color(0xFF000000 | c),
      place: b.on.world,
    );
    box(x - 1.0, x + 1.0, .8, 1.62 + up, top, 1.75, 0x7C8FE0);
    box(x - 1.02, x + 1.02, .8, 1.66 + up, top - .2, top, 0xF4F6FF);
    for (final z in [.1, .75, 1.4]) {
      if (z < top) continue;
      box(x - 1.01, x + 1.01, 1.0, 1.63 + up, z, z + .16, 0xA9B6F0);
    }
    return Body(polys);
  }

  /// [plain] leaves out what only helps to find the way.
  WorldPainter _painter(bool dark, bool still, {bool plain = false}) {
    final t = _clock.value, a = _act;
    final shown = _theirLevel == scene.level.id;
    final Pose mine, theirs;
    if (a != null) {
      final p = _poses(a, t - a.start);
      mine = p.me;
      theirs = p.partner;
    } else if (_carry case final c?) {
      final p = _carryPoses(c, t);
      mine = p.me;
      theirs = p.partner;
    } else {
      mine = _handsOn(me, _pose(me, t, 0, still), t);
      theirs = _handsOn(you, _pose(you, t, 1, still), t);
    }
    final gone = shown && _partner == Partner.asleep && you.busy != null;
    final asleep = gone || (shown && a == null && _dozes(you, t));
    final dozing = a == null && _dozes(me, t);
    double pulled(Walker w) =>
        still ? 1 : ((t - w.since - 3) / 1.2).clamp(0.0, 1.0);
    final one = _onRide(me, actorOf(mine, _mine, asleep: dozing));
    final other = shown
        ? _onRide(you, actorOf(theirs, _them.avatar, asleep: asleep))
        : null;
    final waiter = _waiter;
    final server = waiter == null
        ? null
        : actorOf(waiter.pose(still ? 0 : t), waiter.who.config);
    final age = t - _hearts;
    final goal = plain || _decorating || me.way.isEmpty ? null : me.way.last;
    final spots = _near.value;
    final pick = _selected;
    return WorldPainter(
      scene: scene,
      camera: camera,
      focus: _focus,
      time: t,
      accent: AppColors.accent,
      dark: dark,
      weather: _outside,
      calm: still,
      actors: [one, ?other, ?server],
      bodies: [
        ..._moving,
        ..._swingSeats(),
        if (asleep)
          _blanket(
            you.busy!,
            still ? 0 : t,
            tucked: gone && _life.tuckedBy(_me),
            on: gone ? 1 : pulled(you),
          ),
        if (dozing)
          _blanket(me.busy!, still ? 0 : t, tucked: false, on: pulled(me)),
        ..._foodBodies(one, other, t),
        ..._umbrellas(one, other),
        if (waiter != null && waiter.carries && _dinner != null)
          waiter.dish(server!, _dinner!.dish),
      ],
      goal: goal == null ? null : V3(goal.dx, 0, goal.dy),
      selected: _decorating && pick != null
          ? scene.held ?? scene.find('mine/$pick')
          : null,
      grid: _decorating ? _room : null,
      marker:
          !plain &&
              _free &&
              me.busy == null &&
              spots.isNotEmpty &&
              _panel == null
          ? spots.first.above
          : null,
      particles: [
        if (a != null)
          ...particlesFor(
            a.kind,
            t - a.start,
            center: Offset((mine.x + theirs.x) / 2, (mine.z + theirs.z) / 2),
          ),
        if (age < 2.4)
          for (var i = 0; i < 7; i++)
            if (age - i * .12 > 0 && age - i * .12 < 1.5)
              Particle(
                'heart',
                _heartsAt +
                    V3(math.sin(i * 2.2) * .7, 0, math.cos(i * 1.7) * .4),
                (age - i * .12) / 1.5,
              ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = widget.uid;
    ref
      ..listen(liveProvider((otherUid: uid, game: 'room')), (_, next) {
        final v = next.value;
        if (v != null) _onLive(v);
      })
      ..listen(liveProvider((otherUid: uid, game: Footstep.docOf(uid, _me))), (
        _,
        next,
      ) {
        final v = next.value;
        if (v != null) _onPosition(v);
      });
    return PartnerGate(
      uid: uid,
      builder: (context, c) {
        final profile = ref.watch(sessionProvider).profile;
        _mine = profile?.avatar ?? AvatarConfig.defaults;
        _them = c.other;
        story
          ..me = profile?.displayName ?? 'You'
          ..you = c.other.displayName;
        final async = ref.watch(spaceProvider(uid));
        return PopScope(
          canPop: _allowPop,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _back();
          },
          child: Scaffold(
            backgroundColor: AppColors.background,
            resizeToAvoidBottomInset: false,
            body: Stack(
              fit: StackFit.expand,
              children: [
                async.when(
                  loading: () => const LoadingState(),
                  error: (e, _) => Stack(
                    children: [
                      ErrorState(
                        message: e is AppFailure
                            ? e.message
                            : 'Could not load your little world.',
                        onRetry: () => ref.invalidate(spaceProvider(uid)),
                      ),
                      SafeArea(
                        child: IconButton(
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                      ),
                    ],
                  ),
                  data: (space) => _world(context, c, space),
                ),
                Curtain(visible: _curtain, leaving: _leaving),
              ],
            ),
          ),
        );
      },
    );
  }

  List<PlacedItem>? _furnished;

  /// The things to do close by have to be looked up again.
  bool _nearStale = false;

  /// Our own furniture may have been moved from under somebody: they go with
  /// it, or stand up if it is gone.
  void _keepSeats() {
    _nearStale = true;
    for (final w in [me, you]) {
      final b = w.busy;
      if (b == null || b.on.mine == null) continue;
      final held = scene.held;
      final now = scene.find(b.on.key) ?? (held?.key == b.on.key ? held : null);
      if (identical(now, b.on)) continue;
      if (now != null) {
        w.busy = Busy(now, b.use, b.seat);
        continue;
      }
      w
        ..pos = _frontOf(b.on, from: scene.level.start)
        ..busy = null;
      if (w == me) {
        _lookAgain();
        unawaited(_sendPosition());
      }
    }
  }

  Widget _world(BuildContext context, Connection c, Space space) {
    _ready = true;
    _space = space;
    final placed = _draft ?? space.placed;
    final live = ref
        .watch(liveProvider((otherUid: widget.uid, game: 'life')))
        .value;
    if (live != null) {
      _life = WorldLife.decode(live.data);
      _lifeKnown = true;
      if (_life.printed(SharedClock.ms) case final card?
          when card.at > _printSeen) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _heardPrint(card);
        });
      }
      if (_awake && _life.notes.any((n) => n.by == widget.uid)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_readNotes());
        });
      }
    }
    final s = watchPresence(ref, widget.uid);
    _follow(watchWhere(ref, widget.uid), s.presence?.isOnline(s.now) ?? false);
    scene.furnish(placed, holding: _dragging);
    if (!identical(placed, _furnished)) {
      _furnished = placed;
      _keepSeats();
    }
    if (!_curtain && !_started && !_leaving) {
      // Loading took longer than the curtain waited.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_started) unawaited(_begin());
      });
    }
    _maybeLift(MediaQuery.orientationOf(context) == Orientation.landscape);

    final still = reducedMotion(context);
    final dark = _outside.sky.night || scene.level.dim;
    final quiet =
        story.playing ||
        _travelling ||
        _watching ||
        _dinner?.course == Course.coming;
    return Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            _size = box.biggest;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onScaleStart: _scaleStart,
              onScaleUpdate: _scaleUpdate,
              onScaleEnd: _scaleEnd,
              onTapUp: (d) => _bare ? _touchBare() : _tap(d.localPosition),
              child: RepaintBoundary(
                child: ListenableBuilder(
                  listenable: _clock,
                  builder: (context, _) => CustomPaint(
                    size: Size.infinite,
                    painter: _painter(dark, still, plain: _bare),
                    foregroundPainter:
                        quiet || _bare || _decorating || _panel != null
                        ? null
                        : ExitSigns(
                            exits: scene.level.exits,
                            camera: camera,
                            from: me.pos,
                            color: AppColors.surfaceHigh,
                            ink: AppColors.text,
                            accent: AppColors.accent,
                          ),
                  ),
                ),
              ),
            );
          },
        ),
        if (_bare && !quiet) _bareTools(),
        if (!quiet && !_bare) ...[
          _topBar(context, c, space),
          if (_decorating)
            _decoratePanel(context, space, placed)
          else ...[
            SafeArea(
              minimum: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Joystick(
                  enabled: _act == null && (_carry == null || _iSteer),
                  onChanged: (v) => _stick = v,
                ),
              ),
            ),
            if (_panel == null) ...[
              _prompts(context),
              _interactionMenu(context),
            ],
          ],
        ],
        if (!_watching) _banner(context),
        if (_watching) _show(context),
        StoryOverlay(player: story, mine: _mine, theirs: c.other.avatar),
        if (_panel != null) _sidePanel(space, placed),
        if (_tasksOpen)
          TasksPanel(
            life: _life,
            onGo: (id) => unawaited(travel(id)),
            onClose: () => setState(() => _tasksOpen = false),
          ),
        if (_full != _Full.none) _fullScreen(space),
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: _flash ? .85 : 0,
            duration: Duration(milliseconds: still ? 0 : 160),
            child: const ColoredBox(color: Colors.white),
          ),
        ),
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: _veil ? 1 : 0,
            duration: Duration(milliseconds: still ? 0 : 240),
            child: const ColoredBox(color: Colors.black),
          ),
        ),
      ],
    );
  }

  Widget _fullScreen(Space space) {
    void close() => setState(() => _full = _Full.none);
    // The same person plays the same part on both phones.
    final meFirst = _me.compareTo(widget.uid) < 0;
    switch (_full) {
      case _Full.map:
        return WorldMap(
          here: scene.level.id,
          there: _theirLevel,
          mine: _mine,
          theirs: _them.avatar,
          theirName: _them.displayName,
          life: _life,
          weather: _weather,
          onClose: close,
          onGo: (id) => id == scene.level.id ? close() : unawaited(travel(id)),
        );
      case _Full.cinema:
        final t = _seen;
        final film = filmById(t.film);
        return CinemaView(
          key: ValueKey(film.id),
          film: film,
          list: _chapterList,
          ticket: t,
          me: (id: _me, look: _mine),
          them: (id: widget.uid, look: _them.avatar, name: _them.displayName),
          beside: () => _besideMe,
          onReady: (on) => _change(
            (w, _) => Life.ready(w, todayKey(), film.id, _me, on: on),
          ),
          onGo: () => unawaited(
            _change(
              (w, _) => Life.goOn(w, todayKey(), film.id, {
                _me,
                widget.uid,
              }, SharedClock.ms),
              quiet: true,
            ),
          ),
          onHold: (at) => unawaited(
            _change(
              (w, _) => Life.holdFilm(
                w,
                todayKey(),
                film.id,
                at,
                gone: widget.uid,
                stays: _me,
                showing: t.start,
              ),
              quiet: true,
            ),
          ),
          hidden: !_settings.showOnline,
          onAlone: () => _change(
            (w, _) =>
                Life.watchAlone(w, todayKey(), film.id, _me, SharedClock.ms),
          ),
          onAway: (at) => unawaited(
            _change(
              (w, _) => Life.holdFilm(
                w,
                todayKey(),
                film.id,
                at,
                gone: _me,
                stays: _besideMe ? widget.uid : null,
                showing: t.start,
              ),
              quiet: true,
            ),
          ),
          onSkip: (at) => unawaited(
            _change(
              (w, _) => Life.skipTo(w, todayKey(), film.id, at, SharedClock.ms),
              quiet: true,
            ),
          ),
          a: meFirst ? _mine : _them.avatar,
          b: meFirst ? _them.avatar : _mine,
          nameA: meFirst ? story.me : story.you,
          nameB: meFirst ? story.you : story.me,
          company: together ? '${_them.displayName} is here with you' : null,
          onEnd: () => unawaited(_filmOver()),
          onLeave: _leaveFilm,
        );
      case _Full.booth:
        return PhotoBooth(
          a: meFirst ? _mine : _them.avatar,
          b: meFirst ? _them.avatar : _mine,
          names: meFirst
              ? '${story.me} & ${story.you}'
              : '${story.you} & ${story.me}',
          coins: space.coins,
          missing: _nobodyBeside,
          me: (look: _mine, name: story.me),
          them: _them.displayName,
          meFirst: meFirst,
          theirs: _theirBooth,
          onTalk: _tellBooth,
          live: _life.printed(SharedClock.ms),
          turned:
              _life.gallery
                  .where((s) => s.b != null)
                  .lastOrNull
                  ?.poses
                  .any(isTurned) ??
              false,
          onPay: (card) async {
            if (card.b != null && !together) return null;
            var taken = card;
            final o = await _change((w, c) {
              // When both phones print, it is the strip of whoever was first.
              final now = SharedClock.ms;
              taken = w.printedAs(card, now) ?? card.takenAt(now);
              return Life.photos(w, todayKey(), c, taken);
            });
            return o == null ? null : taken;
          },
          onBusy: (on) => _posing = on,
          onSound: (n) => unawaited(_sounds.play(n)),
          onClose: () {
            _posing = false;
            close();
          },
        );
      case _Full.prize:
        return PrizeGame(
          key: ValueKey(_stall),
          stall: _stall,
          left: Life.playsLeft(_life, todayKey(), _me, _stall.name),
          coins: space.coins,
          onPlay: (won) async {
            final o = await _change(
              (w, c) =>
                  Life.play(w, todayKey(), c, _me, won: won, game: _stall.name),
            );
            if (o != null && won) _task('games');
            if (o != null && together) {
              unawaited(_tell({'k': 'game', 'g': _stall.name, 'w': won}));
            }
            return o != null;
          },
          onSound: (n) => unawaited(_sounds.play(n)),
          onClose: close,
        );
      case _Full.none:
        return const SizedBox.shrink();
    }
  }

  Widget _sidePanel(Space space, List<PlacedItem> placed) {
    void close() => setState(() => _panel = null);
    MenuPanel menu(String title, String note, List<Dish> dishes) => MenuPanel(
      title: title,
      note: note,
      menu: dishes,
      coins: space.coins,
      busy: _busy,
      forTwo: together,
      onOrder: (d, {required two}) => unawaited(_order(d, two: two)),
      onClose: close,
    );
    return switch (_panel!) {
      Panel.rides => RidesPanel(
        onGo: (id) => unawaited(_goToRide(id)),
        onClose: close,
      ),
      Panel.kitchen => KitchenPanel(
        life: _life,
        busy: _busy,
        onCook: _cook,
        onShop: () => unawaited(travel('mall')),
        onClose: close,
      ),
      Panel.grocery => GroceryPanel(
        life: _life,
        coins: space.coins,
        busy: _busy,
        onBuy: (b) async {
          final o = await _change(
            (w, c) => Life.buyGroceries(w, todayKey(), c, b),
          );
          if (o != null && mounted) _say('Sent to your kitchen');
          return o != null;
        },
        onClose: close,
      ),
      Panel.hiromitsu => menu(
        'Hiromitsu',
        'Everything is made for two',
        hiromitsuMenu,
      ),
      Panel.cafe => menu('Sunny Cafe', 'Ask Miko about the foam', cafeMenu),
      Panel.snacks => menu('Snacks', 'To eat on the way', snackMenu),
      Panel.icecream => menu('Ice cream', 'It melts if you argue', iceMenu),
      Panel.candy => menu('Sweets', 'Sugar that believed in itself', candyMenu),
      Panel.popcorn => menu('Popcorn', 'Always popcorn first', popcornMenu),
      Panel.churros => menu('Churros', 'Hot out of the sugar', churroMenu),
      Panel.drinks => menu('Cold drinks', 'Two straws are free', drinkMenu),
      Panel.grill => menu('The grill', 'Straight off the fire', grillMenu),
      Panel.tickets => TicketPanel(
        life: _life,
        coins: space.coins,
        busy: _busy,
        leads: _me.compareTo(widget.uid) < 0
            ? (_mine, _them.avatar)
            : (_them.avatar, _mine),
        pair: (id: _pair, me: _me, theirName: _them.displayName),
        onBuy: (f) async {
          final o = await _change(
            (w, c) => Life.buyTicket(
              w,
              todayKey(),
              c,
              f.id,
              nowMs: SharedClock.ms,
              lengthOf: (id) => filmById(id).length,
            ),
          );
          if (o == null || !mounted) return;
          close();
          final sat = me.busy;
          if (sat != null && sat.use.panel == Panel.cinema) {
            // Bought from the seat: lights down.
            await _cinema(sat.on, sat.use);
          } else {
            _say('Two seats for ${f.name}. The door is behind the rope.');
          }
        },
        onClose: close,
      ),
      Panel.outfits => OutfitPanel(
        mine: _mine,
        theirs: _them.avatar,
        theirName: _them.displayName,
        busy: _busy,
        onWear: (m, h) => unawaited(_wear(m, h)),
        onClose: close,
      ),
      Panel.furniture => SidePanel(
        title: 'Furniture',
        note: 'Delivered to your living room',
        coins: space.coins,
        onClose: close,
        child: FurnitureGrid(
          space: space,
          placed: placed,
          onBuy: (i) => unawaited(_buy(i, shop: true)),
        ),
      ),
      Panel.arcade => ArcadePanel(
        space: space,
        me: _me,
        them: widget.uid,
        theirName: _them.displayName,
        onPlay: (g) => unawaited(_playGame(g)),
        onClose: close,
      ),
      _ => const SizedBox.shrink(),
    };
  }

  /// Short news, and my partner asking to match.
  /// The music I do not want to be asked about again.
  String? _giftLater;

  /// Music for a film that my partner sent me: one tap and it is mine.
  Widget? _musicGift() {
    final going = ref.watch(musicTransferProvider);
    if (going.move != MusicMove.none) {
      return Glass(
        radius: 22,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
        child: MusicProgressLine(going, _them.displayName),
      );
    }
    for (final id in musicFilms) {
      final sent = ref.watch(sentMusicProvider((pair: _pair, film: id))).value;
      if (sent == null ||
          sent.by != widget.uid ||
          sent.state != MusicState.ready ||
          sent.sha == _giftLater) {
        continue;
      }
      final film = filmById(id);
      return Glass(
        radius: 22,
        padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                going.problem ??
                    '${_them.displayName} sent you music for ${film.name}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            TextButton(
              onPressed: () async {
                final ok = await ref
                    .read(musicTransferProvider.notifier)
                    .get(_pair, film, sent);
                if (ok && mounted) _say('The music is on this phone now');
              },
              child: Text('Get it (${sent.megabytes} MB)'),
            ),
            IconButton(
              tooltip: 'Not now',
              onPressed: () => setState(() => _giftLater = sent.sha),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      );
    }
    return null;
  }

  Widget _banner(BuildContext context) {
    final ask = _life.ask;
    final look = ask == null || ask.by != widget.uid
        ? null
        : AvatarConfig.matchLooks.where((m) => m.name == ask.look).firstOrNull;
    final toast = _toast;
    final Widget? child = toast != null
        ? Material(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Text(
                toast,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.onAccent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          )
        : look != null && _free && _panel == null
        ? Glass(
            radius: 22,
            padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    '${_them.displayName} wants to match: ${look.name}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _wear(look, 1 - ask!.half, answer: true),
                  child: const Text('Wear it'),
                ),
                IconButton(
                  tooltip: 'Not now',
                  onPressed: () => unawaited(
                    _change((w, _) => Life.endAsk(w, todayKey()), quiet: true),
                  ),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          )
        : _free && _panel == null
        ? _musicGift()
        : null;
    if (child == null) return const SizedBox.shrink();
    return SafeArea(
      minimum: const EdgeInsets.symmetric(horizontal: 12),
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 68),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Semantics(liveRegion: true, child: child),
          ),
        ),
      ),
    );
  }

  String get _theirStatus => switch (_partner) {
    Partner.here => '${_them.displayName} is here',
    Partner.away => '${_them.displayName} is ${placeText(_theirLevel)}',
    Partner.home => '${_them.displayName} is in the living room',
    Partner.asleep => '${_them.displayName} is asleep',
  };

  Widget _topBar(BuildContext context, Connection c, Space space) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 700;
    final now = _life.on(todayKey());
    final left = tasksOf(now.day).where((t) => !now.done.contains(t.id)).length;
    final buttons = <Widget>[
      if (!_decorating) ...[
        Badge(
          isLabelVisible: left > 0,
          label: Text('$left'),
          backgroundColor: AppColors.accent,
          textColor: AppColors.onAccent,
          child: RoundButton(
            icon: Icons.checklist_rounded,
            label: 'Today, level ${_life.level}',
            onTap: () => setState(() {
              _tasksOpen = true;
              _menuOpen = false;
            }),
          ),
        ),
        RoundButton(
          icon: Icons.map_rounded,
          label: 'Map',
          onTap: () => setState(() {
            _full = _Full.map;
            _menuOpen = false;
          }),
        ),
        RoundButton(
          icon: Icons.fullscreen_rounded,
          label: 'Full view',
          onTap: _showBare,
        ),
      ],
      if (_canDecorate)
        PillButton(
          icon: _decorating ? Icons.check_rounded : Icons.chair_rounded,
          label: _decorating ? 'Done' : 'Decorate',
          filled: _decorating,
          compact: width < 860,
          onTap: () => _decorate(!_decorating),
        ),
    ];
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Align(
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                RoundButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Back',
                  onTap: _back,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Press(
                      label: '$_theirStatus. Go to them',
                      onTap: _free ? () => unawaited(_goToThem()) : null,
                      child: Glass(
                        radius: 24,
                        padding: const EdgeInsets.fromLTRB(5, 5, 14, 5),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 38),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (width >= 340)
                                AvatarBadge(
                                  config: c.other.avatar,
                                  size: 38,
                                  ring: together,
                                ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  _theirStatus,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (AvatarConfig.matchOf(_mine, _them.avatar) !=
                                  null) ...[
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.favorite_rounded,
                                  size: 18,
                                  color: Color(0xFFFF5C84),
                                  semanticLabel: 'You two match',
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Glass(
                  radius: 24,
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: CoinLabel(space.coins),
                  ),
                ),
                if (wide && _panel == null)
                  for (final b in buttons) ...[const SizedBox(width: 8), b],
              ],
            ),
            if (!wide && _panel == null)
              for (final b in buttons) ...[const SizedBox(height: 8), b],
          ],
        ),
      ),
    );
  }

  /// What can be done right here, above the dock or beside it.
  Widget _prompts(BuildContext context) {
    final roomy = MediaQuery.sizeOf(context).width >= 800;
    return SafeArea(
      minimum: EdgeInsets.fromLTRB(
        roomy ? 132 : 12,
        0,
        roomy ? 318 : 12,
        roomy ? 18 : 128,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ValueListenableBuilder<List<Prompt>>(
          valueListenable: _near,
          builder: (context, list, _) => _close
              ? const SizedBox.shrink()
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final (i, p) in list.indexed)
                      PillButton(
                        key: ValueKey(p.key),
                        icon: p.icon,
                        label: p.label,
                        filled: i == 0,
                        onTap: p.go,
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  void _choose(Interaction k, {bool swap = false}) {
    setState(() => _menuOpen = false);
    perform(k, swap: swap);
  }

  /// Everything we can do together, all inside one button.
  Widget _interactionMenu(BuildContext context) {
    final busy = _act != null, carry = _carry;
    final dur = reducedMotion(context) ? Duration.zero : Motion.base;
    final screen = MediaQuery.sizeOf(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_menuOpen)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: () => setState(() => _menuOpen = false),
            ),
          ),
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(12, 66, 12, 12),
          child: Align(
            alignment: Alignment.bottomRight,
            child: AnimatedSlide(
              // Out of the way while the two of you are busy.
              offset: busy || carry?.down != null
                  ? const Offset(0, 1.4)
                  : Offset.zero,
              duration: dur,
              curve: Motion.curve,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (carry == null)
                    Flexible(child: _allMoves(dur, busy, screen)),
                  Glass(
                    padding: const EdgeInsets.all(6),
                    child: carry != null
                        ? ActionTile(
                            icon: Icons.south_rounded,
                            label: carry.mine ? 'Put down' : 'Get down',
                            filled: true,
                            enabled: carry.down == null,
                            onTap: _putDown,
                          )
                        : ActionTile(
                            icon: _menuOpen
                                ? Icons.close_rounded
                                : Icons.favorite_rounded,
                            label: _menuOpen ? 'Close' : 'Together',
                            filled: true,
                            enabled: !busy,
                            onTap: () => setState(() => _menuOpen = !_menuOpen),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The ones you use most come first.
  static const _moves = [
    Interaction.hug,
    Interaction.kiss,
    Interaction.cuddle,
    Interaction.holdHands,
    Interaction.forehead,
    Interaction.cheek,
    Interaction.backHug,
    Interaction.bridal,
    Interaction.piggyback,
    Interaction.liftSpin,
  ];

  Widget _allMoves(Duration dur, bool busy, Size screen) => IgnorePointer(
    ignoring: !_menuOpen,
    child: ExcludeSemantics(
      excluding: !_menuOpen,
      child: AnimatedScale(
        scale: _menuOpen ? 1 : .9,
        alignment: Alignment.bottomRight,
        duration: dur,
        curve: Motion.curve,
        child: AnimatedOpacity(
          opacity: _menuOpen ? 1 : 0,
          duration: dur,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Glass(
              padding: const EdgeInsets.all(8),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: math.min(5 * 72.0, screen.width * .8),
                ),
                child: SingleChildScrollView(
                  child: Wrap(
                    children: [
                      for (final k in {..._moves, ...Interaction.values}) ...[
                        ActionTile(
                          icon: k.icon,
                          label: k.label,
                          enabled: !busy,
                          onTap: () => _choose(k),
                        ),
                        if (k.carries)
                          ActionTile(
                            icon: k == Interaction.bridal
                                ? Icons.volunteer_activism_rounded
                                : Icons.backpack_rounded,
                            label: k == Interaction.bridal
                                ? 'Carry me'
                                : 'Hop on',
                            enabled: !busy,
                            onTap: () => _choose(k, swap: true),
                          ),
                      ],
                      ActionTile(
                        icon: Icons.bolt_rounded,
                        label: 'Double',
                        onTap: () {
                          setState(() => _menuOpen = false);
                          _pickDoubleHussMove();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _decoratePanel(
    BuildContext context,
    Space space,
    List<PlacedItem> placed,
  ) {
    final w = MediaQuery.sizeOf(context).width;
    final panelW = math.min(312.0, w * .42);
    final sel = placed.where((p) => p.id == _selected).firstOrNull;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width: panelW,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: reducedMotion(context) ? 0 : 1, end: 0),
            duration: Motion.page,
            curve: Motion.curve,
            builder: (context, v, child) =>
                FractionalTranslation(translation: Offset(v, 0), child: child),
            child: SafeArea(
              minimum: EdgeInsets.fromLTRB(0, w >= 700 ? 68 : 124, 12, 12),
              child: Glass(
                child: FurnitureGrid(
                  space: space,
                  placed: placed,
                  selected: _selected,
                  onBuy: (i) => unawaited(_buy(i)),
                  onPlace: (i) => unawaited(_place(i, placed)),
                  onSelect: (id) => setState(() => _selected = id),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: panelW,
          bottom: 0,
          child: SafeArea(
            minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Center(
              heightFactor: 1,
              child: sel == null
                  ? Glass(
                      radius: 20,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Text(
                        '${_room.room.name}. Drag a piece to move it, into '
                        'another room if you like.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13),
                      ),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        PillButton(
                          icon: Icons.rotate_90_degrees_cw_rounded,
                          label: 'Rotate',
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _save([
                              for (final p in placed)
                                p.id == sel.id ? p.turned() : p,
                            ], sel.id);
                          },
                        ),
                        PillButton(
                          icon: Icons.inventory_2_rounded,
                          label: 'Put away',
                          onTap: () {
                            setState(() => _selected = null);
                            _save([
                              for (final p in placed)
                                if (p.id != sel.id) p,
                            ], sel.id);
                          },
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Signs that float over the ways out: where they go.
class ExitSigns extends CustomPainter {
  ExitSigns({
    required this.exits,
    required this.camera,
    required this.from,
    required this.color,
    required this.ink,
    required this.accent,
  });

  final List<Exit> exits;
  final RoomCamera camera;
  final Offset from;
  final Color color, ink, accent;

  // The words never change, so they are laid out once.
  static final _texts = <(String, Color), TextPainter>{};
  static TextPainter _text(
    String s,
    Color c, {
    String? font,
    double size = 13,
  }) {
    if (_texts.length > 60) _texts.clear();
    return _texts[(s, c)] ??= TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontFamily: font ?? 'Jakarta',
          fontSize: size,
          fontWeight: FontWeight.w800,
          color: c,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cam = camera.at(size);
    for (final e in exits) {
      final far = (e.at - from).distance;
      if (far > 15) continue;
      final p = V3(e.at.dx, 3.7, e.at.dy);
      if (cam.depthOf(p) < 2) continue;
      final at = cam.project(p);
      final a = ((15 - far) / 4).clamp(0.0, 1.0);
      final icon = _text(
        String.fromCharCode(e.icon.codePoint),
        accent,
        font: e.icon.fontFamily,
        size: 17,
      );
      final text = _text(e.label, ink);
      final w = icon.width + 6 + text.width + 22, h = 30.0;
      final box = Rect.fromCenter(center: at, width: w, height: h);
      if (!box.overlaps(Offset.zero & size)) continue;
      canvas
        ..saveLayer(
          box.inflate(12),
          Paint()..color = Colors.white.withValues(alpha: a),
        )
        ..drawPath(
          Path()
            ..addRRect(RRect.fromRectAndRadius(box, const Radius.circular(15)))
            ..moveTo(at.dx - 6, box.bottom)
            ..lineTo(at.dx, box.bottom + 8)
            ..lineTo(at.dx + 6, box.bottom)
            ..close(),
          Paint()..color = color,
        );
      icon.paint(canvas, Offset(box.left + 11, at.dy - icon.height / 2));
      text.paint(
        canvas,
        Offset(box.left + 17 + icon.width, at.dy - text.height / 2),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ExitSigns old) => true;
}
