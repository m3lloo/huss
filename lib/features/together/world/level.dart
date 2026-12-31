import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/solid.dart';
import '../../../core/theme/new_year.dart';
import '../../../domain/models/avatar_config.dart';
import '../../../domain/models/space.dart';
import '../room/room3d.dart';
import '../room/room_choreo.dart';
import 'new_year_models.dart';
import 'props.dart' show signFont;
import 'uses.dart';

// A place in the world is a floor plan: a rectangle cut in two by a wall, whose
// halves are cut again, down to single rooms. The same cuts give the drawing
// order, so walls and rooms are always in front of what is behind them.
//
// x runs west to east and z north to south. The camera starts in the south.

enum Ground {
  wood,
  darkWood,
  tile,
  checker,
  marble,
  carpet,
  redCarpet,
  tatami,
  grass,
  sand,
  asphalt,
  paving,
  deck,
  water,
}

enum WallKind { none, solid, rail }

/// A hole in a wall, centred on [at] along it.
class Gap {
  const Gap.door(this.at, [this.width = 2.2]) : window = false, open = false;
  const Gap.window(this.at, [this.width = 2.6]) : window = true, open = false;

  /// No wall at all, only a railing (a terrace).
  const Gap.open(this.at, this.width) : window = false, open = true;
  final double at, width;
  final bool window, open;
}

sealed class Plan {
  const Plan();
}

/// Two halves. [Cut.x] stands a wall across x (west and east of it), [Cut.z]
/// across z (north and south of it).
class Cut extends Plan {
  const Cut.x(
    this.at,
    this.lo,
    this.hi, {
    this.kind = WallKind.solid,
    this.gaps = const [],
  }) : alongX = false;
  const Cut.z(
    this.at,
    this.lo,
    this.hi, {
    this.kind = WallKind.solid,
    this.gaps = const [],
  }) : alongX = true;

  final bool alongX;
  final double at;
  final Plan lo, hi;
  final WallKind kind;
  final List<Gap> gaps;
}

enum Side { north, south, west, east }

/// A piece standing in a room. Without a [side] it is [x], [z] from the middle
/// of the room, turned [r] quarters. With one its back is to that wall, [x]
/// along from the middle and [z] out from it.
class Put {
  const Put(this.id, this.x, this.z, [this.r = 0]) : side = null, there = false;

  /// At [x], [z] of the place itself, wherever its room is.
  const Put.at(this.id, this.x, this.z, [this.r = 0])
    : side = null,
      there = true;
  const Put.n(this.id, this.x, [this.z = 0])
    : side = Side.north,
      there = false,
      r = 0;
  const Put.s(this.id, this.x, [this.z = 0])
    : side = Side.south,
      there = false,
      r = 2;
  const Put.w(this.id, this.x, [this.z = 0])
    : side = Side.west,
      there = false,
      r = 1;
  const Put.e(this.id, this.x, [this.z = 0])
    : side = Side.east,
      there = false,
      r = 3;
  final bool there;
  final String id;
  final double x, z;
  final int r;
  final Side? side;
}

/// Somebody who works or lives there. They stand still.
class Extra {
  const Extra(
    this.x,
    this.z,
    this.facing,
    this.config, {
    this.sit = 0,
    this.nod = 0,
    this.id = 'vendor',
  });

  /// Who this is, for the talks (see `cast`).
  final String id;
  final double x, z, facing;
  final AvatarConfig config;

  /// Seat height, or 0 when standing; and how far down they look.
  final double sit, nod;
}

class Room extends Plan {
  const Room(
    this.id,
    this.name,
    this.ground, {
    this.paper = 0xF3E3D3,
    this.panel = 0xFBF5EC,
    this.puts = const [],
    this.people = const [],
    this.yours = false,
  });

  final String id, name;
  final Ground ground;

  /// Colours of the wall and of the boards along its foot.
  final int paper, panel;
  final List<Put> puts;
  final List<Extra> people;

  /// The two of you can put your own furniture here.
  final bool yours;
}

/// A way out: walk onto it and you are somewhere else.
class Exit {
  const Exit(
    this.at,
    this.to,
    this.arrive,
    this.label, {
    this.facing = 0,
    this.icon = Icons.meeting_room_rounded,
  });
  final Offset at;
  final String to;

  /// Where you come out, and which way you then face.
  final Offset arrive;
  final double facing;
  final String label;
  final IconData icon;
}

class Edge {
  const Edge(this.kind, [this.gaps = const []]);
  final WallKind kind;
  final List<Gap> gaps;
}

class Level {
  const Level({
    required this.id,
    required this.name,
    required this.icon,
    required this.bounds,
    required this.plan,
    required this.start,
    this.north = const Edge(WallKind.solid),
    this.south = const Edge(WallKind.solid),
    this.west = const Edge(WallKind.solid),
    this.east = const Edge(WallKind.solid),
    this.exits = const [],
    this.beyond = 0x8CC68A,
    this.outdoors = false,
    this.distance = 11.5,
    this.pitch = .56,
    this.motion,
    this.dim = false,
    this.closed = const [],
    this.aprons = const [],
    this.sunset = false,
  });

  final String id, name;
  final IconData icon;

  /// left, top, right and bottom are west, north, east and south.
  final Rect bounds;
  final Plan plan;
  final Offset start;
  final Edge north, south, west, east;
  final List<Exit> exits;

  /// The ground outside.
  final int beyond;
  final bool outdoors;

  final double distance, pitch;

  /// Things that move by themselves.
  final Mover Function()? motion;

  /// Dark all around, for the cinema.
  final bool dim;

