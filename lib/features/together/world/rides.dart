import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/solid.dart';
import '../../../core/widgets/blocky_character.dart';
import '../room/room_choreo.dart';
import 'fireworks.dart';
import 'level.dart';
import 'uses.dart';

// The rides of the Starlight Fair. Where everything is depends on nothing but
// the time, which is the same on both phones, so the two of us are always in
// the same place at the same moment.

const _pi = math.pi;

double _ease(double a, double b, double t) {
  final k = ((t - a) / (b - a)).clamp(0.0, 1.0);
  return k * k * (3 - 2 * k);
}

/// A corner of its own in the world: where it is and which way its sides point.
class Frame {
  const Frame(this.o, this.x, this.y, this.z);

  /// Upright at [o], facing [facing] (0 looks toward +z).
  factory Frame.flat(V3 o, [double facing = 0]) {
    final c = math.cos(facing), s = math.sin(facing);
    return Frame(o, V3(c, 0, -s), const V3(0, 1, 0), V3(s, 0, c));
  }

  /// At [o] looking along [z] with [up] as nearly up as that allows.
  factory Frame.along(V3 o, V3 z, V3 up) {
    final f = z.unit, x = up.cross(f).unit;
    return Frame(o, x, f.cross(x), f);
  }

  final V3 o, x, y, z;

  V3 put(V3 p) => o + x * p.x + y * p.y + z * p.z;

  /// A frame inside this one, at [p] and turned by [facing].
  Frame at(V3 p, [double facing = 0]) {
    final c = math.cos(facing), s = math.sin(facing);
    return Frame(put(p), x * c - z * s, y, x * s + z * c);
  }

  /// Leaning forward by [a].
  Frame tipped(double a) {
    final c = math.cos(a), s = math.sin(a);
    return Frame(o, x, y * c + z * s, z * c - y * s);
  }
}

class _Kit {
  final polys = <Poly>[];

  void box(
    Frame f,
    double x0,
    double x1,
    double y0,
    double y1,
    double z0,
    double z1,
    int c, {
    bool glow = false,
  }) => addBox(
    polys,
    V3(x0, y0, z0),
    V3(x1, y1, z1),
    Color(0xFF000000 | c),
    finish: glow ? Finish.glow : Finish.lit,
    place: f.put,
  );

  Body get body => Body(polys, simple: true);

  /// One that goes in and out between the parts of what stands on [ground].
  Body among(Rect ground) => Body(polys, simple: true, within: ground);
}

/// How the camera watches somebody on a ride: at [look] from [dist] away, from
/// the side [yaw] and [pitch] above.
class RideShot {
  const RideShot(
    this.look,
    this.dist,
    this.pitch, [
    this.yaw = 0,
    this.cut = 0,
  ]);

  /// From [eye], looking at [look].
  factory RideShot.from(V3 eye, V3 look, [int cut = 0]) {
    final d = eye - look, dist = d.length;
    return RideShot(
      look,
      dist,
      math.asin(d.y / dist),
      math.atan2(d.x, d.z),
      cut,
    );
  }
  final V3 look;
  final double dist, pitch, yaw;

  /// Another number is another picture: the camera is there at once instead of
  /// flying over.
  final int cut;
}

abstract class Ride {
  const Ride();

  String get name;

  /// What it says on the board.
  String get about;

  /// Where it stands, and how far it reaches from there.
  Offset get at;
  double get reach;
  double get high;

  /// How many can ride; every two of them, 0 and 1, 2 and 3, belong together.
  int get seats;

  /// How long one go takes, for the ones that stop to let people on. 0 for one
  /// that always turns.
  double get trip => 0;

  RideShot film(double t, int n);

  /// The seat [n] at [t]: hips at its middle, looking along its z.
  Frame seat(double t, int n);

  /// Which arms whoever is in seat [n] folds in: the one next to somebody who is
  /// close, when they are [both] on. The other arm has all the room there is.
  ({double left, double right}) tuck(int n, {required bool both}) {
    final me = seat(0, n), gap = seat(0, n ^ 1).o - me.o;
    final side = gap.dot(me.x);
    // Across from each other there is all the room there is.
    if (!both || side.abs() > 2.1 || side.abs() < gap.length * .7) {
      return (left: 0, right: 0);
    }
    return side < 0 ? (left: 1, right: 0) : (left: 0, right: 1);
  }

  /// How wild it is just now, 0 to 1: hands up and screaming.
  double thrill(double t, int n) => 0;

  /// What moves. [fine] is off for one far away.
  List<Body> bodies(double t, {bool fine = true});

  /// The first of the two seats that are best got on at [t].
  int board(double t) => 0;

  /// Runs all day, with or without anybody on it.
  bool get byItself => true;

  /// For something to watch instead of ride: what whoever is on [n] does at [t],
  /// where they are in the world, when they are [both] there. [clock] goes on
  /// while it has not begun.
  Pose? plays(double t, int n, {required bool both, double clock = 0}) => null;

  /// What is said while it goes on, and from when: when we are [both] there, or
  /// alone.
  List<(double, String)> words({required bool both}) => const [];
}

/// By the id of what they stand on.
final rides = <String, Ride>{
  'coaster': Coaster.comet,
  'wheelbase': const WheelRide(),
  'carousel': const Carousel(),
  'pirateship': const PirateShip(),
  'droptower': const DropTower(),
  'flyingchairs': const FlyingChairs(),
  'bumpercars': const BumperCars(),
  'teacups': const Teacups(),
  'bigslide': BigSlide.rainbow,
  'fireworks': const Fireworks(),
};

/// Everything at the fair that turns, drops or swings.
class FairRides extends Mover {
  /// When the go of each ride that is on began, in the time of [at]. The others
  /// run by themselves.
  final began = <String, double>{};

  /// Those that stand still because somebody is waiting for somebody, and those
  /// with one of us on.
  final held = <String>{}, ridden = <String>{};

  /// What faded out of the way (see [WorldScene.clearView]).
  final hidden = <String>{};

  /// The time of [at] starts again after this long.
  static const wrap = 4400.0;

  double timeOf(String id, double t) {
    final r = rides[id]!;
    if (r.trip == 0) return t;
    if (held.contains(id)) return 0;
    final from = began[id];
    if (from == null || !(r.byItself || ridden.contains(id))) {
      return r.byItself ? (t + r.high * 3) % r.trip : 0;
    }
    var go = t - from;
    // A little before its start it waits. Longer before it, the time began
    // again since: also for a ride that somebody got off from long ago.
    if (go < (ridden.contains(id) ? -60 : -2)) go += wrap;
    if (go < 0) return 0;
    return ridden.contains(id) ? math.min(go, r.trip) : go % r.trip;
  }

  @override
  List<Body> at(double t, double dt, List<Offset> people) {
    final me = people.isEmpty ? Offset.zero : people.first;
    return [
      for (final MapEntry(key: id, value: r) in rides.entries)
        if (!hidden.contains(id) &&
            (sees?.call(
                  V3(r.at.dx, r.high / 2, r.at.dy),
                  math.sqrt(r.reach * r.reach + r.high * r.high / 4),
                ) ??
                true))
          for (final b in r.bodies(
            timeOf(id, t),
            fine: (r.at - me).distance < 15 + r.reach,
          ))
            // With one of us in it, it is sorted properly.
            ridden.contains(id) ? (b..simple = false) : b,
    ];
  }
}

// --- the giant wheel ----------------------------------------------------------

/// Hub height and spoke length of the giant wheel.
const wheelHub = 12.4, wheelReach = 11.0;

/// The middle of the giant wheel.
const wheelAt = Offset(-3, -26.5);

/// The big wheel: twelve cabins that stay upright as it turns.
class WheelRide extends Ride {
  const WheelRide();

  static const cabins = 12, lap = 88.0;

  /// Above a cabin's middle: over the riders' heads, clear of the next cabin.
  static const cabinRoof = 1.95;

  /// From a cabin's middle to its side, and to the middle of whoever sits in
  /// it: two of the widest people with their arms at their sides.
  static const cabinSide = 2.34, cabinSeat = 1.18;

  @override
  String get name => 'Giant wheel';
  @override
  String get about => 'Slow, and the whole town at your feet';
  @override
  Offset get at => wheelAt;
  @override
  double get reach => 13;
  @override
  double get high => 25;
  @override
  int get seats => cabins * 2;
  @override
  RideShot film(double t, int n) =>
      RideShot(seat(t, n).o + const V3(0, .9, 0), 13, .16);

  /// The middle of cabin [i]'s seat at [t].
  static V3 cabin(double t, int i) {
    final a = t / lap * 2 * _pi + i * 2 * _pi / cabins - _pi / 2;
    return V3(
      wheelAt.dx + math.cos(a) * wheelReach,
      wheelHub + math.sin(a) * wheelReach,
      wheelAt.dy,
    );
  }

  /// Two to a cabin, side by side, with room between them.
  @override
  Frame seat(double t, int n) {
    final c = cabin(t, (n ~/ 2) % cabins);
    return Frame.flat(
      V3(c.x + (n.isEven ? -cabinSeat : cabinSeat), c.y - .2, c.z),
    );
  }

