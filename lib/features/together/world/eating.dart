import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/solid.dart';
import '../../../domain/food.dart';
import '../room/room3d.dart';
import '../room/room_choreo.dart';
import 'food.dart';
import 'level.dart';

// Holding food, handing it over, eating it and having it brought to a table.

double _ease(double a, double b, double t) {
  final k = ((t - a) / (b - a)).clamp(0.0, 1.0);
  return k * k * (3 - 2 * k);
}

/// What somebody has in their two hands: the right one is filled first.
class Hands {
  Hands([String? right, String? left]) : _in = [right, left];

  final List<String?> _in;

  String? get right => _in[0];
  String? get left => _in[1];
  int get count => _in.where((d) => d != null).length;
  bool get full => count == 2;
  bool get empty => count == 0;

  /// The hand to eat from, and the one to give from: not the same when both
  /// are full. 0 is the right one.
  int get toEat => right != null ? 0 : 1;
  int get toGive => left != null ? 1 : 0;

  String? operator [](int hand) => _in[hand];

  /// Whether there was a hand free for [dish].
  bool take(String dish) {
    final i = _in.indexOf(null);
    if (i < 0) return false;
    _in[i] = dish;
    return true;
  }

  String? drop(int hand) {
    final d = _in[hand];
    _in[hand] = null;
    return d;
  }

  void clear() => _in.fillRange(0, 2, null);

  void copy(Hands o) => _in.setAll(0, o._in);

  /// As it is sent to the other phone; empty for empty hands.
  String get code => empty ? '' : '${right ?? ''},${left ?? ''}';

  static Hands of(String? code) {
    final p = (code ?? '').split(',');
    String? at(int i) => i < p.length && hasFood(p[i]) ? p[i] : null;
    return Hands(at(0), at(1));
  }
}

/// Eating something, mouthful by mouthful: up to the mouth, a bite, and down
/// again while it is chewed.
class Eating {
  Eating(this.dish, this.start, {this.hand = 0});

  final String dish;

  /// When it began, on the clock of the screen.
  final double start;
  final int hand;

  static const mouthful = 1.6;

  /// When in a mouthful the teeth close.
  static const _bite = .44;

  /// The ones from our own kitchen are on no menu.
  static const _homemade = {'smoothies', 'lemonades', 'homecocoa'};

  static bool isDrink(String dish) =>
      dishById(dish)?.drink ?? _homemade.contains(dish);

  static int mouthfulsOf(String dish) => mealFor(dish).bites.length.clamp(4, 7);

  static double secondsOf(String dish) => mouthfulsOf(dish) * mouthful + .5;

  double get seconds => secondsOf(dish);
  bool over(double now) => now - start >= seconds;

  /// How many bites were taken [t] seconds in.
  static int bitesAt(String dish, double t) =>
      ((t / mouthful) + 1 - _bite).floor().clamp(0, mouthfulsOf(dish));

  /// How much of it is gone, 0 to 1.
  static double eatenAt(String dish, double t) =>
      bitesAt(dish, t) / mouthfulsOf(dish);

  /// How near the hand is to the mouth, how wide that is open, and how far the
  /// head goes back.
  static ({double up, double mouth, double back}) actAt(String dish, double t) {
    if (t < 0 || t >= mouthfulsOf(dish) * mouthful) {
      return (up: 0, mouth: 0, back: 0);
    }
    final p = (t / mouthful) % 1;
    final up = _ease(0, .34, p) * (1 - _ease(.54, .8, p));
    if (isDrink(dish)) {
      return (up: up, mouth: p > .3 && p < .56 ? .16 : 0, back: up * .16);
    }
    return (
      up: up,
      mouth: p < .6
          ? .85 * _ease(.22, .36, p) * (1 - _ease(_bite, .5, p))
          : .2 * math.sin((p - .6) * 40).abs() * (1 - _ease(.9, 1, p)),
      back: -.1 * up,
    );
  }

  /// Seconds since the last bite, or null before the first.
  static double? sinceBite(String dish, double t) {
    final n = bitesAt(dish, t);
    return n == 0 ? null : t - (n - 1 + _bite) * mouthful;
  }
}

/// How far up a hand goes for [dish]: the top of what is left of it meets the
/// mouth.
double liftFor(String dish, double eaten) {
  var top = 0.0;
  for (final b in mealFor(dish).left(eaten).boxes) {
    top = math.max(top, b.y1);
  }
  return (1.12 - top * _held * 1.25).clamp(.42, 1.0);
}

/// Things in a hand are drawn a little smaller than on a table.
const _held = .72;