  /// Places nobody can walk (the sea).
  final List<Rect> closed;

  /// Ground outside that is not like the rest of it, and its colour.
  final List<(Rect, int)> aprons;

  /// The sun is going down over the sea in the north.
  final bool sunset;
}

// --- a level ready for walking and drawing ------------------------------------

/// Something that moves by itself: traffic, a turning wheel, the waves.
abstract class Mover {
  /// Whether anything within a distance of a spot can be seen now, so the rest
  /// need not be worked out. Everything counts as seen while this is null.
  bool Function(V3 at, double within)? sees;

  /// Where it is at [t], [dt] after the last time. It minds [people].
  List<Body> at(double t, double dt, List<Offset> people);
}

/// Faces that move, with the ground they cover.
class Body {
  Body(
    this.polys, {
    this.simple = false,
    this.within,
    this.layered = false,
    this.tree,
  }) {
    var a = double.infinity, b = -a, c = a, d = -a;
    for (final q in polys) {
      final p = q.pts;
      for (var i = 0; i < p.length; i += 3) {
        if (p[i] < a) a = p[i];
        if (p[i] > b) b = p[i];
        if (p[i + 2] < c) c = p[i + 2];
        if (p[i + 2] > d) d = p[i + 2];
      }
    }
    x0 = a;
    x1 = b;
    z0 = c;
    z1 = d;
  }
  final List<Poly> polys;

  /// Its faces in order already, for things of many little parts.
  final SolidTree? tree;

  /// From far off it can be drawn without sorting it into what is around it.
  /// Not while somebody sits in it.
  bool simple;

  /// Flat and upright, facing south, its faces given from the back to the
  /// front.
  final bool layered;

  /// The ground of the thing it moves in and out of, if there is one: near
  /// enough to that is near enough to this.
  final Rect? within;
  late final double x0, x1, z0, z1;
}

/// One stretch of a wall, as seen from one side.
class Stretch {
  Stretch(this.area, this.from, this.to);
  final Area? area;
  final double from, to;
}

class Line {
  Line(
    this.alongX,
    this.at,
    this.from,
    this.to,
    this.kind,
    this.gaps, {
    this.outer = false,
  });
  final bool alongX;
  final double at, from, to;
  final WallKind kind;
  final List<Gap> gaps;
  final bool outer;

  /// What it looks like from the lower and the higher side.
  final lo = <Stretch>[], hi = <Stretch>[];

  /// How tall it stands now: low between you and the camera, so it never
  /// hides you.
  double height = tall;

  static const tall = 3.6, low = .32, railing = 1.05, thick = .2;
  static const doorTop = 3.0;

  V3 point(double u, double y, double out) =>
      alongX ? V3(u, y, at + out) : V3(at + out, y, u);
  double across(double x, double z) => (alongX ? z : x) - at;

  void aim(V3 eye, Offset focus, double k) {
    final target = switch (kind) {
      WallKind.none => 0.0,
      WallKind.rail => railing,
      WallKind.solid =>
        across(eye.x, eye.z) * across(focus.dx, focus.dy) < 0 ? low : tall,
    };
    height += (target - height) * k;
    if ((target - height).abs() < .01) height = target;
  }
}

/// A piece of furniture where it stands.
class Standing {
  Standing(this.key, this.id, this.model, this.pos, this.angle, {this.mine});
  final String key, id;
  final Furniture model;
  final V3 pos;
  final double angle;
  final PlacedItem? mine;

  /// How much of it shows: things between the camera and you fade away.
  double seen = 1;

  /// Whether it is big enough to stand in the way. You ride the wheel, so that
  /// one stays.
  late final bool tall =
      !model.wall &&
      !model.flat &&
      id != 'wheelbase' &&
      model.boxes.any((b) => b.y1 > 2.3);

  /// Whether it is on the line from [eye] to someone at [at].
  bool between(V3 eye, Offset at) {
    for (final b in model.boxes) {
      if (b.y1 < 1.6) continue;
      final p = world(V3(b.x0, b.y0, b.z0)), q = world(V3(b.x1, b.y1, b.z1));
      final r = Rect.fromPoints(Offset(p.x, p.z), Offset(q.x, q.z)).inflate(.7);
      // Somebody at its door is in front of it, not behind.
      final from = Offset(eye.x, eye.z), d = at - from;
      var t0 = 0.0, t1 = 1.0;
      bool cut(double p, double v, double lo, double hi) {
        if (v.abs() < 1e-6) return p >= lo && p <= hi;
        final a = (lo - p) / v, b = (hi - p) / v;
        t0 = math.max(t0, math.min(a, b));
        t1 = math.min(t1, math.max(a, b));
        return t0 <= t1;
      }

      if (!cut(from.dx, d.dx, r.left, r.right)) continue;
      if (!cut(from.dy, d.dy, r.top, r.bottom)) continue;
      if (t1 - t0 < .02 || t0 > .97) continue;
      // The line comes down from the eye to a face at 1.6.
      double y(double t) => eye.y + (1.6 - eye.y) * t;
      if (y(t1) < q.y + .3 && y(t0) > p.y - .8) return true;
    }
    return false;
  }

  V3 world(V3 p) {
    final c = math.cos(angle), s = math.sin(angle);
    return V3(
      pos.x + p.x * c + p.z * s,
      pos.y + p.y,
      pos.z - p.x * s + p.z * c,
    );
  }