  /// Whichever cabin is at the bottom.
  @override
  int board(double t) {
    var low = 0;
    for (var i = 1; i < cabins; i++) {
      if (cabin(t, i).y < cabin(t, low).y) low = i;
    }
    return low * 2;
  }

  static const _colors = [0xFF5C84, 0x6CCBFF, 0xFFC857, 0x5CE8C0];

  @override
  List<Body> bodies(double t, {bool fine = true}) {
    final wheel = _Kit(), out = <Body>[];
    final hub = V3(wheelAt.dx, wheelHub, wheelAt.dy);
    Frame spin(double a) {
      final c = math.cos(a), s = math.sin(a);
      return Frame(hub, V3(c, s, 0), V3(-s, c, 0), const V3(0, 0, 1));
    }

    final r = wheelReach * math.cos(_pi / cabins);
    final half = wheelReach * math.sin(_pi / cabins);
    double turn(int i) => t / lap * 2 * _pi + i * 2 * _pi / cabins - _pi / 2;
    // From the back to the front, see [Body.layered].
    if (fine) {
      for (var i = 0; i < cabins; i++) {
        wheel.box(
          spin(turn(i) + _pi / cabins),
          r * .6 - .06,
          r * .6 + .06,
          -half * .6,
          half * .6,
          -.74,
          -.68,
          0x8FA0FF,
        );
      }
    }
    for (var i = 0; i < cabins; i++) {
      final arm = spin(turn(i));
      wheel.box(arm, .5, wheelReach, -.09, .09, -.72, -.64, 0xF3EDE2);
    }
    for (var i = 0; i < cabins; i++) {
      wheel.box(
        spin(turn(i) + _pi / cabins),
        r - .08,
        r + .08,
        -half,
        half,
        -.7,
        -.62,
        0xFFE27A,
        glow: true,
      );
    }
    for (var i = 0; fine && i < cabins; i++) {
      // Lamps that run along the spokes.
      final arm = spin(turn(i));
      for (var k = 1; k < 6; k++) {
        final on = ((t * 2).floor() + k + i) % 3 == 0;
        wheel.box(
          arm,
          k * 1.75 - .13,
          k * 1.75 + .13,
          -.13,
          .13,
          -.64,
          -.58,
          on ? 0xFFF3B0 : _colors[i % 4],
          glow: true,
        );
      }
    }
    for (var i = 0; i < cabins; i++) {
      final f = Frame.flat(cabin(t, i)), kit = _Kit(), col = _colors[i % 4];
      const w = cabinSide;
      kit
        ..box(f, -w, w, -.75, -.62, -.5, 1, col)
        ..box(f, -w, w, -.62, -.2, .92, 1, col)
        ..box(f, -w, w, -.62, .1, -.5, -.42, col)
        ..box(
          f,
          -w - .07,
          w + .07,
          cabinRoof,
          cabinRoof + .12,
          -.56,
          1.06,
          col,
        );
      if (fine) {
        // The bench, and the sides one leans on.
        kit
          ..box(f, -w + .08, w - .08, -.62, -.3, -.42, .3, 0xFFF1DC)
          ..box(f, -w, -w + .08, -.62, -.2, -.42, .92, col)
          ..box(f, w - .08, w, -.62, -.2, -.42, .92, col);
      }
      for (final dx in [-w + .05, w - .05]) {
        kit.box(f, dx - .04, dx + .04, -.1, cabinRoof, -.46, -.38, 0xF3EDE2);
      }
      out.add(kit.body);
    }
    return [Body(wheel.polys, simple: true, layered: true), ...out];
  }
}

// --- the carousel -------------------------------------------------------------

/// Six pairs of horses going up and down.
class Carousel extends Ride {
  const Carousel();

  static const pairs = 6, lap = 22.0;
  static const _radius = [3.34, 1.8];

  @override
  String get name => 'Carousel';
  @override
  String get about => 'Pick a horse. They all go up and down';
  @override
  Offset get at => const Offset(5, -11.5);
  @override
  double get reach => 4.4;
  @override
  double get high => 5.6;
  @override
  int get seats => pairs * 2;

  /// Round with the horse, from outside, so nothing gets in between.
  @override
  RideShot film(double t, int n) => RideShot(
    _horse(t, n).o + const V3(0, 1.35, 0),
    7.6,
    .1,
    t / lap * 2 * _pi + (n ~/ 2) * 2 * _pi / pairs + .62,
  );

  Frame _horse(double t, int n) {
    final a = t / lap * 2 * _pi + (n ~/ 2) * 2 * _pi / pairs;
    final r = _radius[n % 2];
    final up = .16 * math.sin(t * 2.2 + n * 1.9);
    return Frame.flat(
      V3(at.dx + math.sin(a) * r, .95 + up, at.dy + math.cos(a) * r),
      a + _pi / 2,
    );
  }

  @override
  Frame seat(double t, int n) => _horse(t, n).at(const V3(0, .5, -.05));

  /// The pair that is in front.
  @override
  int board(double t) {
    var best = 0;
    for (var i = 1; i < pairs; i++) {
      if (_horse(t, i * 2).o.z > _horse(t, best * 2).o.z) best = i;
    }
    return best * 2;
  }

  static const _coats = [
    0xFFFFFF,
    0xC9A6F0,
    0x9ED2F0,
    0xFFD9A0,
    0xFFB3CE,
    0xA8E6CF,
  ];

  @override
  List<Body> bodies(double t, {bool fine = true}) => [
    for (var n = 0; n < seats; n++)
      () {
        final f = _horse(t, n), k = _Kit(), c = _coats[(n * 5 + 1) % 6];
        k.box(f, -.24, .24, .0, .44, -.62, .56, c);
        if (!fine) return k.body;
        k
          ..box(f, -.15, .15, .3, .98, .46, .74, c)
          ..box(f, -.17, .17, .84, 1.16, .56, 1.02, c)
          ..box(f, -.06, .06, .5, 1.2, .38, .48, 0x7A4B30)
          ..box(f, -.07, .07, .0, .42, -.76, -.62, 0x7A4B30)
          ..box(f, -.27, .27, .42, .5, -.32, .2, 0xE5486A);
        for (final (x, z) in const [
          (-.16, .42),
          (.16, .36),
          (-.16, -.5),
          (.16, -.44),
        ]) {
          k.box(f, x - .07, x + .07, -.5, .0, z - .08, z + .08, c);
        }
        // Pole, from the floor to the roof.
        final p = Frame.flat(V3(f.o.x, 0, f.o.z), t);
        final hx = f.o + f.z * .3;
        k.box(
          Frame.flat(V3(hx.x, 0, hx.z)),
          -.035,
          .035,
          .3,
          3.7,
          -.035,
          .035,
          p.o.y == 0 ? 0xE8C45A : 0xE8C45A,
        );
        return k.body;
      }(),
  ];
}

// --- the pirate ship ----------------------------------------------------------

/// Swings higher and higher, and slowly comes to rest again.
class PirateShip extends Ride {
  const PirateShip();

  static const _hub = 9.4, _arm = 6.7, _most = 1.12;

  @override
  String get name => 'Pirate ship';
  @override
  String get about => 'Swings higher every time';
  @override
  Offset get at => const Offset(20, -26.5);
  @override
  double get reach => 9.5;
  @override
  double get high => 11;
  @override
  int get seats => 8;
  @override
  double get trip => 44;
  @override
  RideShot film(double t, int n) {
    final p = seat(t, n).o;
    return RideShot(V3((p.x + at.dx) / 2, p.y * .55 + 2.6, at.dy), 13.5, .1);
  }

  static double angle(double t) =>
      _most *
      _ease(3, 17, t) *
      (1 - _ease(29, 41, t)) *
      math.sin((t - 3) * 2 * _pi / 5.2);

  Frame _hull(double t) {
    final a = angle(t), c = math.cos(a), s = math.sin(a);
    return Frame(
      V3(at.dx, _hub, at.dy),
      V3(c, s, 0),
      V3(-s, c, 0),
      const V3(0, 0, 1),
    );
  }

  /// Four benches, all looking at the middle: the two at the ends first.
  @override
  Frame seat(double t, int n) {
    final row = const [2.75, -2.75, 1.25, -1.25][n ~/ 2];
    return _hull(t).at(
      V3(
        row,
        -_arm + .74 + row.abs() * .12,
        (n.isEven ? -.76 : .76) * (row > 0 ? 1 : -1),
      ),
      row > 0 ? -_pi / 2 : _pi / 2,
    );
  }

  @override
  double thrill(double t, int n) => ((angle(t).abs() - .5) * 2).clamp(0.0, 1.0);

