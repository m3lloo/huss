import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/solid.dart';
import '../../../core/widgets/mood.dart';
import '../../../domain/models/avatar_config.dart';
import '../room/room3d.dart';
import '../room/room_choreo.dart';
import 'fireworks.dart';
import 'level.dart';
import 'places.dart' show sushiHelper;
import 'story.dart' show Shot;
import 'uses.dart';

part 'film_cast.dart';
part 'film_faces.dart';
part 'film_house.dart';
part 'film_places.dart';
part 'film_props.dart';
part 'film_ready.dart';
part 'film_star.dart';
part 'film_tale.dart';
part 'film_treasure.dart';
part 'film_percent.dart';
part 'film_table.dart';
part 'film_letters.dart';
part 'film_passenger.dart';
part 'film_light.dart';
part 'film_show.dart';
part 'film_left.dart';
part 'film_distance.dart';
part 'film_sea.dart';
part 'film_bolt.dart';
part 'film_moon.dart';
part 'film_moves.dart';
part 'film_outside.dart';
part 'film_people.dart';

// A thriller, a drama and a horror of about eleven minutes each and a long love
// story, drawn live by the same engine as the world and starring the two of you. Every shot is a
// set, a camera move, some lines and a function of time, so both phones show the
// same picture at the same moment.

const _pi = math.pi;

/// Something standing on the set.
class On {
  const On(this.id, this.x, this.z, {this.y = 0, this.r = 0, this.k = 1});
  final String id;
  final double x, y, z;

  /// Turned by this many radians, and this many times its size.
  final double r, k;
}

class FilmLine {
  const FilmLine(this.at, this.who, this.text);

  /// Seconds into the shot.
  final double at;

  /// `a`, `b`, another name, or empty for the storyteller.
  final String who;
  final String text;
}

/// A road that goes on and on. Everybody on it really gets ahead, the camera
/// goes along, and all that stands beside it stands still. It looks the same
/// again after every [round] metres, and there they start over: nobody can tell,
/// and it never ends in the picture.
class _Road {
  const _Road(
    this.pace,
    this.round, {
    this.across = false,
    required this.things,
  });

  /// Coming toward us, with [beside] on both sides, each [every] metres.
  _Road.toUs({
    double pace = 1.5,
    List<String> beside = const ['cherry', 'lamppost'],
    double every = 7,
  }) : this(
         pace,
         every * 2,
         things: [
           for (var i = 0; i * every < 72; i++)
             for (final side in [-1.0, 1.0])
               On(
                 beside[(i + (side > 0 ? 1 : 0)) % beside.length],
                 side * (3.7 + (i % 2) * .5),
                 _along(every * 2, every) -
                     i * every -
                     (side > 0 ? every / 2 : 0),
                 r: side * -.3,
               ),
         ],
       );

  /// Where the things beside the road begin: behind the camera, wherever they
  /// have got to.
  static double _along(double round, double every) =>
      ((round + 14) / every).ceil() * every;

  /// Nothing is drawn farther away than this, and it comes up out of the haze.
  static const seen = 50.0, clear = 34.0;

  /// Metres a second.
  final double pace;
  final double round;

  /// From the left to the right, instead of toward us.
  final bool across;
  final List<On> things;

  /// How far they have got, [t] seconds in.
  V3 at(double t) {
    final d = (t * pace) % round;
    return across ? V3(d, 0, 0) : V3(0, 0, d);
  }
}

/// The road of the shot whose people are being asked for.
_Road? _onRoad;

/// Everything in [m], [by] further on.
Moment _ahead(Moment m, V3 by) => (
  actors: [for (final p in m.actors) p.copyWith(pos: p.pos + by)],
  bodies: [
    for (final o in m.bodies)
      Body([for (final q in o.polys) q.moved(by)], simple: o.simple),
  ],
  air: [for (final p in m.air) Particle(p.kind, p.pos + by, p.life)],
  out: m.out,
);

/// How far the people of [s] have got along their road, for the tests.
@visibleForTesting
V3 roadAt(FilmShot s, double t) => s.road?.at(t) ?? const V3(0, 0, 0);

/// Who is there, what moves, what floats in the air, and [out] what is on the
/// other side of the windows.
typedef Moment = ({
  List<Actor> actors,
  List<Body> bodies,
  List<Particle> air,
  List<Body> out,
});

class FilmShot {
  FilmShot({
    required this.seconds,
    required this.top,
    required this.low,
    required this.from,
    required this.to,
    required Moment Function(double t, AvatarConfig a, AvatarConfig b) play,
    this.ground,
    this.ground2,
    this.far,
    this.set = const [],
    this.lines = const [],
    this.stars = 0,
    this.rain = false,
    this.dark = false,
    this.gloom = 0,
    this.nerves = 0,
    this.soft = .7,
    this.shade,
    this.flash,
    this.title = '',
    this.under = '',
    this.kicker = '',
    this.chat = const [],
    this.photo = false,
    this.pink = 0,
    this.petals = 0,
    this.cut = false,
    this.later = false,
    this.seeker,
    this.road,
  }) : _play = play;

  final double seconds;

  /// Where the eyes are that the two hide from. Whoever hides has to be hidden:
  /// from there nothing of them may be seen.
  final V3 Function(double t)? seeker;

  /// Time has passed since the scene before, though the place is the same.
  final bool later;

  /// The road everybody is on the way along, and the camera with them. Without
  /// one nobody may walk or run on the spot.
  final _Road? road;

  /// The sky, and the ground's two colours (no ground out in space).
  final int top, low;
  final int? ground, ground2;

  /// The colour of everything beyond the beach.
  final int? far;
  final List<On> set;
  final Shot from, to;
  final List<FilmLine> lines;

  /// How many stars are out, 0 to 1.
  final double stars;
  final bool rain, dark;

  /// How far the dark creeps in from the edges, 0 to 1.
  final double gloom;

  /// How unsteady the hand that holds the camera is, 0 to 1.
  final double nerves;

  /// Seconds it takes to come up from black: next to none for a fright.
  final double soft;

  /// The lights going down (0 to 1), and lightning (0 to 1), [t] seconds in.
  final double Function(double t)? shade, flash;
  final String title, under;

  /// A few small words over the title.
  final String kicker;

  /// Messages that come in on a phone at the side of the picture.
  final List<FilmLine> chat;

  /// Holds up the picture in [filmPhoto].
  final bool photo;

  /// How pink the light is, and how many petals are in the air, 0 to 1.
  final double pink, petals;

  /// Ends at once, in the middle of a word, instead of fading out.
  final bool cut;

  final Moment Function(double t, AvatarConfig a, AvatarConfig b) _play;

  /// Who and what moves, [t] seconds in, with the two leads.
  Moment play(double t, AvatarConfig a, AvatarConfig b) {
    final on = road;
    if (on == null) return _play(t, a, b);
    _onRoad = on;
    try {
      return _ahead(_play(t, a, b), on.at(t));
    } finally {
      _onRoad = null;
    }
  }

  /// The set never changes, so it is sorted once, ahead of time if there is a
  /// [FilmReady].
  _Built? _built;
  _Built get _still => _built ??= _buildShot(this);
  late final _Place? _place = _placeOf(this);

  /// Where the front of the back wall is, in a room.
  late final double? _wall = () {
    for (final o in set) {
      if (o.id.endsWith('wall')) return o.z + .15;
    }
    return null;
  }();
  late final (Float32List, Int32List) _floor = FilmPainter._floorOf(this);
  late final List<_Room> _own = [
    for (final o in set)
      if (!o.id.endsWith('wall')) _Room.of(_stand(o)),
  ];

  RoomCamera camera(double t) {
    final k = Curves.easeInOut.transform((t / seconds).clamp(0.0, 1.0));
    double mix(double a, double b) => a + (b - a) * k;
    double shiver(double a, double b) =>
        nerves * (math.sin(t * a) + .6 * math.sin(t * b));
    return RoomCamera(
      yaw: mix(from.yaw, to.yaw) + .012 * shiver(3.1, 7.3),
      pitch: mix(from.pitch, to.pitch) + .008 * shiver(3.7, 8.9),
      dist: mix(from.dist, to.dist),
      target:
          V3(mix(from.x, to.x), mix(from.y, to.y), mix(from.z, to.z)) +
          (road?.at(t) ?? const V3(0, 0, 0)),
    );
  }

  /// The camera for what is so far away that it hardly moves when they do.
  RoomCamera farCamera(double t) {
    final c = camera(t);
    return c..target = c.target - (road?.at(t) ?? const V3(0, 0, 0));
  }