  /// The floor it covers up to [height], in the room.
  Rect? footprint([double height = 1.6]) {
    var a = double.infinity, b = -a, c = a, d = -a;
    for (final q in model.boxes) {
      if (q.y0 > height) continue;
      for (final p in [V3(q.x0, 0, q.z0), V3(q.x1, 0, q.z1)]) {
        final w = world(p);
        a = math.min(a, w.x);
        b = math.max(b, w.x);
        c = math.min(c, w.z);
        d = math.max(d, w.z);
      }
    }
    return b < a ? null : Rect.fromLTRB(a, c, b, d);
  }

  /// What of it stands on the floor: all of it as one, or the posts of
  /// something that one walks through.
  List<Rect> feet() {
    final whole = footprint();
    if (whole == null) return const [];
    if (!_walkThrough.contains(id)) return [whole];
    final out = <Rect>[];
    for (final q in model.boxes) {
      if (q.y0 > 1.6) continue;
      final a = world(V3(q.x0, 0, q.z0)), b = world(V3(q.x1, 0, q.z1));
      var r = Rect.fromPoints(Offset(a.x, a.z), Offset(b.x, b.z));
      // The parts of one post are one.
      out.removeWhere((o) {
        if (!o.overlaps(r)) return false;
        r = r.expandToInclude(o);
        return true;
      });
      out.add(r);
    }
    return out;
  }

  late final List<Poly> faces = modelFaces(model, world);
}

/// Two posts with something high up between them.
const _walkThrough = {
  'arch',
  'fairgate',
  'flagline',
  'newyeararch',
  'stringlights',
};

/// Every face of [m], its letters included, moved by [place].
List<Poly> modelFaces(Furniture m, V3 Function(V3) place) {
  final out = <Poly>[];
  for (final b in m.boxes) {
    addBlock(out, b, place: place, bottom: b.y0 > 1.4);
  }
  if (m.shape != null) out.addAll(m.shape!(place));
  for (final s in m.signs) {
    final cell = s.size / 5;
    var wide = -cell;
    for (final ch in s.text.split('')) {
      wide += ch == ' '
          ? cell * 3
          : cell * ((signFont[ch]?[0].length ?? 0) + 1);
    }
    var x = s.x - wide / 2;
    for (final ch in s.text.split('')) {
      final rows = signFont[ch];
      if (rows == null) {
        x += cell * 3;
        continue;
      }
      for (var r = 0; r < 5; r++) {
        for (var c = 0; c < rows[r].length; c++) {
          if (rows[r][c] != '1') continue;
          final from = c;
          while (c + 1 < rows[r].length && rows[r][c + 1] == '1') {
            c++;
          }
          final x0 = x + from * cell, x1 = x + (c + 1) * cell;
          final y0 = s.y + (4 - r) * cell, y1 = y0 + cell;
          final q = Poly.from(
            [
              place(V3(x0, y0, s.z)),
              place(V3(x1, y0, s.z)),
              place(V3(x1, y1, s.z)),
              place(V3(x0, y1, s.z)),
            ],
            place(V3((x0 + x1) / 2, (y0 + y1) / 2, s.z - 1)),
            s.color,
            Finish.flat,
          );
          // The whole word can be read from afar, or none of it.
          if (q != null) out.add(q..wide = s.size * 1.2);
        }
      }
      x += cell * (rows[0].length + 1);
    }
  }
  return out;
}

/// A room with everything in it.
class Area {
  Area(this.room, this.rect);
  final Room room;
  final Rect rect;
  final fixed = <Standing>[];
  var mine = <Standing>[];
  late Line north, south, west, east;

  /// Whatever hangs on each wall.
  final hung = <Side, List<Standing>>{};

  Line line(Side s) => switch (s) {
    Side.north => north,
    Side.south => south,
    Side.west => west,
    Side.east => east,
  };

  Iterable<Standing> get all => fixed.followedBy(mine);

  SolidRoom? _solids;

  /// Everything that stands here, sorted once.
  SolidRoom get solids => _solids ??= SolidRoom([
    for (final s in all)
      if (!s.model.wall && !s.model.flat)
        (
          faces: s.tall ? [for (final q in s.faces) q..of = s] : s.faces,
          loose: s.model.loose,
        ),
    for (final p in room.people)
      if (p != away) (faces: _person(p), loose: false),
  ]);

  /// Does the slow work beforehand, a bit at a time.
  Iterable<void> prepare() sync* {
    for (var i = 0; i < solids.things.length; i++) {
      solids.tree([i], 0);
      if (solids.things[i].faces.length > 400) yield null;
    }
    yield null;
  }

  /// From how far off the smallest faces are left out, and how small.
  static List<(double, double)> farther = const [(26, .2), (38, .34), (54, .5)];

  /// Everything here in one, for a test to compare with.
  @visibleForTesting
  void takeTogether() => _solids = SolidRoom([
    (faces: [for (final t in solids.things) ...t.faces], loose: false),
  ]);

  void changed() {
    _solids = null;
    shadows = null;
  }

  /// Whoever of the people here is not on their spot now, but walking about.
  Extra? get away => _away;
  Extra? _away;
  set away(Extra? e) {
    if (e == _away) return;
    _away = e;
    _solids = null;
  }

  List<Poly> _person(Extra e) => actorOf(
    Pose(
      x: rect.center.dx + e.x,
      z: rect.center.dy + e.z,
      y: e.sit,
      facing: e.facing,
      sit: e.sit > 0 ? 1 : 0,
      knee: e.sit > .5 ? 1 : 0,
      reach: e.sit > 0 ? .3 : 0,
      nod: e.nod,
    ),
    e.config,
  ).faces(null);

  /// Soft dark patches where things meet the floor: corners and colours.
  List<(List<V3>, List<int>)>? shadows;