  @override
  List<Body> bodies(double t, {bool fine = true}) {
    final f = _hull(t), k = _Kit();
    const b = -_arm;
    k
      ..box(f, -2.2, 2.2, b - .5, b + .2, -1.0, 1.0, 0x7A4326)
      ..box(f, -3.4, 3.4, b, b + .3, -1.42, 1.42, 0x9A5A2E);
    for (final z in [-1.46, 1.38]) {
      k
        ..box(f, -3.5, 3.5, b + .3, b + .95, z, z + .08, 0xB5703A)
        ..box(f, -3.5, 3.5, b + .95, b + 1.06, z - .02, z + .1, 0xFFC857);
    }
    for (final s in [-1.0, 1.0]) {
      double x(double v) => v * s;
      void both(double p, double q, double y0, double y1, double w, int c) => k
          .box(f, math.min(x(p), x(q)), math.max(x(p), x(q)), y0, y1, -w, w, c);
      both(3.4, 4.1, b + .2, b + 1.5, 1.2, 0x9A5A2E);
      both(4.1, 4.6, b + .8, b + 2.1, .75, 0xB5703A);
      // The arms it hangs on.
      for (final z in [-1.24, 1.24]) {
        k.box(
          Frame.along(
            f.put(V3(0, 0, z)),
            f.x * (s * 2.2) + f.y * (b + .5),
            f.z,
          ),
          -.07,
          .07,
          -.07,
          .07,
          0,
          math.sqrt(2.2 * 2.2 + (b + .5) * (b + .5)),
          0xF3EDE2,
        );
      }
    }
    // A head at the front, a lantern at the back.
    k
      ..box(f, 4.5, 5.3, b + 1.9, b + 2.6, -.3, .3, 0xFFC857)
      ..box(f, 5.0, 5.1, b + 2.3, b + 2.42, -.32, .32, 0x23262E)
      ..box(f, -4.7, -4.3, b + 2.1, b + 2.6, -.2, .2, 0xFFF3B0, glow: true);
    if (fine) {
      for (final row in [2.75, -2.75, 1.25, -1.25]) {
        final y = b + .3 + row.abs() * .12, s = row.sign;
        k.box(
          f,
          math.min(row + s * .4, row + s * .54),
          math.max(row + s * .4, row + s * .54),
          y,
          y + 1.3,
          -1.32,
          1.32,
          0xC23B4E,
        );
        k.box(f, row - .35, row + .4, y, y + .3, -1.32, 1.32, 0xC23B4E);
      }
    }
    k.box(f, -.5, .5, -.5, .5, -1.7, 1.7, 0xFFC857);
    return [k.body];
  }
}

// --- the drop tower -----------------------------------------------------------

/// Slowly up, a long look at the town, and down in two seconds.
class DropTower extends Ride {
  const DropTower();

  static const top = 19.0, _low = 1.0;

  @override
  String get name => 'Star Drop';
  @override
  String get about => 'All the way up. Then all the way down';
  @override
  Offset get at => const Offset(36, -26.5);
  @override
  double get reach => 3.4;
  @override
  double get high => 24;
  @override
  int get seats => 8;
  @override
  double get trip => 27;
  @override
  RideShot film(double t, int n) =>
      RideShot(seat(t, n).o + const V3(0, .7, 0), 10, .2, (n ~/ 2) * _pi / 2);

  static const _drop = 17.0, _g = 15.0;

  static double height(double t) {
    if (t < _drop) return _low + (top - _low) * _ease(3.5, 14, t);
    final f = t - _drop, y = top - _g * f * f / 2;
    const soft = 5.6;
    if (y > soft) return y;
    // Caught by the brakes, a little bounce, and gently down.
    final s = f - math.sqrt(2 * (top - soft) / _g);
    return 2.6 +
        (soft - 2.6) * math.exp(-s * 5) -
        (2.6 - _low) * _ease(1.4, 4.4, s) +
        .5 * math.sin(s * 5) * math.exp(-s * 1.8);
  }

  Frame _side(double t, int i) =>
      Frame.flat(V3(at.dx, height(t), at.dy), i * _pi / 2);

  /// Two on each side, looking out; the ones in front first.
  @override
  Frame seat(double t, int n) =>
      _side(t, n ~/ 2).at(V3(n.isEven ? -.76 : .76, .5, 2.1));

  @override
  double thrill(double t, int n) =>
      t > _drop - .1 && t < _drop + 2.2 ? 1 : .15 * _ease(9, 14, t);

  @override
  List<Body> bodies(double t, {bool fine = true}) {
    final k = _Kit();
    for (var i = 0; i < 4; i++) {
      final f = _side(t, i), c = i.isEven ? 0xE5486A : 0xFFC857;
      k
        ..box(f, -1.45, 1.45, -.1, .2, .95, 2.45, c)
        ..box(f, -1.45, 1.45, .2, 1.9, 1.35, 1.7, 0x3A2F6B)
        ..box(f, -1.45, 1.45, 1.9, 2.1, 1.3, 2.0, 0xFFF3B0, glow: true);
      if (fine) {
        for (final x in [-1.4, 0.0, 1.4]) {
          k.box(f, x - .05, x + .05, .2, 1.2, 1.7, 1.95, c);
        }
      }
    }
    return [k.body];
  }
}

// --- the flying chairs --------------------------------------------------------

/// Double chairs on long chains that swing out as it turns.
class FlyingChairs extends Ride {
  const FlyingChairs();

  static const chairs = 8;
  static const _rim = 3.5, _chain = 4.9, _speed = .95;

  @override
  String get name => 'Flying chairs';
  @override
  String get about => 'Round and out over the trees';
  @override
  Offset get at => const Offset(52, -26.4);
  @override
  double get reach => 8;
  @override
  double get high => 11;
  @override
  int get seats => chairs * 2;
  @override
  double get trip => 42;
  @override
  RideShot film(double t, int n) {
    final p = seat(t, n).o;
    return RideShot(
      V3((p.x + at.dx) / 2, (p.y + _roof(t)) / 2, (p.z + at.dy) / 2),
      15.5,
      .06,
    );
  }

  /// How fast it turns, 0 to 1.
  static double pace(double t) => _ease(3, 14, t) * (1 - _ease(27, 38, t));

  /// How far round it is: the speed added up.
  static double turned(double t) {
    // The whole of a smooth step from 0 to 1 is half its length.
    double sum(double a, double b, double t) {
      final w = b - a, k = ((t - a) / w).clamp(0.0, 1.0);
      return w * (k * k * k - k * k * k * k / 2) + math.max(0, t - b);
    }

    return _speed * (sum(3, 14, t) - sum(27, 38, t));
  }

  static double _roof(double t) => 6.2 + 2.6 * pace(t);

  Frame _chair(double t, int i) {
    final a = turned(t) + i * 2 * _pi / chairs, p = pace(t);
    final out = V3(math.sin(a), 0, math.cos(a));
    final along = V3(math.cos(a), 0, -math.sin(a));
    final tilt = .78 * p * p + .03 * math.sin(t * 1.7 + i) * p;
    final down = V3(0, -math.cos(tilt), 0) + out * math.sin(tilt);
    final from = V3(at.dx, _roof(t), at.dy) + out * _rim;
    return Frame.along(from + down * _chain, along, down * -1);
  }

  @override
  Frame seat(double t, int n) =>
      _chair(t, n ~/ 2).at(V3(n.isEven ? -.76 : .76, 0, 0));

  /// The chair in front.
  @override
  int board(double t) => 0;

  @override
  double thrill(double t, int n) => .55 * pace(t);

  @override
  List<Body> bodies(double t, {bool fine = true}) {
    final roof = _Kit(), y = _roof(t);
    for (var i = 0; i < 4; i++) {
      final f = Frame.flat(V3(at.dx, y, at.dy), turned(t) + i * _pi / 4);
      roof
        ..box(
          f,
          -1.75,
          1.75,
          .0,
          .55,
          -4.1,
          4.1,
          i.isEven ? 0xFF6B8B : 0xFFF3E2,
        )
        ..box(
          f,
          -1.0,
          1.0,
          .55,
          1.1,
          -2.4,
          2.4,
          i.isEven ? 0xFFF3E2 : 0xFF6B8B,
        );
      if (fine) {
        for (final z in [-4.14, 4.1]) {
          roof.box(f, -.7, .7, .12, .42, z, z + .04, 0xFFE27A, glow: true);
        }
      }
    }
    return [
      roof.body,
      for (var i = 0; i < chairs; i++)
        () {
          final f = _chair(t, i), k = _Kit();
          final c = const [0xE5486A, 0x3FA7D6, 0xFFC857, 0x4FB58A][i % 4];
          k
            ..box(f, -1.34, 1.34, -.34, -.2, -.42, .4, c)
            ..box(f, -1.34, 1.34, -.2, .5, -.5, -.42, c);
          for (final x in [-1.32, 1.32]) {
            k.box(f, x - .03, x + .03, -.2, _chain, -.1, -.04, 0xD7DCE4);
          }
          if (fine) k.box(f, -1.32, 1.32, .2, .28, .42, .5, 0xF3EDE2);
          return k.body;
        }(),
    ];
  }
}

// --- the bumper cars ----------------------------------------------------------

/// Two and two they drive at each other, bump, and back off again.
class BumperCars extends Ride {
  const BumperCars();

  static const every = 4.4;

  @override
  String get name => 'Bumper cars';
  @override
  String get about => 'You against me, all day long';
  @override
  Offset get at => const Offset(21.5, -11.5);
  @override
  double get reach => 7.5;
  @override
  double get high => 4;
  @override
  int get seats => 4;
  @override
  RideShot film(double t, int n) {
    final p = seat(t, n).o;
    return RideShot(V3((p.x + at.dx) / 2, 1.3, (p.z * 2 + at.dy) / 3), 10, .5);
  }