/// What is left of [dish] in a hand of [who]. [tip] leans it to the mouth.
Body inHand(
  Actor who,
  String dish, {
  required bool left,
  double eaten = 0,
  double tip = 0,
}) {
  final palm = who.palm(left: left);
  return _served(dish, eaten, _upright(palm, who.facing, tip, _held));
}

/// What is left of [dish], put somewhere.
Body _served(String dish, double eaten, V3 Function(V3) put) {
  final tree = mealFor(dish).served(eaten, put);
  return Body(tree.faces, tree: tree);
}

V3 Function(V3) _upright(V3 at, double facing, double tip, double k) {
  final c = math.cos(facing), s = math.sin(facing);
  final ct = math.cos(tip), st = math.sin(tip);
  return (p) {
    final y = p.y * ct + p.z * st, z = -p.y * st + p.z * ct + .1;
    return V3(
      at.x + (p.x * c + z * s) * k,
      at.y + (y - .05) * k,
      at.z + (-p.x * s + z * c) * k,
    );
  };
}

/// [dish] on its way from the hand of [from] into the hand of [to]; [k] is how
/// far it got.
Body between(
  Actor from,
  Actor to,
  String dish,
  double k, {
  required bool fromLeft,
  required bool toLeft,
}) {
  final a = from.palm(left: fromLeft), b = to.palm(left: toLeft);
  final e = _ease(0, 1, k);
  final at = a + (b - a) * e + V3(0, .12 * math.sin(e * math.pi), 0);
  return _served(
    dish,
    0,
    _upright(at, turnToward(from.facing, to.facing, e), 0, _held),
  );
}

/// Chopsticks, a fork or a little cup in the right hand of [who] at a table,
/// with a [morsel] on it when there is one.
Body cutlery(Actor who, String dish, {Color? morsel, bool sticks = true}) {
  final polys = <Poly>[];
  final place = _upright(who.palm(left: false), who.facing, 0, 1);
  void box(V3 a, V3 b, int c) =>
      addBox(polys, a, b, Color(0xFF000000 | c), place: place);
  if (Eating.isDrink(dish)) {
    box(const V3(-.1, -.02, .0), const V3(.1, .2, .2), 0xF3EDE2);
    if (morsel != null) {
      addBox(
        polys,
        const V3(-.075, .2, .025),
        const V3(.075, .21, .175),
        morsel,
        place: place,
      );
    }
    return Body(polys);
  }
  if (sticks) {
    for (final x in [-.035, .035]) {
      box(V3(x - .012, .02, -.12), V3(x + .012, .045, .42), 0x9A2A30);
    }
  } else {
    box(const V3(-.018, .02, -.12), const V3(.018, .045, .32), 0xC9CFDA);
    box(const V3(-.05, .02, .32), const V3(.05, .045, .42), 0xC9CFDA);
  }
  if (morsel != null) {
    addBox(
      polys,
      const V3(-.065, .0, .34),
      const V3(.065, .12, .47),
      morsel,
      place: place,
    );
  }
  return Body(polys);
}

/// What falls from a bite of [color], [age] seconds after it.
Body? crumbs(Actor who, Color color, double age) {
  if (age < 0 || age > .7) return null;
  final polys = <Poly>[];
  final place = who.place;
  for (var i = 0; i < 5; i++) {
    final from = place(V3(-.3 + i * .15, 4.05 + (i % 2) * .1, .75));
    final way = place(V3(-.6 + i * .3, 4.05, 1.3)) - from;
    final at = from + way * (age * 1.4) - V3(0, 4.2 * age * age, 0);
    if (at.y < .03) continue;
    final r = .032 * (1 - age * .6);
    addBox(polys, at - V3(r, r, r), at + V3(r, r, r), color);
  }
  return polys.isEmpty ? null : Body(polys);
}

/// A dish at a table for two, from the order to the last bite.
enum Course { coming, ready, eating, eaten }

class Meal {
  Meal(
    this.dish,
    this.table,
    this.places, {
    required this.level,
    this.mine = true,
    this.at = 0,
  });

  /// Whether I ordered it, and when, on the shared clock.
  final bool mine;
  final int at;

  final String dish, level;
  final Standing table;

  /// The two seats, as `Busy.code`.
  final Set<String> places;
  Course course = Course.coming;

  /// For how long it has been eaten from.
  double ate = 0;

  double get eaten => course == Course.eaten ? 1 : Eating.eatenAt(dish, ate);

  Body? _body;
  int _of = -1;

