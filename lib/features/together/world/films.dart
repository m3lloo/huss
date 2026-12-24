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
import 'level.dart';
import 'story.dart' show Shot;
import 'uses.dart';

part 'film_cast.dart';
part 'film_faces.dart';
part 'film_places.dart';
part 'film_props.dart';
part 'film_ready.dart';
part 'film_star.dart';
part 'film_sea.dart';
part 'film_bolt.dart';
part 'film_moon.dart';
part 'film_moves.dart';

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

typedef Moment = ({List<Actor> actors, List<Body> bodies, List<Particle> air});

class FilmShot {
  FilmShot({
    required this.seconds,
    required this.top,
    required this.low,
    required this.from,
    required this.to,
    required this.play,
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
  });

  final double seconds;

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

  /// Who and what moves, [t] seconds in, with the two leads.
  final Moment Function(double t, AvatarConfig a, AvatarConfig b) play;

  /// The set never changes, so it is sorted once, ahead of time if there is a
  /// [FilmReady].
  _Built? _built;
  _Built get _still => _built ??= _buildShot(this);
  late final _Place? _place = _placeOf(this);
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
      target: V3(mix(from.x, to.x), mix(from.y, to.y), mix(from.z, to.z)),
    );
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
  // Indoors after dark.
  'nightwall': [
    _b(0, 0, 24, .3, 0, 6, 0x48506E),
    _b(0, .2, 24, .1, 0, 1.0, 0x5B6484),
  ],
  'nightwindow': [
    _b(0, 0, 2.2, .14, 1.3, 2.2, 0xD9DCE6),
    _b(0, .08, 1.9, .06, 1.45, 1.9, 0x16203E),
    _b(0, .12, .1, .06, 1.45, 1.9, 0xD9DCE6),
    _b(0, .12, 1.9, .06, 2.36, .09, 0xD9DCE6),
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

Body _prop(On o) => Body(_stand(o));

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
  return Body(polys);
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
/// so it can last as long as the shot.
(List<Actor>, List<Particle>) _together(
  Interaction k,
  double t,
  AvatarConfig a,
  AvatarConfig b,
  Offset pa,
  Offset pb, {
  double y = 0,
}) {
  final at = t.clamp(0.0, k.seconds - .01);
  final p = posesFor(k, at, meFrom: pa, partnerFrom: pb, meLeft: true);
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
}) => (actors: actors, bodies: bodies, air: air);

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

Actor _inBed(
  AvatarConfig c,
  double x,
  double t, {
  bool up = false,
  bool talk = false,
  double blink = 0,
  double turn = 0,
  double nod = 0,
  double mouth = 0,
}) => up
    ? _stands(
        c,
        x,
        _bedZ - .95,
        0,
        t,
        y: .84,
        sit: 1,
        tuck: 1,
        talk: talk,
        blink: blink,
        turn: turn,
        nod: nod,
        mouth: mouth,
      )
    : _stands(
        c,
        x,
        _bedZ + 1.35,
        0,
        0,
        y: 1.2 + .01 * math.sin(t * 1.6 + x),
        lean: -_pi / 2,
        // On a good thick pillow.
        nod: .4,
        blink: blink,
        turn: turn,
        mouth: mouth,
      );

/// The blanket over that bed.
Body _quilt({bool up = false}) {
  final polys = <Poly>[];
  void box(double y1, double z0, double z1, int c) => addBox(
    polys,
    V3(-1.68, .74, _bedZ + z0),
    V3(1.68, y1, _bedZ + z1),
    Color(0xFF000000 | c),
  );
  if (up) {
    box(1.42, -.62, 1.78, 0x5E6FC0);
    box(1.46, -.8, -.6, 0xF4F6FF);
  } else {
    box(1.52, -.3, 1.2, 0x5E6FC0);
    // Feet.
    box(1.72, 1.2, 1.78, 0x5E6FC0);
    box(1.55, -.5, -.28, 0xF4F6FF);
  }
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
    final (who, air) = t < 7
        ? _together(
            Interaction.wave,
            t % 3.4,
            a,
            b,
            const Offset(-3.4, .6),
            const Offset(3.4, .6),
          )
        : _together(
            Interaction.bow,
            (t - 7) % 3.6,
            a,
            b,
            const Offset(-3.4, .6),
            const Offset(3.4, .6),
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
    if (shot.stars > 0) _stars(canvas, size, shot, t, horizon);

    final batch = SolidBatch(
      cam,
      light: sunlight,
      ambient: shot.dark ? .6 : .72,
      diffuse: .32,
      groundShade: shot.ground == null ? 0 : .14,
      groundHeight: 1.4,
      size: size,
    );
    if (shot.ground != null) {
      _ground(batch, shot);
      _shine(batch, shot);
    }
    final still = shot._still;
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
        if (q.facing(cam.eye)) to.add(q);
      }
    }
    sky.forEach(batch.add);
    for (final q in still.far) {
      if (q.facing(cam.eye)) batch.still(q);
    }
    birds.forEach(batch.add);
    final flip = film.flips(a, b);
    final m = _Acting(film, shot, t).play(flip ? b : a, flip ? a : b);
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
    visitClumps(still.tree, cam.eye, batch.still, [
      for (final p in m.actors)
        if (_inView(cam, size, p)) Clump(p.faces(cam.eye)),
      for (final o in m.bodies)
        Clump([
          for (final q in o.polys)
            if (q.facing(cam.eye)) q,
        ]),
      if (near.isNotEmpty) Clump(near),
    ], batch.add);
    batch.flush(canvas);
    paintParticles(canvas, cam, m.air);
    if (shot.rain) _rain(canvas, size, t);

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
    at.addAll([-70, -60, 70, 40]);
    cs.add(one);
    for (var i = -7; i < 7; i++) {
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

  void _stars(Canvas canvas, Size size, FilmShot s, double t, double horizon) {
    final n = (150 * s.stars).round();
    final paint = Paint();
    for (var i = 0; i < n; i++) {
      double r(double k) {
        final v = math.sin((i + 1) * k) * 43758.5453;
        return v - v.floor();
      }

      // They come out one after another in the shot that calls them back.
      final born = s == _starsBack ? 15 + r(3.3) * 7 : 0.0;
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
  'moon': _theMoonSmiled.startOf(_moonSmiles) + 14,
  'star': _theLastStar.startOf(_starChase) + 7,
  'sea': _somethingForTheSea.startOf(_sea8) + 14,
  'bolt': _theBolt.startOf(_boltEnters) + 12,
};