  static double _phase(double t, int n) => t / every + (n ~/ 2) * .4;

  /// Seconds since car [n] last bumped.
  static double since(double t, int n) => (_phase(t, n) % 1) * every;

  Frame _car(double t, int n) {
    final p = _phase(t, n) * _pi, side = n.isEven ? -1.0 : 1.0;
    final gap = 1.02 + 3.9 * math.sin(p).abs();
    final z = (n < 2 ? 2.1 : -2.1) + .75 * math.sin(t * .8 + n ~/ 2);
    final jolt = math.exp(-since(t, n) * 7) * .16;
    return Frame.flat(
      V3(at.dx + side * gap, .2, at.dy + z),
      -side * _pi / 2 + side * .6 * math.sin(p * 2),
    ).tipped(jolt);
  }

  @override
  Frame seat(double t, int n) => _car(t, n).at(const V3(0, .56, -.2));

  @override
  double thrill(double t, int n) => math.exp(-since(t, n) * 2.2);

  @override
  List<Body> bodies(double t, {bool fine = true}) => [
    for (var n = 0; n < seats; n++)
      () {
        final f = _car(t, n), k = _Kit();
        final c = const [0xE5486A, 0x3FA7D6, 0xFFC857, 0x8F6BD0][n];
        k
          ..box(f, -.84, .84, .0, .3, -.94, .94, 0x23262E)
          ..box(f, -.76, .76, .3, .62, .3, .84, c)
          ..box(f, -.76, .76, .3, 1.2, -.86, -.66, c);
        for (final x in [-.8, .64]) {
          k.box(f, x, x + .16, .3, .72, -.8, .5, c);
        }
        if (fine) {
          k
            ..box(f, -.5, -.26, .4, .56, .84, .88, 0xFFF3B0, glow: true)
            ..box(f, .26, .5, .4, .56, .84, .88, 0xFFF3B0, glow: true)
            ..box(f, -.03, .03, 1.2, 3.5, -.8, -.74, 0xD7DCE4);
          // Sparks where it meets the ceiling, and where the cars meet.
          final s = since(t, n);
          if (s < .3) {
            k.box(f, -.12, .12, 3.5, 3.72, -.9, -.66, 0xFFF9D0, glow: true);
            for (var i = 0; i < 4; i++) {
              final x = -.5 + i * .33, y = .5 + s * 3 + (i % 2) * .3;
              k.box(
                f,
                x,
                x + .09,
                y,
                y + .09,
                .9 - s,
                .99 - s,
                0xFFE27A,
                glow: true,
              );
            }
          }
        }
        return k.body;
      }(),
  ];
}

// --- the teacups --------------------------------------------------------------

/// Cups that spin on a plate that turns. The two of you look at each other.
class Teacups extends Ride {
  const Teacups();

  static const cups = 5;

  @override
  String get name => 'Teacups';
  @override
  String get about => 'Face to face, and very dizzy';
  @override
  Offset get at => const Offset(47.5, -11.5);
  @override
  double get reach => 6;
  @override
  double get high => 3.4;
  @override
  int get seats => cups * 2;
  @override
  RideShot film(double t, int n) =>
      RideShot(_cup(t, n ~/ 2).o + const V3(0, 1.0, 0), 9, .42);

  Frame _cup(double t, int i) {
    final a = t * .32 + i * 2 * _pi / cups;
    return Frame.flat(
      V3(at.dx + math.sin(a) * 3.5, .34, at.dy + math.cos(a) * 3.5),
      -(t * 1.15 + 1.3 * math.sin(t * .45 + i) + i),
    );
  }

  @override
  Frame seat(double t, int n) => _cup(
    t,
    n ~/ 2,
  ).at(V3(0, .62, n.isEven ? -1.02 : 1.02), n.isEven ? 0 : _pi);

  @override
  int board(double t) {
    var best = 0;
    for (var i = 1; i < cups; i++) {
      if (_cup(t, i).o.z > _cup(t, best).o.z) best = i;
    }
    return best * 2;
  }

  @override
  double thrill(double t, int n) =>
      (.35 + .35 * math.cos(t * .45 + n ~/ 2)).clamp(0.0, 1.0) * .6;

  @override
  List<Body> bodies(double t, {bool fine = true}) => [
    for (var i = 0; i < cups; i++)
      () {
        final f = _cup(t, i), k = _Kit();
        final c = const [0xFFB3CE, 0x9ED2F0, 0xFFE27A, 0xA8E6CF, 0xC9A6F0][i];
        k
          ..box(f, -1.6, 1.6, -.04, .08, -1.6, 1.6, 0xFFFFFF)
          ..box(f, -1.05, 1.05, .08, .34, -1.05, 1.05, c);
        for (final s in [-1.0, 1.0]) {
          final lo = s < 0 ? -1.38 : 1.24, hi = s < 0 ? -1.24 : 1.38;
          k
            ..box(f, -1.38, 1.38, .3, 1.16, lo, hi, c)
            ..box(f, lo, hi, .3, 1.16, -1.24, 1.24, c);
          if (fine) {
            k.box(f, -1.4, 1.4, .82, .94, lo - .02, hi + .02, 0xFFFFFF);
          }
        }
        if (fine) {
          k
            ..box(f, 1.38, 1.7, .5, .62, -.12, .12, c)
            ..box(f, 1.62, 1.76, .5, 1.02, -.12, .12, c)
            // Something to turn, over the knees.
            ..box(f, -.07, .07, .34, 1.12, -.07, .07, 0xF3EDE2)
            ..box(f, -.3, .3, 1.12, 1.2, -.3, .3, 0xFFC857);
        }
        return k.body;
      }(),
  ];
}

// --- the roller coaster -------------------------------------------------------

/// The Comet: up, down, round a loop and home. The track is worked out once.
class Coaster extends Ride {
  Coaster._() {
    _lay();
    _run();
  }

  static final comet = Coaster._();

  static const cars = 4, _gap = 2.35, _step = .4;
  static const _gravity = 10.5;

  /// The loop: its middle, how big, and how far it moves aside.
  static const _loopX = -33.0, _loopZ = -15.4, _loopR = 4.5, _aside = 2.2;
  static const _low = 1.5;

  @override
  String get name => 'The Comet';
  @override
  String get about => 'Up the hill, down the drop and round the loop';
  @override
  Offset get at => const Offset(-33, -19);
  @override
  double get reach => 17;
  @override
  double get high => 16;
  @override
  int get seats => cars * 2;
  @override
  double get trip => _trip;

  /// From behind the car, looking where it goes; the loop from the side.
  @override
  RideShot film(double t, int n) {
    final s = (along(t) - (n ~/ 2) * _gap) % length, f = track(s);
    final d = at3(s + 3.5) - at3(s - 3.5);
    // Faces first, in the station; then round to where it goes.
    final from = along(t) - _start;
    final faces = 1 - _ease(1, 9, from);
    final chase = turnToward(
      math.atan2(-d.x, -d.z),
      math.atan2(-d.x, -d.z) + 2.5,
      faces,
    );
    final k =
        _ease(_loopFrom - 7, _loopFrom, s) *
        (1 - _ease(_loopTo - 1, _loopTo + 6, s));
    final slope = (d.y / d.length) * (1 - k);
    final me = f.o + const V3(0, 1.9, 0);
    const loop = V3(_loopX, _low + _loopR, _loopZ - _aside / 2);
    return RideShot(
      me + (loop - me) * (k * .7),
      8.4 + 6 * k,
      ((.3 - .62 * slope) * (1 - k) + .1 * k).clamp(.04, .95),
      turnToward(chase, 0, k),
    );
  }

  /// Along the track, every [_step]: where it is and which way is up on it.
  late final List<V3> _p, _up;
  late final double length;

  /// Where the chain pulls, and where the brakes are.
  late final double _liftFrom, _liftTo, _brakes, _loopFrom, _loopTo;

  /// When the front car gets to each of those points.
  late final Float64List _at;
  late final double _trip;

  static const _wait = 4.0;

  /// All of it, the fence too.
  static const _ground = Rect.fromLTRB(-51.2, -35, -17.4, -5.4);