  // The floor, laid once: rectangles and their colours by day and by night.
  Float32List? tiles;
  Int32List? day, night;

  /// The same, wet or white.
  final looks = <int, Int32List>{};

  double get top =>
      all.fold<double>(Line.tall, (h, s) => math.max(h, s.model.height));
  late final double height = top;
}

sealed class Node {}

class Branch extends Node {
  Branch(this.line, this.lo, this.hi);
  final Line line;
  final Node? lo, hi;
}

class Leaf extends Node {
  Leaf(this.area);
  final Area area;
}

/// The placed pieces belong to this room when they do not name another.
const livingRoom = 'living';

class WorldScene {
  WorldScene(this.level) {
    final b = level.bounds;
    final n = Line(
      true,
      b.top,
      b.left,
      b.right,
      level.north.kind,
      level.north.gaps,
      outer: true,
    );
    final s = Line(
      true,
      b.bottom,
      b.left,
      b.right,
      level.south.kind,
      level.south.gaps,
      outer: true,
    );
    final w = Line(
      false,
      b.left,
      b.top,
      b.bottom,
      level.west.kind,
      level.west.gaps,
      outer: true,
    );
    final e = Line(
      false,
      b.right,
      b.top,
      b.bottom,
      level.east.kind,
      level.east.gaps,
      outer: true,
    );
    lines.addAll([n, s, w, e]);
    n.lo.add(Stretch(null, b.left, b.right));
    s.hi.add(Stretch(null, b.left, b.right));
    w.lo.add(Stretch(null, b.top, b.bottom));
    e.hi.add(Stretch(null, b.top, b.bottom));
    root = Branch(
      n,
      null,
      Branch(
        s,
        Branch(w, null, Branch(e, _cut(level.plan, b, n, s, w, e), null)),
        null,
      ),
    );
    walk = WalkMap(this);
  }

  final Level level;
  final lines = <Line>[];
  final areas = <Area>[];
  late final Node root;
  late final WalkMap walk;

  Node _cut(Plan plan, Rect r, Line n, Line s, Line w, Line e) {
    switch (plan) {
      case Cut c:
        final line = c.alongX
            ? Line(true, c.at, r.left, r.right, c.kind, c.gaps)
            : Line(false, c.at, r.top, r.bottom, c.kind, c.gaps);
        lines.add(line);
        final (Rect a, Rect b) = c.alongX
            ? (
                Rect.fromLTRB(r.left, r.top, r.right, c.at),
                Rect.fromLTRB(r.left, c.at, r.right, r.bottom),
              )
            : (
                Rect.fromLTRB(r.left, r.top, c.at, r.bottom),
                Rect.fromLTRB(c.at, r.top, r.right, r.bottom),
              );
        return Branch(
          line,
          c.alongX
              ? _cut(c.lo, a, n, line, w, e)
              : _cut(c.lo, a, n, s, w, line),
          c.alongX
              ? _cut(c.hi, b, line, s, w, e)
              : _cut(c.hi, b, n, s, line, e),
        );
      case Room room:
        final area = Area(room, r)
          ..north = n
          ..south = s
          ..west = w
          ..east = e;
        n.hi.add(Stretch(area, r.left, r.right));
        s.lo.add(Stretch(area, r.left, r.right));
        w.hi.add(Stretch(area, r.top, r.bottom));
        e.lo.add(Stretch(area, r.top, r.bottom));
        final extra = NewYear.season()
            ? newYearPuts['${level.id}/${room.id}'] ?? const <Put>[]
            : const <Put>[];
        for (final (i, p) in [...room.puts, ...extra].indexed) {
          final model = furnitureFor(p.id);
          final (pos, angle) = _spot(area, p, model);
          final s = Standing('${room.id}/$i', p.id, model, pos, angle);
          area.fixed.add(s);
          if (model.wall) (area.hung[p.side!] ??= []).add(s);
        }
        areas.add(area);
        return Leaf(area);
    }
  }

  (V3, double) _spot(Area a, Put p, Furniture m) {
    final r = a.rect, c = r.center;
    if (p.there) return (V3(p.x, 0, p.z), p.r * math.pi / 2);
    if (p.side == null) {
      return (V3(c.dx + p.x, 0, c.dy + p.z), p.r * math.pi / 2);
    }
    var back = 0.0;
    if (!m.wall) {
      for (final b in m.boxes) {
        back = math.min(back, b.z0);
      }
      back = -back + .04;
    }
    final out = Line.thick / 2 + back + p.z;
    return switch (p.side!) {
      Side.north => (V3(c.dx + p.x, 0, r.top + out), 0.0),
      Side.south => (V3(c.dx + p.x, 0, r.bottom - out), math.pi),
      Side.west => (V3(r.left + out, 0, c.dy + p.x), math.pi / 2),
      Side.east => (V3(r.right - out, 0, c.dy + p.x), -math.pi / 2),
    };
  }

  Area areaAt(Offset p) {
    for (final a in areas) {
      if (p.dx >= a.rect.left &&
          p.dx < a.rect.right &&
          p.dy >= a.rect.top &&
          p.dy < a.rect.bottom) {
        return a;
      }
    }
    return areas.reduce(
      (a, b) =>
          (a.rect.center - p).distance <= (b.rect.center - p).distance ? a : b,
    );
  }

  Area? areaNamed(String id) => areas
      .where((a) => a.room.id == (id.isEmpty ? livingRoom : id))
      .firstOrNull;

  static const _inset = .5;