  /// The line being said at [t].
  FilmLine? line(double t) => _lineAt(lines, t);
}

FilmLine? _lineAt(List<FilmLine> lines, double t) {
  FilmLine? now;
  for (final l in lines) {
    if (t >= l.at) now = l;
  }
  if (now == null) return null;
  final stays = 1.6 + now.text.length * .062;
  return t - now.at < stays ? now : null;
}

/// A shot whose acting is told who is speaking (`a`, `b`, another name, or
/// nothing).
FilmShot _scene({
  required double seconds,
  required int top,
  required int low,
  required Shot from,
  required Shot to,
  required Moment Function(double t, AvatarConfig a, AvatarConfig b, String who)
  act,
  int? ground,
  int? ground2,
  int? far,
  List<On> set = const [],
  List<FilmLine> lines = const [],
  double stars = 0,
  bool rain = false,
  bool dark = true,
  double gloom = 0,
  double nerves = 0,
  double soft = .7,
  double Function(double t)? shade,
  double Function(double t)? flash,
  String title = '',
  _Road? road,
  V3 Function(double t)? seeker,
}) => FilmShot(
  seconds: seconds,
  top: top,
  low: low,
  from: from,
  to: to,
  ground: ground,
  ground2: ground2,
  far: far,
  set: set,
  lines: lines,
  stars: stars,
  rain: rain,
  dark: dark,
  gloom: gloom,
  nerves: nerves,
  soft: soft,
  shade: shade,
  flash: flash,
  title: title,
  road: road,
  seeker: seeker,
  play: (t, a, b) => act(t, a, b, _lineAt(lines, t)?.who ?? ''),
);

typedef FilmCue = ({double at, String? song});

/// The picture held up in the love story. Until there is one, the two pose.
const filmPhoto = 'assets/film/graduation.jpg';

/// "12:05" for so many seconds into a film.
String filmTime(double seconds) {
  final s = seconds.floor();
  return '${s ~/ 60}:${'${s % 60}'.padLeft(2, '0')}';
}

/// A part of a film to go to, and from which second it plays.
typedef FilmChapter = ({String name, double at});

class Film {
  Film(
    this.id,
    this.name,
    this.kind,
    this.about,
    this.poster,
    this.shots, {
    this.cues = const [],
    this.told = false,
    this.forTwo = false,
    this.parts = const [],
  });

  /// [kind] is what sort of film it is, for the booth.
  final String id, name, kind, about;
  final Color poster;
  final List<FilmShot> shots;

  /// The songs of a film that has more than one, and from which second each is
  /// heard. No song means silence. Empty when the film has a score of its own.
  final List<FilmCue> cues;

  /// Told by `a` to `b`, so it matters who is who (see [flips]).
  final bool told;

  /// Only for the two of you together: nobody can watch it alone.
  final bool forTwo;

  /// Where the chapters begin, and what each is called.
  final List<(FilmShot, String)> parts;

  late final List<FilmChapter> chapters = [
    for (final (shot, name) in parts) (name: name, at: startOf(shot)),
  ];

  /// The chapter playing at [t].
  int chapterAt(double t) =>
      math.max(0, chapters.lastIndexWhere((c) => c.at <= t + .01));

  /// Whether the two swap parts. In a [told] film the girl of a boy and a girl
  /// is the one it is told to; any other two keep their places.
  bool flips(AvatarConfig a, AvatarConfig b) =>
      told && a.body == 1 && b.body != 1;

  /// When [shot] begins.
  double startOf(FilmShot shot) =>
      shots.takeWhile((s) => s != shot).fold(0, (t, s) => t + s.seconds);

  late final double seconds = shots.fold(0, (s, x) => s + x.seconds);
  Duration get length => Duration(milliseconds: (seconds * 1000).round());

  /// The shot playing at [t], and how far into it.
  (FilmShot, double) at(double t) {
    var left = t.clamp(0.0, seconds - .001);
    for (final s in shots) {
      if (left < s.seconds) return (s, left);
      left -= s.seconds;
    }
    return (shots.last, shots.last.seconds);
  }
}

// --- the props ------------------------------------------------------------------

Box _b(
  double x,
  double z,
  double w,
  double d,
  double y,
  double h,
  int c, [
  bool glow = false,
]) => Box(
  x - w / 2,
  x + w / 2,
  y,
  y + h,
  z - d / 2,
  z + d / 2,
  Color(0xFF000000 | c),
  glow: glow,
);