  void _lay() {
    final dense = <(V3, V3?)>[];
    void curve(List<V3> c) {
      for (var i = 1; i + 2 < c.length; i++) {
        final a = c[i - 1], b = c[i], d = c[i + 1], e = c[i + 2];
        for (var k = 0; k < 24; k++) {
          final t = k / 24, t2 = t * t, t3 = t2 * t;
          dense.add((
            (b * 2 +
                    (d - a) * t +
                    (a * 2 - b * 5 + d * 4 - e) * t2 +
                    (b * 3 - a - d * 3 + e) * t3) *
                .5,
            null,
          ));
        }
      }
    }

    const entry = V3(_loopX, _low, _loopZ);
    const exit = V3(_loopX, _low, _loopZ - _aside);
    curve(const [
      V3(-46, 1.2, -8),
      // The station.
      V3(-41, 1.2, -8),
      V3(-34, 1.2, -8),
      V3(-26, 1.2, -8),
      V3(-21.4, 1.3, -9.2),
      V3(-19.2, 1.6, -13),
      // Up the chain.
      V3(-19.2, 3.8, -17),
      V3(-19.2, 9.4, -23),
      V3(-19.6, 14.0, -28.4),
      V3(-22.4, 14.9, -31.6),
      // The big drop.
      V3(-27, 13.0, -32),
      V3(-32, 6.0, -32),
      V3(-36.5, 2.0, -32),
      V3(-41, 4.4, -31.8),
      V3(-45.6, 8.2, -30.4),
      V3(-48, 8.4, -26.6),
      V3(-48.2, 5.0, -21.6),
      V3(-47.6, 1.9, -17.4),
      V3(-44, _low, -15.5),
      V3(-38, _low, -15.4),
      entry,
      V3(-28, _low, -15.4),
    ]);
    for (var k = 0; k < 96; k++) {
      final a = k / 96 * 2 * _pi;
      dense.add((
        V3(
          _loopX + _loopR * math.sin(a),
          _low + _loopR * (1 - math.cos(a)),
          _loopZ - _aside * _ease(0, 1, k / 96),
        ),
        V3(-math.sin(a), math.cos(a), 0),
      ));
    }
    curve(const [
      V3(-38, _low, -17.6),
      exit,
      V3(-28.4, _low, -17.7),
      V3(-24.4, 2.4, -19.4),
      V3(-23.4, 4.4, -23.2),
      V3(-26, 6.4, -26.8),
      V3(-31, 6.6, -27.8),
      V3(-36.4, 4.6, -27.4),
      V3(-41.2, 5.0, -25),
      V3(-43.4, 6.0, -20.4),
      // Over the way into the loop.
      V3(-43.8, 6.2, -15.6),
      V3(-44.2, 4.0, -11.2),
      V3(-44.0, 1.7, -8.6),
      V3(-41, 1.2, -8),
      V3(-34, 1.2, -8),
    ]);

    // Points at the same distance from each other.
    final p = <V3>[dense.first.$1], loop = <V3?>[null];
    var over = 0.0;
    for (var i = 0; i < dense.length; i++) {
      final a = dense[i], b = dense[(i + 1) % dense.length];
      final d = (b.$1 - a.$1).length;
      if (d < 1e-9) continue;
      while (over + _step <= d) {
        over += _step;
        p.add(a.$1 + (b.$1 - a.$1) * (over / d));
        final u = a.$2, v = b.$2;
        loop.add(u == null || v == null ? u ?? v : u + (v - u) * (over / d));
      }
      over -= d;
    }
    final n = p.length;
    length = n * _step;
    final up = List<V3>.filled(n, const V3(0, 1, 0));
    for (var i = 0; i < n; i++) {
      final fixed = loop[i];
      if (fixed != null) {
        up[i] = fixed.unit;
        continue;
      }
      // Leaning into the bends.
      final a = p[(i - 6 + n) % n], b = p[i], c = p[(i + 6) % n];
      final bend = (c - b).unit - (b - a).unit;
      final lean = V3(bend.x, 0, bend.z) * 1.5;
      up[i] = (const V3(0, 1, 0) + lean).unit;
    }
    // Evened out, so nothing jerks.
    _up = [
      for (var i = 0; i < n; i++)
        () {
          var s = const V3(0, 0, 0);
          for (var k = -4; k <= 4; k++) {
            s += up[(i + k + n) % n];
          }
          return s.unit;
        }(),
    ];
    _p = p;
    double near(V3 q) {
      var best = 0;
      for (var i = 1; i < n; i++) {
        if ((p[i] - q).length < (p[best] - q).length) best = i;
      }
      return best * _step;
    }

    _liftFrom = near(const V3(-19.2, 1.6, -13));
    _liftTo = near(const V3(-22.4, 14.9, -31.6));
    _brakes = near(const V3(-44.2, 4.0, -11.2));
    _loopFrom = near(entry);
    _loopTo = near(exit);
  }

  /// The front of the train in the station.
  static const _start = 11.5;

  void _run() {
    final n = _p.length;
    _at = Float64List(n + 1);
    var t = _wait, v = .2;
    final from = (_start / _step).round();
    // Of the whole train, its middle is what falls.
    double high(double s) => at3(s - _gap * (cars - 1) / 2).y;
    for (var i = 0; i < n; i++) {
      _at[i] = t;
      final s = (from + i) * _step, left = length - i * _step;
      final fall = high(s) - high(s + _step);
      if (s < _liftFrom) {
        v = math.min(3.4, v + _step * .5);
      } else if (s < _liftTo + 2) {
        v += (3.4 - v) * .2;
      } else if (s < _brakes) {
        v = math.sqrt(
          math.max(9, v * v + 2 * _gravity * fall - v * v * .0035 * _step),
        );
      } else {
        v = math.min(v, math.max(.35, math.sqrt(2 * 3.4 * left)));
        v = math.max(v - _step * .55, math.min(v, 4.2));
        v = math.min(v, math.max(.35, math.sqrt(2 * 1.6 * left)));
      }
      t += _step / v;
    }
    _at[n] = t;
    _trip = t + 1.5;
  }

  /// How far the front car is along the track at [t].
  double along(double t) {
    if (t <= _wait) return _start;
    if (t >= _at.last) return _start + length;
    var lo = 0, hi = _at.length - 1;
    while (hi - lo > 1) {
      final m = (lo + hi) >> 1;
      _at[m] <= t ? lo = m : hi = m;
    }
    return _start + (lo + (t - _at[lo]) / (_at[hi] - _at[lo])) * _step;
  }

  V3 at3(double s) => _mix(_p, s);

  V3 _mix(List<V3> of, double s) {
    final n = of.length, k = (s / _step) % n, i = k.floor() % n;
    return of[i] + (of[(i + 1) % n] - of[i]) * (k - k.floor());
  }

  /// The track [s] along it.
  Frame track(double s) =>
      Frame.along(at3(s), at3(s + .5) - at3(s - .5), _mix(_up, s));

  Frame car(double t, int i) => track(along(t) - i * _gap);

  @override
  Frame seat(double t, int n) =>
      car(t, n ~/ 2).at(V3(n.isEven ? -.76 : .76, .84, -.2));

  double speed(double t) => (along(t + .1) - along(t - .1)) / .2;

  @override
  double thrill(double t, int n) {
    final v = speed(t), down = -car(t, n ~/ 2).z.y;
    return (((v - 6) / 6).clamp(0.0, 1.0) * (.55 + down)).clamp(0.0, 1.0);
  }

  /// The moment it goes over the top.
  double get topAt {
    for (var i = 0; i < _at.length - 1; i++) {
      if (_start + i * _step >= _liftTo + 3) return _at[i];
    }
    return 0;
  }

  @override
  List<Body> bodies(double t, {bool fine = true}) => [
    for (var i = 0; i < cars; i++)
      () {
        final f = car(t, i), k = _Kit(), c = i == 0 ? 0xE5486A : 0xF0607C;
        k
          ..box(f, -1.36, 1.36, .14, .42, -1.0, .98, 0x3A2F6B)
          ..box(f, -1.36, 1.36, .42, 1.75, -1.02, -.86, c);
        for (final x in [-1.42, 1.3]) {
          k.box(f, x, x + .12, .3, 1.0, -.95, .9, c);
        }
        k.box(f, -1.36, 1.36, .42, .94, .8, .98, c);
        if (i == 0) {
          k
            ..box(f, -1.05, 1.05, .2, .78, .98, 1.4, c)
            ..box(f, -.55, .55, .2, .6, 1.4, 1.75, 0xFFC857)
            ..box(f, -.7, -.4, .5, .7, 1.4, 1.44, 0xFFF3B0, glow: true)
            ..box(f, .4, .7, .5, .7, 1.4, 1.44, 0xFFF3B0, glow: true);
        }
        if (fine) {
          k
            ..box(f, -1.2, 1.2, 1.02, 1.12, .36, .46, 0xFFC857)
            ..box(f, -.06, .06, .42, 1.02, .38, .46, 0xFFC857);
        }
        return k.among(_ground);
      }(),
  ];

