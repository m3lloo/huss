import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/solid.dart';
import '../room/room3d.dart';
import 'level.dart';
import 'weather.dart';

/// Draws a whole place: its floors, the walls that drop out of the way, all
/// that stands in it and the people. Rooms are drawn far to near along the
/// cuts of the floor plan, and each room keeps its own sorted faces, so only
/// what moves is worked out again.
class WorldPainter extends CustomPainter {
  WorldPainter({
    required this.scene,
    required this.camera,
    required this.actors,
    required this.accent,
    required this.dark,
    required this.focus,
    this.bodies = const [],
    this.particles = const [],
    this.time = 0,
    this.goal,
    this.selected,
    this.grid,
    this.marker,
    Weather? weather,
    this.calm = false,
    super.repaint,
  }) : weather = weather ?? (dark ? Weather.starry : Weather.sunny);

  final WorldScene scene;
  final RoomCamera camera;
  final List<Actor> actors;
  final Color accent;
  final bool dark;
  final Weather weather;

  /// Without flashes and anything quick, for whoever gets dizzy.
  final bool calm;

  /// Where I am: walls between here and the camera are low.
  final Offset focus;

  /// Other moving things.
  final List<Body> bodies;
  final List<Particle> particles;
  final double time;

  /// The spot I am walking to.
  final V3? goal;

  /// The piece being decorated, and the room being decorated.
  final Standing? selected;
  final Area? grid;

  /// Something that can be used, marked with a bobbing arrow above it.
  final V3? marker;

  static Color _tone(Color c, double k) => Color.fromARGB(
    255,
    (c.r * 255 * k).clamp(0, 255).round(),
    (c.g * 255 * k).clamp(0, 255).round(),
    (c.b * 255 * k).clamp(0, 255).round(),
  );
  static Color _c(int v) => Color(0xFF000000 | v);

  /// Rooms with the lamps on: warm and light, however dark it is outside.
  bool get _lampLit => dark && !scene.level.outdoors && !scene.level.dim;

  static Color _warm(Color c) => Color.fromARGB(
    255,
    (c.r * 255 * .95).round(),
    (c.g * 255 * .84).round(),
    (c.b * 255 * .70).round(),
  );

  double get _ambient => !dark
      ? .72
      : scene.level.outdoors || scene.level.dim
      ? .56
      : .67;
  double get _diffuse => dark ? .32 : .32;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final cam = camera.at(size);
    final batch = SolidBatch(
      cam,
      light: sunlight,
      ambient: _ambient,
      diffuse: _diffuse,
      groundShade: .14,
      groundHeight: 1.4,
      size: size,
    );
    _half = Offset(
      math.max(cam.center.dx, size.width - cam.center.dx) / cam.focal,
      math.max(cam.center.dy, size.height - cam.center.dy) / cam.focal,
    );
    final air = WeatherPaint(
      weather,
      cam,
      size,
      yaw: camera.yaw,
      time: time,
      calm: calm,
    );
    _sky(canvas, size, cam, air);

    final b = scene.level.bounds;
    batch.tiles(
      Float32List.fromList([
        b.left - 700,
        b.top - 700,
        b.right + 700,
        b.bottom + 700,
      ]),
      Int32List.fromList([_far(scene.level.beyond).toARGB32()]),
      -.03,
    );
    for (final (r, c) in scene.level.aprons) {
      batch.tiles(
        Float32List.fromList([r.left, r.top, r.right, r.bottom]),
        Int32List.fromList([_far(c).toARGB32()]),
        -.02,
      );
    }