final _props = <String, List<Box>>{
  'moonlet': [
    _b(0, 0, 7, 7, -2.6, 2.6, 0xC9C6D6),
    _b(0, 0, 9, 5, -2.2, 1.9, 0xBDB9CC),
    _b(0, 0, 5, 9, -2.2, 1.9, 0xBDB9CC),
    _b(-2, 1.6, 1.2, 1.0, 0, .05, 0xA7A2B8),
    _b(2.2, -1.4, .9, .9, 0, .05, 0xA7A2B8),
  ],
  'planet': [
    _b(0, 0, 3.2, 3.2, -2.2, 4.4, 0xE08A5A),
    _b(0, 0, 4.4, 3.0, -1.5, 3.0, 0xEBA06E),
    _b(0, 0, 3.0, 4.4, -1.5, 3.0, 0xEBA06E),
    _b(0, 0, 7.6, 7.6, -.12, .24, 0xF6DDA8),
  ],
  'planet2': [
    _b(0, 0, 3.0, 3.0, -2, 4, 0x5CB6D9),
    _b(0, 0, 4.0, 2.6, -1.3, 2.6, 0x4FA36B),
    _b(0, 0, 2.6, 4.0, -1.3, 2.6, 0x66C4E4),
  ],
  'lighthouse': [
    _b(0, 0, 4.4, 4.4, 0, .5, 0x8E8B88),
    for (var i = 0; i < 5; i++)
      _b(
        0,
        0,
        2.6 - i * .2,
        2.6 - i * .2,
        .5 + i * 1.3,
        1.3,
        i.isEven ? 0xF4F1EA : 0xE5484D,
      ),
    _b(0, 0, 2.4, 2.4, 7.0, .2, 0x3A3F4A),
    _b(0, 0, 2.0, 2.0, 8.5, .3, 0xE5484D),
    _b(0, 0, 1.2, 1.2, 8.8, .5, 0xE5484D),
    for (final (x, z) in [(-.8, -.8), (.8, -.8), (-.8, .8), (.8, .8)])
      _b(x, z, .12, .12, 7.2, 1.3, 0x3A3F4A),
    _b(0, 1.32, .8, .1, .5, 1.6, 0x6B4A33),
  ],
  'lens': [_b(0, 0, 1.0, 1.0, 7.3, 1.1, 0xFFF3B0, true)],
  'rocks': [
    _b(0, 0, 3, 1.8, 0, .8, 0x7C7F88),
    _b(-1, .4, 1.4, 1.4, .3, .9, 0x6B6E77),
    _b(1.3, -.2, 1.5, 1.2, .2, 1.1, 0x868A93),
  ],
  'bottle': [
    _b(0, 0, .26, .26, 0, .44, 0x7FD6B8),
    _b(0, 0, .12, .12, .44, .2, 0x7FD6B8),
    _b(0, 0, .13, .13, .62, .1, 0xB98A5E),
    _b(0, .135, .12, .02, .06, .3, 0xFFF9EC),
  ],
  'letter': [_b(0, 0, .5, .02, 0, .36, 0xFFF9EC)],
  'postbox': [
    _b(0, 0, .16, .16, 0, 1.1, 0x5A4630),
    _b(0, 0, .6, .8, 1.1, .6, 0xE5484D),
    _b(.32, .1, .05, .3, 1.5, .4, 0xFFC94D),
  ],
  'backwall': [
    _b(0, 0, 22, .3, 0, 5.4, 0xE8D3BF),
    _b(0, .2, 22, .1, 0, 1.1, 0xF7EFE4),
  ],
  'darkwall': [
    _b(0, 0, 22, .3, 0, 5.4, 0x6C6A8C),
    _b(0, .2, 22, .1, 0, 1.1, 0x8482A4),
  ],
  'toolbench': [
    _b(0, 0, 3.4, 1.0, .9, .14, 0x9A6A43),
    _b(-1.5, 0, .2, .9, 0, .9, 0x7A4F2E),
    _b(1.5, 0, .2, .9, 0, .9, 0x7A4F2E),
    _b(-.9, 0, .6, .4, 1.04, .3, 0xE5484D),
    _b(.2, 0, .3, .5, 1.04, .12, 0x8CA0AA),
    _b(.9, .1, .5, .3, 1.04, .4, 0x3F6FD8),
  ],
  'cloud': [
    _b(0, 0, 3, 1.4, 0, .8, 0xFFFFFF),
    _b(-.4, 0, 1.6, 1.2, .8, .5, 0xF4F8FC),
  ],
  'screen': [_b(0, 0, 26, .2, -4, 16, 0x0E0C14)],
  // A cinema: its wall with the light of the projector, and its steps.
  'velvetwall': [
    _b(0, 0, 24, .3, 0, 7, 0x6B2A48),
    _b(0, .2, 24, .1, 0, 2.2, 0x4E1D36),
    _b(0, .22, 1.3, .1, 4.7, .7, 0xFFF3C4, true),
  ],
  'cinefloor': [
    _b(0, -2.05, 24, 1.9, 0, .55, 0x56223C),
    _b(0, -4.6, 24, 3.2, 0, 1.1, 0x4E1D36),
  ],
  'cornbucket': [
    _b(0, 0, .42, .42, 0, .46, 0xE5484D),
    for (final x in [-.13, .13]) _b(x, 0, .08, .44, .01, .44, 0xFFF9EC),
    _b(0, 0, .46, .46, .46, .1, 0xFFE9A8),
    _b(.06, -.05, .3, .28, .56, .08, 0xFFF3C9),
  ],
  // Tall and wide enough for two to hide behind.
  'bigwardrobe': [
    _b(0, 0, 3.0, 1.0, .1, 3.3, 0x6A5A8C),
    _b(0, 0, 3.2, 1.2, 3.4, .16, 0x54467A),
    _b(0, 0, 3.1, 1.1, 0, .12, 0x54467A),
    for (final s in [-1.0, 1.0]) ...[
      _b(s * .74, .52, 1.36, .06, .24, 3.0, 0x7D6CA3),
      _b(s * .14, .57, .08, .06, 1.6, .5, 0xFFD36A),
    ],
  ],
  // A hollow in a rock out in space: a back, a roof and a floor.
  'rockcave': [
    _b(0, -3.6, 9.6, 2.6, -3.4, 7.4, 0x6B6E77),
    _b(-3.9, -2.4, 3.4, 3.0, -3.0, 5.4, 0x757883),
    _b(4.1, -2.2, 3.2, 3.2, -3.2, 5.8, 0x70737D),
    _b(-.4, -1.7, 8.6, 3.6, 3.1, 1.1, 0x7C7F88),
    _b(1.2, -1.2, 5.0, 3.0, 4.0, .7, 0x868A93),
    _b(.2, -1.0, 7.4, 4.2, -2.6, 1.3, 0x7C7F88),
    _b(-2.6, .6, 2.4, 1.6, -1.6, .8, 0x868A93),
    _b(3.0, .3, 2.6, 1.8, -1.7, .9, 0x757883),
  ],
  // Indoors after dark.
  'nightwall': [
    _b(0, 0, 24, .3, 0, 6, 0x48506E),
    _b(0, .2, 24, .1, 0, 1.0, 0x5B6484),
  ],
  'stonewall': [
    _b(0, 0, 24, .3, 0, 6, 0x9A9FA6),
    for (var i = 0; i < 11; i++)
      _b(-10 + i * 2.0, .16, 1.7, .05, .7 + (i % 3) * 1.4, .6, 0x8B9098),
  ],
  'doorframe': [
    _b(-1.0, 0, .2, .34, 0, 3.5, 0xC9B79C),
    _b(1.0, 0, .2, .34, 0, 3.5, 0xC9B79C),
    _b(0, 0, 2.2, .34, 3.5, .2, 0xC9B79C),
    _b(0, -.1, 1.8, .06, 0, 3.5, 0x05060A),
  ],
  // Hung on its left edge, so turning it opens it.
  'doorleaf': [
    _b(.88, 0, 1.76, .12, 0, 3.46, 0x7A5138),
    _b(.88, .08, 1.3, .05, .4, 1.1, 0x6A4530),
    _b(.88, .08, 1.3, .05, 1.9, 1.2, 0x6A4530),
    _b(1.6, .1, .12, .12, 1.6, .12, 0xE8C45A),
  ],
  'planks': [
    _b(0, .2, 2.5, .1, .9, .3, 0xB98A5E),
    _b(0, .24, 2.6, .1, 1.7, .3, 0xA87A50),
    _b(0, .2, 2.5, .1, 2.5, .3, 0xB98A5E),
    for (final x in [-1.05, 1.05])
      for (final y in [1.0, 1.8, 2.6]) _b(x, .3, .08, .05, y, .08, 0x5A5F6B),
  ],
  'brickwall': [
    _b(0, 0, 26, .3, 0, 8, 0x5A4A4A),
    for (var i = 0; i < 9; i++)
      _b(-10.4 + i * 2.6, .16, 1.5, .04, 3.6 + (i % 2) * .5, .4, 0x6A5656),
  ],
  // Rows of robots that were never finished.
  'toyshelf': [
    _b(-1.7, 0, .12, .9, 0, 3.4, 0x4E3B2E),
    _b(1.7, 0, .12, .9, 0, 3.4, 0x4E3B2E),
    for (final y in [.5, 1.6, 2.7]) ...[
      _b(0, 0, 3.4, .9, y, .1, 0x5C4736),
      for (final x in [-1.15, -.38, .38, 1.15]) ...[
        _b(x, 0, .42, .32, y + .1, .34, 0x8B929C),
        _b(x, 0, .5, .4, y + .46, .4, 0x9AA2AC),
        _b(x, .21, .38, .03, y + .52, .26, 0x14161C),
      ],
    ],
  ],
  'crate': [
    _b(0, 0, 1.1, 1.1, 0, 1.0, 0x7A5A3C),
    _b(0, .56, 1.0, .04, .1, .16, 0x5E4430),
    _b(0, .56, 1.0, .04, .74, .16, 0x5E4430),
  ],
  'lantern': [
    _b(0, 0, .3, .3, 0, .08, 0x3A3F4A),
    _b(0, 0, .2, .2, .08, .3, 0xFFD27A, true),
    _b(0, 0, .3, .3, .38, .08, 0x3A3F4A),
    _b(0, 0, .06, .06, .46, .16, 0x3A3F4A),
  ],
  'wheels': [
    for (final x in [-.8, .8])
      for (final z in [-.5, .5]) _b(x, z, .5, .16, 0, .5, 0x23262E),
    _b(0, 0, 2.0, .8, .22, .1, 0x7A4F2E),
  ],
  'blackcar': [
    _b(0, 0, 4.4, 1.8, .35, .7, 0x1C1E26),
    _b(-.2, 0, 2.4, 1.6, 1.05, .75, 0x12141A),
    _b(-.2, .81, 2.0, .04, 1.12, .55, 0x39415A),
    for (final x in [-1.35, 1.35])
      for (final z in [-.8, .8]) _b(x, z, .8, .26, 0, .8, 0x0B0C10),
    for (final z in [-.55, .55]) _b(2.21, z, .06, .36, .6, .26, 0xFFF6D0, true),
  ],
  'chart': [
    _b(0, 0, 4.6, .08, 1.0, 2.4, 0xC9A97A),
    for (final (x, y, w) in [
      (-1.6, 2.6, .5),
      (-.6, 2.9, .4),
      (.5, 2.5, .6),
      (1.6, 2.8, .4),
      (-1.2, 1.6, .6),
      (.1, 1.5, .5),
      (1.4, 1.6, .5),
    ])
      _b(x, .06, w, .04, y - .2, .36, 0xFFF9EC),
    _b(-1.1, .09, 1.2, .02, 2.66, .04, 0xE5484D),
    _b(0, .09, 1.1, .02, 2.6, .04, 0xE5484D),
    _b(1.0, .09, 1.1, .02, 2.55, .04, 0xE5484D),
  ],
  'shelfwall': [
    for (final y in [.5, 1.7, 2.9, 4.1]) _b(0, 0, 15, .9, y, .08, 0x2E313C),
    for (var i = 0; i < 6; i++)
      _b(-7.4 + i * 2.96, 0, .1, .9, 0, 5.2, 0x24262F),
    _b(0, -.6, 26, .2, -.2, 9, 0x14161D),
  ],
  'wreck': [
    _b(-.9, 0, 1.5, .16, .1, .7, 0xE0605A),
    _b(-.4, .9, 2.0, .3, 0, .12, 0x9A6A43),
    _b(1.1, .5, 1.2, .24, 0, .12, 0x7A4F2E),
    _b(.9, -.4, .16, 1.3, 0, .6, 0xF6EFE4),
    _b(1.7, -.2, 1.6, .06, .02, .06, 0xFFFFFF),
  ],
  'glassbits': [
    for (final (x, z) in [
      (-.5, .1),
      (-.2, .5),
      (.1, .1),
      (.4, .4),
      (.6, -.1),
      (-.1, -.2),
    ])
      _b(x, z, .16, .1, 0, .06, 0xCFE8F2),
  ],
  'biglamp': [
    _b(0, 0, 1.8, 1.8, 0, .5, 0x3A3F4A),
    _b(0, 0, .9, .9, .5, .4, 0x5A5F6B),
    for (final (x, z) in [(-.7, -.7), (.7, -.7), (-.7, .7), (.7, .7)])
      _b(x, z, .1, .1, .5, 2.2, 0x5A5F6B),
    _b(0, 0, 1.8, 1.8, 2.7, .2, 0x3A3F4A),
  ],
  // Upstairs has to be got to somehow.
  'stairs': [
    for (var i = 0; i < 9; i++)
      _b(
        -1.6 + i * .4,
        0,
        .4,
        1.0,
        0,
        .3 + i * .3,
        i.isEven ? 0x7A5138 : 0x6A4530,
      ),
  ],
  // The old house from outside, one window awake upstairs.
  'oldhouse': [
    _b(0, 0, 7.6, 2.4, 0, 4.4, 0x8D7A6A),
    _b(0, 0, 8.4, 3.0, 4.4, .5, 0x4E3F3C),
    _b(0, 0, 6.4, 2.6, 4.9, .7, 0x5E4A44),
    _b(0, 0, 3.6, 2.2, 5.6, .7, 0x6A544C),
    _b(2.4, 0, .6, .6, 5.6, 1.6, 0x6A4A42),
    _b(0, 1.22, 1.4, .1, 0, 2.4, 0x3E2A22),
    _b(.45, 1.3, .12, .06, 1.1, .12, 0xE8C45A),
    for (final x in [-2.4, 2.4]) _b(x, 1.22, 1.2, .08, .9, 1.2, 0x2C3252),
    _b(-2.4, 1.22, 1.2, .08, 2.8, 1.1, 0x2C3252),
    _b(2.4, 1.22, 1.2, .08, 2.8, 1.1, 0xFFD890, true),
  ],
  'recorder': [
    _b(0, 0, .8, .4, 0, .34, 0x4A3B34),
    for (final x in [-.2, .2]) _b(x, .21, .22, .03, .08, .22, 0xD9C6A0),
    _b(.32, .21, .07, .03, .24, .07, 0xE5484D, true),
  ],
  // The walls of the old house: faded green, and darker at night.
  'oldwall': [
    _b(0, 0, 22, .3, 0, 5.4, 0xA9AE93),
    _b(0, .2, 22, .1, 0, 1.1, 0x6E5844),
  ],
  'oldnightwall': [
    _b(0, 0, 24, .3, 0, 6, 0x3F4A48),
    _b(0, .2, 24, .1, 0, 1.0, 0x35302F),
  ],
  'biglight': [_b(0, 0, .9, .9, .95, 1.5, 0xFFF3B0, true)],
  'dimlight': [_b(0, 0, .9, .9, .95, 1.5, 0x5D6670)],
  'bulb': [
    _b(0, 0, .16, .16, 0, .14, 0x8CA0AA),
    _b(0, 0, .3, .3, .14, .32, 0xFF3B5C, true),
  ],
  'compass': [
    _b(0, 0, .4, .4, 0, .1, 0xE8C45A),
    _b(0, 0, .3, .3, .1, .02, 0xFFF9EC),
    _b(0, .05, .05, .18, .12, .02, 0xE5484D),
  ],
  'soup': [
    _b(0, 0, .66, .66, 0, .3, 0x3A3F4A),
    _b(0, 0, .54, .54, .28, .04, 0x7A4A22),
    _b(.5, 0, .4, .1, .16, .08, 0x23262E),
  ],
  'flag': [
    _b(0, 0, .12, .12, 0, 3.4, 0xE9E4DA),
    _b(.62, 0, 1.1, .05, 2.5, .8, 0xE5484D),
  ],
};