  /// The rails, ties and legs, in the world. [place] is not needed: it is where
  /// it is.
  List<Poly> rails() {
    final out = <Poly>[];
    final n = _p.length;
    var i = 0, count = 0;
    while (i < n) {
      // Long pieces where it is straight, short ones in the bends.
      final a = track(i * _step);
      var len = 1;
      while (len < 7 && i + len < n) {
        final b = track((i + len) * _step);
        if (a.z.dot(b.z) < .976 || a.y.dot(b.y) < .97) break;
        len++;
      }
      final p = a.o, q = track(math.min(n, i + len) * _step).o;
      final mid = track((i + len / 2) * _step);
      final f = Frame.along((p + q) * .5, q - p, mid.y);
      final half = (q - p).length / 2 + .05;
      for (final x in [-.62, .5]) {
        final from = out.length;
        addBox(
          out,
          V3(x, -.02, -half),
          V3(x + .12, .12, half),
          const Color(0xFFFFC857),
          place: f.put,
        );
        // The ends are never seen, and from afar only its top and outside.
        for (var k = out.length - 1; k >= from; k--) {
          if (out[k].n.dot(f.z).abs() > .9) {
            out.removeAt(k);
          } else if (out[k].n.dot(f.y) < .5 && out[k].n.dot(f.x) * x < .1) {
            out[k].wide = .18;
          }
        }
      }
      if (count.isEven) {
        final from = out.length;
        addBox(
          out,
          const V3(-.72, -.14, -.16),
          const V3(.72, -.02, .16),
          const Color(0xFF5B6BE0),
          place: f.put,
        );
        for (final q in out.skip(from)) {
          q.wide = .3;
        }
      }
      count++;
      i += len;
    }
    // Legs, wherever there is nothing but ground under it.
    for (var s = 3.0; s < length; s += 4.6) {
      final f = track(s);
      if (f.o.y < 1.9 || f.y.y < .6) continue;
      var clear = true;
      for (var k = 0; k < n; k++) {
        final d = V3(_p[k].x - f.o.x, 0, _p[k].z - f.o.z).length;
        if (d < 1.5 && _p[k].y < f.o.y - 1.2) clear = false;
      }
      if (!clear) continue;
      addBox(
        out,
        V3(f.o.x - .16, 0, f.o.z - .16),
        V3(f.o.x + .16, f.o.y - .16, f.o.z + .16),
        const Color(0xFFF3EDE2),
        bottom: false,
      );
    }
    // What holds the loop, on its far side.
    for (final x in [-2.6, 2.6]) {
      addBox(
        out,
        V3(_loopX + x - .18, 0, _loopZ - _aside - 1.7),
        V3(_loopX + x + .18, 9.2, _loopZ - _aside - 1.34),
        const Color(0xFF6F7EEC),
        bottom: false,
      );
    }
    addBox(
      out,
      const V3(_loopX - 2.8, 9.2, _loopZ - _aside - 1.72),
      const V3(_loopX + 2.8, 9.55, _loopZ - _aside - 1.32),
      const Color(0xFFFFC857),
    );
    return out;
  }
}

// --- the big slide -------------------------------------------------------------

/// A slide as long as a street: a moving belt up to the top, then six times
/// from one side to the other, over little hills and round leaning bends, on a
/// raft for two.
class BigSlide extends Ride {
  BigSlide._() {
    _lay();
    _run();
  }

  static final rainbow = BigSlide._();

  static const rafts = 3, _gap = 3.5, _step = .4, _wait = 4.0;

  /// The lanes: how many, from where to where, how far apart, how much lower.
  static const _lanes = 6, _west = 68.0, _east = 98.0, _first = -33.0;
  static const _apart = 6.4, _top = 16.4, _fall = 2.0, _bend = .62;

  /// The belt up, and half the width inside.
  static const _belt = 107.0, _half = 1.9;

  @override
  String get name => 'Rainbow Slide';
  @override
  String get about => 'The longest slide in the world, on a raft for two';
  @override
  Offset get at => const Offset(86, -17);
  @override
  double get reach => 26;
  @override
  double get high => 18;
  @override
  int get seats => rafts * 2;
  @override
  double get trip => _trip;

  static const _ground = Rect.fromLTRB(62.4, -36, 110, 3);

  late final List<V3> _p, _up;
  late final double length;
  late final double _liftFrom, _liftTo, _end;
  late final Float64List _at;
  late final double _trip;

  void _lay() {
    // Down with a little hill in the middle of every lane.
    const along = [0.0, .2, .4, .58, .78, 1.0], down = [0, .3, .62, .5, .82, 1];
    final c = <V3>[];
    for (var k = 0; k < _lanes; k++) {
      final y = _top - k * (_fall + _bend), z = _first + k * _apart;
      final last = k == _lanes - 1, west = k.isEven;
      for (var i = 0; i < along.length; i++) {
        final x = west
            ? _east - (_east - _west) * along[i]
            : _west + (_east - _west) * along[i];
        c.add(V3(x, last ? y - (y - .5) * down[i] : y - _fall * down[i], z));
      }
      if (!last) {
        c.add(
          V3(
            west ? _west - 3.1 : _east + 3.1,
            y - _fall - _bend / 2,
            z + _apart / 2,
          ),
        );
      }
    }
    c.addAll(const [
      V3(_belt - 4, .5, -1.2),
      V3(_belt - .8, .6, -3.4),
      // Up the belt.
      V3(_belt, 1.0, -7),
      V3(_belt, 4.6, -13),
      V3(_belt, 9.0, -19.4),
      V3(_belt, 13.4, -25.6),
      V3(_belt - .6, 16.0, -30),
      V3(_belt - 3.6, 16.5, -32.6),
    ]);
    final dense = <V3>[];
    for (var i = 0; i < c.length; i++) {
      V3 q(int k) => c[(i + k + c.length) % c.length];
      final a = q(-1), b = q(0), d = q(1), e = q(2);
      for (var k = 0; k < 24; k++) {
        final t = k / 24, t2 = t * t, t3 = t2 * t;
        dense.add(
          (b * 2 +
                  (d - a) * t +
                  (a * 2 - b * 5 + d * 4 - e) * t2 +
                  (b * 3 - a - d * 3 + e) * t3) *
              .5,
        );
      }
    }
    final p = <V3>[dense.first];
    var over = 0.0;
    for (var i = 0; i < dense.length; i++) {
      final a = dense[i], b = dense[(i + 1) % dense.length];
      final d = (b - a).length;
      while (d > 1e-9 && over + _step <= d) {
        over += _step;
        p.add(a + (b - a) * (over / d));
      }
      over -= d;
    }
    final n = p.length;
    length = n * _step;
    final up = [
      for (var i = 0; i < n; i++)
        () {
          final a = p[(i - 6 + n) % n], b = p[i], d = p[(i + 6) % n];
          final bend = (d - b).unit - (b - a).unit;
          return (const V3(0, 1, 0) + V3(bend.x, 0, bend.z) * .8).unit;
        }(),
    ];
    _up = [
      for (var i = 0; i < n; i++)
        () {
          var s = const V3(0, 0, 0);
          for (var k = -5; k <= 5; k++) {
            s += up[(i + k + n) % n];
          }
          return s.unit;
        }(),
    ];
    _p = p;
    double near(V3 q) {
      var best = 0;
      for (var i = 1; i < n; i++) {
        if ((p[i] - q).length < (p[best] - q).length) best = i;
      }
      return best * _step;
    }

    _end = near(const V3(_east - 5, .7, -1));
    _liftFrom = near(const V3(_belt, 1.0, -7));
    _liftTo = near(const V3(_belt - 3.6, 16.5, -32.6));
  }

  /// Where the first raft waits: at the end of the last lane.
  double get _start => _end + 5;

  void _run() {
    final n = _p.length;
    _at = Float64List(n + 1);
    final from = (_start / _step).round();
    var t = _wait, v = .25;
    for (var i = 0; i < n; i++) {
      _at[i] = t;
      final s = (from + i) * _step % length, left = length - i * _step;
      final fall = at3(s).y - at3(s + _step).y;
      if (s >= _liftFrom - 6 && s < _liftTo) {
        v += (4.6 - v) * .16;
      } else if (s >= _start && s < _liftFrom) {
        v = math.min(4.2, v + _step * .55);
      } else {
        // The steeper the faster, but water and air hold it back.
        v = math.sqrt(
          math.max(16, v * v + 2 * 10.5 * fall - v * v * .0135 * _step),
        );
      }
      v = math.min(v, math.max(.3, math.sqrt(2 * 3.2 * left)));
      t += _step / v;
    }
    _at[n] = t;
    _trip = t + 1.5;
  }

  double along(double t) {
    if (t <= _wait) return _start;
    if (t >= _at.last) return _start + length;
    var lo = 0, hi = _at.length - 1;
    while (hi - lo > 1) {
      final m = (lo + hi) >> 1;
      _at[m] <= t ? lo = m : hi = m;
    }
    return _start + (lo + (t - _at[lo]) / (_at[hi] - _at[lo])) * _step;
  }

  V3 at3(double s) => _mix(_p, s);

  V3 _mix(List<V3> of, double s) {
    final n = of.length, k = (s / _step) % n, i = k.floor() % n;
    return of[i] + (of[(i + 1) % n] - of[i]) * (k - k.floor());
  }

  /// The bottom of the slide [s] along it.
  Frame track(double s) =>
      Frame.along(at3(s), at3(s + .5) - at3(s - .5), _mix(_up, s));

  Frame raft(double t, int i) => track(along(t) - i * _gap);

  @override
  Frame seat(double t, int n) =>
      raft(t, n ~/ 2).at(V3(n.isEven ? -.76 : .76, .3, -.38));

  double speed(double t) => (along(t + .1) - along(t - .1)) / .2;

  /// When the first raft goes over the top.
  double get topAt {
    for (var i = 0; i < _at.length; i++) {
      if ((_start + i * _step) % length >= _liftTo &&
          (_start + i * _step) % length < _liftTo + 2) {
        return _at[i];
      }
    }
    return 0;
  }

  @override
  double thrill(double t, int n) {
    final s = (along(t) - (n ~/ 2) * _gap) % length;
    if (s >= _start || t <= _wait) return 0;
    final down = math.max(0.0, -track(s).z.y);
    return (((speed(t) - 6.5) / 4).clamp(0.0, 1.0) * (.5 + 6 * down)).clamp(
      0.0,
      1.0,
    );
  }

