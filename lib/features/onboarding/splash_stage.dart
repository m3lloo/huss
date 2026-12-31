import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/graphics/solid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/avatar_config.dart';

/// The opening of HUSS, filmed: six shouts, six camera cuts.
///
/// It starts as a slit with two eyes in it. Every HUSS is a hard cut to another
/// camera, and the picture itself opens up with the volume: a slit, a window, a
/// taller window, the whole screen. After the widest shot the coloured wall
/// closes down to the HUSS tile, with the person's own character in it.
///
/// A pure function of its inputs: it can be drawn at any moment, in any order.
class SplashStage extends StatelessWidget {
  const SplashStage({
    super.key,
    required this.wall,
    required this.audio,
    required this.look,
    this.still = false,
  });

  /// Seconds since it opened.
  final double wall;

  /// Seconds into the sound, negative before it begins.
  final double audio;
  final AvatarConfig look;

  /// Reduced motion: only the finished end frame.
  final bool still;

  /// Where the six shouts are in the sound.
  static const hits = [0.176, 0.393, 0.578, 1.145, 1.361, 1.549];

  /// When the last shot starts to close into the logo, and how long it takes.
  static const closeAt = 2.26, closeFor = 0.46;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest;
      final safe = MediaQuery.paddingOf(context);
      final plan = _Plan(size, safe);
      final t = still ? 99.0 : audio;
      final whisper = t < hits.first;
      final line = _ease(t, 2.66, 0.34, Curves.easeOutQuint);
      return Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            label: 'HUSS',
            child: CustomPaint(
              painter: _Film(
                wall: still ? 0 : wall,
                audio: t,
                look: look,
                still: still,
                plan: plan,
                palette: AppPalette.current,
              ),
            ),
          ),
          if (whisper)
            Positioned.fromRect(
              rect: plan.hint,
              child: Align(
                alignment: Alignment.topLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topLeft,
                  child: Text(
                    plan.wide
                        ? 'psst... turn your volume up.'
                        : 'psst...\nturn your\nvolume up.',
                    semanticsLabel: 'psst... turn your volume up.',
                    style: displayStyle(
                      plan.hintSize,
                      weight: FontWeight.w600,
                      color: AppColors.text.withValues(
                        alpha: _ease(wall, 0.04, 0.12),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (line > 0)
            Positioned.fromRect(
              rect: plan.tagline,
              child: ClipRect(
                child: FractionalTranslation(
                  translation: Offset(0, 1 - line),
                  child: FittedBox(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Make some noise.',
                      maxLines: 1,
                      textScaler: TextScaler.noScaling,
                      style: displayStyle(
                        40,
                        weight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

double _ease(double t, double from, double length, [Curve c = Curves.linear]) =>
    c.transform(((t - from) / length).clamp(0.0, 1.0));

double _mix(double a, double b, double t) => a + (b - a) * t;

/// Where everything goes on a screen of this shape.
class _Plan {
  _Plan(this.size, this.safe) {
    final w = size.width, h = size.height;
    m = math.max(20.0, math.min(w, h) * 0.05);
    if (wide) {
      // The lockup on the left, the tile on the right.
      final tw = math.min(w * 0.4, h * 1.0);
      tile = Rect.fromLTRB(
        w - safe.right - m - tw,
        safe.top + h * 0.17,
        w - safe.right - m,
        h - safe.bottom - m,
      );
      final lw = tile.left - m * 1.6 - (safe.left + m);
      final th = lw * _taglineShape;
      tagline = Rect.fromLTWH(safe.left + m, tile.bottom - th, lw, th);
      wordmark = Rect.fromLTRB(
        tagline.left,
        tile.top,
        tagline.right,
        tagline.top - m * 0.3,
      );
    } else {
      final lw = w - m * 2;
      final th = lw * _taglineShape;
      tagline = Rect.fromLTWH(m, h - safe.bottom - m * 1.3 - th, lw, th);
      final wh = math.min(lw * 0.40, h * 0.2);
      wordmark = Rect.fromLTWH(m, tagline.top - m * 0.35 - wh, lw, wh);
      tile = Rect.fromLTRB(
        m,
        safe.top + h * 0.13,
        w - m,
        wordmark.top - m * 1.1,
      );
    }
    eyes = math.min(w / 1.02, h * (wide ? 0.66 : 0.45));
    eyeY = h * (wide ? 0.33 : 0.36);
    final under = eyeY + eyes * shhZoom * shhDown;
    hintSize = wide ? h * 0.1 : math.min(w * 0.115, h * 0.062);
    hint = Rect.fromLTRB(
      safe.left + m,
      under + m * (wide ? 0.5 : 1),
      w - m,
      h - safe.bottom - 8,
    );
  }

  /// For the secret the camera goes back a little and shows this much of the
  /// face below the eyes.
  static const shhZoom = .76;
  double get shhDown => wide ? .84 : 1.09;

  /// The tagline's height for its width, so both lines are equally wide.
  static const _taglineShape = 0.15;

  final Size size;
  final EdgeInsets safe;
  late final double m, eyes, eyeY, hintSize;
  late final Rect tile, wordmark, tagline, hint;

  bool get wide => size.width > size.height;

  /// A rectangle in parts of the screen: one for a standing, one for a lying one.
  Rect part(
    (double, double, double, double) tall,
    (double, double, double, double) flat,
  ) {
    final (l, t, r, b) = wide ? flat : tall;
    return Rect.fromLTRB(
      l * size.width,
      t * size.height,
      r * size.width,
      b * size.height,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _Plan && other.size == size && other.safe == safe;

  @override
  int get hashCode => Object.hash(size, safe);
}

/// How the character stands and where the camera is.
class _Pose {
  const _Pose({
    this.yaw = 0,
    this.pitch = 0,
    this.jump = 0,
    this.mouth = 0,
    this.arms = 0,
    this.left = 1,
    this.turn = 0,
    this.nod = 0,
    this.roll = 0,
    this.look = 0,
    this.blink = 0,
    this.shh = 0,
  });

  final double yaw, pitch, jump, mouth, arms, left;
  final double turn, nod, roll, look, blink, shh;
}

/// The character in one pose, seen by one camera, in model units around the
/// point the camera looks at.
class _Figure {
  _Figure(this.look, this.pose)
    : _painter = BlockyCharacterPainter(
        config: look,
        yaw: pose.yaw,
        pitch: pose.pitch,
        jump: pose.jump,
        mouth: pose.mouth,
        arms: pose.arms,
        leftArm: pose.left,
        turn: pose.turn,
        nod: pose.nod,
        roll: pose.roll,
        look: pose.look,
        blink: pose.blink,
        handRight: const V3(.1, 3.66, 1.2),
        grip: pose.shh,
        shadow: false,
      ),
      _span = math.max(6.9, _highest(look) + .55) {
    blocks = _painter.blocks();
  }

  /// The figure as it holds still in a shot, only for framing it: worked out
  /// once per person, since it is the same in every frame.
  factory _Figure.held(AvatarConfig look, _Pose pose) {
    final known = _held[pose];
    if (known != null && known.look == look) return known;
    return _held[pose] = _Figure(look, pose);
  }
  static final _held = <_Pose, _Figure>{};

  static const _eye = 16.0;

  final AvatarConfig look;
  final _Pose pose;
  final BlockyCharacterPainter _painter;
  final double _span;
  late final List<({String limb, double side, List<V3> at})> blocks;

  /// The top of the tallest thing they wear. Remembered for the one character
  /// this is about.
  static (AvatarConfig, double)? _tall;
  static double _highest(AvatarConfig look) {
    final known = _tall;
    if (known != null && known.$1 == look) return known.$2;
    var top = 0.0;
    for (final b in BlockyCharacterPainter(config: look).blocks()) {
      for (final p in b.at) {
        top = math.max(top, p.y);
      }
    }
    _tall = (look, top);
    return top;
  }

  double get _focus => -.6 + _span / 2;

  /// Turned to the camera but not tipped yet: where things stand on the floor.
  V3 _standing(V3 p) {
    final sy = math.sin(pose.yaw), cy = math.cos(pose.yaw);
    final y = p.y + pose.jump * .55;
    return V3(p.x * cy + p.z * sy, y, -p.x * sy + p.z * cy);
  }

  /// From there to the picture.
  Offset seen(V3 p) {
    final sp = math.sin(pose.pitch), cp = math.cos(pose.pitch);
    final y1 = p.y - _focus;
    final y = y1 * cp - p.z * sp, z = y1 * sp + p.z * cp;
    final f = _eye / math.max(.05, _eye - z);
    return Offset(p.x * f, -y * f);
  }

  Offset at(V3 p) => seen(_standing(p));

  /// What there is to see of them from height [from] up. Without the arms when
  /// it is about the head.
  Rect bounds(double from, {String? only}) {
    var l = double.infinity, t = double.infinity;
    var r = -double.infinity, b = -double.infinity;
    for (final q in blocks) {
      if (only != null && q.limb != only) continue;
      if (from >= 4 && q.limb == 'arm') continue;
      for (final p in q.at) {
        if (p.y < from) continue;
        final o = at(p);
        l = math.min(l, o.dx);
        r = math.max(r, o.dx);
        t = math.min(t, o.dy);
        b = math.max(b, o.dy);
      }
    }
    return Rect.fromLTRB(l, t, r, b);
  }

  Path _outline(Offset Function(V3) to, _Lens lens) {
    final path = Path();
    for (final q in blocks) {
      path.addPolygon(_hull([for (final p in q.at) lens.on(to(p))]), true);
    }
    return path;
  }

  /// Their shape as one flat piece.
  Path cutOut(_Lens lens) => _outline(at, lens);

  /// Their shadow on the floor, thrown to the back right.
  Path shadow(_Lens lens) => _outline((p) {
    final q = _standing(p);
    return seen(V3(q.x + q.y * .62, 0, q.z - q.y * .5));
  }, lens);

  void paint(Canvas canvas, _Lens lens) {
    final box = Size(4.6 * lens.scale, _span * lens.scale);
    canvas.save();
    canvas.translate(
      lens.origin.dx - box.width / 2,
      lens.origin.dy - box.height / 2,
    );
    _painter.paint(canvas, box);
    canvas.restore();
  }

  static List<Offset> _hull(List<Offset> pts) {
    pts.sort((a, b) {
      final d = a.dx.compareTo(b.dx);
      return d != 0 ? d : a.dy.compareTo(b.dy);
    });
    double cross(Offset o, Offset a, Offset b) =>
        (a.dx - o.dx) * (b.dy - o.dy) - (a.dy - o.dy) * (b.dx - o.dx);
    List<Offset> half(Iterable<Offset> way) {
      final out = <Offset>[];
      for (final p in way) {
        while (out.length > 1 && cross(out[out.length - 2], out.last, p) <= 0) {
          out.removeLast();
        }
        out.add(p);
      }
      return out..removeLast();
    }

    return [...half(pts), ...half(pts.reversed)];
  }
}

/// How model units land on the screen.
class _Lens {
  const _Lens(this.scale, this.origin);

  /// Shows [what] (model units) as large as it fits in [into].
  factory _Lens.fit(
    Rect what,
    Rect into, [
    Alignment align = Alignment.center,
  ]) {
    final s = math.min(into.width / what.width, into.height / what.height);
    final box = align.inscribe(Size(what.width * s, what.height * s), into);
    return _Lens(s, box.topLeft - what.topLeft * s);
  }

  final double scale;
  final Offset origin;

  Offset on(Offset p) => origin + p * scale;

  /// Closer by [k], with [c] staying where it is.
  _Lens zoom(double k, Offset c, [Offset shake = Offset.zero]) =>
      _Lens(scale * k, c + (origin - c) * k + shake);

  static _Lens mix(_Lens a, _Lens b, double t) => _Lens(
    math.exp(_mix(math.log(a.scale), math.log(b.scale), t)),
    Offset.lerp(a.origin, b.origin, t)!,
  );
}

/// The colours of one shot.
typedef _Set = ({Color wall, Color floor, Color shadow, Color rim, Color word});

class _Film extends CustomPainter {
  _Film({
    required this.wall,
    required this.audio,
    required this.look,
    required this.still,
    required this.plan,
    required this.palette,
  });

  final double wall, audio;
  final AvatarConfig look;
  final bool still;
  final _Plan plan;
  final AppPalette palette;

  Color get _accent => palette.accent;

  Color _dim(Color c, double k) => Color.lerp(c, Colors.black, k)!;

  /// The quiet studio and the loud one.
  _Set get _quiet {
    final p = palette;
    final base = Color.lerp(p.background, p.accent, 0.2)!;
    return (
      wall: base,
      floor: _dim(base, p.dark ? .3 : .12),
      shadow: _dim(base, p.dark ? .68 : .34),
      rim: p.text,
      word: p.text,
    );
  }

  _Set get _loud => (
    wall: _accent,
    floor: _dim(_accent, .14),
    shadow: _dim(_accent, .42),
    rim: AppColors.onAccent,
    word: AppColors.onAccent,
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = palette.background);
    var shot = -1;
    for (var i = 0; i < SplashStage.hits.length; i++) {
      if (audio >= SplashStage.hits[i]) shot = i;
    }
    if (shot < 0) {
      _whisper(canvas);
      return;
    }
    final d = audio - SplashStage.hits[shot];
    switch (shot) {
      case 0:
        _one(canvas, d);
      case 1:
        _two(canvas, d);
      case 2:
        _three(canvas, d);
      case 3:
        _four(canvas, d);
      case 4:
        _five(canvas, d);
      default:
        _last(canvas, d);
    }
  }

  // ---- tools ---------------------------------------------------------------

  /// 1 at the hit, gone soon after.
  static double _hit(double d, [double fade = .05]) => math.exp(-d / fade);

  static Offset _shake(double d, double by) => Offset(
    math.sin(d * 95) * by * _hit(d, .08),
    math.cos(d * 78) * by * .7 * _hit(d, .08),
  );

  /// Open at once, then slowly closing.
  static double _shout(double d, [double hold = .22]) =>
      (.55 + .45 * math.min(1, d / .02)) * math.exp(-math.pow(d / hold, 2));

  /// The studio and the character in it.
  void _scene(
    Canvas canvas,
    _Figure who,
    _Lens lens,
    _Set set, {
    double dutch = 0,
    Offset? around,
    bool ground = true,
  }) {
    final c = around ?? plan.size.center(Offset.zero);
    final far = plan.size.longestSide * 2;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(dutch);
    canvas.translate(-c.dx, -c.dy);
    canvas.drawRect(
      Rect.fromCenter(center: c, width: far * 2, height: far * 2),
      Paint()..color = set.wall,
    );
    if (ground) {
      final back = lens.on(who.seen(const V3(0, 0, -3.4))).dy;
      canvas.drawRect(
        Rect.fromLTRB(c.dx - far, back, c.dx + far, c.dy + far),
        Paint()..color = set.floor,
      );
      canvas.drawPath(who.shadow(lens), Paint()..color = set.shadow);
    }
    _cutOut(canvas, who, lens, set.rim);
    canvas.restore();
  }

  /// The character with a hard edge, so any clothes stand out on any wall.
  void _cutOut(Canvas canvas, _Figure who, _Lens lens, Color rim) {
    canvas.drawPath(
      who.cutOut(lens),
      Paint()
        ..color = rim
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = (lens.scale * .11).clamp(5.0, 16.0),
    );
    who.paint(canvas, lens);
  }

  static const _capHeight = 66.0;

  static TextPainter _letters(String text, Color color, double narrow) =>
      TextPainter(
        text: TextSpan(
          text: text,
          style: displayStyle(100, color: color).copyWith(
            fontVariations: [
              const FontVariation('wght', 800),
              FontVariation('wdth', narrow),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  /// [text] filling [into]: as wide as it is, and up to [tall] times as high as
  /// the letters were drawn, or [broad] times as wide.
  void _word(
    Canvas canvas,
    String text,
    Rect into,
    Color color, {
    double tall = 1,
    double broad = 1,
    double narrow = 100,
    Alignment align = Alignment.center,
    double pop = 1,
    bool upwards = false,
  }) {
    final tp = _letters(text, color, narrow);
    final w = tp.width + 2.5;
    final box = upwards
        ? Rect.fromCenter(
            center: into.center,
            width: into.height,
            height: into.width,
          )
        : into;
    var sx = box.width / w;
    final sy = math.min(box.height / _capHeight, sx * tall);
    sx = math.min(sx, sy * broad);
    canvas.save();
    if (upwards) {
      canvas.translate(into.center.dx, into.center.dy);
      canvas.rotate(-math.pi / 2);
      canvas.translate(-into.center.dx, -into.center.dy);
    }
    final at = align.inscribe(Size(w * sx, _capHeight * sy), box);
    final pin = align.withinRect(at);
    canvas.translate(pin.dx, pin.dy);
    canvas.scale(pop);
    canvas.translate(at.left - pin.dx, at.top - pin.dy);
    canvas.scale(sx, sy);
    final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    tp.paint(canvas, Offset(0, _capHeight - base));
    tp.dispose();
    canvas.restore();
  }

  /// The !!! as three marks, each louder than the one before.
  void _marks(Canvas canvas, Rect into, Color color, double pop) {
    final wide = into.width / 3.5, step = (into.width - wide) / 2;
    final paint = Paint()..color = color;
    for (var i = 0; i < 3; i++) {
      final cx = into.left + wide / 2 + step * i;
      final top = into.bottom - into.height * (.46 + .27 * i) * pop;
      final dot = into.bottom - wide;
      canvas.drawPath(
        Path()..addPolygon([
          Offset(cx - wide * .5, top),
          Offset(cx + wide * .5, top),
          Offset(cx + wide * .33, dot - wide * .32),
          Offset(cx - wide * .33, dot - wide * .32),
        ], true),
        paint,
      );
      canvas.drawCircle(Offset(cx, dot + wide / 2), wide * .5, paint);
    }
  }

  /// Letters arrive a little small and are there within two frames.
  static double _pop(double d) => 1 - .3 * _hit(d, .022);

  // ---- the shots -----------------------------------------------------------

  /// Two eyes in a slit, left, right, and then: psst.
  void _whisper(Canvas canvas) {
    final set = _quiet;
    final open = _ease(wall, 0, .24, Curves.easeOutExpo);
    final secret = _ease(wall, .56, .2, Curves.easeOutQuint);
    final left = _ease(wall, .1, .1, Curves.easeOut);
    final right = _ease(wall, .33, .1, Curves.easeInOut);
    final way = (-left + 2 * right) * (1 - secret);
    final s = plan.eyes;
    final who = _Figure(
      look,
      _Pose(
        turn: way * .3,
        look: way.clamp(-1, 1),
        shh: secret,
        pitch: -.03,
        roll: secret * -.05,
      ),
    );
    final eye = who.at(const V3(0, 4.71, .56));
    final lens = _Lens(
      s * _mix(1, _Plan.shhZoom, secret),
      Offset(plan.size.width / 2, plan.eyeY) -
          eye * s * _mix(1, _Plan.shhZoom, secret),
    );
    final slit = Rect.fromLTRB(
      0,
      plan.eyeY - s * _mix(.27, .3, secret) * open,
      plan.size.width,
      plan.eyeY + s * _mix(.22, _Plan.shhZoom * plan.shhDown, secret) * open,
    );
    canvas.save();
    canvas.clipRect(slit);
    canvas.drawRect(slit, Paint()..color = set.wall);
    who.paint(canvas, lens);
    if (secret > 0) _finger(canvas, who, lens, secret);
    canvas.restore();
  }

  /// A fist with one finger up, on the lips. The figure's own hand is one big
  /// block; this is the same block with fingers.
  void _finger(Canvas canvas, _Figure who, _Lens lens, double up) {
    final skin = look.skinColor;
    final front = Color.lerp(skin, Colors.white, .16)!;
    final low = _mix(2.9, 3.4, up), fist = low + .5;
    final tip = _mix(fist, 4.36, _ease(up, .35, .65));
    void bar(double l, double t, double r, double b, Color c) {
      Offset p(double x, double y) => lens.on(who.at(V3(x, y, 1.8)));
      canvas.drawPath(
        Path()..addPolygon([p(l, t), p(r, t), p(r, b), p(l, b)], true),
        Paint()..color = c,
      );
    }

    const l = -.085, r = .085, side = .56, deep = .045;
    // Shadows first, then the sides, then what faces us.
    bar(l + deep, tip - .06, r + deep * 2.4, fist, _dim(skin, .36));
    bar(l + deep, fist - .06, side + deep * 2.6, low, _dim(skin, .5));
    bar(l, tip, r + deep, fist, _dim(skin, .22));
    bar(l, fist, side + deep, low, _dim(skin, .22));
    bar(l, tip, r, low, front);
    bar(l, fist, side, low, front);
    for (final x in [r, r + .155, r + .31]) {
      bar(x - .012, fist - (x == r ? 0 : .02), x + .012, low, _dim(skin, .3));
    }
    bar(
      l + .04,
      tip - .035,
      r - .04,
      tip - .14,
      Color.lerp(skin, Colors.white, .55)!,
    );
  }

  /// The picture opens: a window of the screen, wider at the hit itself.
  Rect _window(double top, double bottom, double d) {
    final h = plan.size.height, k = _hit(d, .05) * .05;
    return Rect.fromLTRB(0, h * (top - k), plan.size.width, h * (bottom + k));
  }

  /// One: head and shoulders from the side, the word small in the corner.
  void _one(Canvas canvas, double d) {
    final set = _quiet;
    const hold = _Pose(yaw: -.62, pitch: .06);
    final lens = _Lens.fit(
      _Figure.held(look, hold).bounds(4.05),
      plan.part((.3, .3, .97, .66), (.52, .2, .9, .78)),
      Alignment.bottomRight,
    );
    canvas.save();
    canvas.clipRect(plan.wide ? _window(.08, .92, d) : _window(.17, .8, d));
    final who = _Figure(
      look,
      _Pose(
        yaw: hold.yaw,
        pitch: hold.pitch,
        mouth: _shout(d),
        nod: -.12 * _hit(d, .1),
        jump: .12 * _hit(d, .1),
      ),
    );
    _scene(
      canvas,
      who,
      lens.zoom(1 + .16 * _hit(d), plan.size.center(Offset.zero)),
      set,
      ground: false,
    );
    canvas.restore();
    _word(
      canvas,
      'HUSS',
      plan.part((.05, .195, .57, .33), (.06, .2, .4, .8)),
      set.word,
      align: Alignment.topLeft,
      pop: _pop(d),
    );
  }

  /// Two: the other side, tipped over.
  void _two(Canvas canvas, double d) {
    final set = _quiet;
    const hold = _Pose(yaw: .72, pitch: .34);
    final lens = _Lens.fit(
      _Figure.held(look, hold).bounds(2.2),
      plan.part((-.04, .29, .84, .92), (.04, .14, .5, .95)),
      Alignment.bottomLeft,
    );
    canvas.save();
    canvas.clipRect(plan.wide ? _window(.04, .96, d) : _window(.09, .91, d));
    final who = _Figure(
      look,
      _Pose(
        yaw: hold.yaw,
        pitch: hold.pitch,
        mouth: _shout(d),
        arms: .5 * _hit(d, .16),
        left: 0,
        jump: .3 * _hit(d, .1),
      ),
    );
    _scene(
      canvas,
      who,
      lens.zoom(1 + .18 * _hit(d), plan.size.center(Offset.zero)),
      set,
      dutch: -.16,
    );
    canvas.restore();
    _word(
      canvas,
      'HUSS',
      plan.part((.3, .125, .95, .27), (.5, .14, .95, .6)),
      set.word,
      align: Alignment.topRight,
      pop: _pop(d),
    );
  }

  /// Three: the whole screen, close and from below, and then a breath.
  void _three(Canvas canvas, double d) {
    final set = _loud;
    const hold = _Pose(yaw: -.3, pitch: -.3);
    final lens = _Lens.fit(
      _Figure.held(look, hold).bounds(4.05),
      plan.part((.03, .1, .97, .6), (.55, .1, .95, .8)),
      Alignment.bottomCenter,
    );
    final breath = _ease(d, .22, .34, Curves.easeInOut);
    final who = _Figure(
      look,
      _Pose(
        yaw: hold.yaw,
        pitch: hold.pitch,
        mouth: _shout(d, .3),
        nod: -.1 * _hit(d, .12) + .1 * breath,
      ),
    );
    _scene(
      canvas,
      who,
      lens.zoom(
        1 + .24 * _hit(d) + .05 * breath,
        Offset(plan.size.width * (plan.wide ? .75 : .5), plan.size.height * .6),
        _shake(d, 5),
      ),
      set,
      dutch: .05,
      ground: false,
    );
    final band = plan.part((0, .72, 1, 1), (0, 0, .5, 1));
    canvas.drawRect(band, Paint()..color = set.word);
    _word(
      canvas,
      'HUSS',
      plan.part((.05, .755, .95, .95), (.05, .14, .45, .86)),
      set.wall,
      tall: 1.6,
      narrow: 88,
      pop: _pop(d),
    );
  }

  /// Four: the side of the face, shouting up a tower of letters.
  void _four(Canvas canvas, double d) {
    final set = _quiet;
    const hold = _Pose(yaw: 1.25, pitch: .02, turn: -.42);
    // The back of the head may leave the picture; nothing touches the letters.
    final side = _Figure.held(look, hold);
    final head = side.bounds(4.05), body = side.bounds(1);
    final lens = _Lens.fit(
      Rect.fromLTRB(
        head.left,
        head.top,
        math.max(head.right, body.right),
        head.bottom,
      ),
      plan.part((-.16, .2, .47, .62), (.0, .14, .43, .7)),
      Alignment.bottomRight,
    );
    final who = _Figure(
      look,
      _Pose(
        yaw: hold.yaw,
        pitch: hold.pitch,
        mouth: _shout(d),
        turn: hold.turn,
        nod: -.16 * _hit(d, .12),
      ),
    );
    _scene(
      canvas,
      who,
      lens.zoom(
        1 + .2 * _hit(d),
        Offset(plan.size.width * .45, plan.size.height * .5),
        _shake(d, 6),
      ),
      set,
      ground: false,
    );
    _word(
      canvas,
      'HUSS',
      plan.part((.545, .05, .96, .95), (.48, .12, .96, .88)),
      _accent,
      tall: 1.7,
      broad: 1.45,
      upwards: !plan.wide,
      pop: _pop(d),
    );
  }

  /// Five: from the ceiling, with the word painted on the floor.
  void _five(Canvas canvas, double d) {
    final set = _quiet;
    const hold = _Pose(yaw: .26, pitch: .85, nod: -.6, arms: .94);
    final lens = _Lens.fit(
      _Figure.held(look, hold).bounds(-9),
      plan.part((.02, .06, .98, .6), (.02, .06, .46, .94)),
    );
    final who = _Figure(
      look,
      _Pose(
        yaw: hold.yaw,
        pitch: hold.pitch,
        nod: hold.nod,
        arms: .88 + .1 * _hit(d, .2),
        mouth: _shout(d, .3),
        jump: .8 * _hit(d, .09),
      ),
    );
    final view = lens.zoom(
      1 + .22 * _hit(d),
      plan.size.center(Offset.zero),
      _shake(d, 9),
    );
    _scene(canvas, who, view, set);
    _floorWord(
      canvas,
      'HUSS',
      who,
      plan.part((.04, .57, .96, .97), (.46, .1, .97, .95)),
      _accent,
      _pop(d),
    );
  }

  /// [text] lying on the floor the way the character faces.
  void _floorWord(
    Canvas canvas,
    String text,
    _Figure who,
    Rect into,
    Color color,
    double pop,
  ) {
    const deep = 3.3;
    final o = who.at(const V3(0, 0, 0));
    final u = who.at(const V3(1, 0, 0)) - o, v = who.at(const V3(0, 0, 1)) - o;
    final tp = _letters(text, color, 100);
    final w = tp.width + 2.5, h = _capHeight * deep;
    final corners = [Offset.zero, u * w, v * h, u * w + v * h];
    var box = Rect.fromPoints(corners.first, corners.last);
    for (final c in corners) {
      box = box.expandToInclude(Rect.fromPoints(c, c));
    }
    final s = math.min(into.width / box.width, into.height / box.height) * pop;
    final at = into.center - box.center * s;
    canvas.save();
    canvas.transform(
      (Matrix4.identity()
            ..setEntry(0, 0, u.dx * s)
            ..setEntry(1, 0, u.dy * s)
            ..setEntry(0, 1, v.dx * s * deep)
            ..setEntry(1, 1, v.dy * s * deep)
            ..setEntry(0, 3, at.dx)
            ..setEntry(1, 3, at.dy))
          .storage,
    );
    final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    tp.paint(canvas, Offset(0, _capHeight - base));
    tp.dispose();
    canvas.restore();
  }

  static const _hero = _Pose(yaw: -.24, pitch: -.13, arms: 1.08, jump: .35);
  static const _portrait = _Pose(yaw: -.3, pitch: .03);

  /// Six: the widest and the loudest. Then the wall closes into the logo.
  void _last(Canvas canvas, double d) {
    final t = audio - SplashStage.closeAt;
    final close = _ease(
      t,
      0,
      SplashStage.closeFor,
      Curves.easeInOutCubicEmphasized,
    );
    final after = t - SplashStage.closeFor;
    final set = _loud;
    final size = plan.size, tile = plan.tile;

    // Under the coloured wall the end card is already waiting.
    if (close > 0) {
      _word(
        canvas,
        'HUSS',
        plan.wordmark,
        palette.text,
        tall: plan.wide ? 2.2 : 1.35,
        align: Alignment.bottomLeft,
      );
    }

    final field = RRect.fromRectAndRadius(
      Rect.lerp((Offset.zero & size).inflate(2), tile, close)!,
      Radius.circular(close * tile.shortestSide * .2),
    );

    // The widest shot.
    final whole = _Lens.fit(
      _Figure.held(look, _hero).bounds(-9),
      plan.part((.03, .36, .71, .94), (.6, .15, .97, .93)),
      Alignment.bottomCenter,
    ).zoom(1 + .3 * _hit(d), size.center(Offset.zero), _shake(d, 13));
    // The portrait: the head where the face of the logo is.
    final rest = _Figure.held(look, _portrait);
    final only = rest.bounds(4.2, only: 'head');
    final reach = math.max(-only.left, only.right);
    final inner = (reach + .2).clamp(1.0, 1.36), outer = inner + .34;
    final k = math.min(tile.width / (2 * outer + .5), tile.height / 3.0);
    final head = rest.at(const V3(0, 4.62, 0));
    final sky = plan.safe.top + size.height * .025;
    final top = rest.bounds(4.05).top - head.dy;
    final headY = tile.top + tile.height * .43;
    final s = math.min(k, (headY - sky) / -top);
    final near = _Lens(s, Offset(tile.center.dx, headY) - head * s);
    final lens = _Lens.mix(whole, near, close);

    final live = still ? 0.0 : _ease(after, 0, .4);
    final hop = _hit(d, .16);
    final who = _Figure(
      look,
      _Pose(
        yaw: _mix(_hero.yaw, _portrait.yaw, close),
        pitch: _mix(_hero.pitch, _portrait.pitch, close),
        arms: (1.05 + .03 * hop + .03 * math.sin(d * 34)) * (1 - close),
        mouth: _shout(d, .75) * (1 - close),
        jump:
            math.max(hop, .25 * math.sin(d * 14).abs()) * (1 - close) +
            live * .02 * (1 + math.sin(after * 3)),
        blink: still ? 0 : blinkAt(math.max(0, after) + 3.1),
        roll: live * .03 * math.sin(after * 2),
      ),
    );

    canvas.save();
    canvas.clipRRect(field);
    canvas.drawRRect(field, Paint()..color = set.wall);
    final floor = lens.on(who.seen(const V3(0, 0, -3.4))).dy;
    canvas.drawRect(
      Rect.fromLTRB(0, floor, size.width, size.height * 3),
      Paint()..color = set.floor,
    );
    canvas.drawPath(who.shadow(lens), Paint()..color = set.shadow);
    final out = _ease(t, 0, .2, Curves.easeInCubic);
    if (out < 1) {
      final word = plan.part((.045, .055, .955, .345), (.04, .1, .44, .9));
      final marks = plan.part((.69, .375, .95, .94), (.455, .1, .6, .9));
      _word(
        canvas,
        'HUSS',
        word.shift(Offset(0, -size.height * .5 * out)),
        set.word,
        tall: 2.5,
        narrow: 92,
        pop: _pop(d),
      );
      _marks(
        canvas,
        marks.shift(Offset(size.width * .5 * out, 0)),
        set.word,
        _pop(d),
      );
    }
    canvas.restore();

    // The logo's sound arcs, and the character in front of them. A hat may
    // stick out of the tile at the top, but nothing hangs out below.
    canvas.save();
    canvas.clipPath(
      Path()
        ..addRRect(field)
        ..addRect(
          Rect.fromLTRB(0, 0, size.width, field.top + field.height * .5),
        ),
    );
    final mouth = Offset(tile.center.dx, headY);
    for (var i = 0; i < 2; i++) {
      final grow = still
          ? 1.0
          : _ease(after, -.08 + i * .1, .22, Curves.easeOutBack);
      if (grow <= 0) continue;
      final arc = Paint()
        ..color = set.word
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = k * .16;
      final r = k * (i == 0 ? inner : outer) * (.85 + .15 * grow);
      const half = 30 * math.pi / 180;
      const up = -10 * math.pi / 180;
      for (final right in [true, false]) {
        final mid = right ? up : math.pi - up;
        canvas.drawArc(
          Rect.fromCircle(center: mouth, radius: r),
          mid - half * grow,
          2 * half * grow,
          false,
          arc,
        );
      }
    }
    _cutOut(canvas, who, lens, set.rim);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Film old) =>
      old.wall != wall ||
      old.audio != audio ||
      old.look != look ||
      old.still != still ||
      old.plan != plan ||
      old.palette != palette;
}