final _made = {
  for (final e in {
    ..._props,
    ..._moonProps,
    ..._dressing,
    ..._filmBeds,
    ..._frames,
    ..._treasureProps,
    ..._percentProps,
    ..._houseProps,
    ..._tableProps,
    ..._lettersProps,
    ..._passengerProps,
    ..._lightProps,
    ..._showProps,
    ..._leftProps,
    ..._distanceProps,
  }.entries)
    e.key: Furniture(e.value),
};

/// A model for the films: its own props first, then the furniture.
Furniture _model(String id) => _made[id] ?? furnitureFor(id);

List<Poly> _stand(On o) {
  final c = math.cos(o.r), s = math.sin(o.r);
  return modelFaces(
    _model(o.id),
    (p) => V3(
      o.x + (p.x * c + p.z * s) * o.k,
      o.y + p.y * o.k,
      o.z + (-p.x * s + p.z * c) * o.k,
    ),
  );
}

Body _prop(On o) => _holes.containsKey(o.id) ? _Pane(o) : Body(_stand(o));

/// The star that is left: five points, two eyes, and as bright as it feels.
Body _star(double x, double y, double z, double glow, double t) {
  final polys = <Poly>[];
  final c = Color.lerp(const Color(0xFF6E6A7C), const Color(0xFFFFE27A), glow)!;
  final f = glow > .5 ? Finish.glow : Finish.lit;
  final bob = .08 * math.sin(t * 2);
  void box(double w, double h, double dx, double dy, double d, Color col) =>
      addBox(
        polys,
        V3(x + dx - w / 2, y + dy - h / 2 + bob, z - d),
        V3(x + dx + w / 2, y + dy + h / 2 + bob, z + d),
        col,
        finish: f,
      );
  box(1.0, 1.0, 0, 0, .3, c);
  box(.5, .5, 0, .72, .24, c);
  box(.62, .42, -.8, .16, .24, c);
  box(.62, .42, .8, .16, .24, c);
  box(.42, .5, -.42, -.72, .24, c);
  box(.42, .5, .42, -.72, .24, c);
  _screenFace(
    polys,
    (p) => V3(x + p.x, y + p.y + bob, z + p.z),
    _air.fourth,
    at: const Offset(0, .08),
    z: .32,
    gap: .22,
    w: .08,
    h: .11,
    color: const Color(0xFF2A2A30),
    finish: Finish.flat,
    shut: (t % 3.4) < .14,
    talks: _air.who == 'Star',
    t: t,
    mouth: .28,
  );
  return Body(polys);
}

/// Bolt. [arms] forward 0..1, [open] spreads them, [on] lights the eyes.
/// A robot: somebody, not something.
class _Machine extends Body {
  _Machine(super.polys);
}