  /// Always from the low side, where nothing is in the way: along with the raft
  /// down every lane, and the faces in every bend.
  @override
  RideShot film(double t, int n) {
    final s = (along(t) - (n ~/ 2) * _gap) % length;
    final me = at3(s) + const V3(0, 1.4, 0), d = at3(s + 6) - at3(s - 6);
    final down = 1 - _ease(_liftTo - 6, _liftTo + 8, s);
    // From in front while it waits, from outside on the way up.
    final up = s < _start - 4 ? 0.0 : down;
    final yaw =
        (.7 + .55 * _ease(_start + 3, _liftFrom + 4, s)) * up -
        1.0 * d.x / d.length * (1 - up);
    return RideShot(
      me,
      9.6 + 2.4 * up * _ease(_start + 3, _liftFrom + 4, s),
      (.36 - .4 * (d.y / d.length) * (1 - up)).clamp(.14, .6),
      yaw,
    );
  }

  static const _colors = [
    0xFF6B8B,
    0xFF9A4D,
    0xFFD25A,
    0x5CCB8B,
    0x5BB8F0,
    0x9A7BD0,
  ];

  @override
  List<Body> bodies(double t, {bool fine = true}) => [
    for (var i = 0; i < rafts; i++)
      () {
        final f = raft(t, i), k = _Kit();
        final c = const [0xFF5C84, 0x4FB5F0, 0xFFB52E][i];
        k
          ..box(f, -1.5, 1.5, .06, .3, -1.05, 1.3, 0xFFF6E8)
          ..box(f, -1.74, 1.74, .06, .7, -1.36, -1.05, c)
          ..box(f, -1.74, -1.5, .06, .5, -1.05, 1.3, c)
          ..box(f, 1.5, 1.74, .06, .5, -1.05, 1.3, c)
          ..box(f, -1.74, 1.74, .06, .46, 1.3, 1.6, c);
        if (fine) {
          k
            ..box(f, -.05, .05, .3, .36, -1.0, 1.25, c)
            ..box(f, -1.76, -1.48, .5, .56, .1, .5, 0xFFFFFF)
            ..box(f, 1.48, 1.76, .5, .56, .1, .5, 0xFFFFFF);
        }
        return k.among(_ground);
      }(),
  ];

  /// The slide itself, its posts and the hoops over it, in the world.
  List<Poly> shape() {
    final out = <Poly>[];
    final n = _p.length;
    void piece(
      Frame f,
      V3 a,
      V3 b,
      int c, {
      bool glow = false,
      bool below = true,
    }) {
      final from = out.length;
      addBox(
        out,
        a,
        b,
        Color(0xFF000000 | c),
        finish: glow ? Finish.glow : Finish.lit,
        place: f.put,
      );
      // The ends touch the next piece: nobody sees them.
      for (var k = out.length - 1; k >= from; k--) {
        if (out[k].n.dot(f.z).abs() > .9 ||
            (!below && out[k].n.dot(f.y) < -.9)) {
          out.removeAt(k);
        }
      }
    }

    // The outline [of] (across, up) drawn from [a] to [b].
    void between(
      Frame a,
      Frame b,
      List<(double, double)> of,
      int c, {
      bool closed = false,
    }) {
      var mx = 0.0, my = 0.0;
      for (final (x, y) in of) {
        mx += x / of.length;
        my += y / of.length;
      }
      // Of a single face, its inside is the middle of the slide's thickness.
      if (!closed) my = -.09;
      final inside = (a.put(V3(mx, my, 0)) + b.put(V3(mx, my, 0))) * .5;
      for (var k = 0; k < (closed ? of.length : of.length - 1); k++) {
        final (x0, y0) = of[k];
        final (x1, y1) = of[(k + 1) % of.length];
        final q = Poly.from(
          [
            a.put(V3(x0, y0, 0)),
            a.put(V3(x1, y1, 0)),
            b.put(V3(x1, y1, 0)),
            b.put(V3(x0, y0, 0)),
          ],
          inside,
          Color(0xFF000000 | c),
        );
        if (q != null) out.add(q);
      }
    }

    var i = 0, count = 0;
    while (i < n) {
      final s = i * _step, a = track(s);
      var len = 1;
      while (len < 6 && i + len < n) {
        final b = track((i + len) * _step);
        if (a.z.dot(b.z) < .984 || a.y.dot(b.y) < .985) break;
        len++;
      }
      final e = track((i + len) * _step);
      final mid = track((i + len / 2) * _step);
      final belt = s >= _liftFrom && s < _liftTo;
      final lane = ((mid.o.z - _first + _apart / 2) / _apart).floor();
      final base = belt || s > _start
          ? 0x5A6275
          : _colors[lane.clamp(0, _lanes - 1)];
      // Two shades in turn: that is what makes it look fast.
      final c = count.isEven
          ? base
          : Color.lerp(
                  Color(0xFF000000 | base),
                  Colors.white,
                  belt ? .12 : .28,
                )!.toARGB32() &
                0xFFFFFF;
      // Each piece ends where the next begins, so there are no gaps in a bend.
      between(a, e, const [(-_half, 0), (_half, 0)], c);
      between(a, e, const [(-_half, -.18), (_half, -.18)], base);
      final wall = belt ? .4 : .72;
      for (final x in [-_half - .18, _half]) {
        between(
          a,
          e,
          [(x, -.18), (x, wall), (x + .18, wall), (x + .18, -.18)],
          base,
          closed: true,
        );
      }
      count++;
      i += len;
    }
    void post(double x, double z, double y0, double y1, double w, int c) =>
        addBox(
          out,
          V3(x - w, y0, z - w),
          V3(x + w, y1, z + w),
          Color(0xFF000000 | c),
          bottom: false,
        );
    for (var s = 2.0; s < length; s += 5.6) {
      final f = track(s);
      if (f.o.y < 1.3) continue;
      post(f.o.x, f.o.z, 0, f.o.y - .16, .17, 0xF3EDE2);
    }
    // Hoops of light to fly through.
    for (var k = 0; k < _lanes; k++) {
      final x = k.isEven ? _west + 9.4 : _east - 9.4, z = _first + k * _apart;
      var on = 0;
      for (var j = 1; j < n; j++) {
        final a = _p[j] - V3(x, 0, z), b = _p[on] - V3(x, 0, z);
        if (V3(a.x, 0, a.z).length < V3(b.x, 0, b.z).length) on = j;
      }
      final f = track(on * _step), c = _colors[(k + 3) % _lanes];
      piece(f, const V3(-2.3, -.1, -.12), const V3(-2.08, 3.5, .12), c);
      piece(f, const V3(2.08, -.1, -.12), const V3(2.3, 3.5, .12), c);
      piece(f, const V3(-2.3, 3.5, -.12), const V3(2.3, 3.72, .12), c);
      for (var j = 0; j < 7; j++) {
        final at = -1.8 + j * .6;
        piece(
          f,
          V3(at - .09, 3.32, -.09),
          V3(at + .09, 3.5, .09),
          j.isEven ? 0xFFF3B0 : 0xFFB3CE,
          glow: true,
        );
      }
    }
    return out;
  }
}

// --- the swings ----------------------------------------------------------------

/// The seats of every swing set, and how high whoever is on them goes. They go
/// by the time both phones share, so we see each other at the same height.
class Swings {
  /// The bar they hang from, and the seat.
  static const bar = 3.42, board = .78, _chain = bar - board;
  static const _most = .62, _pace = 1.95;

  /// How far out each one goes, by [Busy.code].
  final _wide = <String, double>{};

  /// [dt] later, with somebody on the ones in [taken]: higher every time, and
  /// slowly to rest again once they are off.
  void tick(double dt, Set<String> taken) {
    for (final k in {..._wide.keys, ...taken}) {
      final on = taken.contains(k), was = _wide[k] ?? 0;
      final now = was + ((on ? _most : 0) - was) * (1 - math.exp(-dt * .5));
      if (!on && now < .01) {
        _wide.remove(k);
      } else {
        _wide[k] = now;
      }
    }
  }

  void clear() => _wide.clear();

  /// Forward is above 0.
  double angle(Standing s, int seat, double t) =>
      (_wide['${s.key}|$seat'] ?? 0) * math.sin(t * _pace + seat * .8) +
      .025 * math.sin(t * .9 + seat * 2);

  /// How fast it goes forward, -1 to 1.
  double speed(Standing s, int seat, double t) =>
      (_wide['${s.key}|$seat'] ?? 0) / _most * math.cos(t * _pace + seat * .8);

  Frame _hangs(Standing s, int seat, double a) {
    final top = usesOf[s.id]!.seats[seat];
    return Frame.flat(s.world(V3(top.x, bar, 0)), s.angle).tipped(-a);
  }

  /// Where whoever is on [seat] sits.
  Frame sits(Standing s, int seat, double a) {
    final f = _hangs(s, seat, a), at = usesOf[s.id]!.seats[seat];
    return Frame(f.put(V3(0, at.y - bar, at.z)), f.x, f.y, f.z);
  }

  Body body(Standing s, int seat, double a) {
    final f = _hangs(s, seat, a), k = _Kit();
    k.box(f, -.78, .78, -_chain - .08, -_chain, -.42, .2, 0x4B8FD8);
    for (final x in const [-.72, .72]) {
      k.box(f, x - .025, x + .025, -_chain, 0, .03, .08, 0xB9BEC8);
    }
    return Body(k.polys);
  }
}