  /// What is left of it on the table.
  Body get onTable {
    final left = mealFor(dish).left(eaten);
    if (_body != null && _of == left.boxes.length) return _body!;
    _of = left.boxes.length;
    var top = 0.0, wide = 0.0;
    for (final b in table.model.boxes) {
      final area = (b.x1 - b.x0) * (b.z1 - b.z0);
      if (area > wide) {
        wide = area;
        top = b.y1;
      }
    }
    return _body = _served(
      dish,
      eaten,
      (p) => table.world(V3(p.x, p.y + top + .02, p.z + .1)),
    );
  }
}

/// Whoever brings the dish: from the kitchen to the table, a few words, a bow,
/// and back again.
class Waiter {
  Waiter(this.area, this.who, this.spot, List<Offset> way, this.table)
    : _way = way,
      pos = spot,
      face = who.facing {
    _pace = math.max(2.4, _length(spot, way) / 3.6);
  }

  /// The room they work in, and who of the people there it is.
  final Area area;
  final Extra who;
  final Offset spot;

  /// The middle of the table.
  final Offset table;
  final List<Offset> _way;
  late final double _pace;

  Offset pos;
  double face, walked = 0, stride = 0;

  /// 0 takes it, 1 comes, 2 puts it down, 3 waits, 4 bows, 5 goes back, 6 gone.
  int step = 0;
  double _t = 0;
  int _next = 0;

  bool get carries => step < 2 || (step == 2 && _t < .55);
  bool get served => step > 2;
  bool get gone => step > 5;

  static double _length(Offset from, List<Offset> way) {
    var sum = 0.0;
    for (final p in way) {
      sum += (p - from).distance;
      from = p;
    }
    return sum;
  }

  /// How far there still is to go to the table.
  double get left => step > 1 ? 0 : _length(pos, _way.sublist(_next));

  void _to(int s) {
    step = s;
    _t = 0;
  }

  /// The guests have thanked them.
  void thanked() {
    if (step == 3) _to(4);
  }

  /// Puts it down at once: nobody wants to wait.
  void hurry() {
    if (step > 2) return;
    pos = _way.isEmpty ? pos : _way.last;
    face = headingOf(pos, table);
    _next = _way.length;
    _to(3);
  }

  void tick(double dt) {
    _t += dt;
    switch (step) {
      case 0:
        if (_t > .7) _to(1);
      case 1:
        if (_walk(dt, _way)) _to(2);
      case 2:
        face = turnToward(face, headingOf(pos, table), dt * 9);
        if (_t > 1) _to(3);
      case 3:
        face = turnToward(face, headingOf(pos, table), dt * 9);
      case 4:
        if (_t > 1.1) {
          _back = [..._way.reversed.skip(1), spot];
          _next = 0;
          _to(5);
        }
      case 5:
        if (_walk(dt, _back)) {
          face = turnToward(face, who.facing, dt * 9);
          if (_t > 30 || (turnToward(face, who.facing, 1) - face).abs() < .05) {
            _to(6);
          }
        }
    }
    if (step != 1 && step != 5) stride *= math.exp(-dt * 14);
  }

  var _back = <Offset>[];

  bool _walk(double dt, List<Offset> way) {
    var go = _pace * dt;
    while (go > 0 && _next < way.length) {
      final d = way[_next] - pos;
      if (d.distance > .01) {
        face = turnToward(face, headingOf(Offset.zero, d), dt * 11);
      }
      final by = math.min(go, d.distance);
      if (d.distance > 0) pos += d / d.distance * by;
      walked += by;
      go -= by;
      if (d.distance <= by + 1e-6) {
        _next++;
      } else {
        break;
      }
    }
    final there = _next >= way.length;
    stride = there ? stride * math.exp(-dt * 14) : strideAt(walked) * .8;
    return there;
  }

  Pose pose(double t) {
    final down = step == 2 ? _ease(0, .5, _t) * (1 - _ease(.6, 1, _t)) : 0.0;
    final bow = step == 4 ? math.sin((_t / 1.1).clamp(0.0, 1.0) * math.pi) : 0;
    final hold = carries
        ? step == 0
              ? _ease(0, .4, _t)
              : 1.0
        : 0.0;
    return Pose(
      x: pos.dx,
      z: pos.dy,
      facing: face,
      swing: stride,
      jump: stride.abs() * .06 + .01 * (math.sin(t * 2.1) + 1),
      bend: down * .55 + bow * .7,
      nod: bow * .2,
      holdLeft: hold,
      holdRight: hold,
      reach: step == 2 && !carries ? .6 * (1 - _ease(.55, 1, _t)) : 0,
    );
  }

  /// The dish between their hands.
  Body dish(Actor me, String dish) {
    final l = me.palm(left: true), r = me.palm(left: false);
    return _served(dish, 0, _upright((l + r) * .5, me.facing, 0, .8));
  }
}