Body _bolt(
  double x,
  double z,
  double face,
  double t, {
  double arms = 0,
  double open = 0,
  double on = 1,
  double nod = 0,
  bool walk = false,
}) {
  final polys = <Poly>[];
  final cf = math.cos(face), sf = math.sin(face);
  final step = walk ? math.sin(t * 7) : 0.0;
  final bob = walk ? .05 * step.abs() : .02 * math.sin(t * 2);
  V3 put(V3 p) =>
      V3(x + p.x * cf + p.z * sf, p.y + bob, z - p.x * sf + p.z * cf);
  void box(
    double x0,
    double x1,
    double y0,
    double y1,
    double z0,
    double z1,
    int c, [
    Finish f = Finish.lit,
    V3 Function(V3)? via,
  ]) => addBox(
    polys,
    V3(x0, y0, z0),
    V3(x1, y1, z1),
    Color(0xFF000000 | c),
    finish: f,
    place: (p) => put(via == null ? p : via(p)),
  );
  box(-.42, -.08, 0, .16, -.3 + step * .18, .4 + step * .18, 0x4A4F5C);
  box(.08, .42, 0, .16, -.3 - step * .18, .4 - step * .18, 0x4A4F5C);
  box(-.32, -.18, .16, .5, -.08, .08, 0x7D8896);
  box(.18, .32, .16, .5, -.08, .08, 0x7D8896);
  box(-.56, .56, .5, 1.42, -.4, .4, 0xB9C2CC);
  box(-.3, .3, .78, 1.2, .4, .45, 0x7D8896);
  // A little heart light on the chest.
  box(
    -.14,
    .14,
    .94,
    1.08,
    .45,
    .47,
    on > .5 ? 0xFF5C84 : 0x5A5F6B,
    on > .5 ? Finish.glow : Finish.lit,
  );
  box(
    -.07,
    .07,
    .86,
    .94,
    .45,
    .47,
    on > .5 ? 0xFF5C84 : 0x5A5F6B,
    on > .5 ? Finish.glow : Finish.lit,
  );
  box(-.12, .12, 1.42, 1.54, -.1, .1, 0x7D8896);
  V3 head(V3 p) {
    final c = math.cos(nod), s = math.sin(nod);
    final y = p.y - 1.54;
    return V3(p.x, 1.54 + y * c - p.z * s, y * s + p.z * c);
  }

  box(-.5, .5, 1.54, 2.22, -.36, .36, 0xCBD3DB, Finish.lit, head);
  box(-.4, .4, 1.68, 2.08, .36, .4, 0x1B1E25, Finish.lit, head);
  if (on > .2) {
    _screenFace(
      polys,
      (p) => put(head(p)),
      _air.third,
      at: const Offset(0, 1.93),
      z: .42,
      gap: .19,
      w: .09,
      h: .1,
      color: const Color(0xFF7CF3FF),
      shut: (t % 4.1) < .13,
      talks: _air.who == 'Bolt',
      t: t,
      mouth: .17,
    );
  }
  for (final s in [-1.0, 1.0]) {
    box(
      s * .5 - (s < 0 ? .08 : 0),
      s * .5 + (s < 0 ? 0 : .08),
      1.76,
      2.0,
      -.12,
      .12,
      0xFFC857,
      Finish.lit,
      head,
    );
    // Arms swing up from the shoulder.
    final a = arms * _pi / 2;
    V3 arm(V3 p) {
      final y = p.y - 1.3, c = math.cos(a), n = math.sin(a);
      final z0 = p.z, y1 = y * c + z0 * n, z1 = -y * n + z0 * c;
      final o = open * s;
      return V3(p.x + o * z1 * .8, 1.3 + y1, z1 * (1 - open.abs() * .3));
    }

    box(
      s < 0 ? -.76 : .58,
      s < 0 ? -.58 : .76,
      .6,
      1.38,
      -.1,
      .1,
      0x7D8896,
      Finish.lit,
      arm,
    );
    box(
      s < 0 ? -.8 : .54,
      s < 0 ? -.54 : .8,
      .42,
      .6,
      -.14,
      .14,
      0xFFC857,
      Finish.lit,
      arm,
    );
  }
  box(-.03, .03, 2.22, 2.5, -.03, .03, 0x7D8896, Finish.lit, head);
  box(
    -.09,
    .09,
    2.5,
    2.68,
    -.09,
    .09,
    on > .5 ? 0xFF5C84 : 0x5A5F6B,
    on > .5 ? Finish.glow : Finish.lit,
    head,
  );
  return _Machine(polys);
}

/// The sea: rows of swell, [rough] 0..1. Along a [shore] it lies on the sand.
Body _sea(
  double t,
  double rough, {
  double z0 = -14,
  double z1 = 8,
  int? tone,
  bool shore = false,
}) {
  final polys = <Poly>[];
  final c = Color(0xFF000000 | (tone ?? 0x4DB2DC));
  var i = 0;
  for (var z = z0; z < z1 - .1; z += 1.6, i++) {
    final y = (.12 + .5 * rough) * math.sin(t * (1 + rough) + i * 1.3);
    // Smaller and smaller toward the beach.
    final near = shore ? ((z1 - z) / 9).clamp(.12, 1.0) : 1.0;
    addBox(
      polys,
      V3(-60, shore ? -.01 : -1.6, z),
      V3(60, shore ? math.max(.03, .1 + y * near) : y - .15, z + 1.6),
      Color.lerp(c, Colors.white, i.isEven ? .05 : .13)!,
      bottom: false,
    );
  }
  return Body(polys);
}

/// Where a boat rides on that sea.
double _swell(double t, double rough) =>
    (.12 + .4 * rough) * math.sin(t * (1 + rough) + 6);

Body _flames(double x, double y, double z, double t) {
  final polys = <Poly>[];
  for (var i = 0; i < 3; i++) {
    final h = .5 + .35 * math.sin(t * 23 + i * 2).abs();
    addBox(
      polys,
      V3(x - .5 + i * .36, y - h, z - .16),
      V3(x - .24 + i * .36, y, z + .16),
      i == 1 ? const Color(0xFFFFE066) : const Color(0xFFFF9F1C),
      finish: Finish.glow,
    );
  }
  return Body(polys);
}

// --- the acting -------------------------------------------------------------------

double _ease(double a, double b, double t) {
  final k = ((t - a) / (b - a)).clamp(0.0, 1.0);
  return k * k * (3 - 2 * k);
}

double _pulse(double a, double b, double t) =>
    t <= a || t >= b ? 0 : math.sin((t - a) / (b - a) * _pi);

/// Standing about, alive: breathing, blinking, talking while [talk].
Actor _stands(
  AvatarConfig c,
  double x,
  double z,
  double face,
  double t, {
  double y = 0,
  bool talk = false,
  double arms = 0,
  double reach = 0,
  double left = 1,
  double right = 1,
  double wrap = 0,
  double tuck = 0,
  double bend = 0,
  double jump = 0,
  double turn = 0,
  double nod = 0,
  double roll = 0,
  double sit = 0,
  double knee = 0,
  double mouth = 0,
  double tilt = 0,
  double lean = 0,
  double seed = 0,
  double blink = 0,
}) => Actor(
  config: c,
  pos: V3(x, y, z),
  facing: face,
  arms: arms,
  reach: reach + (talk ? .16 * math.sin(t * 5).abs() : 0),
  leftArm: left,
  rightArm: right,
  wrap: wrap,
  tuckLeft: tuck,
  tuckRight: tuck,
  bend: bend,
  sit: sit,
  knee: knee,
  jump: jump + .02 * (math.sin(t * 2.1 + seed) + 1),
  turn: turn,
  nod: nod + (talk ? .05 * math.sin(t * 7) : 0),
  roll: roll + (talk ? .05 * math.sin(t * 3) : 0),
  mouth: math.max(mouth, talk ? .5 * math.sin(t * 11).abs() : 0),
  tilt: tilt,
  lean: lean,
  blink: math.max(blink, (t + seed * 1.7) % 3.7 < .13 ? 1 : 0),
);

/// Where the palms are around a thing before the chest, for every build: to the
/// side, up from the feet and forward, in room units.
const _before = V3(.3, 1.475, .5);

/// [p] with [make] in the hands: the hands really go to it and it goes with
/// them, however [p] stands, sits, walks or bends. [take] is how far they are:
/// at 0 it still lies at [from], if there. [up] and [out] move it all a little,
/// and with [side] only that hand has it, held out next to the body.
(Actor, Body) _holdsUp(
  Actor p,
  Body Function(V3 at, double face) make, {
  double take = 1,
  double up = 0,
  double out = 0,
  int side = 0,
  V3? from,
}) {
  final at = _before + V3(0, up, out);
  final own = side == 0 ? at : V3(.68, at.y + .02, .56 + out);
  final who = p.copyWith(
    handLeft: side > 0 ? null : V3(-own.x, own.y, own.z),
    handRight: side < 0 ? null : own,
    grip: take,
    busy: math.max(p.busy, take),
  );
  final full = who.copyWith(grip: 1);
  final l = full.palm(left: true), r = full.palm(left: false);
  final hand = side < 0
      ? l
      : side > 0
      ? r
      : (l + r) * .5;
  // In one hand it is just before the palm.
  final face = V3(math.sin(p.facing), 0, math.cos(p.facing));
  final spot = side == 0 ? hand : hand + face * .2;
  return (
    who,
    make(from == null ? spot : from + (spot - from) * take, p.facing),
  );
}

/// The same for a thing with a name, [drop] of it below the palms.
(Actor, Body) _inHands(
  Actor p,
  String id, {
  double take = 1,
  double up = 0,
  double out = 0,
  double drop = .05,
  double k = 1,
  double r = _pi,
  int side = 0,
  On? from,
}) => _holdsUp(
  p,
  (at, face) => _prop(
    On(
      id,
      at.x,
      at.z,
      y: at.y - drop * take,
      r: from == null ? face + r : turnToward(from.r, face + r, take),
      k: k,
    ),
  ),
  take: take,
  up: up,
  out: out,
  side: side,
  from: from == null ? null : V3(from.x, from.y, from.z),
);

/// [p] at a desk with both hands on it: on the keys, or on a page. [busy] is
/// how fast the fingers go.
Actor _atDesk(Actor p, double t, {double busy = 1}) {
  double tap(double s) => .02 * busy * math.sin(t * 11 + s).abs();
  return p.copyWith(
    handLeft: V3(-.33, 1.33 + tap(0), .42),
    handRight: V3(.33, 1.33 + tap(1.9), .42),
    grip: 1,
    busy: 1,
  );
}