  /// Where the fractions of a placed piece are in [a], and back.
  static Offset inArea(Area a, double fx, double fy) => Offset(
    a.rect.left + _inset + fx * (a.rect.width - 2 * _inset),
    a.rect.top + _inset + fy * (a.rect.height - 2 * _inset),
  );
  static (double, double) fractions(Area a, Offset p) => (
    ((p.dx - a.rect.left - _inset) / (a.rect.width - 2 * _inset)).clamp(0, 1),
    ((p.dy - a.rect.top - _inset) / (a.rect.height - 2 * _inset)).clamp(0, 1),
  );

  /// How a piece of yours stands in [a]. Wall pieces go to the nearest wall.
  Standing stand(Area a, PlacedItem p) {
    final model = furnitureFor(p.id), at = inArea(a, p.x, p.y), r = a.rect;
    final key = 'mine/${p.id}';
    if (!model.wall) {
      Standing put(Offset at) => Standing(
        key,
        p.id,
        model,
        V3(at.dx, 0, at.dy),
        p.r * math.pi / 2,
        mine: p,
      );
      final s = put(at);
      return put(at + _fit(a, s));
    }
    final gap = <Side, double>{
      Side.north: at.dy - r.top,
      Side.south: r.bottom - at.dy,
      Side.west: at.dx - r.left,
      Side.east: r.right - at.dx,
    }..removeWhere((s, _) => a.line(s).kind != WallKind.solid);
    // The nearest wall with room beside its doors.
    final sides = gap.keys.toList()..sort((x, y) => gap[x]!.compareTo(gap[y]!));
    const t = Line.thick / 2;
    double? on(Side side, {bool anywhere = false}) {
      final l = a.line(side);
      return l.alongX
          ? _onWall(model, l, at.dx, r.left, r.right, anywhere: anywhere)
          : _onWall(model, l, at.dy, r.top, r.bottom, anywhere: anywhere);
    }

    final side =
        sides.where((x) => on(x) != null).firstOrNull ??
        sides.firstOrNull ??
        Side.north;
    final u = on(side, anywhere: true)!;
    final (pos, angle) = switch (side) {
      Side.north => (V3(u, 0, r.top + t), 0.0),
      Side.south => (V3(u, 0, r.bottom - t), math.pi),
      Side.west => (V3(r.left + t, 0, u), math.pi / 2),
      Side.east => (V3(r.right - t, 0, u), -math.pi / 2),
    };
    return Standing(key, p.id, model, pos, angle, mine: p);
  }

  /// The spot nearest to [at] where [m] hangs on the wall alone: inside the
  /// room's own stretch of it and not across a doorway. Null when there is no
  /// space beside the doors, unless it may hang [anywhere].
  static double? _onWall(
    Furniture m,
    Line l,
    double at,
    double from,
    double to, {
    bool anywhere = false,
  }) {
    var half = 0.0, foot = double.infinity;
    for (final b in m.boxes) {
      half = math.max(half, math.max(b.x0.abs(), b.x1.abs()));
      foot = math.min(foot, b.y0);
    }
    final lo = from + Line.thick / 2 + half, hi = to - Line.thick / 2 - half;
    if (lo >= hi) return anywhere ? (from + to) / 2 : null;
    final u = at.clamp(lo, hi);
    // What hangs clear above the doorways can hang anywhere.
    if (foot >= Line.doorTop - .15) return u;
    final doors = [
      for (final g in l.gaps)
        if (!g.window)
          (g.at - g.width / 2 - .1 - half, g.at + g.width / 2 + .1 + half),
    ];
    bool ok(double v) =>
        v >= lo && v <= hi && doors.every((d) => v <= d.$1 || v >= d.$2);
    if (ok(u)) return u;
    final spots = [
      for (final d in doors) ...[d.$1, d.$2],
      lo,
      hi,
    ].where(ok).toList();
    if (spots.isEmpty) return anywhere ? u : null;
    return spots.reduce((p, q) => (p - u).abs() <= (q - u).abs() ? p : q);
  }

  /// The floor before every door of [a], which stays free to walk.
  static Iterable<Rect> doorways(Area a) sync* {
    const deep = 1.2;
    final r = a.rect;
    for (final side in Side.values) {
      final l = a.line(side);
      if (l.kind == WallKind.none) continue;
      for (final g in l.gaps) {
        if (g.window || g.open) continue;
        final from = g.at - g.width / 2, to = g.at + g.width / 2;
        final d = l.alongX
            ? Rect.fromLTRB(from, l.at - deep, to, l.at + deep)
            : Rect.fromLTRB(l.at - deep, from, l.at + deep, to);
        if (d.overlaps(r)) yield d.intersect(r);
      }
    }
  }

  /// How far to move [s], one of your own pieces, so it stands inside the walls
  /// and not in a doorway: as little as possible.
  static Offset _fit(Area a, Standing s) {
    final whole = s.footprint(99);
    if (whole == null) return Offset.zero;
    final room = a.rect.deflate(Line.thick / 2);
    double into(double lo, double hi, double from, double to) =>
        hi - lo > to - from
        ? (from + to - lo - hi) / 2
        : lo < from
        ? from - lo
        : hi > to
        ? to - hi
        : 0;
    final inside = Offset(
      into(whole.left, whole.right, room.left, room.right),
      into(whole.top, whole.bottom, room.top, room.bottom),
    );
    final low = s.footprint(Line.doorTop);
    if (s.model.flat || s.model.height < .4 || low == null) return inside;
    final f = low.shift(inside), all = whole.shift(inside);
    final doors = [for (final d in doorways(a)) d.deflate(.02)];
    bool ok(Offset by) => !doors.any((d) => d.overlaps(f.shift(by)));
    if (ok(Offset.zero)) return inside;
    Offset? best;
    void attempt(Offset by) {
      final g = all.shift(by);
      if (g.left < room.left - .01 ||
          g.right > room.right + .01 ||
          g.top < room.top - .01 ||
          g.bottom > room.bottom + .01 ||
          !ok(by)) {
        return;
      }
      if (best == null || by.distance < best!.distance) best = by;
    }

    final xs = {
      .0,
      for (final d in doors) ...[d.left - f.right, d.right - f.left],
    };
    final zs = {
      .0,
      for (final d in doors) ...[d.top - f.bottom, d.bottom - f.top],
    };
    for (final x in xs) {
      for (final z in zs) {
        attempt(Offset(x, z));
      }
    }
    return inside + (best ?? Offset.zero);
  }