// --- the fireworks ------------------------------------------------------------

/// A blanket on the hill beside the fair, and the sky above it. The whole show
/// is one scene for two: sitting down, looking up, looking at each other.
class Fireworks extends Ride {
  const Fireworks();

  /// The middle of the blanket.
  static const hill = Offset(-68, -4);

  /// When they get up, and when the heart opens.
  static const up = 35.0, heart = 41.0;

  /// Half as far apart as they sit.
  static const _apart = .85;

  @override
  String get name => 'Fireworks on the hill';
  @override
  String get about => 'One blanket, and the whole sky';
  @override
  Offset get at => hill;
  @override
  double get reach => 60;
  @override
  double get high => 40;
  @override
  int get seats => 2;
  @override
  double get trip => 49;
  @override
  bool get byItself => false;

  @override
  Frame seat(double t, int n) {
    final p = plays(t, n, both: true);
    return Frame.flat(V3(p.x, t < up ? .12 : 0, p.z), p.facing);
  }

  @override
  Pose plays(double t, int n, {required bool both, double clock = 0}) {
    final me = n.isEven, side = me ? -1.0 : 1.0;
    if (t >= up) {
      if (!both) {
        // Arms up at the sky.
        final k = _ease(up + 4.6, up + 6, t);
        return Pose(
          x: hill.dx + side * _apart,
          z: hill.dy,
          facing: _pi,
          nod: -.34,
          arms: k,
          jump: k * .12 * math.sin(clock * 5).abs(),
          mouth: .5 * k,
          turn: .12 * math.sin(clock * .5),
          blink: blinkAt(clock, n * 1.0),
        );
      }
      final p = posesFor(
        Interaction.kiss,
        // Closer while the last ones go up, and there when the heart opens.
        math.min((t - up) * .42, Interaction.kiss.seconds * .5),
        meFrom: const Offset(-.73, 0) + hill,
        partnerFrom: const Offset(.73, 0) + hill,
        meLeft: true,
        meFacing: _pi / 2,
        partnerFacing: -_pi / 2,
      );
      return me ? p.me : p.partner;
    }
    // Facing north, the other one is on the left arm of whoever sits east.
    final inner = me ? 1.0 : -1.0;
    final eyes = both ? _ease(21, 22.2, t) * (1 - _ease(27.4, 28.6, t)) : 0.0;
    final close = both ? _ease(27.6, 29.6, t) : 0.0;
    final hands = both ? _ease(15.6, 17, t) : 0.0;
    // The first ones, and the big ones: oh.
    final oh =
        _ease(5, 5.4, t) * (1 - _ease(7, 8, t)) +
        _ease(13, 13.4, t) * (1 - _ease(15, 16, t));
    final point = me ? 0.0 : _ease(8.2, 8.9, t) * (1 - _ease(11, 11.8, t));
    final sky = -.32 * _ease(1.5, 4, t);
    final breath = .02 * math.sin(clock * 1.9 + n);
    return Pose(
      x: hill.dx + side * _apart,
      y: .12,
      z: hill.dy,
      facing: _pi,
      sit: 1,
      jump: breath,
      nod: sky * (1 - eyes) * (1 - close * .3) + .04 * eyes,
      turn:
          -inner * (.95 * eyes + .1 * close) +
          .16 * math.sin(clock * .43 + n * 2) * (1 - eyes) * (1 - close),
      roll: inner * (me ? .1 : .3) * close,
      mouth: .1 * (1 - eyes) + .45 * oh.clamp(0, 1),
      reach: .3 + 1.5 * point,
      rightArm: point > 0 ? 0 : 1,
      wrap: .3 * (1 - point),
      // One hand lies on the other.
      handLeft: V3(me ? -.74 : -.57, .98, .42),
      handRight: V3(me ? .57 : .74, me ? .98 : 1.14, .42),
      // The arm between the two is kept close.
      tuckLeft: me ? .7 * (1 - hands) : 0,
      tuckRight: me ? 0 : .7 * (1 - hands),
      grip: hands,
      blink: blinkAt(clock, n * 1.0),
    );
  }

  @override
  List<(double, String)> words({required bool both}) => both
      ? const [
          (1, 'One by one, the lights of the fair go out.'),
          (5.2, 'And then the sky begins.'),
          (13.4, 'Pink, then gold, then blue.'),
          (17.4, 'A hand finds a hand, without looking.'),
          (22, 'Every colour falls into your eyes first.'),
          (28.6, 'Nobody says a word. Nobody has to.'),
          (35.4, 'They saved the best one for last.'),
          (42.2, 'And under it, only the two of you.'),
        ]
      : const [
          (1, 'One by one, the lights of the fair go out.'),
          (5.2, 'And then the sky begins.'),
          (13.4, 'Pink, then gold, then blue.'),
          (20.6, 'Next time, there will be two of you on this blanket.'),
          (28.6, 'Remember this one, and tell them about it.'),
          (35.4, 'They saved the best one for last.'),
          (42.2, 'You know who it is for.'),
        ];

  /// What the camera does: from when, where it stands and what it looks at,
  /// from the middle of the blanket. North is where the sky is.
  static const _film = <(double, V3, V3, V3, V3)>[
    (0, V3(3.4, 3.2, 14), V3(0, 3, -6), V3(1.2, 2.4, 9.8), V3(0, 3.6, -10)),
    (7.4, V3(-2.6, 1.7, -7), V3(0, 1.5, 0), V3(-.6, 1.4, -5.6), V3(0, 1.4, 0)),
    (13, V3(-1.8, 1.6, 9), V3(0, 3.7, -14), V3(1.2, 1.5, 7.6), V3(0, 3.9, -14)),
    (20.6, V3(1.1, 1.7, -5.2), V3(0, 1.4, 0), V3(0, 1.6, -4.3), V3(0, 1.4, 0)),
    (28.2, V3(2, 1.8, 8.4), V3(0, 3.7, -14), V3(-1, 1.7, 7), V3(0, 3.9, -14)),
    (up, V3(0, 1.6, 7.4), V3(0, 4.2, -14), V3(0, 1.7, 11), V3(0, 4.7, -14)),
  ];

  @override
  RideShot film(double t, int n) {
    var i = 0;
    while (i + 1 < _film.length && t >= _film[i + 1].$1) {
      i++;
    }
    final (from, e0, l0, e1, l1) = _film[i];
    final to = i + 1 < _film.length ? _film[i + 1].$1 : trip;
    final k = Curves.easeInOutSine.transform(
      ((t - from) / (to - from)).clamp(0, 1),
    );
    final o = V3(hill.dx, 0, hill.dy);
    return RideShot.from(o + e0 + (e1 - e0) * k, o + l0 + (l1 - l0) * k, i + 1);
  }

  static const _pink = 0xFF6FA8, _gold = 0xFFD36A, _blue = 0x7CC8FF;
  static const _mauve = 0xC79BFF, _mint = 0x8CF0C8, _peach = 0xFFB26A;

  /// Every one of them: when it opens, where, and its colour.
  static const shells = <(double, double, double, int)>[
    (5.0, -4, 12, _gold),
    (7.2, 7, 14, _pink),
    (8.8, -9, 13, _blue),
    (10.4, 3, 16, _mauve),
    (11.8, -3, 11, _peach),
    (13.4, 0, 16, _pink),
    (14.8, -10, 13, _gold),
    (15.6, 10, 14, _blue),
    (17.0, -4, 17, _mint),
    (18.2, 6, 12, _gold),
    (19.6, -11, 16, _pink),
    (21.0, 2, 14, _mauve),
    (22.6, 9, 16, _gold),
    (24.2, -6, 13, _blue),
    (25.8, 5, 17, _pink),
    (27.2, -9, 15, _mint),
    (28.8, 1, 14, _gold),
    (29.8, -8, 16, _pink),
    (30.8, 9, 13, _blue),
    (32.0, -2, 17, _mauve),
    (33.0, 6, 15, _peach),
    (34.0, -10, 13, _gold),
    (36.0, 9, 14, _mauve),
    (37.4, -9, 15, _blue),
    (39.0, 0, 12, _gold),
    (44.0, -14, 14, _gold),
    (44.4, 14, 14, _gold),
    (45.6, -9, 17, _pink),
    (46.0, 9, 17, _pink),
  ];

  @override
  List<Body> bodies(double t, {bool fine = true}) => t <= 0
      ? const []
      : [
          for (final (born, x, y, c) in shells)
            if (t > born - 1.1 && t < born + 3)
              burst(
                t,
                born,
                hill.dx + x,
                y,
                hill.dy - 38,
                c,
                wide: 5.4,
                big: 1.4,
              ),
          if (t > heart - 1.1)
            for (final again in const [0.0, 2.6, 5.2])
              if (t < heart + again + 3)
                burst(
                  t,
                  heart + again,
                  hill.dx,
                  14.6,
                  hill.dy - 38,
                  again == 0 ? 0xFF5C93 : 0xFF8FB4,
                  wide: 6 + again * .3,
                  heart: true,
                  big: 1.5,
                ),
        ];
}