/// Walking along [path], to each spot by its time: turning before setting off,
/// and standing still where two times have the same spot.
Actor _roams(
  AvatarConfig c,
  List<(double, Offset)> path,
  double t, {
  double? then,
  bool talk = false,
}) {
  var i = 0;
  while (i < path.length - 2 && t >= path[i + 1].$1) {
    i++;
  }
  final (t0, p) = path[i];
  final (t1, q) = path[i + 1];
  if (p != q) {
    final last = i == path.length - 2;
    final going = _walks(
      c,
      p,
      q,
      t0,
      t1,
      t,
      then: last ? then : null,
      talk: talk,
    );
    if (i == 0 || path[i - 1].$2 == p) return going;
    // Round a corner without stopping: that takes a moment too.
    return going.copyWith(
      facing: turnToward(
        headingOf(path[i - 1].$2, p),
        going.facing,
        _ease(t0, t0 + .35, t),
      ),
    );
  }
  final before = i > 0 ? headingOf(path[i - 1].$2, p) : null;
  final after = i + 2 < path.length ? headingOf(q, path[i + 2].$2) : then;
  final from = before ?? after ?? 0;
  return _stands(
    c,
    p.dx,
    p.dy,
    turnToward(from, after ?? from, _ease(t0, t1, t)),
    t,
    talk: talk,
  );
}

/// Walking from [p] to [q] between [t0] and [t1], standing before and after.
Actor _walks(
  AvatarConfig c,
  Offset p,
  Offset q,
  double t0,
  double t1,
  double t, {
  double? then,
  bool talk = false,
}) {
  final k = ((t - t0) / (t1 - t0)).clamp(0.0, 1.0);
  // Setting off and stopping take a moment.
  final long = (q - p).distance, r = math.min(.3, .4 / (t1 - t0));
  final gone =
      (k < r
          ? k * k / (2 * r)
          : k > 1 - r
          ? 1 - r - (1 - k) * (1 - k) / (2 * r)
          : k - r / 2) /
      (1 - r);
  final at = Offset.lerp(p, q, gone)!;
  final going = k > 0 && k < 1;
  final way = headingOf(p, q);
  final face = then == null
      ? way
      : turnToward(way, then, _ease(t1 - .1, t1 + .4, t));
  final base = _stands(c, at.dx, at.dy, face, t, talk: talk);
  if (!going) return base;
  final settle = _ease(0, r, k) * (1 - _ease(1 - r, 1, k));
  final stride = strideAt(long * gone) * settle;
  return Actor(
    config: c,
    pos: V3(at.dx, 0, at.dy),
    facing: face,
    swing: stride,
    jump: stride.abs() * .07,
    reach: base.reach * (1 - settle),
    mouth: base.mouth,
    blink: base.blink,
    busy: settle,
  );
}

/// One of the couple's moves from the world, [t] seconds in, looping its middle
/// so it can last as long as the shot. [met] when they look at each other
/// already, from the move before.
(List<Actor>, List<Particle>) _together(
  Interaction k,
  double t,
  AvatarConfig a,
  AvatarConfig b,
  Offset pa,
  Offset pb, {
  double y = 0,
  bool met = false,
}) {
  final at = t.clamp(0.0, k.seconds - .01);
  final p = posesFor(
    k,
    at,
    meFrom: pa,
    partnerFrom: pb,
    meLeft: true,
    meFacing: met ? headingOf(pa, pb) : .55,
    partnerFacing: met ? headingOf(pb, pa) : -.55,
  );
  Actor lift(Actor x) =>
      y == 0 ? x : x.copyWith(pos: V3(x.pos.x, x.pos.y + y, x.pos.z));
  return (
    [lift(actorOf(p.me, a)), lift(actorOf(p.partner, b))],
    particlesFor(k, at, center: (pa + pb) / 2),
  );
}

Moment _cut({
  List<Actor> actors = const [],
  List<Body> bodies = const [],
  List<Particle> air = const [],
  List<Body> out = const [],
}) => (actors: actors, bodies: bodies, air: air, out: out);

List<Particle> _sparkle(double t, double x, double z, {String kind = 'star'}) =>
    [
      for (var i = 0; i < 6; i++)
        Particle(
          kind,
          V3(
            x + math.sin(i * 2.4) * 1.6,
            1.2 + (i % 3) * .8,
            z + math.cos(i * 1.9),
          ),
          (t * .4 + i / 6) % 1.0,
        ),
    ];

bool _says(FilmShot s, String who, double t) => s.line(t)?.who == who;

/// On a chair at ([x], [z]).
Actor _sits(
  AvatarConfig c,
  double x,
  double z,
  double face,
  double t, {
  double y = .74,
  double reach = .3,
  double left = 1,
  double right = 1,
  bool talk = false,
  double nod = 0,
  double turn = 0,
  double roll = 0,
  double seed = 0,
  double blink = 0,
  double mouth = 0,
  double tuck = 0,
}) => _stands(
  c,
  x + .1 * math.sin(face),
  z + .1 * math.cos(face),
  face,
  t,
  y: y,
  sit: 1,
  knee: 1,
  reach: reach,
  left: left,
  right: right,
  wrap: .4,
  tuck: tuck,
  talk: talk,
  nod: nod,
  turn: turn,
  roll: roll,
  seed: seed,
  blink: blink,
  mouth: mouth,
);

/// A big bed at (0, -1.2) for two, and whoever is in it.
const _bedZ = -1.2;

/// [up] goes from lying down (0) to sitting up against the pillow (1), and all
/// that is between: the hips slide back while the legs stay flat.
Actor _inBed(
  AvatarConfig c,
  double x,
  double t, {
  double up = 0,
  bool talk = false,
  double blink = 0,
  double turn = 0,
  double nod = 0,
  double mouth = 0,
}) {
  final back = -_pi / 2 * (1 - up);
  final hips = V3(x, 1.2 - .135 * up, _bedZ + .35 - 1.3 * up);
  final low = up >= 1;
  return _stands(
    c,
    hips.x,
    hips.z - math.sin(back),
    0,
    low ? t : 0,
    y: hips.y - math.cos(back) + .775 * up + .01 * math.sin(t * 1.6 + x),
    sit: up,
    lean: back,
    tuck: 1,
    talk: talk && low,
    blink: blink,
    turn: turn,
    // On a good thick pillow.
    nod: nod + .4 * (1 - up),
    mouth: mouth,
  );
}

/// The blanket over that bed.
Body _quilt({double up = 0}) {
  final polys = <Poly>[];
  double at(double lying, double sitting) => lying + (sitting - lying) * up;
  void box(double y1, double z0, double z1, int c) => addBox(
    polys,
    V3(-1.68, .74, _bedZ + z0),
    V3(1.68, y1, _bedZ + z1),
    Color(0xFF000000 | c),
  );
  box(at(1.52, 1.42), at(-.3, -.62), at(1.2, 1.78), 0x5E6FC0);
  // Feet.
  if (up < 1) box(at(1.72, 1.42), 1.2, 1.78, 0x5E6FC0);
  box(at(1.55, 1.46), at(-.5, -.8), at(-.28, -.6), 0xF4F6FF);
  return Body(polys);
}

/// Three quick dips of the lights, as before a power cut.
double _flicker(double t, double at) {
  final k = t - at;
  if (k < 0 || k >= 1.5) return 0;
  return const [.7, .1, .55, 0.0, .8, .2][(k * 4).floor()];
}

/// Lightning at [at]: one soft flash, never a strobe.
double _bolted(double t, double at) {
  final k = t - at;
  return k < 0 || k > .9 ? 0 : .55 * math.exp(-k * 5);
}

/// Credits over a dark sky, the two of them taking a bow.
FilmShot _credits(String name, List<String> thanks) => FilmShot(
  seconds: 14,
  top: 0x0B0D1E,
  low: 0x2A2450,
  stars: .8,
  ground: 0x3A2F6B,
  ground2: 0x42367A,
  dark: true,
  title: 'The End',
  under: '$name\nstarring {a} and {b}\n${thanks.join('\n')}',
  from: const Shot(0, 0, 0, .12, 11, y: 2.6),
  to: const Shot(0, 0, 0, .1, 9.5, y: 2.4),
  play: (t, a, b) {
    // Twice each, one right after the other.
    final (who, air) = t < 6.8
        ? _together(
            Interaction.wave,
            t % 3.4,
            a,
            b,
            const Offset(-3.4, .6),
            const Offset(3.4, .6),
            met: t >= 3.4,
          )
        : _together(
            Interaction.bow,
            (t - 6.8) % 3.6,
            a,
            b,
            const Offset(-3.4, .6),
            const Offset(3.4, .6),
            met: true,
          );
    return _cut(actors: who, air: air);
  },
);