  Side _sideOf(Standing s) {
    final q = (s.angle / (math.pi / 2)).round() % 4;
    return const [Side.north, Side.west, Side.south, Side.east][q];
  }

  List<PlacedItem>? _shown;
  String? _lifted;

  /// The piece in someone's hand is drawn by itself, so the rest can stay put.
  Standing? held;

  /// Puts the couple's own furniture in its rooms. Rooms where nothing changed
  /// keep what they had.
  void furnish(List<PlacedItem> placed, {String? holding}) {
    if (identical(placed, _shown) && holding == _lifted) return;
    _shown = placed;
    _lifted = holding;
    held = null;
    final next = {for (final a in areas) a: <Standing>[]};
    for (final p in placed) {
      final a = areaNamed(p.room);
      if (a == null || !a.room.yours) continue;
      final s = stand(a, p);
      if (p.id == holding) {
        held = s;
      } else {
        next[a]!.add(s);
      }
    }
    var moved = false;
    for (final a in areas) {
      final was = a.mine, now = next[a]!;
      final same =
          was.length == now.length &&
          Iterable<int>.generate(now.length).every((i) {
            final x = was[i].mine!, y = now[i].mine!;
            return x.id == y.id && x.x == y.x && x.y == y.y && x.r == y.r;
          });
      if (same) continue;
      a.mine = now;
      for (final side in Side.values) {
        a.hung[side] = [
          for (final s in a.fixed)
            if (s.model.wall && _sideOf(s) == side) s,
          for (final s in now)
            if (s.model.wall && _sideOf(s) == side) s,
        ];
      }
      a.changed();
      moved = true;
    }
    if (moved) walk.refresh();
  }

  /// Fades out whatever stands between the camera at [eye] and somebody at
  /// [focus], and the rest back in; [k] is how far to go this time. [keep] is
  /// what they are on, which stays.
  void clearView(
    V3 eye,
    Offset focus,
    double k, {
    Set<Standing> keep = const {},
  }) {
    for (final a in areas) {
      for (final s in a.all) {
        if (!s.tall) continue;
        final to = !keep.contains(s) && s.between(eye, focus) ? 0.0 : 1.0;
        s.seen += (to - s.seen) * k;
        if ((to - s.seen).abs() < .02) s.seen = to;
      }
    }
  }

  /// Everything here that can be used, with where it is.
  Iterable<(Standing, Use)> get uses sync* {
    for (final a in areas) {
      for (final s in a.all) {
        final u = usesOf[s.id];
        if (u != null) yield (s, u);
      }
    }
  }

  Standing? find(String key) {
    for (final a in areas) {
      for (final s in a.all) {
        if (s.key == key) return s;
      }
    }
    return null;
  }
}

// --- walking --------------------------------------------------------------------

/// Where feet can go, and the way from here to there.
class WalkMap {
  WalkMap(this.scene) {
    refresh();
  }

  final WorldScene scene;
  static const body = .32, _cell = .3;

  var _blocks = <Rect>[];

  /// What nobody reaches through or over: walls and high pieces.
  var _screens = <(Rect, Standing?)>[];
  late Rect _b;
  late int _w, _h;
  late Uint8List _shut;