    final seen = {
      for (final a in scene.areas)
        if (_inView(a, cam, size)) a,
    };
    for (final a in seen) {
      if (a.tiles == null) _lay(a);
      batch.tiles(a.tiles!, _floor(a), 0);
    }
    for (final a in seen) {
      _underfoot(batch, a, cam);
    }
    final held = scene.held;
    if (held != null && held.model.flat) {
      for (final q in held.faces) {
        if (q.facing(cam.eye)) batch.add(q);
      }
    }
    if (grid != null) _grid(batch, grid!);
    for (final a in actors) {
      if (a.pos.y > .35 || a.lean < -1) continue;
      final k = (1 - .5 * a.jump).clamp(.3, 1.0);
      batch.spot(
        V3(a.pos.x, a.pos.y + .1, a.pos.z),
        .85 * k,
        .62 * k,
        Colors.black.withValues(alpha: (dark ? .42 : .24) * k),
      );
    }
    final pick = selected;
    if (pick != null) {
      _ring(batch, pick.pos, pick.model.radius + .25, .09, .95);
    }
    final to = goal;
    if (to != null) {
      final beat = (time * 1.4) % 1.0;
      _ring(batch, to, .16 + .3 * beat, .06, 1 - beat);
      batch.spot(V3(to.x, .11, to.z), .12, .12, accent, core: .9);
    }

    _visit(scene.root, cam, batch, seen, [
      for (final a in actors) Body(a.faces(cam.eye)),
      ...bodies,
      if (held != null && !held.model.flat) Body(held.faces),
    ]);
    batch.flush(canvas);