/// What is on at the cinema.
final films = <Film>[
  _theMoonSmiled,
  _theLastStar,
  _somethingForTheSea,
  _theBolt,
  _theHouse,
  _treasureFilm,
  _percentFilm,
  _tableFilm,
  _lettersFilm,
  _passengerFilm,
  _lightFilm,
  _showFilm,
  _leftFilm,
  _distanceFilm,
];

Film filmById(String id) =>
    films.firstWhere((f) => f.id == id, orElse: () => films.first);

// --- the projector ---------------------------------------------------------------------

class FilmPainter extends CustomPainter {
  FilmPainter({
    required this.film,
    required this.time,
    required this.a,
    required this.b,
  });

  final Film film;
  final double time;
  final AvatarConfig a, b;

  static int _tone(int c, double k) => Color.fromARGB(
    255,
    (((c >> 16) & 255) * k).clamp(0, 255).round(),
    (((c >> 8) & 255) * k).clamp(0, 255).round(),
    ((c & 255) * k).clamp(0, 255).round(),
  ).toARGB32();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final (shot, t) = film.at(time);
    final cam = shot.camera(t).at(size);
    final rect = Offset.zero & size;
    final pitch = math.asin(-cam.forward.y.clamp(-1.0, 1.0));
    final horizon = shot.ground == null
        ? 1.0
        : ((cam.center.dy - math.tan(pitch) * cam.focal) / size.height).clamp(
            .02,
            1.0,
          );
    canvas
      ..save()
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF000000 | shot.top),
              Color(0xFF000000 | shot.low),
            ],
            stops: [0, horizon],
          ).createShader(rect),
      );
    if (shot.stars > 0) {
      // They come out one after another in the shot that calls them back.
      _stars(
        canvas,
        size,
        shot.stars,
        t,
        horizon,
        late: identical(shot, _starsBack),
      );
    }

    SolidBatch solids() => SolidBatch(
      cam,
      light: sunlight,
      ambient: shot.dark ? .6 : .72,
      diffuse: .32,
      groundShade: shot.ground == null ? 0 : .14,
      groundHeight: 1.4,
      size: size,
    );
    var batch = solids();
    if (shot.ground != null) {
      _ground(batch, shot);
      _shine(batch, shot);
    }
    final still = shot._still;
    final away = shot.road == null ? cam : shot.farCamera(t).at(size);
    // Clouds behind the hills, birds before them, the rest among the set.
    final near = <Poly>[], sky = <Poly>[], birds = <Poly>[];
    for (final o in shot._place?.moves?.call(t, shot) ?? const <Body>[]) {
      if (o.polys.isEmpty) continue;
      final z = o.polys.first.pts[2];
      final to = z < -20
          ? sky
          : z < -11.5
          ? birds
          : near;
      for (final q in o.polys) {
        if (to == near ? q.facing(cam.eye) : q.facing(away.eye)) to.add(q);
      }
    }
    if (shot.road != null) {
      // The hills and the skyline stay where they are.
      batch.flush(canvas);
      batch = SolidBatch(
        away,
        light: sunlight,
        ambient: shot.dark ? .6 : .72,
        diffuse: .32,
        groundShade: .14,
        groundHeight: 1.4,
        size: size,
      );
      sky.forEach(batch.add);
      for (final q in still.far) {
        if (q.facing(away.eye)) batch.still(q);
      }
      birds.forEach(batch.add);
      batch.flush(canvas);
      batch = solids();
    } else {
      sky.forEach(batch.add);
      for (final q in still.far) {
        if (q.facing(cam.eye)) batch.still(q);
      }
      birds.forEach(batch.add);
    }
    final flip = film.flips(a, b);
    final m = _Acting(film, shot, t).play(flip ? b : a, flip ? a : b);
    final panes = [
      ...still.panes,
      for (final o in m.bodies)
        if (o is _Pane) o.at,
    ];
    if (panes.isNotEmpty) {
      // The walls, the world behind them, and then all that is in the room.
      SolidTree.visit(still.walls, cam.eye, batch.still);
      batch.flush(canvas);
      _outside(canvas, size, cam, away, shot, t, m, still, panes, horizon);
      batch = solids();
    }
    if (shot.ground != null) {
      for (final p in m.actors) {
        if (p.pos.y > .3) continue;
        final k = (1 - .5 * p.jump).clamp(.3, 1.0);
        batch.spot(
          V3(p.pos.x, .06, p.pos.z),
          .85 * k,
          .62 * k,
          Colors.black.withValues(alpha: .26 * k),
        );
      }
    }
    // Whatever is behind the wall of a room with windows is not in the room.
    final wall = panes.isEmpty ? null : shot._wall;
    List<Poly> inside(List<Poly> faces, double z0) =>
        wall == null || z0 > wall ? faces : splitSouth(faces, wall);
    void still0(Poly q) {
      final p = q.pts;
      final far =
          (p[0] - cam.eye.x) * cam.forward.x +
          (p[1] - cam.eye.y) * cam.forward.y +
          (p[2] - cam.eye.z) * cam.forward.z;
      if (far < _Road.clear) return batch.still(q);
      final k = (_Road.seen - far) / (_Road.seen - _Road.clear);
      if (k > 0) batch.ghost(q, k);
    }

    visitClumps(still.tree, cam.eye, shot.road == null ? batch.still : still0, [
      for (final p in m.actors)
        if (_inView(cam, size, p))
          Clump(inside(p.faces(cam.eye), p.pos.z - 1.4)),
      for (final o in m.bodies)
        Clump(
          inside([
            for (final q in o.polys)
              if (q.facing(cam.eye)) q,
          ], o.z0),
        ),
      if (near.isNotEmpty) Clump(near),
    ], batch.add);
    batch.flush(canvas);
    paintParticles(canvas, cam, m.air);
    if (shot.rain && panes.isEmpty) _rain(canvas, size, t);

    if (shot.petals > 0) _petals(canvas, size, shot.petals, t);
    if (shot.pink > 0) _blush(canvas, rect, shot.pink);
    if (shot.gloom > 0) _gloom(canvas, rect, shot.gloom);
    final flash = shot.flash?.call(t) ?? 0;
    if (flash > .01) {
      canvas.drawRect(
        rect,
        Paint()
          ..color = const Color(0xFFDCE6FF)
              .withValues(alpha: flash.clamp(0.0, .6)),
      );
    }

    // Cuts are soft: every shot comes up from black and goes back to it.
    final open = math.min(
      _ease(0, shot.soft, t),
      shot.cut ? 1.0 : 1 - _ease(shot.seconds - .6, shot.seconds, t),
    );
    final cover = 1 - open * (1 - (shot.shade?.call(t) ?? 0).clamp(0.0, 1.0));
    if (cover > 0) {
      canvas.drawRect(
        rect,
        Paint()..color = Colors.black.withValues(alpha: cover),
      );
    }
    canvas.restore();
  }

  /// What there is to see through [panes], and only through them.
  void _outside(
    Canvas canvas,
    Size size,
    SolidCamera cam,
    SolidCamera away,
    FilmShot shot,
    double t,
    Moment m,
    _Built still,
    List<On> panes,
    double horizon,
  ) {
    final view = still.view!, glass = Path();
    final sides = <Poly>[];
    for (final o in panes) {
      for (final h in _holes[o.id]!) {
        final at = _seenHole(o, h, cam);
        if (at == null) continue;
        glass.addPolygon(at, true);
        sides.addAll(_reveal(o, h));
      }
    }
    final rect = Offset.zero & size;
    if (glass.getBounds().isEmpty || !glass.getBounds().overlaps(rect)) return;
    canvas
      ..save()
      ..clipPath(glass)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF000000 | view.top),
              Color(0xFF000000 | view.low),
            ],
            stops: [0, view.space ? 1 : horizon],
          ).createShader(rect),
      );
    if (view.stars > 0) {
      _stars(canvas, size, view.stars, t, view.space ? 1 : horizon);
    }
    SolidBatch out(SolidCamera cam) => SolidBatch(
      cam,
      light: sunlight,
      ambient: view.dark ? .6 : .72,
      diffuse: .32,
      groundShade: 0,
      size: size,
    );
    // From where we stand: what is out there does not run along.
    final batch = out(away);
    if (!view.space) {
      final k = view.dark ? .62 : 1.0;
      batch.tiles(
        Float32List.fromList([-90, -80, 90, 60]),
        Int32List.fromList([_tone(view.ground, k)]),
        view.floor,
      );
      if (!view.sea) {
        // The road that goes by.
        batch.tiles(
          Float32List.fromList([-90, -13.4, 90, -8.6]),
          Int32List.fromList([_tone(view.ground2, k * .86)]),
          view.floor,
        );
      }
    }
    if (view.sea) {
      for (final q in _sea(
        t,
        view.dark ? .25 : .1,
        z0: -40,
        z1: 24,
        tone: _tone(view.ground, view.dark ? .8 : 1),
      ).polys) {
        if (q.facing(away.eye)) batch.add(q);
      }
    }
    visitClumps(view.tree, away.eye, batch.still, [
      for (final o in m.out)
        Clump([
          for (final q in o.polys)
            if (q.facing(away.eye)) q,
        ]),
    ], batch.add);
    batch.flush(canvas);
    final frames = out(cam);
    for (final q in sides) {
      if (q.facing(cam.eye)) frames.add(q);
    }
    frames.flush(canvas);
    if (shot.rain) _rain(canvas, size, t);
    // A little of the room in the glass.
    canvas
      ..drawRect(rect, Paint()..color = const Color(0x0CFFFFFF))
      ..restore();
  }

  /// Rose light, most of it round the edges.
  static void _blush(Canvas canvas, Rect rect, double k) {
    final wide = math.max(rect.width, rect.height * 1.6);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: wide * .62 / rect.shortestSide,
          colors: [
            Color.fromRGBO(255, 214, 230, .06 * k),
            Color.fromRGBO(255, 158, 199, .16 * k),
            Color.fromRGBO(255, 105, 170, .46 * k),
          ],
          stops: const [.2, .6, 1],
        ).createShader(rect),
    );
  }

  /// Petals drifting down across the picture.
  static void _petals(Canvas canvas, Size size, double k, double t) {
    final paint = Paint();
    for (var i = 0; i < (42 * k).round(); i++) {
      double r(double s) {
        final v = math.sin((i + 1) * s) * 43758.5453;
        return v - v.floor();
      }

      final fall = (r(78.233) + t * (.035 + .03 * r(3.7))) % 1.1;
      final x =
          (r(12.9898) + .05 * math.sin(t * (.5 + r(9.1)) + i) + fall * .12) %
          1.0;
      final w = size.height * (.008 + .011 * r(5.3));
      paint.color = Color.lerp(
        const Color(0xFFFFD9E6),
        const Color(0xFFFF8FBC),
        r(2.2),
      )!.withValues(alpha: .85);
      canvas
        ..save()
        ..translate(x * size.width, (fall - .05) * size.height)
        ..rotate(t * (.6 + r(4.4)) + i)
        ..drawOval(
          Rect.fromCenter(center: Offset.zero, width: w * 1.7, height: w),
          paint,
        )
        ..restore();
    }
  }

  /// Only the middle of the picture is lit.
  static void _gloom(Canvas canvas, Rect rect, double k) {
    final wide = math.max(rect.width, rect.height * 1.6);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: wide * .62 / rect.shortestSide,
          colors: [
            const Color(0x00000000),
            Color.fromRGBO(2, 3, 10, .35 * k),
            Color.fromRGBO(2, 3, 10, .94 * k),
          ],
          stops: const [.28, .62, 1],
        ).createShader(rect),
    );
  }

  void _ground(SolidBatch batch, FilmShot s) {
    final (at, cs) = s._floor;
    batch.tiles(at, cs, -.02);
  }

  static (Float32List, Int32List) _floorOf(FilmShot s) {
    final at = <double>[], cs = <int>[];
    final k = s.dark ? .55 : 1.0;
    final one = _tone(s.ground!, k), two = _tone(s.ground2 ?? s.ground!, k);
    at.addAll([-130, -60, 130, 60]);
    cs.add(one);
    // Not on a road: they would see where the pattern starts over.
    for (var i = -7; i < 7 && s.road == null; i++) {
      for (var j = -5; j < 4; j++) {
        at.addAll([i * 2.0, j * 2.0, i * 2.0 + 2, j * 2.0 + 2]);
        cs.add((i + j).isEven ? one : two);
      }
    }
    if (s.far != null) {
      at.addAll([-90, -90, 90, -4]);
      cs.add(_tone(s.far!, k == 1 ? .97 : .8));
    }
    for (final (x0, z0, x1, z1, c) in s._place?.patches ?? const <_Patch>[]) {
      at.addAll([x0, z0, x1, z1]);
      cs.add(_tone(c, k));
    }
    return (Float32List.fromList(at), Int32List.fromList(cs));
  }

  /// Whether any of [p] can be in the picture.
  static bool _inView(SolidCamera cam, Size size, Actor p) {
    final at = V3(p.pos.x, p.pos.y + 1.4, p.pos.z), d = cam.depthOf(at);
    if (d < -2) return false;
    if (d < 2.6) return true;
    final o = cam.project(at), r = 2.4 * cam.focal / (d - 1);
    return o.dx > -r &&
        o.dy > -r &&
        o.dx < size.width + r &&
        o.dy < size.height + r;
  }

  /// The light of lamps on the ground, and the shadow of what stands on it.
  static void _shine(SolidBatch batch, FilmShot s) {
    final around = s._still;
    for (final (x, z, wide, colour, alpha) in around.glows) {
      batch.spot(
        V3(x, -.01, z),
        wide,
        wide * .8,
        Color(0xFF000000 | colour)
            .withValues(alpha: s.dark ? alpha : alpha * .4),
        core: .2,
      );
    }
    final shade = Colors.black.withValues(alpha: s.dark ? .2 : .11).toARGB32();
    for (final r in around.shadows) {
      batch.patch(
        [
          V3(r.left, 0, r.top),
          V3(r.right, 0, r.top),
          V3(r.right, 0, r.bottom),
          V3(r.left, 0, r.bottom),
        ],
        [shade, shade, shade, shade],
      );
    }
  }

  void _stars(
    Canvas canvas,
    Size size,
    double many,
    double t,
    double horizon, {
    bool late = false,
  }) {
    final n = (150 * many).round();
    final paint = Paint();
    for (var i = 0; i < n; i++) {
      double r(double k) {
        final v = math.sin((i + 1) * k) * 43758.5453;
        return v - v.floor();
      }

      final born = late ? 15 + r(3.3) * 7 : 0.0;
      if (t < born) continue;
      final glint = .55 + .45 * math.sin(t * 2 + i);
      paint.color = Colors.white.withValues(alpha: glint * .9);
      final w = 1.2 + r(5.1) * size.height * .006;
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(
            r(12.9898) * size.width,
            r(78.233) * size.height * horizon,
          ),
          width: w,
          height: w,
        ),
        paint,
      );
    }
  }

  void _rain(Canvas canvas, Size size, double t) {
    final paint = Paint()
      ..color = const Color(0x66C8DCF2)
      ..strokeWidth = 1.4;
    for (var i = 0; i < 90; i++) {
      final f = math.sin((i + 1) * 12.9898) * 43758.5453;
      final x = (f - f.floor()) * size.width * 1.2;
      final g = math.sin((i + 1) * 4.1414) * 24634.6345;
      final y = ((g - g.floor()) + t * (1.5 + (i % 4) * .2)) % 1.0;
      final from = Offset(x - y * size.width * .08, y * size.height * 1.1);
      canvas.drawLine(from, from + Offset(-2, size.height * .05), paint);
    }
  }

  @override
  bool shouldRepaint(FilmPainter old) => old.time != time || old.film != film;
}

/// When the two pose for [filmPhoto].
final photoTime =
    _theMoonSmiled.startOf(_capsPicture) + _capsPicture.seconds - 3;

/// A good moment of each film for its poster: the moon, the chase, the storm,
/// the door.
final posterTime = {
  'treasure': _treasurePoster,
  'percent': _percentPoster,
  'table': _tablePoster,
  'letters': _lettersPoster,
  'passenger': _passengerPoster,
  'light': _lightPoster,
  'show': _showPoster,
  'left': _leftPoster,
  'distance': _distancePoster,
  'moon': _theMoonSmiled.startOf(_moonSmiles) + 14,
  'star': _theLastStar.startOf(_starChase) + 7,
  'sea': _somethingForTheSea.startOf(_sea8) + 14,
  'bolt': _theBolt.startOf(_boltEnters) + 12,
  'house': _theHouse.startOf(_houseLast) + 18,
};