  void refresh() {
    final l = scene.level;
    _b = l.bounds.deflate(body + Line.thick / 2);
    _blocks = [for (final r in l.closed) r.inflate(body)];
    _screens = [];
    final doors = <Rect>[for (final e in l.exits) _around(e.at, 1.0)];
    for (final line in scene.lines) {
      if (line.kind == WallKind.none) continue;
      final gaps = [
        for (final g in line.gaps)
          if (!g.window && !g.open) (g.at - g.width / 2, g.at + g.width / 2),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
      Rect along(double a, double b, double t) => line.alongX
          ? Rect.fromLTRB(a, line.at - t, b, line.at + t)
          : Rect.fromLTRB(line.at - t, a, line.at + t, b);
      var from = line.from;
      void wall(double a, double b) {
        _blocks.add(along(a, b, .1).inflate(body));
        _screens.add((along(a, b, .04), null));
      }

      for (final (a, b) in gaps) {
        if (a > from) wall(from, a);
        doors.add(along(a, b, 1.1));
        from = b;
      }
      if (line.to > from) wall(from, line.to);
    }
    for (final a in scene.areas) {
      for (final s in a.all) {
        if (s.model.flat || s.model.wall || s.model.height < .4) continue;
        final f = s.footprint();
        if (f == null || f.shortestSide < .02) continue;
        // A seat before a desk is no fence.
        if (s.model.height >= 1 && (usesOf[s.id]?.seats.isEmpty ?? true)) {
          for (final r in s.feet()) {
            _screens.add((r.deflate(math.min(.04, r.shortestSide / 4)), s));
          }
        }
        // Your own furniture can never shut you in.
        if (s.mine != null && doors.any((d) => d.overlaps(f))) continue;
        for (final r in s.feet()) {
          _blocks.add(r.inflate(body * .8));
        }
      }
      for (final p in a.room.people) {
        _blocks.add(_around(a.rect.center + Offset(p.x, p.z), .4 + body));
      }
    }
    _w = (_b.width / _cell).ceil() + 1;
    _h = (_b.height / _cell).ceil() + 1;
    _shut = Uint8List(_w * _h);
    for (var j = 0; j < _h; j++) {
      for (var i = 0; i < _w; i++) {
        if (!free(_at(i, j))) _shut[j * _w + i] = 1;
      }
    }
  }

  static Rect _around(Offset p, double r) =>
      Rect.fromCenter(center: p, width: r * 2, height: r * 2);

  Offset _at(int i, int j) => Offset(
    math.min(_b.left + i * _cell, _b.right),
    math.min(_b.top + j * _cell, _b.bottom),
  );

  (int, int) _cellOf(Offset p) => (
    ((p.dx - _b.left) / _cell).round().clamp(0, _w - 1),
    ((p.dy - _b.top) / _cell).round().clamp(0, _h - 1),
  );

  bool free(Offset p) {
    if (p.dx < _b.left ||
        p.dx > _b.right ||
        p.dy < _b.top ||
        p.dy > _b.bottom) {
      return false;
    }
    for (final r in _blocks) {
      if (p.dx > r.left && p.dx < r.right && p.dy > r.top && p.dy < r.bottom) {
        return false;
      }
    }
    return true;
  }

  /// The closest place to [p] where someone can stand. With [from], one that
  /// can be walked to from there.
  Offset nearest(Offset p, {Offset? from}) {
    if (from == null && free(p)) return p;
    final reach = from == null ? null : _reach(from);
    final (ci, cj) = _cellOf(p);
    if (free(p) && (reach == null || reach[cj * _w + ci] == 1)) return p;
    Offset? best;
    var least = double.infinity;
    for (var r = 0; r < math.max(_w, _h); r++) {
      if (best != null && (r - 1) * _cell > least) break;
      for (var j = cj - r; j <= cj + r; j++) {
        if (j < 0 || j >= _h) continue;
        final edge = j == cj - r || j == cj + r;
        for (var i = ci - r; i <= ci + r; i += edge ? 1 : math.max(1, 2 * r)) {
          if (i < 0 || i >= _w) continue;
          final k = j * _w + i;
          if (_shut[k] == 1 || (reach != null && reach[k] == 0)) continue;
          final d = (_at(i, j) - p).distance;
          if (d < least) {
            least = d;
            best = _at(i, j);
          }
        }
      }
    }
    return best ?? p;
  }

  Uint8List _reach(Offset from) {
    final seen = Uint8List(_w * _h);
    final (i, j) = _cellOf(nearest(from));
    final stack = <int>[j * _w + i];
    seen[stack.first] = 1;
    while (stack.isNotEmpty) {
      final k = stack.removeLast(), x = k % _w, y = k ~/ _w;
      void go(int n) {
        if (_shut[n] == 0 && seen[n] == 0) {
          seen[n] = 1;
          stack.add(n);
        }
      }

      if (x > 0) go(k - 1);
      if (x < _w - 1) go(k + 1);
      if (y > 0) go(k - _w);
      if (y < _h - 1) go(k + _w);
    }
    return seen;
  }

  /// How far [p] is from the edge of [s].
  double gapTo(Offset p, Standing s) {
    final f = s.footprint(99);
    return f == null ? double.infinity : (_onto(f, p) - p).distance;
  }

  static Offset _onto(Rect r, Offset p) => Offset(
    p.dx.clamp(r.left, r.right).toDouble(),
    p.dy.clamp(r.top, r.bottom).toDouble(),
  );

  /// Whether somebody at [p] can put a hand on [s]: no wall and nothing high
  /// between the two.
  bool reaches(Offset p, Standing s) {
    final f = s.footprint(99);
    if (f == null) return false;
    final to = _onto(s.footprint() ?? f, p);
    return !_screens.any((w) => w.$2 != s && _crosses(p, to, w.$1));
  }

  /// Whether no wall stands between [a] and [b].
  bool sameSide(Offset a, Offset b) =>
      !_screens.any((w) => w.$2 == null && _crosses(a, b, w.$1));

  static bool _crosses(Offset a, Offset b, Rect r) {
    var t0 = 0.0, t1 = 1.0;
    final d = b - a;
    bool cut(double p, double v, double lo, double hi) {
      if (v.abs() < 1e-9) return p > lo && p < hi;
      final x = (lo - p) / v, y = (hi - p) / v;
      t0 = math.max(t0, math.min(x, y));
      t1 = math.min(t1, math.max(x, y));
      return t0 < t1;
    }

    return cut(a.dx, d.dx, r.left, r.right) && cut(a.dy, d.dy, r.top, r.bottom);
  }

  /// Where to stand to use [s], coming from [from]: before it, or else the
  /// nearest spot to there from which it can be reached.
  Offset before(Standing s, Offset from) {
    var out = .4;
    for (final b in s.model.boxes) {
      if (b.y0 < 1.6) out = math.max(out, b.z1);
    }
    final w = s.world(V3(0, 0, out + .55)), front = Offset(w.x, w.z);
    final at = nearest(front, from: from);
    if (gapTo(at, s) < 1.15 && reaches(at, s)) return at;
    final f = s.footprint(99);
    if (f == null) return at;
    final reach = _reach(from), round = f.inflate(1.1);
    Offset? best;
    var least = double.infinity;
    final (i0, j0) = _cellOf(round.topLeft);
    final (i1, j1) = _cellOf(round.bottomRight);
    for (var j = j0; j <= j1; j++) {
      for (var i = i0; i <= i1; i++) {
        if (reach[j * _w + i] == 0) continue;
        final p = _at(i, j), d = (p - front).distance;
        if (d >= least || gapTo(p, s) > 1.1 || !reaches(p, s)) continue;
        least = d;
        best = p;
      }
    }
    return best ?? at;
  }

  /// Whether [b] can be walked to from [a].
  bool connected(Offset a, Offset b) {
    final (i, j) = _cellOf(b);
    return _reach(a)[j * _w + i] == 1;
  }

  bool clear(Offset a, Offset b) {
    final d = b - a, n = (d.distance / .1).ceil();
    for (var i = 0; i <= n; i++) {
      if (!free(a + d * (n == 0 ? 0 : i / n))) return false;
    }
    return true;
  }

  /// One step, sliding along whatever is in the way.
  Offset step(Offset p, Offset by) {
    if (!free(p)) {
      // Something was put down on top of us: just walk out of it.
      final out = nearest(p) - p;
      if (out.distance < .01) return p + by;
      return p + out / out.distance * math.min(out.distance, by.distance);
    }
    if (free(p + by)) return p + by;
    final x = p + Offset(by.dx, 0), z = p + Offset(0, by.dy);
    final fx = free(x), fz = free(z);
    if (fx && (!fz || by.dx.abs() >= by.dy.abs())) return x;
    return fz ? z : p;
  }

  /// The way from [from] to [to] round everything, or as near as it gets.
  List<Offset> path(Offset from, Offset to) {
    final start = nearest(from), goal = nearest(to, from: start);
    if (clear(start, goal)) return [goal];
    final (si, sj) = _cellOf(start);
    final (gi, gj) = _cellOf(goal);
    var s = sj * _w + si;
    final g = gj * _w + gi;
    if (_shut[s] == 1) s = _open(si, sj);
    final cost = Float64List(_w * _h)..fillRange(0, _w * _h, double.infinity);
    final came = Int32List(_w * _h)..fillRange(0, _w * _h, -1);
    double left(int k) {
      final dx = (k % _w - gi).abs(), dy = (k ~/ _w - gj).abs();
      return math.max(dx, dy) + .41421 * math.min(dx, dy);
    }

    final heap = _Heap();
    cost[s] = 0;
    heap.add(s, left(s));
    while (heap.isNotEmpty) {
      final k = heap.pop();
      if (k == g) break;
      final x = k % _w, y = k ~/ _w;
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          if (dx == 0 && dy == 0) continue;
          final nx = x + dx, ny = y + dy;
          if (nx < 0 || ny < 0 || nx >= _w || ny >= _h) continue;
          final n = ny * _w + nx;
          if (_shut[n] == 1) continue;
          if (dx != 0 &&
              dy != 0 &&
              (_shut[y * _w + nx] == 1 || _shut[ny * _w + x] == 1)) {
            continue;
          }
          final c = cost[k] + (dx != 0 && dy != 0 ? 1.41421 : 1);
          if (c < cost[n]) {
            cost[n] = c;
            came[n] = k;
            heap.add(n, c + left(n));
          }
        }
      }
    }
    if (came[g] < 0) return [];
    final cells = <Offset>[goal];
    for (var k = came[g]; k >= 0 && k != s; k = came[k]) {
      cells.add(_at(k % _w, k ~/ _w));
    }
    final way = cells.reversed.toList();
    // Pull the corners tight.
    final out = <Offset>[];
    var at = start;
    var i = 0;
    while (i < way.length) {
      var far = i;
      for (var j = math.min(way.length - 1, i + 40); j > i; j--) {
        if (clear(at, way[j])) {
          far = j;
          break;
        }
      }
      at = way[far];
      out.add(at);
      i = far + 1;
    }
    return out;
  }

  int _open(int i, int j) {
    for (var r = 1; r < 6; r++) {
      for (var y = math.max(0, j - r); y <= math.min(_h - 1, j + r); y++) {
        for (var x = math.max(0, i - r); x <= math.min(_w - 1, i + r); x++) {
          if (_shut[y * _w + x] == 0) return y * _w + x;
        }
      }
    }
    return j * _w + i;
  }
}

class _Heap {
  final _k = <int>[];
  final _p = <double>[];
  bool get isNotEmpty => _k.isNotEmpty;

  void _swap(int a, int b) {
    final k = _k[a], p = _p[a];
    _k[a] = _k[b];
    _p[a] = _p[b];
    _k[b] = k;
    _p[b] = p;
  }

  void add(int k, double p) {
    _k.add(k);
    _p.add(p);
    var i = _k.length - 1;
    while (i > 0 && _p[(i - 1) >> 1] > _p[i]) {
      _swap(i, (i - 1) >> 1);
      i = (i - 1) >> 1;
    }
  }

  int pop() {
    final top = _k.first;
    _swap(0, _k.length - 1);
    _k.removeLast();
    _p.removeLast();
    var i = 0;
    while (true) {
      var m = i;
      for (final c in [2 * i + 1, 2 * i + 2]) {
        if (c < _k.length && _p[c] < _p[m]) m = c;
      }
      if (m == i) return top;
      _swap(i, m);
      i = m;
    }
  }
}