    air.inFront(
      canvas,
      focus,
      outside: scene.level.outdoors
          ? null
          : scene.level.dim
          ? const []
          : [
              for (final a in seen)
                if (_isOut(a)) a.rect,
            ],
    );
    _glow(canvas, cam);
    paintSleep(canvas, cam, actors, time: time, dark: dark);
    paintParticles(canvas, cam, particles);
    if (marker != null) _arrow(canvas, cam, marker!);

    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: .95,
          colors: [
            const Color(0x00140A1E),
            Color.fromRGBO(20, 10, 30, dark ? .5 : .18),
          ],
          stops: const [.6, 1],
        ).createShader(rect),
    );
  }

  /// Under the open sky.
  static bool _isOut(Area a) => a.room.ground.index >= Ground.grass.index;

  static const _white = 0xF1F5FB;

  /// The ground out there, where nobody can walk.
  Color _far(int color) {
    // Snow does not stay on the sea.
    final snowy = weather.white && !scene.level.dim && color != 0x55B9E1;
    final c = snowy ? Color.lerp(_c(color), _c(_white), .82)! : _c(color);
    return _tone(c, dark ? .42 : 1);
  }

  /// The colours of the floor of [a] as it is now.
  Int32List _floor(Area a) {
    final wet = weather.sky.rain > .5, white = weather.white;
    if (!(wet || white) || !_isOut(a) || a.room.ground == Ground.water) {
      return dark ? a.night! : a.day!;
    }
    return a.looks.putIfAbsent((dark ? 1 : 0) | (white ? 2 : 0), () {
      final from = dark ? a.night! : a.day!;
      final to = white ? _tone(_c(_white), dark ? .62 : 1) : _c(0x26303F);
      return Int32List.fromList([
        for (final (i, c) in from.indexed)
          Color.lerp(
            Color(c),
            to,
            // Uneven, the way it falls and is walked on.
            white ? .74 + .1 * ((i * 73) % 5) / 4 : .18 + .02 * (i % 3),
          )!.toARGB32(),
      ]);
    });
  }

  void _sky(Canvas canvas, Size size, SolidCamera cam, WeatherPaint air) {
    final rect = Offset.zero & size;
    final level = scene.level;
    if (level.dim) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF08060C), Color(0xFF1B1220)],
          ).createShader(rect),
      );
      return;
    }
    air.behind(canvas, open: level.outdoors);
    final line = air.line;
    if (!level.outdoors || line < -size.height * .2) return;

    // Which way a column of the picture looks: 0 is north, over the sea.
    double way(double x) =>
        camera.yaw - math.atan((x - cam.center.dx) / cam.focal);
    // Hills all round; by the sea only on the land's side, islands on the other.
    for (final (tall, seed, color) in [
      (.085, 0.0, _c(weather.sky.hills.first)),
      (.05, 2.4, _c(weather.sky.hills.last)),
    ]) {
      final path = Path()..moveTo(0, line + 10);
      for (var x = 0.0; x <= size.width + 12; x += 12) {
        final w = way(x);
        var h =
            .55 +
            .25 * math.sin(w * 3 + seed) +
            .2 * math.sin(w * 7 + seed * 2.3);
        if (level.sunset) {
          final land = ((-math.cos(w) + .15) * 3).clamp(0.0, 1.0);
          final isle = math.max(0.0, math.sin(w * 5 + seed * 1.7) - .72);
          h = h * land + isle * (1 - land);
          if (h <= .01) h = -.5;
        }
        path.lineTo(x, line - h * tall * cam.focal);
      }
      path
        ..lineTo(size.width, line + 10)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }
  }

  bool _inView(Area a, SolidCamera cam, Size size) {
    var x0 = double.infinity, x1 = -x0, y0 = x0, y1 = -x0;
    var ahead = false;
    final r = a.rect;
    for (final x in [r.left, r.right]) {
      for (final z in [r.top, r.bottom]) {
        for (final y in [0.0, a.height]) {
          final p = V3(x, y, z);
          final d = cam.depthOf(p);
          if (d < .2) {
            // Partly behind the eye: any side of the screen is possible.
            final side = (p - cam.eye).dot(cam.right);
            side < 0 ? x0 = -double.infinity : x1 = double.infinity;
            y1 = double.infinity;
            continue;
          }
          ahead = true;
          final o = cam.project(p);
          x0 = math.min(x0, o.dx);
          x1 = math.max(x1, o.dx);
          y0 = math.min(y0, o.dy);
          y1 = math.max(y1, o.dy);
        }
      }
    }
    return ahead && x1 > 0 && y1 > 0 && x0 < size.width && y0 < size.height;
  }

  // ---- floors ----------------------------------------------------------------

  void _lay(Area a) {
    final at = <double>[], cs = <Color>[];
    final r = a.rect;
    void put(double x0, double z0, double x1, double z1, Color c) {
      if (x1 - x0 < 1e-6 || z1 - z0 < 1e-6) return;
      at.addAll([x0, z0, x1, z1]);
      cs.add(c);
    }

    void squares(double s, Color Function(int i, int j) c) {
      final nx = math.max(1, (r.width / s).round());
      final nz = math.max(1, (r.height / s).round());
      final w = r.width / nx, h = r.height / nz;
      for (var j = 0; j < nz; j++) {
        for (var i = 0; i < nx; i++) {
          put(
            r.left + i * w,
            r.top + j * h,
            r.left + (i + 1) * w,
            r.top + (j + 1) * h,
            c(i, j),
          );
        }
      }
    }

    void planks(List<int> tones, double wide, double long, double seam) {
      final rows = (r.height / wide).round();
      final h = r.height / rows;
      for (var j = 0; j < rows; j++) {
        final z = r.top + j * h;
        var x = r.left - ((j * 7) % 5) / 5 * long;
        for (var i = 0; x < r.right; i++, x += long) {
          final c = _c(tones[(j * 5 + i * 3 + j ~/ 3) % tones.length]);
          put(math.max(x, r.left), z, math.min(x + long, r.right), z + h, c);
        }
        put(r.left, z, r.right, z + .025, _tone(_c(tones[0]), seam));
      }
    }

    int mix(int i, int j, int n) => ((i * 73 + j * 151) % 97) % n;

    switch (a.room.ground) {
      case Ground.wood:
        planks(const [0xD7A777, 0xCD9A69, 0xDFB286], .55, 2.9, .74);
      case Ground.darkWood:
        planks(const [0x8A5D40, 0x7E5338, 0x946748], .55, 2.9, .74);
      case Ground.deck:
        planks(const [0xB98A5E, 0xAD7F54, 0xC29468], .7, 3.6, .6);
      case Ground.tile:
        squares(1.0, (i, j) => _c((i + j).isEven ? 0xE8F1F3 : 0xD6E6EA));
      case Ground.checker:
        squares(1.0, (i, j) => _c((i + j).isEven ? 0xF7F1E6 : 0xE2C9A8));
      case Ground.marble:
        squares(2.0, (i, j) => _c((i + j).isEven ? 0xF1EEE8 : 0xE6E1D8));
      case Ground.carpet:
        squares(2.4, (i, j) => _c((i + j).isEven ? 0xC9B9DC : 0xC3B2D7));
      case Ground.redCarpet:
        squares(1.6, (i, j) => _c((i + j).isEven ? 0x7A1F33 : 0x701B2E));
      case Ground.tatami:
        final nx = math.max(1, (r.width / 2.6).round());
        final nz = math.max(1, (r.height / 1.5).round());
        final w = r.width / nx, h = r.height / nz;
        for (var j = 0; j < nz; j++) {
          for (var i = 0; i < nx; i++) {
            final x = r.left + i * w, z = r.top + j * h;
            put(x, z, x + w, z + h, _c(0x4F6B45));
            put(
              x + .06,
              z + .06,
              x + w - .06,
              z + h - .06,
              _c((i + j).isEven ? 0xD6CF9A : 0xCDC58E),
            );
          }
        }
      case Ground.grass:
        squares(
          2.6,
          (i, j) => _c(const [0x8CC68A, 0x86C184, 0x93CB90][mix(i, j, 3)]),
        );
      case Ground.sand:
        squares(
          2.6,
          (i, j) => _c(const [0xF2DDAE, 0xEED7A5, 0xF5E2B7][mix(i, j, 3)]),
        );
      case Ground.asphalt:
        squares(4, (i, j) => _c(0x6B7079));
        for (var x = r.left + 1; x < r.right - 1.6; x += 3.4) {
          put(x, r.center.dy - .09, x + 1.7, r.center.dy + .09, _c(0xF3EBD2));
        }
      case Ground.paving:
        squares(1.5, (i, j) => _c((i + j).isEven ? 0xD9D3C8 : 0xD0C9BD));
      case Ground.water:
        squares(3, (i, j) => _c((i + j).isEven ? 0x4DB2DC : 0x55B9E1));
    }
    a.tiles = Float32List.fromList(at);
    a.day = Int32List.fromList([for (final c in cs) c.toARGB32()]);
    final night = a.room.ground.index >= Ground.grass.index ? .5 : .66;
    final lit =
        a.room.ground.index < Ground.grass.index &&
        !scene.level.outdoors &&
        !scene.level.dim;
    a.night = Int32List.fromList([
      for (final c in cs)
        (lit
                ? _warm(c)
                : Color.lerp(_tone(c, night), const Color(0xFF2A2C55), .16)!)
            .toARGB32(),
    ]);
  }

  /// Rugs, then the shade along the walls and under the furniture.
  void _underfoot(SolidBatch batch, Area a, SolidCamera cam) {
    for (final s in a.all) {
      if (!s.model.flat) continue;
      for (final q in s.faces) {
        if (q.facing(cam.eye)) batch.still(q);
      }
    }
    for (final (at, cs) in a.shadows ??= _shade(a)) {
      batch.patch(at, cs);
    }
  }

  List<(List<V3>, List<int>)> _shade(Area a) {
    final out = <(List<V3>, List<int>)>[];
    const y = .075;
    final wall = Colors.black.withValues(alpha: .2).toARGB32();
    final r = a.rect;
    void strip(V3 p, V3 q, V3 q2, V3 p2) =>
        out.add(([p, q, q2, p2], [wall, wall, 0, 0]));
    const d = .9;
    if (a.north.kind == WallKind.solid) {
      strip(
        V3(r.left, y, r.top),
        V3(r.right, y, r.top),
        V3(r.right, y, r.top + d),
        V3(r.left, y, r.top + d),
      );
    }
    if (a.west.kind == WallKind.solid) {
      strip(
        V3(r.left, y, r.top),
        V3(r.left, y, r.bottom),
        V3(r.left + d, y, r.bottom),
        V3(r.left + d, y, r.top),
      );
    }
    if (a.east.kind == WallKind.solid) {
      strip(
        V3(r.right, y, r.top),
        V3(r.right, y, r.bottom),
        V3(r.right - d, y, r.bottom),
        V3(r.right - d, y, r.top),
      );
    }
    final ink = Colors.black.withValues(alpha: .24).toARGB32();
    for (final s in a.all) {
      if (s.model.wall || s.model.flat) continue;
      final f = s.footprint(.5);
      if (f == null) continue;
      final i = f.deflate(math.min(.06, f.shortestSide / 3));
      final o = f.inflate(.38);
      final inner = [
        V3(i.left, y, i.top),
        V3(i.right, y, i.top),
        V3(i.right, y, i.bottom),
        V3(i.left, y, i.bottom),
      ];
      final outer = [
        V3(o.left, y, o.top),
        V3(o.right, y, o.top),
        V3(o.right, y, o.bottom),
        V3(o.left, y, o.bottom),
      ];
      out.add((inner, [ink, ink, ink, ink]));
      for (var k = 0; k < 4; k++) {
        final n = (k + 1) % 4;
        out.add(([inner[k], inner[n], outer[n], outer[k]], [ink, ink, 0, 0]));
      }
    }
    return out;
  }

  void _grid(SolidBatch batch, Area a) {
    final line = accent.withValues(alpha: .35).toARGB32();
    final r = a.rect.deflate(.5);
    final at = <double>[];
    final nx = r.width.round(), nz = r.height.round();
    for (var i = 0; i <= nx; i++) {
      final x = r.left + r.width * i / nx;
      at.addAll([x - .012, r.top, x + .012, r.bottom]);
    }
    for (var j = 0; j <= nz; j++) {
      final z = r.top + r.height * j / nz;
      at.addAll([r.left, z - .012, r.right, z + .012]);
    }
    batch.tiles(
      Float32List.fromList(at),
      Int32List(at.length ~/ 4)..fillRange(0, at.length ~/ 4, line),
      .08,
    );
  }

  void _ring(SolidBatch batch, V3 c, double r, double w, double alpha) {
    final col = accent.withValues(alpha: alpha.clamp(0.0, 1.0)).toARGB32();
    V3 at(int i, double k) {
      final a = i / 30 * math.pi * 2;
      return V3(c.x + math.cos(a) * k, .11, c.z + math.sin(a) * k);
    }

    for (var i = 0; i < 30; i++) {
      batch.patch(
        [at(i, r), at(i, r + w), at(i + 1, r + w), at(i + 1, r)],
        [col, col, col, col],
      );
    }
  }

  // ---- rooms and walls ---------------------------------------------------------

  /// From here on a [Body.simple] one is drawn the simple way.
  static double simply = 15;

  static bool _afar(Body b, V3 eye) {
    if (!b.simple) return false;
    final r = b.within ?? Rect.fromLTRB(b.x0, b.z0, b.x1, b.z1);
    final x = eye.x.clamp(r.left, r.right) - eye.x;
    final z = eye.z.clamp(r.top, r.bottom) - eye.z;
    return x * x + z * z > simply * simply;
  }

  static List<Clump> _clumps(List<Body> moving, SolidCamera cam) => [
    for (final b in moving)
      if (b.tree != null && !_afar(b, cam.eye))
        Clump(b.polys, tree: b.tree)
      else if ([
            for (final q in b.polys)
              if (q.facing(cam.eye)) q,
          ]
          case final faces when faces.isNotEmpty)
        Clump(
          faces,
          order: b.layered && cam.eye.z > b.z1
              ? FaceOrder.given
              : _afar(b, cam.eye)
              ? FaceOrder.distance
              : FaceOrder.exact,
        ),
  ];

  /// Half the picture, seen from one away.
  Offset _half = Offset.zero;

  /// Whether any of [c] can be in the picture.
  bool _shows(Clump c, SolidCamera cam) {
    double across(V3 v) =>
        c.half.x * v.x.abs() + c.half.y * v.y.abs() + c.half.z * v.z.abs();
    final d = c.center - cam.eye, deep = across(cam.forward);
    final depth = d.dot(cam.forward);
    if (depth < -deep) return false;
    final far = depth + deep;
    return d.dot(cam.right).abs() <= far * _half.dx + across(cam.right) &&
        d.dot(cam.up).abs() <= far * _half.dy + across(cam.up);
  }

  /// The smallest face of [c] worth drawing: far off the little ones are less
  /// than a dot.
  static double _least(Clump c, V3 eye) {
    double off(double e, double m, double h) => math.max(0, (e - m).abs() - h);
    final x = off(eye.x, c.center.x, c.half.x);
    final y = off(eye.y, c.center.y, c.half.y);
    final z = off(eye.z, c.center.z, c.half.z);
    final d = x * x + y * y + z * z;
    var least = 0.0;
    for (final (far, size) in Area.farther) {
      if (d > far * far) least = size;
    }
    return least;
  }

  /// How much snow lies on what stands or hangs in [a]: none under a roof.
  @visibleForTesting
  double snowOn(Area a) => weather.white && _isOut(a) ? .78 : 0;

  void _visit(
    Node? node,
    SolidCamera cam,
    SolidBatch batch,
    Set<Area> seen,
    List<Body> moving,
  ) {
    switch (node) {
      case null:
        // Out beyond the edge: ships, birds.
        SolidRoom(const []).draw(
          cam.eye,
          seen: (_) => true,
          least: (_) => 0,
          still: batch.still,
          moving: _clumps(moving, cam),
          live: batch.add,
        );
      case Leaf l:
        if (!seen.contains(l.area)) return;
        batch.snow = snowOn(l.area);
        l.area.solids.draw(
          cam.eye,
          seen: (c) => _shows(c, cam),
          least: (c) => _least(c, cam.eye),
          still: (q) {
            final of = q.of;
            if (of is! Standing || of.seen >= 1) {
              batch.still(q);
            } else if (of.seen > .02) {
              batch.ghost(q, of.seen);
            }
          },
          moving: _clumps(moving, cam),
          live: batch.add,
        );
      case Branch b:
        final line = b.line;
        final lo = <Body>[], hi = <Body>[];
        for (final m in moving) {
          final from = line.alongX ? m.z0 : m.x0;
          final to = line.alongX ? m.z1 : m.x1;
          if (to <= line.at) {
            lo.add(m);
          } else if (from >= line.at) {
            hi.add(m);
          } else {
            final (a, c) = splitAt(m.polys, line.alongX, line.at);
            if (a.isNotEmpty) lo.add(Body(a));
            if (c.isNotEmpty) hi.add(Body(c));
          }
        }
        final high = line.across(cam.eye.x, cam.eye.z) > 0;
        _visit(high ? b.lo : b.hi, cam, batch, seen, high ? lo : hi);
        if (line.kind != WallKind.none) _wall(batch, line, cam, high, seen);
        _visit(high ? b.hi : b.lo, cam, batch, seen, high ? hi : lo);
    }
  }

  void _wall(
    SolidBatch batch,
    Line l,
    SolidCamera cam,
    bool high,
    Set<Area> seen,
  ) {
    final h = l.height;
    if (h < .02) return;
    const t = Line.thick / 2;
    final face = high ? t : -t;
    final eyeU = l.alongX ? cam.eye.x : cam.eye.z;
    final sun = sunlight.unit;
    final n = l.alongX ? V3(0, 0, high ? 1 : -1) : V3(high ? 1 : -1, 0, 0);
    final k = _ambient + _diffuse * math.max(-.35, n.dot(sun));
    final capK = _ambient + _diffuse * sun.y;

    void quad(
      double u0,
      double u1,
      double y0,
      double y1,
      Color c, [
      double out = 0,
      double foot = 1,
    ]) {
      if (u1 - u0 < 1e-4 || y1 - y0 < 1e-4) return;
      final o = face + (high ? out : -out);
      final a = _tone(c, k * foot).toARGB32(), b = _tone(c, k).toARGB32();
      batch.patch(
        [
          l.point(u0, y0, o),
          l.point(u1, y0, o),
          l.point(u1, y1, o),
          l.point(u0, y1, o),
        ],
        [a, a, b, b],
      );
    }

    void cap(double u0, double u1, double y, Color c) {
      if (cam.eye.y <= y || u1 - u0 < 1e-4) return;
      final a = _tone(c, capK).toARGB32();
      batch.patch(
        [
          l.point(u0, y, -t),
          l.point(u1, y, -t),
          l.point(u1, y, t),
          l.point(u0, y, t),
        ],
        [a, a, a, a],
      );
    }

    /// The end of a wall, seen through a doorway.
    void end(double u, double y0, double y1, bool ahead, Color c) {
      if (y1 <= y0 || (ahead ? eyeU <= u : eyeU >= u)) return;
      final m = l.alongX ? V3(ahead ? 1 : -1, 0, 0) : V3(0, 0, ahead ? 1 : -1);
      final a = _tone(
        c,
        _ambient + _diffuse * math.max(-.35, m.dot(sun)),
      ).toARGB32();
      batch.patch(
        [
          l.point(u, y0, -t),
          l.point(u, y0, t),
          l.point(u, y1, t),
          l.point(u, y1, -t),
        ],
        [a, a, a, a],
      );
    }

    final trim = _c(dark ? 0xB9BCD6 : 0xFFFFFF);
    final sides = high ? l.hi : l.lo;

    void railing(double from, double to, double h) {
      final c = _c(0xF3EDE2);
      final posts = ((to - from) / 1.2).ceil();
      bool open(double u) =>
          l.gaps.any((g) => !g.open && (u - g.at).abs() < g.width / 2);
      for (var i = 0; i < posts; i++) {
        final u0 = from + (to - from) * i / posts;
        final u1 = from + (to - from) * (i + 1) / posts;
        if (open((u0 + u1) / 2)) continue;
        quad(u0, u0 + .1, 0, h, c);
        quad(u0, u1, h - .14, h, c);
        quad(u0, u1, .18, .28, c);
        cap(u0, u1, h, c);
      }
    }

    if (l.kind == WallKind.rail) {
      railing(l.from, l.to, h);
      return;
    }

    // Each stretch between doorways is one block; far ones first.
    final doors = [
      for (final g in l.gaps)
        if (!g.window) (g.at - g.width / 2, g.at + g.width / 2, g.open),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    final blocks = <(double, double, double, double)>[]; // u0, u1, y0, y1
    var from = l.from - (l.outer ? t : 0);
    final last = l.to + (l.outer ? t : 0);
    for (final (a, b, open) in doors) {
      if (a > from) blocks.add((from, a, 0, h));
      if (open) {
        railing(a, b, math.min(h, Line.railing));
      } else if (h > Line.doorTop) {
        blocks.add((a, b, Line.doorTop, h));
      }
      from = b;
    }
    if (last > from) blocks.add((from, last, 0, h));
    double away(double a, double b) =>
        eyeU < a ? a - eyeU : (eyeU > b ? eyeU - b : 0);
    blocks.sort((p, q) => away(q.$1, q.$2).compareTo(away(p.$1, p.$2)));

    for (final (u0, u1, y0, y1) in blocks) {
      end(u0, y0, math.min(y1, h), false, trim);
      end(u1, y0, math.min(y1, h), true, trim);
      for (final s in sides) {
        final a = math.max(u0, s.area == null ? u0 : s.from);
        final b = math.min(u1, s.area == null ? u1 : s.to);
        if (b <= a) continue;
        final room = s.area?.room;
        if (room == null) {
          // The outside of the building.
          quad(a, b, y0, y1, _c(0xE7C9AE), 0, .86);
          continue;
        }
        if (s.area != null && !seen.contains(s.area)) continue;
        final paper = dark
            ? _lampLit
                  ? _warm(_c(room.paper))
                  : Color.lerp(_c(room.paper), const Color(0xFF39405C), .5)!
            : Color.lerp(_c(room.paper), accent, .04)!;
        final panel = dark
            ? _lampLit
                  ? _warm(_c(room.panel))
                  : Color.lerp(_c(room.panel), const Color(0xFF4B5070), .5)!
            : _c(room.panel);
        if (y0 == 0) {
          quad(a, b, 0, math.min(y1, 1.1), panel, 0, .84);
          if (y1 > .2) quad(a, b, 0, .2, trim, .005, .9);
        }
        if (y1 > 1.1) {
          quad(a, b, math.max(y0, 1.1), y1, paper);
          if (y0 < 1.1) quad(a, b, 1.06, 1.18, trim, .005);
          if (y1 > 3) quad(a, b, y1 - .16, y1, trim, .005);
        }
        if (y0 == 0 && y1 > 3) {
          // Trim round the doorways at its ends.
          if (doors.any((d) => (d.$2 - a).abs() < .01)) {
            quad(a, a + .14, 0, Line.doorTop + .14, trim, .01);
          }
          if (doors.any((d) => (d.$1 - b).abs() < .01)) {
            quad(b - .14, b, 0, Line.doorTop + .14, trim, .01);
          }
        } else if (y0 > 0) {
          quad(a, b, y0, y0 + .14, trim, .01);
        }
      }
      cap(u0, u1, y1, trim);
    }

    if (h < 3.3) return;
    for (final g in l.gaps) {
      if (!g.window) continue;
      final a = g.at - g.width / 2, b = g.at + g.width / 2;
      if (sides.every((s) => s.area != null && !seen.contains(s.area))) {
        continue;
      }
      quad(a - .12, b + .12, 1.25, 3.05, trim, .012);
      final o = face + (high ? .02 : -.02);
      final top = _c(dark ? 0x16204A : 0x8FD0F5).toARGB32();
      final low = _c(dark ? 0x5A4A86 : 0xFFF4DD).toARGB32();
      batch.patch(
        [
          l.point(a, 1.4, o),
          l.point(b, 1.4, o),
          l.point(b, 2.92, o),
          l.point(a, 2.92, o),
        ],
        [low, low, top, top],
      );
      quad(g.at - .05, g.at + .05, 1.4, 2.92, trim, .03);
      quad(a, b, 2.2, 2.28, trim, .03);
      quad(a - .22, b + .22, 1.16, 1.27, trim, .06);
    }

    // Whatever hangs on this side.
    for (final s in sides) {
      final a = s.area;
      if (a == null || !seen.contains(a)) continue;
      final side = l.alongX
          ? (high ? Side.north : Side.south)
          : (high ? Side.west : Side.east);
      final was = batch.snow;
      batch.snow = snowOn(a);
      for (final p in a.hung[side] ?? const <Standing>[]) {
        SolidTree.visit(_hung(p), cam.eye, batch.still);
      }
      batch.snow = was;
    }
  }

  static final _trees = Expando<SolidTree>();
  static SolidTree? _hung(Standing s) => _trees[s] ??= SolidTree.build(s.faces);

  // ---- light and marks -----------------------------------------------------------

  static final _halos = <int, Paint>{};

  /// Warm light around the lamps of the room I am in.
  void _glow(Canvas canvas, SolidCamera cam) {
    final here = scene.areaAt(focus);
    var n = 0;
    for (final s in here.all) {
      Box? lamp;
      for (final b in s.model.boxes) {
        if (b.glow) lamp ??= b;
      }
      if (lamp == null || (s.pos - V3(focus.dx, 0, focus.dy)).length > 14) {
        continue;
      }
      if (s.model.wall &&
          V3(math.sin(s.angle), 0, math.cos(s.angle)).dot(cam.eye - s.pos) <
              1) {
        continue;
      }
      final p = s.world(
        V3((lamp.x0 + lamp.x1) / 2, (lamp.y0 + lamp.y1) / 2, lamp.z1),
      );
      final depth = cam.depthOf(p);
      if (depth < 1 || ++n > 10) continue;
      final r = cam.focal / depth * 1.6 * (1 + .05 * math.sin(time * 5 + p.x));
      final at = cam.project(p);
      final paint = _halos.putIfAbsent(
        lamp.color.toARGB32() ^ (dark ? 1 : 0),
        () => Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(
            colors: [
              lamp!.color.withValues(alpha: dark ? .26 : .09),
              lamp.color.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)),
      );
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..scale(r)
        ..drawCircle(Offset.zero, 1, paint)
        ..restore();
    }
  }

  void _arrow(Canvas canvas, SolidCamera cam, V3 p) {
    final q = p + V3(0, .12 * math.sin(time * 4), 0);
    if (cam.depthOf(q) < 1) return;
    final at = cam.project(q),
        s = (cam.focal / cam.depthOf(q) * .2).clamp(6, 20);
    final path = Path()
      ..moveTo(at.dx - s, at.dy - s * 1.2)
      ..lineTo(at.dx + s, at.dy - s * 1.2)
      ..lineTo(at.dx, at.dy)
      ..close();
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = const Color(0x55000000)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(path, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(WorldPainter old) => true;
}
