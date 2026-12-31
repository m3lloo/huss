import 'dart:math' as math;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../../domain/models/avatar_config.dart';
import '../graphics/solid.dart';
import '../theme/app_colors.dart';
import 'mood.dart';

part 'blocky_face.dart';
part 'photo_props.dart';

/// Which limb a block belongs to, so poses move the right ones.
enum _Limb { none, arm, leg, head }

/// One block of the character, in model units (the figure is about 5.4 tall,
/// feet at y = 0, facing +z).
class _Part {
  const _Part(this.x0, this.x1, this.y0, this.y1, this.z0, this.z1, this.color)
    : limb = _Limb.none,
      side = 1,
      head = false;

  const _Part._(
    this.x0,
    this.x1,
    this.y0,
    this.y1,
    this.z0,
    this.z1,
    this.color,
    this.limb,
    this.side,
    this.head,
  );

  final double x0, x1, y0, y1, z0, z1;
  final Color color;
  final _Limb limb;

  /// -1 for the left limb, 1 for the right.
  final double side;
  final bool head;

  _Part on(_Limb limb, double side) =>
      _Part._(x0, x1, y0, y1, z0, z1, color, limb, side, head);

  _Part asHead() => _Part._(x0, x1, y0, y1, z0, z1, color, limb, side, true);

  _Part tinted(Color c) => _Part._(x0, x1, y0, y1, z0, z1, c, limb, side, head);

  _Part between(double lo, double hi) => _Part._(
    x0,
    x1,
    math.max(y0, lo),
    math.min(y1, hi),
    z0,
    z1,
    color,
    limb,
    side,
    head,
  );
}

const _ink = Color(0xFF1B1F24);

Color _shade(Color c, double k) {
  if (k <= 1) {
    return Color.fromARGB(
      (c.a * 255).round(),
      (c.r * 255 * k).clamp(0, 255).round(),
      (c.g * 255 * k).clamp(0, 255).round(),
      (c.b * 255 * k).clamp(0, 255).round(),
    );
  }
  return Color.lerp(c, Colors.white, (k - 1).clamp(0, 1))!;
}

/// An original blocky HUSS character, drawn as real 3D: blocks are rotated in
/// 3D, perspective projected, lit from the top left and drawn as one solid (see
/// [SolidTree]). Style reference only: chunky blocks, big expressive faces.
/// No third-party avatar assets are used.
class BlockyCharacterPainter extends CustomPainter {
  BlockyCharacterPainter({
    this.jump = 0,
    this.mouth = 0,
    this.arms = 0,
    this.rings = const [],
    this.tilt = 0,
    this.config = AvatarConfig.defaults,
    this.yaw = -0.42,
    this.pitch = 0.1,
    this.crop = false,
    this.wide = false,
    this.shadow = true,
    this.swing = 0,
    this.armsForward = 0,
    this.sit = 0,
    this.footPop = 0,
    this.drop = 0,
    this.knee = 0,
    this.blink = 0,
    this.look = 0,
    this.leftArm = 1,
    this.rightArm = 1,
    this.bend = 0,
    this.wrap = 0,
    this.tuckLeft = 0,
    this.tuckRight = 0,
    this.holdLeft = 0,
    this.holdRight = 0,
    this.handLeft,
    this.handRight,
    this.grip = 0,
    this.spread = 0,
    this.roll = 0,
    this.nod = 0,
    this.turn = 0,
    this.still = false,
    this.mood,
    this.clock = 0,
  });

  /// What the face shows instead of the one it was given, if anything. [clock]
  /// moves its tears and trembling lips.
  final Mood? mood;
  final double clock;

  /// -1..1 walking stride: legs and arms swing against each other.
  final double swing;

  /// 0..1 how far both arms reach forward (for a hug).
  final double armsForward;

  /// 0..1 how far the legs are bent forward to sit.
  final double sit;

  /// 0..1 how far the shins hang down (sitting on a seat, not the floor).
  final double knee;

  /// 0..1 how closed the eyes are.
  final double blink;

  /// -1..1 where the eyes point, left to right.
  final double look;

  /// 0..1 how much each arm joins in with [arms] and [armsForward], for
  /// one-armed moves like a wave.
  final double leftArm, rightArm;

  /// Bending forward at the waist, radians.
  final double bend;

  /// 0..1 closes reaching arms around someone.
  final double wrap;

  /// 0..1 how far each arm is folded in front of the body, a hand on the lap,
  /// so somebody can sit right beside it.
  final double tuckLeft, tuckRight;

  /// Each hand holding something: 0 hangs free, 1 is up before the chest and 2
  /// at the mouth.
  final double holdLeft, holdRight;

  /// Where each palm goes, in the figure's own space before it bends, and how
  /// far it is on its way there (0..1). The elbow follows.
  final V3? handLeft, handRight;
  final double grip;

  /// How far the legs are apart, radians: for riding on somebody's back.
  final double spread;

  /// The head on its neck, radians: tipped sideways, nodded down, turned.
  final double roll, nod, turn;

  /// Drawn once and left alone (thumbnails), so nothing is kept for later.
  final bool still;

  /// 0..1 lifts one foot behind (the kiss pose).
  final double footPop;

  /// How far the whole body is lowered, in model units (sitting).
  final double drop;

  /// 0..1 how high the character hops.
  final double jump;

  /// 0..1 how wide the mouth is open (shouting HUSS).
  final double mouth;

  /// 0..1 how far the arms are thrown up.
  final double arms;

  /// Soundwave ring progress values (0..1). Values outside 0..1 are skipped.
  final List<double> rings;

  /// Small body tilt in radians.
  final double tilt;

  /// Which parts and colours to draw.
  final AvatarConfig config;

  /// Turn around the vertical axis, radians. 0 faces the viewer.
  final double yaw;
  final double pitch;

  /// Zoom on the head and shoulders (for avatars in lists).
  final bool crop;

  /// With [crop]: show the torso as well as the head.
  final bool wide;
  final bool shadow;

  static const _camera = 16.0;

  // ---- model -------------------------------------------------------------

  static void _add(
    List<_Part> p,
    double x0,
    double x1,
    double y0,
    double y1,
    double z0,
    double z1,
    Color c,
  ) => p.add(_Part(x0, x1, y0, y1, z0, z1, c));

  /// Draws one shoe and returns the height where the leg starts above it.
  static double _shoes(
    List<_Part> p,
    int style,
    double cx,
    double legW,
    double td,
    Color top,
    Color skin,
  ) {
    final sw = legW / 2 + 0.02;
    final zb = -td / 2 - 0.05, zf = td / 2 + 0.25;
    void b(double hw, double y0, double y1, double z0, double z1, Color c) =>
        _add(p, cx - hw, cx + hw, y0, y1, z0, z1, c);
    switch (style) {
      case 1: // boots
        b(sw, 0, 0.12, zb - 0.02, zf + 0.02, const Color(0xFF241812));
        b(sw, 0.12, 0.84, zb, zf, const Color(0xFF4A3426));
        return 0.84;
      case 2: // slides
        b(sw, 0, 0.1, zb - 0.02, zf + 0.02, _ink);
        b(sw, 0.1, 0.2, zb, zf, skin);
        b(sw, 0.2, 0.3, td / 2 + 0.01, zf, _ink);
        return 0.2;
      case 3: // hi-tops
        b(sw, 0, 0.1, zb - 0.02, zf + 0.02, const Color(0xFFE9E7E0));
        b(sw, 0.1, 0.68, zb, zf, top);
        b(sw, 0.1, 0.3, zf, zf + 0.06, Colors.white);
        return 0.68;
      case 4: // heels
        const red = Color(0xFFC2185B);
        b(sw * 0.7, 0, 0.2, zb, zb + 0.25, const Color(0xFF7A0F3B));
        b(sw, 0, 0.08, td / 2 - 0.3, zf, const Color(0xFF7A0F3B));
        b(sw, 0.08, 0.2, td / 2 - 0.2, zf, red);
        b(sw, 0.2, 0.38, zb, zf, red);
        return 0.38;
      case 5: // clogs
        b(sw, 0, 0.16, zb - 0.02, zf + 0.02, const Color(0xFF8B5A2B));
        b(sw, 0.16, 0.42, zb, zf, const Color(0xFFC98B5E));
        return 0.42;
      case 6: // roller skates
        for (final z in [zb + 0.05, zb + 0.4, zf - 0.55, zf - 0.2]) {
          b(sw * 0.8, 0, 0.12, z, z + 0.15, _ink);
        }
        b(sw, 0.12, 0.2, zb, zf, const Color(0xFF5A5F66));
        b(sw, 0.2, 0.7, zb, zf, Colors.white);
        b(sw, 0.7, 0.78, zb, zf, top);
        return 0.78;
      case 7: // polished dress shoes
        const black = Color(0xFF14161A);
        b(sw, 0, 0.12, zb - 0.02, zf + 0.04, black);
        b(sw, 0.12, 0.34, zb, zf - 0.25, black);
        b(sw, 0.12, 0.22, zf - 0.25, zf + 0.04, const Color(0xFF2A2D33));
        return 0.34;
      case 8: // tall riding boots
        b(sw, 0, 0.12, zb - 0.02, zf + 0.02, const Color(0xFF241812));
        b(sw, 0.12, 1.2, zb, zf, const Color(0xFF4A3426));
        b(sw + 0.03, 1.2, 1.36, zb - 0.03, zf + 0.03, const Color(0xFF2E2018));
        return 1.36;
      case 9: // bridal heels: ivory with a bow and a pearl
        const ivory = Color(0xFFF6F0E4);
        const gild = Color(0xFFD9B66A);
        b(sw * 0.6, 0, 0.22, zb, zb + 0.22, gild);
        b(sw, 0, 0.08, td / 2 - 0.3, zf, ivory);
        b(sw, 0.08, 0.2, td / 2 - 0.2, zf, ivory);
        b(sw, 0.2, 0.4, zb, zf, ivory);
        b(sw * 0.45, 0.28, 0.42, zf - 0.02, zf + 0.04, gild);
        return 0.4;
      case 10: // cowboy boots: pointed toe, stitched shaft, small heel
        const leather = Color(0xFF8A5530);
        const dk = Color(0xFF3F2312);
        const stitch = Color(0xFFE2C27A);
        b(sw, 0, 0.12, zb - 0.02, zf + 0.1, dk);
        b(sw, 0.12, 0.5, zb, zf + 0.1, leather);
        b(sw * 0.6, 0.12, 0.3, zf + 0.1, zf + 0.25, leather);
        b(sw, 0.5, 0.95, zb, td / 2 + 0.02, leather);
        b(
          sw + 0.02,
          0.95,
          1.05,
          zb - 0.02,
          td / 2 + 0.04,
          _shade(leather, 0.8),
        );
        b(sw * 0.3, 0.6, 0.9, td / 2 + 0.02, td / 2 + 0.05, stitch);
        return 1.05;
      case 11: // sparkle boots: knee-high silver glitter
        const silver = Color(0xFFC8CCD6);
        b(sw, 0, 0.12, zb - 0.02, zf + 0.02, _ink);
        b(sw, 0.12, 1.3, zb, zf, silver);
        for (final (y, w) in [(0.35, 0.3), (0.7, 0.2), (1.05, 0.3)]) {
          b(sw * w, y, y + 0.1, zf, zf + 0.04, Colors.white);
        }
        return 1.3;
      case 12: // platform sneakers
        b(sw, 0, 0.3, zb - 0.04, zf + 0.06, Colors.white);
        b(sw, 0.3, 0.62, zb, zf, top);
        b(sw, 0.3, 0.46, zf, zf + 0.06, const Color(0xFFF4F3EE));
        return 0.62;
      case 13: // mary janes with white socks
        const sock = Color(0xFFF4F1EA);
        b(sw, 0, 0.1, zb - 0.02, zf + 0.02, _ink);
        b(sw, 0.1, 0.3, zb, zf, _ink);
        b(sw, 0.3, 0.7, -td / 2, td / 2, sock);
        b(sw, 0.3, 0.34, zf - 0.45, zf - 0.25, _ink);
        b(0.07, 0.34, 0.4, zf - 0.4, zf - 0.3, const Color(0xFFE2B33C));
        return 0.7;
      case 14: // rain boots
        const yellow = Color(0xFFFFC53D);
        b(sw, 0, 0.1, zb - 0.02, zf + 0.02, _shade(yellow, 0.6));
        b(sw, 0.1, 0.4, zb, zf, yellow);
        b(sw, 0.4, 1.0, zb, td / 2 + 0.02, yellow);
        b(sw + 0.02, 1.0, 1.08, zb - 0.02, td / 2 + 0.04, _shade(yellow, 1.3));
        return 1.08;
      case 15: // bunny slippers
        const fluff = Color(0xFFF7F4F1);
        const pinkIn = Color(0xFFFF9DB5);
        b(sw + 0.03, 0, 0.3, zb - 0.03, zf + 0.1, fluff);
        for (final dx in [-0.2, 0.06]) {
          _add(
            p,
            cx + dx,
            cx + dx + 0.14,
            0.3,
            0.7,
            zf - 0.3,
            zf - 0.18,
            fluff,
          );
          _add(
            p,
            cx + dx + 0.03,
            cx + dx + 0.11,
            0.34,
            0.62,
            zf - 0.18,
            zf - 0.15,
            pinkIn,
          );
        }
        return 0.3;
      case 16: // combat boots
        const cream = Color(0xFFEDE6D6);
        b(sw + 0.02, 0, 0.18, zb - 0.04, zf + 0.04, const Color(0xFF2B2E33));
        b(sw, 0.18, 0.45, zb, zf, _ink);
        b(sw, 0.45, 0.9, zb, td / 2 + 0.02, _ink);
        b(0.09, 0.45, 0.9, td / 2 + 0.02, td / 2 + 0.05, cream);
        b(0.09, 0.18, 0.45, zf, zf + 0.03, cream);
        return 0.9;
      case 17: // ballet flats with ankle ribbons
        b(sw, 0, 0.06, zb, zf, const Color(0xFFF2E6DA));
        b(sw, 0.06, 0.2, zb, zf, top);
        b(sw, 0.2, 0.28, -td / 2, td / 2, _shade(top, 0.85));
        return 0.28;
      default: // sneakers
        b(sw, 0, 0.1, zb - 0.02, zf + 0.02, top);
        b(sw, 0.1, 0.4, zb, zf, const Color(0xFFF4F3EE));
        return 0.4;
    }
  }

  /// A bow tie at the collar, drawn through the body's own box helper.
  static void _bowTie(
    void Function(double, double, double, double, double, double, Color) box,
    double tf,
    int argb,
  ) {
    final c = Color(argb);
    final dk = _shade(c, 0.7);
    box(-0.3, -0.06, 3.68, 3.96, tf, tf + 0.07, c);
    box(0.06, 0.3, 3.68, 3.96, tf, tf + 0.07, c);
    box(-0.07, 0.07, 3.72, 3.92, tf, tf + 0.1, dk);
  }

  static double _armW(AvatarConfig c) => switch (c.body) {
    1 => 0.8,
    0 => 0.98,
    _ => 0.88,
  };

  static double _armX(AvatarConfig c) => switch (c.body) {
    1 => 1.75 / 2 + 0.8 / 2 + 0.02,
    0 => 2.1 / 2 + 0.98 / 2 + 0.02,
    _ => 1.9 / 2 + 0.88 / 2 + 0.02,
  };

  List<_Part> _buildStatic() {
    final cfg = config;
    final skin = cfg.skinColor;
    final hair = cfg.hairColorValue;
    final top = cfg.shirtColor;
    final bottomC = cfg.pantsColor;
    final fem = cfg.body == 1;
    final masc = cfg.body == 0;
    final tw = fem ? 1.75 : (masc ? 2.1 : 1.9);
    final td = fem ? 0.95 : 1.05;
    final armW = _armW(cfg);
    final legW = fem ? 0.86 : (masc ? 0.98 : 0.92);
    final legX = legW / 2 + 0.035;
    final legHw = legW / 2 + 0.02;
    final armX = _armX(cfg);
    const shoulderY = 3.95;
    const headY = 4.62;
    final tf = td / 2, tb = -td / 2;
    final parts = <_Part>[];
    final gown = cfg.top == 16 || cfg.top == 23;
    final sparkleGown = cfg.top == 23;
    final dress = cfg.top == 5 || gown;
    final scarf = cfg.wears(19) || cfg.wears(23) || cfg.wears(24);
    const navy = Color(0xFF263040);
    const cream = Color(0xFFF2F1EC);

    void box(
      double x0,
      double x1,
      double y0,
      double y1,
      double z0,
      double z1,
      Color c,
    ) => _add(parts, x0, x1, y0, y1, z0, z1, c);

    // ---- legs, shoes and bottoms ----
    for (final side in [-1.0, 1.0]) {
      final cx = side * legX;
      void leg(double hw, double y0, double y1, double d, Color c) =>
          box(cx - hw, cx + hw, y0, y1, -d / 2, d / 2, c);
      final st = _shoes(parts, cfg.shoes, cx, legW, td, top, skin);
      var skinTop = st;
      if (gown) {
        skinTop = st; // legs stay hidden under the skirt
      } else if (dress) {
        skinTop = 1.0;
      } else {
        switch (cfg.bottom) {
          case 1: // shorts
            skinTop = 1.0;
            leg(legHw, 1.0, 2.0, td + 0.04, bottomC);
          case 2 || 11 || 14: // skirts (flare added below)
            skinTop = 1.3;
          case 12: // fringe shorts: frayed hem
            skinTop = 0.8;
            leg(legHw, 1.0, 2.0, td + 0.04, bottomC);
            for (var k = 0; k < 4; k++) {
              final x0 = cx - legX + 0.03 + k * (legX * 2 - 0.06) / 4;
              box(
                x0,
                x0 + 0.17,
                0.8,
                1.0,
                -td / 2 - 0.02,
                td / 2 + 0.02,
                k.isEven ? _shade(bottomC, 0.85) : bottomC,
              );
            }
          case 13: // flare jeans
            final lo = side > 0 ? cx - legX : cx - legX - 0.12;
            final hi = side > 0 ? cx + legX + 0.12 : cx + legX;
            box(
              lo,
              hi,
              st,
              st + 0.5,
              -td / 2 - 0.1,
              td / 2 + 0.1,
              _shade(bottomC, 0.9),
            );
            leg(legHw, st + 0.5, 2.0, td, bottomC);
          case 15: // wide-leg trousers
            final lo = side > 0 ? cx - legX : cx - legX - 0.15;
            final hi = side > 0 ? cx + legX + 0.15 : cx + legX;
            box(lo, hi, st, 2.0, -td / 2 - 0.12, td / 2 + 0.12, bottomC);
            box(
              cx - 0.03,
              cx + 0.03,
              st,
              2.0,
              td / 2 + 0.12,
              td / 2 + 0.14,
              _shade(bottomC, 0.72),
            );
          case 16: // biker shorts: tight, with a side stripe
            skinTop = 1.0;
            leg(legW / 2 + 0.01, 1.0, 2.0, td * 0.97, _shade(bottomC, 0.92));
            box(
              cx + side * (legW / 2 + 0.01),
              cx + side * (legW / 2 + 0.035),
              1.0,
              2.0,
              -0.2,
              0.2,
              Colors.white,
            );
          case 3: // joggers
            leg(legHw, st, st + 0.14, td + 0.06, _shade(bottomC, 0.7));
            leg(legHw, st + 0.14, 2.0, td, bottomC);
          case 4: // cargo
            leg(legHw, st, st + 0.12, td + 0.04, _shade(bottomC, 0.75));
            leg(legHw, st + 0.12, 2.0, td, bottomC);
            box(
              cx - legW * 0.35,
              cx + legW * 0.35,
              1.1,
              1.5,
              tf,
              tf + 0.07,
              _shade(bottomC, 0.82),
            );
            box(
              cx - legW * 0.35,
              cx + legW * 0.35,
              1.5,
              1.62,
              tf,
              tf + 0.09,
              _shade(bottomC, 0.65),
            );
          case 5: // leggings
            leg(legW / 2 + 0.01, st, 2.0, td * 0.97, _shade(bottomC, 0.92));
          case 6: // tiered skirt
            skinTop = 1.3;
          case 7: // bermuda
            skinTop = 0.9;
            leg(legHw, 0.9, 1.0, td + 0.04, _shade(bottomC, 0.8));
            leg(legHw, 1.0, 2.0, td + 0.04, bottomC);
          case 8: // slacks with a crease
            leg(legHw, st, 2.0, td, bottomC);
            box(
              cx - 0.04,
              cx + 0.04,
              st,
              2.0,
              td / 2,
              td / 2 + 0.02,
              _shade(bottomC, 0.72),
            );
          case 9: // pleated skirt (flare added below)
            skinTop = 1.3;
          case 10: // tuxedo trousers: crease and a satin side stripe
            leg(legHw, st, 2.0, td, bottomC);
            box(
              cx - 0.04,
              cx + 0.04,
              st,
              2.0,
              td / 2,
              td / 2 + 0.02,
              _shade(bottomC, 1.9),
            );
            box(
              cx + side * legX,
              cx + side * (legX + 0.025),
              st,
              2.0,
              -td * 0.2,
              td * 0.2,
              const Color(0xFF3A3F46),
            );
          default: // jeans
            leg(legHw, st, 2.0, td, bottomC);
        }
      }
      if (skinTop > st) leg(legW / 2, st, skinTop, td * 0.95, skin);
    }
    for (var i = 0; i < parts.length; i++) {
      final q = parts[i];
      parts[i] = q.on(_Limb.leg, (q.x0 + q.x1) < 0 ? -1 : 1);
    }
    if (gown) {
      // A full ball-gown skirt in three tiers, lace hem and a short train.
      const goldTrim = Color(0xFFE8C45A);
      final lace = sparkleGown ? goldTrim : _shade(top, 0.9);
      for (final (y0, y1, extra) in [
        (1.3, 2.0, 0.55),
        (0.8, 1.3, 1.0),
        (0.28, 0.8, 1.45),
      ]) {
        final w = (tw + extra) / 2, d = (td + extra * 0.8) / 2;
        box(-w, w, y0, y1, -d, d, top);
        box(-w - 0.02, w + 0.02, y0, y0 + 0.07, -d - 0.02, d + 0.02, lace);
        if (sparkleGown) {
          final ym = (y0 + y1) / 2 + 0.04;
          for (var i = 0; i < 5; i++) {
            final x = -w * 0.8 + i * (w * 1.6 / 4);
            final c = i.isEven ? _shade(top, 1.6) : goldTrim;
            box(x - 0.06, x + 0.06, ym - 0.06, ym + 0.06, d, d + 0.03, c);
            box(x - 0.06, x + 0.06, ym - 0.06, ym + 0.06, -d - 0.03, -d, c);
          }
        }
      }
      final dw = (tw + 1.45) / 2, dd = (td + 1.16) / 2;
      box(-dw * 0.7, dw * 0.7, 0.28, 0.8, -dd - 0.7, -dd, top);
      box(-dw * 0.7, dw * 0.7, 0.28, 0.35, -dd - 0.7, -dd, lace);
    } else if (dress) {
      final w = (tw + 0.55) / 2, d = (td + 0.45) / 2;
      box(-w, w, 1.0, 2.0, -d, d, top);
    } else if (cfg.bottom == 2) {
      final w = (tw + 0.4) / 2, d = (td + 0.35) / 2;
      box(-w, w, 1.3, 2.0, -d, d, bottomC);
    } else if (cfg.bottom == 11) {
      // Glitter skirt: shiny hem band and scattered sequins.
      final w = (tw + 0.4) / 2, d = (td + 0.35) / 2;
      final glint = _shade(bottomC, 1.7);
      box(-w - 0.02, w + 0.02, 1.3, 1.4, -d - 0.02, d + 0.02, glint);
      box(-w, w, 1.4, 2.0, -d, d, bottomC);
      for (var r = 0; r < 2; r++) {
        for (var i = 0; i < 5; i++) {
          final x = -w * 0.8 + (i + (r.isEven ? 0.0 : 0.5)) * (w * 1.6 / 5);
          final y = 1.5 + r * 0.25;
          final c = (i + r).isEven ? glint : _shade(bottomC, 0.7);
          box(x - 0.06, x + 0.06, y, y + 0.12, d, d + 0.03, c);
          box(x - 0.06, x + 0.06, y, y + 0.12, -d - 0.03, -d, c);
        }
      }
    } else if (cfg.bottom == 14) {
      // Tutu: three frilly layers.
      for (final (y0, y1, extra, k) in [
        (1.72, 2.0, 0.3, 1.0),
        (1.5, 1.72, 0.55, 1.12),
        (1.3, 1.5, 0.8, 1.24),
      ]) {
        final w = (tw + extra) / 2, d = (td + extra * 0.85) / 2;
        box(-w, w, y0, y1, -d, d, _shade(bottomC, k));
      }
    } else if (cfg.bottom == 6) {
      var w = (tw + 0.3) / 2, d = (td + 0.25) / 2;
      box(-w, w, 1.65, 2.0, -d, d, bottomC);
      w = (tw + 0.6) / 2;
      d = (td + 0.5) / 2;
      box(-w, w, 1.3, 1.65, -d, d, _shade(bottomC, 0.88));
    } else if (cfg.bottom == 9) {
      final w = (tw + 0.5) / 2, d = (td + 0.4) / 2;
      final light = _shade(bottomC, 1.35);
      box(-w, w, 1.3, 2.02, -d, d, bottomC);
      for (var i = 0; i < 6; i++) {
        final x = -w + (i + 0.5) * (2 * w / 6);
        box(x - 0.03, x + 0.03, 1.3, 2.02, d, d + 0.025, light);
        box(x - 0.03, x + 0.03, 1.3, 2.02, -d - 0.025, -d, light);
      }
      box(-w, w, 1.55, 1.62, d, d + 0.025, light);
      box(-w, w, 1.82, 1.89, d, d + 0.025, light);
    }

    // ---- torso ----
    void torso(double y0, double y1, double w, Color c, {double dd = 0}) =>
        box(-w / 2, w / 2, y0, y1, tb - dd, tf + dd, c);
    void frame(double y0, double y1, double hw, double hd, double t, Color c) {
      box(-hw - t, hw + t, y0, y1, hd, hd + t, c);
      box(-hw - t, hw + t, y0, y1, -hd - t, -hd, c);
      box(hw, hw + t, y0, y1, -hd, hd, c);
      box(-hw - t, -hw, y0, y1, -hd, hd, c);
    }

    final lowW = fem ? tw - 0.22 : tw;
    switch (cfg.top) {
      case 3: // stripes: alternate bands
        for (var i = 0; i < 5; i++) {
          final y0 = 2.0 + i * 0.4;
          torso(y0, y0 + 0.4, tw, i.isEven ? top : cream);
        }
      case 7: // crop: bare belly
        torso(2.0, 3.0, lowW, skin);
        torso(3.0, 4.0, tw, top);
      case 10: // puffer: ridged bands
        for (var i = 0; i < 4; i++) {
          torso(
            2.0 + i * 0.5,
            2.5 + i * 0.5,
            tw,
            i.isEven ? top : _shade(top, 0.88),
            dd: i.isEven ? 0.0 : 0.05,
          );
        }
      default:
        if (fem) {
          torso(2.0, 3.0, lowW, top);
          torso(3.0, 4.0, tw, top);
        } else {
          torso(2.0, 4.0, tw, top);
        }
    }
    switch (cfg.top) {
      case 1: // hoodie: hood, pocket, strings
        if (!scarf) {
          box(
            -tw * 0.31,
            tw * 0.31,
            3.75,
            4.06,
            tb - 0.3,
            tb,
            _shade(top, 0.82),
          );
          for (final s in [-1.0, 1.0]) {
            box(
              s * 0.195 - 0.035,
              s * 0.195 + 0.035,
              3.35,
              3.95,
              tf,
              tf + 0.05,
              Colors.white,
            );
          }
        }
        box(-tw * 0.31, tw * 0.31, 2.3, 2.8, tf, tf + 0.06, _shade(top, 0.82));
      case 2: // jacket: panel, zip, lapels
        box(-tw * 0.15, tw * 0.15, 2.0, 4.0, tf, tf + 0.025, cream);
        box(-0.04, 0.04, 2.0, 4.0, tf + 0.025, tf + 0.075, _shade(top, 0.6));
        if (!scarf) {
          for (final s in [-1.0, 1.0]) {
            final x0 = s > 0 ? tw * 0.15 : -tw * 0.45;
            final x1 = s > 0 ? tw * 0.45 : -tw * 0.15;
            box(x0, x1, 3.55, 4.0, tf, tf + 0.06, _shade(top, 0.78));
          }
        }
      case 5: // dress belt
        frame(2.05, 2.19, tw / 2, td / 2, 0.035, _shade(top, 0.7));
      case 6: // overalls: bib and straps over a tee
        final strapTop = scarf ? 3.6 : 4.0;
        box(-tw * 0.31, tw * 0.31, 2.0, 3.3, tf, tf + 0.05, bottomC);
        box(
          -tw * 0.18,
          tw * 0.18,
          2.45,
          2.8,
          tf + 0.05,
          tf + 0.1,
          _shade(bottomC, 0.8),
        );
        for (final s in [-1.0, 1.0]) {
          final xc = s * tw * 0.22;
          box(xc - 0.1, xc + 0.1, 3.3, strapTop, tf, tf + 0.05, bottomC);
          box(xc - 0.1, xc + 0.1, 3.3, strapTop, tb - 0.05, tb, bottomC);
        }
        box(-tw * 0.31, tw * 0.31, 2.0, 3.3, tb - 0.05, tb, bottomC);
      case 8: // sweater: hem and collar bands
        frame(2.0, 2.2, tw / 2, td / 2, 0.04, _shade(top, 0.85));
        if (!scarf) frame(3.82, 4.0, tw / 2, td / 2, 0.05, _shade(top, 0.85));
      case 9: // sailor: collar flaps and a ribbon
        if (!scarf) {
          box(-tw * 0.4, tw * 0.4, 3.45, 4.0, tb - 0.045, tb, navy);
          for (final s in [-1.0, 1.0]) {
            final x0 = s > 0 ? 0.1 : -tw * 0.42;
            final x1 = s > 0 ? tw * 0.42 : -0.1;
            box(x0, x1, 3.5, 4.0, tf, tf + 0.045, navy);
          }
          const red = Color(0xFFE5484D);
          box(-0.12, 0.12, 3.45, 3.7, tf + 0.045, tf + 0.1, red);
          box(-0.13, -0.02, 3.0, 3.45, tf + 0.045, tf + 0.08, red);
          box(0.02, 0.13, 3.0, 3.45, tf + 0.045, tf + 0.08, red);
        }
      case 11: // overcoat: knee-length skirt, big lapels, buttons, collar
        {
          final w = tw / 2 + 0.05, d = td / 2 + 0.05;
          const hem = 0.95;
          final dk = _shade(top, 0.72);
          // The skirt wraps the legs without touching them (y reaches 2.02 so
          // it does not swing with the legs).
          box(-w, -0.03, hem, 2.02, d - 0.07, d, top);
          box(0.03, w, hem, 2.02, d - 0.07, d, top);
          box(-w, w, hem, 2.02, -d, -d + 0.07, top);
          box(w - 0.07, w, hem, 2.02, -d + 0.07, d - 0.07, top);
          box(-w, -w + 0.07, hem, 2.02, -d + 0.07, d - 0.07, top);
          box(-w, -0.03, hem, hem + 0.1, d - 0.07, d + 0.02, dk);
          box(0.03, w, hem, hem + 0.1, d - 0.07, d + 0.02, dk);
          box(-w, w, hem, hem + 0.1, -d - 0.02, -d + 0.07, dk);
          box(-0.03, 0.03, hem, 2.02, d - 0.07, d - 0.01, _shade(top, 0.45));
          if (!scarf) {
            for (final s in [-1.0, 1.0]) {
              final x0 = s > 0 ? 0.05 : -tw * 0.47;
              final x1 = s > 0 ? tw * 0.47 : -0.05;
              box(x0, x1, 3.25, 4.02, tf, tf + 0.07, dk);
            }
            box(-tw * 0.42, tw * 0.42, 3.9, 4.14, tb - 0.1, tb, dk);
          }
          for (final y in [2.35, 2.85]) {
            for (final s in [-1.0, 1.0]) {
              box(
                s * 0.3 - 0.05,
                s * 0.3 + 0.05,
                y,
                y + 0.1,
                tf + 0.07,
                tf + 0.12,
                _ink,
              );
            }
          }
        }
      case 12: // suit jacket: white shirt, tie, notch lapels
        {
          final dk = _shade(top, 0.7);
          box(-tw * 0.17, tw * 0.17, 2.0, 4.0, tf, tf + 0.03, Colors.white);
          for (final s in [-1.0, 1.0]) {
            final x0 = s > 0 ? tw * 0.17 : -tw * 0.45;
            final x1 = s > 0 ? tw * 0.45 : -tw * 0.17;
            box(x0, x1, 2.0, 4.0, tf, tf + 0.045, top);
            if (!scarf) {
              final l0 = s > 0 ? tw * 0.17 : -tw * 0.4;
              final l1 = s > 0 ? tw * 0.4 : -tw * 0.17;
              box(l0, l1, 3.1, 4.0, tf + 0.045, tf + 0.09, dk);
            }
          }
          if (!scarf) {
            const tie = Color(0xFF3A1F2B);
            box(-0.1, 0.1, 3.68, 3.9, tf + 0.03, tf + 0.08, tie);
            box(-0.075, 0.075, 2.55, 3.68, tf + 0.03, tf + 0.07, tie);
          }
          box(-tw / 2, tw / 2, 2.0, 2.3, tf, tf + 0.06, dk);
          box(-tw / 2, tw / 2, 2.0, 2.3, tb - 0.06, tb, dk);
        }
      case 13: // school blazer: white shirt, ribbon, badge
        {
          final dk = _shade(top, 0.78);
          const red = Color(0xFFD6453D);
          const gold = Color(0xFFE2B33C);
          box(-tw * 0.2, tw * 0.2, 2.0, 4.0, tf, tf + 0.03, Colors.white);
          for (final s in [-1.0, 1.0]) {
            final x0 = s > 0 ? tw * 0.2 : -tw * 0.46;
            final x1 = s > 0 ? tw * 0.46 : -tw * 0.2;
            box(x0, x1, 2.0, 4.0, tf, tf + 0.045, top);
            if (!scarf) {
              box(x0, x1, 3.45, 4.0, tf + 0.045, tf + 0.09, dk);
            }
          }
          if (!scarf) {
            box(-0.22, 0.22, 3.5, 3.78, tf + 0.03, tf + 0.1, red);
            box(-0.1, 0.1, 2.85, 3.5, tf + 0.03, tf + 0.08, red);
          }
          box(tw * 0.22, tw * 0.46, 3.0, 3.28, tf + 0.045, tf + 0.09, gold);
          box(-tw / 2, tw / 2, 2.0, 2.2, tf, tf + 0.05, dk);
        }
      case 15: // groom's tuxedo: white shirt, satin lapels, bow tie, tails
        {
          final satin = _shade(top, 2.2);
          box(-tw * 0.17, tw * 0.17, 2.0, 4.0, tf, tf + 0.03, Colors.white);
          for (final s in [-1.0, 1.0]) {
            final x0 = s > 0 ? tw * 0.17 : -tw * 0.45;
            final x1 = s > 0 ? tw * 0.45 : -tw * 0.17;
            box(x0, x1, 2.0, 4.0, tf, tf + 0.045, top);
            final l0 = s > 0 ? tw * 0.17 : -tw * 0.36;
            final l1 = s > 0 ? tw * 0.36 : -tw * 0.17;
            box(l0, l1, 2.7, 3.95, tf + 0.045, tf + 0.085, satin);
          }
          // cummerbund and studs
          box(
            -tw / 2,
            tw / 2,
            2.0,
            2.28,
            tf,
            tf + 0.07,
            const Color(0xFF8E1E3A),
          );
          for (final y in [2.55, 2.85, 3.15]) {
            box(-0.03, 0.03, y, y + 0.06, tf + 0.03, tf + 0.07, Colors.white);
          }
          // tails
          box(-tw / 2, -0.03, 1.1, 2.0, tb - 0.1, tb, top);
          box(0.03, tw / 2, 1.1, 2.0, tb - 0.1, tb, top);
          // pocket square and boutonniere
          box(
            -tw * 0.4,
            -tw * 0.22,
            3.2,
            3.38,
            tf + 0.045,
            tf + 0.1,
            Colors.white,
          );
          const rose = Color(0xFFFF5C84);
          box(tw * 0.24, tw * 0.38, 3.35, 3.55, tf + 0.085, tf + 0.16, rose);
          box(
            tw * 0.28,
            tw * 0.34,
            3.23,
            3.35,
            tf + 0.085,
            tf + 0.12,
            const Color(0xFF3E9B5E),
          );
          if (!scarf) _bowTie(box, tf, 0xFF14161A);
        }
      case 16: // wedding gown: bodice, sash, sweetheart neckline, bow
        {
          final lace = _shade(top, 0.88);
          const sash = Color(0xFFE7B8C8);
          box(-tw * 0.38, tw * 0.38, 3.55, 3.95, tf, tf + 0.04, skin);
          for (var i = 0; i < 5; i++) {
            final x = -tw * 0.34 + i * (tw * 0.68 / 4);
            box(x - 0.05, x + 0.05, 2.2, 3.55, tf, tf + 0.035, lace);
          }
          frame(2.0, 2.22, tw / 2, td / 2, 0.04, sash);
          box(-0.1, 0.1, 2.0, 2.22, tf + 0.04, tf + 0.1, _shade(sash, 0.85));
          box(-0.36, -0.08, 1.98, 2.3, tb - 0.1, tb, sash);
          box(0.08, 0.36, 1.98, 2.3, tb - 0.1, tb, sash);
        }
      case 17: // varsity jacket: ribbed hem and collar, snaps, patch, stripes
        {
          const rib = Color(0xFFF2F1EC);
          const gold = Color(0xFFE2B33C);
          box(-tw / 2, tw / 2, 2.0, 2.25, tb - 0.04, tf + 0.04, rib);
          box(-0.02, 0.02, 2.25, 3.95, tf, tf + 0.05, _shade(top, 0.7));
          for (final y in [2.5, 2.95, 3.4]) {
            box(-0.06, 0.06, y, y + 0.1, tf + 0.05, tf + 0.08, gold);
          }
          box(tw * 0.14, tw * 0.4, 3.1, 3.55, tf, tf + 0.07, rib);
          box(tw * 0.2, tw * 0.34, 3.2, 3.45, tf + 0.07, tf + 0.1, top);
          if (!scarf) {
            box(-tw * 0.4, tw * 0.4, 3.9, 4.08, tb - 0.04, tf + 0.04, rib);
          }
        }
      case 18: // cozy cardigan: open front over a tee, buttons, pockets
        {
          final dk = _shade(top, 0.8);
          const wood = Color(0xFF7A5230);
          box(-tw * 0.16, tw * 0.16, 2.0, 4.0, tf, tf + 0.03, cream);
          for (final s in [-1.0, 1.0]) {
            final x0 = s > 0 ? tw * 0.16 : -tw * 0.45;
            final x1 = s > 0 ? tw * 0.45 : -tw * 0.16;
            box(x0, x1, 2.0, 4.0, tf, tf + 0.05, top);
            final e0 = s > 0 ? tw * 0.16 : -tw * 0.16 - 0.07;
            final e1 = s > 0 ? tw * 0.16 + 0.07 : -tw * 0.16;
            box(e0, e1, 2.0, 4.0, tf + 0.05, tf + 0.08, dk);
          }
          for (final y in [2.4, 2.9, 3.4]) {
            box(
              tw * 0.26,
              tw * 0.26 + 0.1,
              y,
              y + 0.1,
              tf + 0.05,
              tf + 0.09,
              wood,
            );
          }
          box(-tw * 0.43, -tw * 0.22, 2.15, 2.55, tf + 0.05, tf + 0.09, dk);
          box(-tw / 2, tw / 2, 2.0, 2.18, tb - 0.04, tb, dk);
          box(tw / 2, tw / 2 + 0.04, 2.0, 2.18, tb, tf, dk);
          box(-tw / 2 - 0.04, -tw / 2, 2.0, 2.18, tb, tf, dk);
        }
      case 19: // sparkle bodysuit: sequin grid, gold trim
        {
          const gold = Color(0xFFE8C45A);
          frame(2.0, 2.14, tw / 2, td / 2, 0.035, gold);
          for (var r = 0; r < 4; r++) {
            for (var i = 0; i < 6; i++) {
              final x0 = -tw * 0.42 + i * (tw * 0.84 / 6);
              final c = (r + i).isEven ? _shade(top, 1.55) : _shade(top, 0.78);
              final y0 = 2.28 + r * 0.4;
              box(x0, x0 + tw * 0.84 / 6, y0, y0 + 0.2, tf, tf + 0.03, c);
              box(x0, x0 + tw * 0.84 / 6, y0, y0 + 0.2, tb - 0.03, tb, c);
            }
          }
        }
      case 20: // era jacket: sequin blazer, shoulder pads, gold buttons
        {
          final dk = _shade(top, 0.7);
          const gold = Color(0xFFE8C45A);
          box(-tw * 0.17, tw * 0.17, 2.0, 4.0, tf, tf + 0.03, _ink);
          for (final s in [-1.0, 1.0]) {
            for (var k = 0; k < 3; k++) {
              final a = tw * (0.17 + k * 0.093),
                  z = tw * (0.17 + (k + 1) * 0.093);
              final c = _shade(top, [1.3, 1.0, 0.85][k]);
              box(s > 0 ? a : -z, s > 0 ? z : -a, 2.0, 4.0, tf, tf + 0.045, c);
              box(s > 0 ? a : -z, s > 0 ? z : -a, 2.0, 4.0, tb - 0.045, tb, c);
            }
            if (!scarf) {
              final l0 = s > 0 ? tw * 0.17 : -tw * 0.4;
              final l1 = s > 0 ? tw * 0.4 : -tw * 0.17;
              box(l0, l1, 3.3, 4.0, tf + 0.045, tf + 0.09, dk);
            }
            final x0 = s > 0 ? tw / 2 : -tw / 2 - armW - 0.04;
            final x1 = s > 0 ? tw / 2 + armW + 0.04 : -tw / 2;
            box(x0, x1, 3.96, 4.1, -0.5, 0.5, top);
          }
          for (final y in [2.4, 2.8]) {
            box(
              tw * 0.3,
              tw * 0.3 + 0.1,
              y,
              y + 0.1,
              tf + 0.045,
              tf + 0.09,
              gold,
            );
          }
        }
      case 21: // bracelet tee: a row of letter beads across the chest
        {
          const beads = [
            Color(0xFFFF7EB6),
            Color(0xFFE8C45A),
            Color(0xFF6CCBFF),
            Colors.white,
            Color(0xFFB69CFF),
            Color(0xFF4FD08C),
            Color(0xFFFF8A65),
          ];
          for (var i = 0; i < 7; i++) {
            final x0 = -tw * 0.42 + i * (tw * 0.84 / 7);
            box(
              x0,
              x0 + tw * 0.84 / 7 - 0.02,
              3.2,
              3.5,
              tf,
              tf + 0.06,
              beads[i],
            );
          }
          for (var i = 0; i < 3; i++) {
            final x0 = -tw * 0.21 + i * (tw * 0.42 / 3);
            box(
              x0,
              x0 + tw * 0.42 / 3 - 0.02,
              2.8,
              3.05,
              tf,
              tf + 0.05,
              beads[(i * 2 + 1) % 7],
            );
          }
        }
      case 22: // fringe vest over a tee
        {
          final dk = _shade(top, 0.75);
          box(-tw * 0.3, tw * 0.3, 3.0, 4.0, tf, tf + 0.03, cream);
          for (final s in [-1.0, 1.0]) {
            final x0 = s > 0 ? tw * 0.3 : -tw * 0.5 - 0.02;
            final x1 = s > 0 ? tw * 0.5 + 0.02 : -tw * 0.3;
            box(x0, x1, 3.0, 4.0, tf, tf + 0.045, top);
            box(x0, x1, 3.0, 3.1, tf + 0.045, tf + 0.08, dk);
          }
          for (final s in [-1.0, 1.0]) {
            for (final x in [0.22, 0.5, 0.78]) {
              final cx = s * x;
              box(cx - 0.05, cx + 0.05, 1.62, 2.0, tf, tf + 0.05, dk);
              box(cx - 0.05, cx + 0.05, 1.62, 2.0, tb - 0.05, tb, dk);
            }
          }
          box(
            -0.07,
            0.07,
            3.35,
            3.5,
            tf + 0.045,
            tf + 0.09,
            const Color(0xFFE8C45A),
          );
        }
      case 23: // sequin gown: strapless sweetheart bodice, glittering columns
        {
          const gold = Color(0xFFE8C45A);
          box(-tw * 0.38, tw * 0.38, 3.55, 3.95, tf, tf + 0.04, skin);
          for (var i = 0; i < 6; i++) {
            final x = -tw * 0.35 + i * (tw * 0.7 / 5);
            final c = i.isEven ? _shade(top, 1.5) : _shade(top, 0.8);
            box(x - 0.06, x + 0.06, 2.2, 3.55, tf, tf + 0.035, c);
          }
          frame(2.0, 2.22, tw / 2, td / 2, 0.04, gold);
        }
      case 24: // flannel: plaid bands, collar and cuffs
        {
          final dk = _shade(top, 0.7);
          for (final y in [2.4, 2.95, 3.5]) {
            frame(y, y + 0.14, tw / 2, td / 2, 0.025, dk);
          }
          if (!scarf) {
            for (final s in [-1.0, 1.0]) {
              final x0 = s > 0 ? 0.02 : -tw * 0.38;
              final x1 = s > 0 ? tw * 0.38 : -0.02;
              box(x0, x1, 3.74, 4.0, tf, tf + 0.05, _shade(top, 0.82));
            }
            box(
              -tw * 0.4,
              tw * 0.4,
              3.74,
              4.0,
              tb - 0.05,
              tb,
              _shade(top, 0.82),
            );
          }
          box(-0.04, 0.04, 2.1, 2.35, tf, tf + 0.04, cream);
          box(-0.04, 0.04, 2.6, 2.9, tf, tf + 0.04, cream);
          box(-0.04, 0.04, 3.1, 3.4, tf, tf + 0.04, cream);
        }
      case 25: // polo: collar flaps, placket and buttons
        {
          if (!scarf) {
            for (final s in [-1.0, 1.0]) {
              final x0 = s > 0 ? 0.02 : -tw * 0.4;
              final x1 = s > 0 ? tw * 0.4 : -0.02;
              box(x0, x1, 3.72, 4.0, tf, tf + 0.05, cream);
            }
            box(-tw * 0.4, tw * 0.4, 3.72, 4.0, tb - 0.05, tb, cream);
          }
          box(-0.07, 0.07, 3.2, 3.72, tf, tf + 0.03, _shade(top, 0.8));
          for (final y in [3.28, 3.5]) {
            box(-0.03, 0.03, y, y + 0.07, tf + 0.03, tf + 0.06, cream);
          }
        }
      case 26: // ruffle blouse: frilly neckline and hem, bow
        {
          final fr = _shade(top, 1.25);
          if (!scarf) {
            box(-tw * 0.46, tw * 0.46, 3.65, 4.0, tf, tf + 0.08, fr);
            box(-tw * 0.46, tw * 0.46, 3.65, 4.0, tb - 0.08, tb, fr);
            box(-0.14, 0.14, 3.35, 3.65, tf + 0.0, tf + 0.1, _shade(top, 0.75));
          }
          frame(2.0, 2.22, tw / 2, td / 2, 0.06, fr);
        }
      case 27: // turtleneck: cable ribs and a folded collar
        {
          for (var i = 0; i < 5; i++) {
            final x = -tw * 0.36 + i * (tw * 0.72 / 4);
            box(
              x - 0.05,
              x + 0.05,
              2.15,
              3.7,
              tf,
              tf + 0.03,
              _shade(top, 0.86),
            );
          }
          frame(2.0, 2.14, tw / 2, td / 2, 0.04, _shade(top, 0.8));
          if (!scarf) frame(3.72, 4.02, tw / 2, td / 2, 0.06, _shade(top, 0.9));
        }
      case 28: // track jacket: zip, side stripes, chest logo
        {
          box(-tw * 0.15, tw * 0.15, 2.0, 4.0, tf, tf + 0.025, cream);
          box(-0.04, 0.04, 2.0, 4.0, tf + 0.025, tf + 0.075, _shade(top, 0.6));
          box(tw * 0.19, tw * 0.36, 3.2, 3.45, tf, tf + 0.04, Colors.white);
          for (final s in [-1.0, 1.0]) {
            final x0 = s > 0 ? tw / 2 : -tw / 2 - 0.03;
            final x1 = s > 0 ? tw / 2 + 0.03 : -tw / 2;
            box(x0, x1, 2.0, 4.0, -0.25, 0.25, Colors.white);
          }
          if (!scarf) {
            box(
              -tw * 0.35,
              tw * 0.35,
              3.9,
              4.1,
              tb - 0.04,
              tf + 0.04,
              _shade(top, 0.85),
            );
          }
        }
      case 29: // heart sweater: a big pink heart on the chest
        {
          const heart = Color(0xFFFF5C84);
          frame(2.0, 2.2, tw / 2, td / 2, 0.04, _shade(top, 0.85));
          if (!scarf) frame(3.82, 4.0, tw / 2, td / 2, 0.05, _shade(top, 0.85));
          for (final (x0, x1, y0, y1) in [
            (-0.4, -0.08, 3.4, 3.6),
            (0.08, 0.4, 3.4, 3.6),
            (-0.44, 0.44, 3.15, 3.4),
            (-0.3, 0.3, 2.95, 3.15),
            (-0.14, 0.14, 2.8, 2.95),
          ]) {
            box(x0, x1, y0, y1, tf, tf + 0.04, heart);
          }
        }
      case 30: // kimono: crossed collar, wide sash, a long wrap to the shins
        {
          final dk = _shade(top, 0.72), hi = _shade(top, 1.4);
          const sash = Color(0xFFE8C45A);
          final w = tw / 2 + 0.05, d = td / 2 + 0.05;
          const hem = 0.42;
          box(-w, 0.06, hem, 2.02, d - 0.07, d, top);
          box(0.06, w, hem, 2.02, d - 0.09, d - 0.02, dk);
          box(-w, w, hem, 2.02, -d, -d + 0.07, top);
          box(w - 0.07, w, hem, 2.02, -d + 0.07, d - 0.09, top);
          box(-w, -w + 0.07, hem, 2.02, -d + 0.07, d - 0.07, top);
          for (final (x, y) in [(-0.55, 0.7), (-0.3, 1.2), (-0.62, 1.6)]) {
            box(x, x + 0.16, y, y + 0.16, d, d + 0.03, hi);
          }
          frame(2.0, 2.62, tw / 2, td / 2, 0.06, sash);
          box(-0.14, 0.14, 2.2, 2.42, tf + 0.06, tf + 0.11, dk);
          box(-0.4, 0.4, 2.1, 2.75, tb - 0.24, tb - 0.06, dk);
          if (!scarf) {
            for (var i = 0; i < 5; i++) {
              final x = tw * 0.32 - i * 0.14, y0 = 3.72 - i * 0.24;
              box(x - 0.14, x, y0, y0 + 0.28, tf, tf + 0.05, cream);
              if (i < 3) {
                box(-x, -x + 0.14, y0, y0 + 0.28, tf, tf + 0.05, cream);
              }
            }
          }
          for (final (x, y) in [(0.42, 2.9), (-0.7, 3.0), (0.6, 3.4)]) {
            box(x, x + 0.16, y, y + 0.16, tf, tf + 0.03, hi);
          }
        }
      case 31: // happi coat: open front, bold collar, crest on the back
        {
          final dk = _shade(top, 0.6);
          box(-tw * 0.14, tw * 0.14, 2.0, 4.0, tf, tf + 0.025, cream);
          for (final s in [-1.0, 1.0]) {
            final x0 = s > 0 ? tw * 0.14 : -tw * 0.27;
            final x1 = s > 0 ? tw * 0.27 : -tw * 0.14;
            box(x0, x1, 2.0, 4.0, tf, tf + 0.06, dk);
            box(
              s > 0 ? x0 + 0.05 : x0 + 0.05,
              x1 - 0.05,
              2.9,
              3.5,
              tf + 0.06,
              tf + 0.08,
              Colors.white,
            );
          }
          frame(2.38, 2.56, tw / 2, td / 2, 0.05, Colors.white);
          frame(2.0, 2.14, tw / 2, td / 2, 0.04, Colors.white);
          box(-0.45, 0.45, 2.8, 3.7, tb - 0.04, tb, Colors.white);
          box(-0.28, 0.28, 2.97, 3.53, tb - 0.07, tb - 0.04, dk);
        }
      case 32 || 33: // half a heart each: side by side they make a whole one
        {
          final s = cfg.top == 32 ? 1.0 : -1.0;
          const heart = Color(0xFFFF4F7B);
          final edge = tw / 2;
          for (final (len, y0, y1) in [
            (0.5, 3.35, 3.55),
            (0.72, 3.1, 3.35),
            (0.72, 2.9, 3.1),
            (0.52, 2.72, 2.9),
            (0.32, 2.56, 2.72),
            (0.14, 2.42, 2.56),
          ]) {
            // The left half sits against the wearer's own left edge, so the
            // two meet when they stand shoulder to shoulder.
            box(
              s > 0 ? edge - len : -edge,
              s > 0 ? edge : -edge + len,
              y0,
              y1,
              tf,
              tf + 0.045,
              heart,
            );
          }
          if (!scarf) {
            box(
              -tw * 0.31,
              tw * 0.31,
              3.75,
              4.06,
              tb - 0.3,
              tb,
              _shade(top, 0.82),
            );
          }
          frame(2.0, 2.2, tw / 2, td / 2, 0.04, _shade(top, 0.85));
        }
      case 34: // pajamas: piping, buttons, pocket and little stars
        {
          final hi = _shade(top, 1.35);
          box(-0.04, 0.04, 2.0, 3.7, tf, tf + 0.03, Colors.white);
          for (final y in [2.3, 2.75, 3.2]) {
            box(0.07, 0.16, y, y + 0.09, tf, tf + 0.05, Colors.white);
          }
          if (!scarf) {
            for (final s in [-1.0, 1.0]) {
              final x0 = s > 0 ? 0.04 : -tw * 0.4;
              final x1 = s > 0 ? tw * 0.4 : -0.04;
              box(x0, x1, 3.7, 4.0, tf, tf + 0.05, hi);
            }
          }
          box(tw * 0.18, tw * 0.4, 3.0, 3.35, tf, tf + 0.04, hi);
          for (final (x, y) in [(-0.6, 2.4), (-0.35, 3.1), (0.45, 2.45)]) {
            box(x, x + 0.13, y, y + 0.13, tf, tf + 0.025, Colors.white);
            box(x, x + 0.13, y, y + 0.13, tb - 0.025, tb, Colors.white);
          }
          frame(2.0, 2.1, tw / 2, td / 2, 0.03, Colors.white);
        }
      case 35 || 36: // jerseys with a big number, front and back
        {
          const px = 0.17;
          final rows = cfg.top == 35
              ? const ['010', '110', '010', '010', '111']
              : const ['111', '001', '111', '100', '111'];
          for (var r = 0; r < 5; r++) {
            for (var i = 0; i < 3; i++) {
              if (rows[r][i] != '1') continue;
              final x = -1.5 * px + i * px, y = 3.35 - r * px;
              box(x, x + px, y, y + px, tf, tf + 0.04, Colors.white);
              box(-x - px, -x, y, y + px, tb - 0.04, tb, Colors.white);
            }
          }
          for (final s in [-1.0, 1.0]) {
            final x0 = s > 0 ? tw / 2 : -tw / 2 - 0.03;
            final x1 = s > 0 ? tw / 2 + 0.03 : -tw / 2;
            box(x0, x1, 2.0, 4.0, -0.2, 0.2, Colors.white);
          }
          frame(2.0, 2.12, tw / 2, td / 2, 0.035, Colors.white);
        }
      case 37: // bear onesie: soft tummy, zip, tail, and a hood with ears
        {
          final belly = _shade(top, 1.35), dk = _shade(top, 0.75);
          box(-tw * 0.3, tw * 0.3, 2.1, 3.4, tf, tf + 0.05, belly);
          box(-0.03, 0.03, 3.4, 4.0, tf, tf + 0.04, dk);
          box(-0.17, 0.17, 2.05, 2.4, tb - 0.24, tb, belly);
          if (!scarf) frame(3.8, 4.06, tw / 2, td / 2, 0.08, dk);
        }
      case 14: // armour: plate over cloth, pauldrons, belt, tassets
        {
          const steel = Color(0xFF59616B);
          const steelHi = Color(0xFF7D8896);
          const gold = Color(0xFFD9A93A);
          const leather = Color(0xFF3A2A20);
          box(-tw * 0.43, tw * 0.43, 2.45, 3.95, tf, tf + 0.14, steel);
          box(-0.06, 0.06, 2.45, 3.95, tf + 0.14, tf + 0.18, steelHi);
          for (final s in [-1.0, 1.0]) {
            for (final y in [2.7, 3.2, 3.7]) {
              box(
                s * 0.35 - 0.05,
                s * 0.35 + 0.05,
                y,
                y + 0.1,
                tf + 0.14,
                tf + 0.19,
                gold,
              );
            }
          }
          box(-tw * 0.43, tw * 0.43, 2.45, 3.95, tb - 0.12, tb, steel);
          frame(2.0, 2.2, tw / 2, td / 2, 0.06, leather);
          box(-0.16, 0.16, 2.0, 2.2, tf + 0.06, tf + 0.1, gold);
          for (final s in [-1.0, 1.0]) {
            final x0 = s > 0 ? tw / 2 - 0.12 : -tw / 2 - armW - 0.14;
            final x1 = s > 0 ? tw / 2 + armW + 0.14 : -tw / 2 + 0.12;
            box(x0, x1, 3.97, 4.22, -0.6, 0.6, steel);
          }
          box(-tw * 0.43, tw * 0.43, 1.2, 2.02, tf + 0.0, tf + 0.1, steel);
          box(-tw * 0.43, tw * 0.43, 1.2, 2.02, tb - 0.1, tb, steel);
          box(-tw * 0.43, tw * 0.43, 1.2, 1.3, tf + 0.1, tf + 0.14, gold);
        }
    }

    // ---- scarf (worn instead of any neck detail) ----
    if (cfg.wears(19)) {
      const red = Color(0xFFD9534F);
      box(-tw / 2, tw / 2, 3.6, 4.06, tf, tf + 0.07, red);
      box(-tw / 2, tw / 2, 3.6, 4.06, tb - 0.07, tb, red);
      box(tw / 2, tw / 2 + 0.05, 3.95, 4.06, tb, tf, red);
      box(-tw / 2 - 0.05, -tw / 2, 3.95, 4.06, tb, tf, red);
      box(0.12, 0.42, 2.85, 3.6, tf + 0.07, tf + 0.13, _shade(red, 0.85));
    }

    if (cfg.wears(28) && cfg.top != 15) {
      _bowTie(box, tf, 0xFFC62F4B);
    }

    // ---- necklaces (hang a little off the chest so no top detail hides them) ----
    final nz = tf + 0.14;
    if (cfg.wears(33)) {
      const gold = Color(0xFFE8C45A);
      const heart = Color(0xFFFF4F7B);
      box(-0.36, 0.36, 3.9, 3.96, nz, nz + 0.03, gold);
      box(-0.24, 0.24, 3.78, 3.84, nz, nz + 0.03, gold);
      box(-0.12, 0.12, 3.66, 3.72, nz, nz + 0.03, gold);
      box(-0.12, -0.02, 3.5, 3.62, nz, nz + 0.05, heart);
      box(0.02, 0.12, 3.5, 3.62, nz, nz + 0.05, heart);
      box(-0.12, 0.12, 3.42, 3.5, nz, nz + 0.05, heart);
      box(-0.06, 0.06, 3.36, 3.42, nz, nz + 0.05, heart);
    }
    if (cfg.wears(38)) {
      const pearl = Color(0xFFF7F3EA);
      for (var i = 0; i < 7; i++) {
        final x = -0.36 + i * 0.12;
        final u = (x / 0.36).abs();
        final y = 3.62 + 0.3 * u * u;
        box(x - 0.06, x + 0.06, y, y + 0.12, nz, nz + 0.07, pearl);
      }
    }

    // ---- arms ----
    final sleeves = switch (cfg.top) {
      0 || 6 || 7 => [(0.85, top)],
      3 => [(0.4, top), (0.45, cream)],
      1 || 2 => [(1.65, top)],
      11 => [(1.5, top), (0.2, _shade(top, 0.7))],
      12 => [(1.55, top), (0.14, Colors.white)],
      13 => [(1.65, top)],
      14 => [(1.0, top), (0.65, const Color(0xFF59616B))],
      15 => [(1.55, top), (0.14, Colors.white)],
      16 || 23 => [(0.3, top)],
      18 => [(1.6, top), (0.2, _shade(top, 0.8))],
      19 => [(0.25, _shade(top, 1.3))],
      20 => [
        (0.5, top),
        (0.5, _shade(top, 1.25)),
        (0.55, top),
        (0.14, const Color(0xFFE8C45A)),
      ],
      21 => [(0.85, top)],
      22 => [(0.85, cream)],
      24 => [(1.55, top), (0.1, _shade(top, 0.7))],
      25 => [(0.75, top), (0.1, cream)],
      26 => [(1.3, top), (0.3, _shade(top, 1.25)), (0.14, top)],
      27 => [(1.7, top), (0.2, _shade(top, 0.85))],
      28 => [
        (1.0, top),
        (0.12, Colors.white),
        (0.12, top),
        (0.12, Colors.white),
        (0.3, top),
      ],
      29 => [(1.49, top), (0.16, _shade(top, 0.85))],
      17 => [(1.5, cream), (0.2, top)],
      30 => [(0.9, top), (0.5, _shade(top, 0.92)), (0.12, cream)],
      31 => [(1.05, top), (0.12, Colors.white)],
      32 || 33 || 37 => [(1.65, top), (0.12, _shade(top, 0.82))],
      34 => [(1.5, top), (0.1, Colors.white)],
      35 || 36 => [(0.75, top), (0.12, Colors.white)],
      8 => [(1.49, top), (0.16, _shade(top, 0.85))],
      9 => [(0.73, top), (0.12, navy)],
      10 => [(0.55, top), (0.55, _shade(top, 0.88)), (0.55, top)],
      _ => <(double, Color)>[],
    };
    const armLen = 1.95;
    for (final side in [-1.0, 1.0]) {
      var y = shoulderY;
      void seg(double len, double hw, double hd, Color c) {
        parts.add(
          _Part(
            side * armX - hw,
            side * armX + hw,
            y - len,
            y,
            -hd,
            hd,
            c,
          ).on(_Limb.arm, side),
        );
        y -= len;
      }

      for (final (len, c) in sleeves) {
        seg(len, armW / 2 + 0.02, armW / 2 + 0.02, c);
      }
      if (cfg.wears(31)) {
        // Friendship bracelets: three beaded bands near the wrist.
        seg(armLen - (shoulderY - y) - 0.5, armW / 2, armW / 2, skin);
        const beads = [Color(0xFFFF7EB6), Color(0xFFE8C45A), Color(0xFF6CCBFF)];
        for (final c in beads) {
          seg(0.1, armW / 2 + 0.035, armW / 2 + 0.035, c);
        }
        seg(0.2, armW / 2, armW / 2, skin);
      } else {
        seg(armLen - (shoulderY - y), armW / 2, armW / 2, skin);
      }
    }

    // ---- head, hair, accessories ----
    parts.add(
      const _Part(
        -0.57,
        0.57,
        headY - 0.56,
        headY + 0.56,
        -0.56,
        0.56,
        _ink,
      ).tinted(skin).asHead().on(_Limb.head, 1),
    );
    if (cfg.top == 37) {
      // The onesie's hood: down the back of the head, with round ears.
      final belly = _shade(top, 1.35);
      for (final q in [
        _Part(-0.66, 0.66, headY - 0.5, headY + 0.72, -0.78, -0.62, top),
        for (final s in [-1.0, 1.0]) ...[
          _Part(
            s * 0.46 - 0.2,
            s * 0.46 + 0.2,
            headY + 0.72,
            headY + 1.04,
            -0.72,
            -0.5,
            top,
          ),
          _Part(
            s * 0.46 - 0.11,
            s * 0.46 + 0.11,
            headY + 0.78,
            headY + 0.96,
            -0.5,
            -0.46,
            belly,
          ),
        ],
      ]) {
        parts.add(q.on(_Limb.head, 1));
      }
    }
    final full = _hair(headY, hair, tf);
    var hatLine = 0.0;
    _hatLine.forEach((hat, line) {
      if (cfg.wears(hat)) hatLine = line;
    });
    _propLine.forEach((hat, line) {
      if (cfg.has(hat)) hatLine = line;
    });
    final hairParts = hatLine > 0 ? _underHat(full, headY, hatLine) : full;
    for (final q in hairParts) {
      parts.add(q.on(_Limb.head, 1));
    }
    for (var a = 1; a < AvatarConfig.accessoryCount; a++) {
      if (cfg.wears(a)) {
        for (final q in _accessory(a, headY, top, hair, hairParts)) {
          parts.add(q.y1 > 4.2 ? q.on(_Limb.head, 1) : q);
        }
      }
    }

    if (cfg.props != 0) {
      for (final p in PhotoProp.values) {
        if (!cfg.has(p)) continue;
        final onHead = p.place.index <= PropPlace.face.index;
        for (final q in _propParts(
          p,
          headY,
          hairParts,
          tw / 2,
          tf,
          tb,
          parts
              .where((q) => q.limb == _Limb.head)
              .fold(0, (t, q) => math.max(t, q.y1)),
        )) {
          parts.add(
            onHead || p.place == PropPlace.above ? q.on(_Limb.head, 1) : q,
          );
        }
      }
    }

    // ---- chunky mufflers ----
    if (cfg.wears(23) || cfg.wears(24)) {
      final plaid = cfg.wears(24);
      const red = Color(0xFFC62B34);
      const dk = Color(0xFF1E1E24);
      Color seg(int i) =>
          plaid ? (i.isEven ? red : dk) : (i.isEven ? red : _shade(red, 0.84));
      final w = tw / 2;
      for (var i = 0; i < 4; i++) {
        final x0 = -w + i * (2 * w / 4);
        box(x0, x0 + 2 * w / 4, 3.45, 3.85, tf, tf + 0.16, seg(i));
      }
      for (var i = 0; i < 3; i++) {
        final x0 = -0.7 + i * (1.4 / 3);
        box(x0, x0 + 1.4 / 3, 3.85, 4.14, tf, tf + 0.22, seg(i + 1));
      }
      for (var i = 0; i < 4; i++) {
        final x0 = -w + i * (2 * w / 4);
        box(x0, x0 + 2 * w / 4, 3.6, 4.1, tb - 0.16, tb, seg(i));
      }
      box(w, w + 0.14, 3.95, 4.12, tb, tf, seg(1));
      box(-w - 0.14, -w, 3.95, 4.12, tb, tf, seg(1));
      // The long tail, with a fringe.
      for (var i = 0; i < 3; i++) {
        final y0 = 2.3 + i * (1.15 / 3);
        box(0.08, 0.55, y0, y0 + 1.15 / 3, tf, tf + 0.14, seg(i));
      }
      for (var i = 0; i < 3; i++) {
        final x0 = 0.1 + i * 0.15;
        box(x0, x0 + 0.1, 2.1, 2.3, tf, tf + 0.1, _shade(red, 0.7));
      }
    }

    // ---- sword through the chest: grip in front, blade tip out the back ----
    if (cfg.wears(26)) {
      const steel = Color(0xFFC9D6E3);
      const glow = Color(0xFF7FD3FF);
      const gold = Color(0xFFE0B040);
      const grip = Color(0xFF3B2A20);
      const sx = -0.3, cy = 3.0;
      box(sx - 0.1, sx, cy - 0.12, cy + 0.12, tb - 1.1, tb, steel);
      box(sx, sx + 0.1, cy - 0.12, cy + 0.12, tb - 1.1, tb, glow);
      box(sx - 0.1, sx + 0.1, cy - 0.12, cy + 0.12, tf, tf + 0.2, steel);
      box(
        sx - 0.45,
        sx + 0.45,
        cy - 0.07,
        cy + 0.07,
        tf + 0.2,
        tf + 0.34,
        gold,
      );
      box(
        sx - 0.08,
        sx + 0.08,
        cy - 0.08,
        cy + 0.08,
        tf + 0.34,
        tf + 0.95,
        grip,
      );
      box(
        sx - 0.15,
        sx + 0.15,
        cy - 0.15,
        cy + 0.15,
        tf + 0.95,
        tf + 1.12,
        gold,
      );
    }

    // ---- things worn on the back ----
    final backItem = cfg.wears(20)
        ? 20
        : (cfg.wears(21) ? 21 : (cfg.wears(34) ? 34 : 0));
    if (backItem != 0) {
      var bz = tb;
      final lo = backItem == 20 ? 2.3 : (backItem == 34 ? 2.0 : 3.4);
      final hi = backItem == 20 ? 3.75 : (backItem == 34 ? 3.6 : 4.5);
      for (final q in parts) {
        if (q.limb == _Limb.arm || q.head) continue;
        if (q.y1 <= lo || q.y0 >= hi || q.x0 >= 1.4 || q.x1 <= -1.4) continue;
        if (q.z1 <= 0) bz = math.min(bz, q.z0);
      }
      if (backItem == 20) {
        final bag = _shade(top, 0.62);
        box(-0.45, 0.45, 2.3, 3.75, bz - 0.45, bz, bag);
        box(-0.3, 0.3, 2.45, 3.0, bz - 0.52, bz - 0.45, _shade(bag, 0.8));
        for (final s in [-1.0, 1.0]) {
          final x0 = s > 0 ? 0.28 : -0.46;
          final x1 = s > 0 ? 0.46 : -0.28;
          box(x0, x1, 2.4, 4.0, tf, tf + 0.04, _shade(bag, 0.8));
          box(x0, x1, 4.0, 4.04, tb, tf, _shade(bag, 0.8));
          box(x0, x1, 3.75, 4.0, tb - 0.04, tb, _shade(bag, 0.8));
        }
      } else if (backItem == 34) {
        const wood = Color(0xFFC98A4B);
        const darkWood = Color(0xFF6B3F1E);
        const strap = Color(0xFF3B2A20);
        box(-0.6, 0.6, 1.9, 2.8, bz - 0.4, bz, wood);
        box(-0.44, 0.44, 2.8, 3.4, bz - 0.4, bz, wood);
        box(-0.2, 0.2, 2.2, 2.6, bz - 0.44, bz - 0.4, darkWood);
        box(-0.3, 0.3, 1.9, 2.0, bz - 0.44, bz - 0.4, darkWood);
        box(0.3, 0.42, 3.4, 4.75, bz - 0.3, bz - 0.1, darkWood);
        box(
          0.26,
          0.46,
          4.75,
          5.05,
          bz - 0.34,
          bz - 0.06,
          const Color(0xFF2B1A0E),
        );
        for (var i = 0; i < 5; i++) {
          final x = -0.55 + i * 0.25;
          final y = 3.9 - i * 0.38;
          box(x, x + 0.28, y - 0.12, y + 0.06, tf + 0.1, tf + 0.13, strap);
        }
      } else {
        const white = Color(0xFFF7F5F2);
        for (final s in [-1.0, 1.0]) {
          double lx(double a, double b) => s > 0 ? a : -b;
          double hx(double a, double b) => s > 0 ? b : -a;
          box(lx(0.25, 0.65), hx(0.25, 0.65), 3.4, 4.15, bz - 0.1, bz, white);
          box(
            lx(0.65, 1.05),
            hx(0.65, 1.05),
            3.65,
            4.4,
            bz - 0.1,
            bz,
            _shade(white, 0.94),
          );
          box(
            lx(1.05, 1.4),
            hx(1.05, 1.4),
            3.9,
            4.6,
            bz - 0.1,
            bz,
            _shade(white, 0.88),
          );
        }
      }
    }
    return parts;
  }

  /// Height of the hair above the head's centre at column ([x], [z]). A bare
  /// head tops out at 0.56.
  static double _topAt(List<_Part> hair, double hy, double x, double z) {
    var t = 0.56;
    for (final q in hair) {
      if (x >= q.x0 - 1e-6 && x <= q.x1 + 1e-6 && z >= q.z0 && z <= q.z1) {
        t = math.max(t, q.y1 - hy);
      }
    }
    return t;
  }

  /// Highest hair over a rectangle on the crown.
  static double _plateau(
    List<_Part> hair,
    double hy,
    double x0,
    double x1,
    double z0,
    double z1,
  ) {
    var t = 0.56;
    const n = 6;
    for (var i = 0; i < n; i++) {
      for (var j = 0; j < n; j++) {
        t = math.max(
          t,
          _topAt(
            hair,
            hy,
            x0 + (x1 - x0) * i / (n - 1),
            z0 + (z1 - z0) * j / (n - 1),
          ),
        );
      }
    }
    return t;
  }

  /// Widest the hair gets sideways between heights [y0] and [y1] (relative to
  /// the head's centre).
  static double _sideReach(List<_Part> hair, double hy, double y0, double y1) {
    var w = 0.57;
    for (final q in hair) {
      if (q.y1 - hy < y0 || q.y0 - hy > y1) continue;
      w = math.max(w, math.max(q.x1.abs(), q.x0.abs()));
    }
    return w;
  }

  /// Hats that sit down over the hair, and how low each one reaches.
  static const _hatLine = {
    1: 0.42,
    6: 0.42,
    39: 0.42,
    14: 0.56,
    25: 0.56,
    30: 0.56,
  };

  /// The hair as it looks under a hat: pressed flat inside the crown and
  /// untouched below the brim. Nothing is taken away, so a hat can never leave
  /// a bald patch, and very wide hair puffs out under it.
  static List<_Part> _underHat(List<_Part> hair, double hy, double line) {
    if (hair.isEmpty) return hair;
    final out = <_Part>[];
    for (final q in hair) {
      if (q.y0 >= hy + 0.56 - 1e-6) continue;
      final sticksOut =
          math.max(q.x1, -q.x0) > 0.635 || q.z1 > 0.625 || q.z0 < -0.69;
      final top = sticksOut ? line : 0.56;
      if (q.y0 >= hy + top - 1e-6) continue;
      out.add(q.between(-99, hy + top));
    }
    // A short fringe always shows below the brim.
    final c = hair.first.color;
    out.add(_Part(-0.6, 0.6, hy + 0.27, hy + 0.56, 0.56, 0.615, c));
    return out;
  }

  List<_Part> _hair(double hy, Color hair, double tf) {
    final dark = _shade(hair, 0.85);
    final stubble = Color.lerp(config.skinColor, hair, 0.45)!;
    const ct = 0.56;
    _Part b(
      double x0,
      double x1,
      double y0,
      double y1,
      double z0,
      double z1, {
      Color? c,
    }) => _Part(x0, x1, hy + y0, hy + y1, z0, z1, c ?? hair);
    // Mirrors an x range to the other side of the head.
    List<_Part> both(
      _Part Function(double x0, double x1) make,
      double x0,
      double x1,
    ) => [make(x0, x1), make(-x1, -x0)];

    List<_Part> cap({bool sides = true, bool back = true}) => [
      b(-0.62, 0.62, 0.56, 0.70, -0.68, 0.62),
      if (back) b(-0.62, 0.62, -0.2, ct, -0.68, -0.56),
      if (sides)
        ...both((a, c) => b(a, c, -0.1, ct, -0.56, 0.4, c: dark), 0.57, 0.63),
      b(-0.6, 0.6, 0.36, 0.56, 0.56, 0.62),
    ];

    final List<_Part> list;
    switch (config.hair) {
      case 1: // flat top
        list = [...cap(), b(-0.6, 0.6, 0.70, 1.05, -0.62, 0.58)];
      case 2: // long
        list = [
          ...cap(sides: false, back: false),
          b(-0.65, 0.65, -1.55, ct, -0.68, -0.56),
          ...both((a, c) => b(a, c, -0.62, ct, -0.56, 0.56), 0.57, 0.77),
          ...both((a, c) => b(a, c, -1.35, -0.62, tf, tf + 0.18), 0.57, 0.77),
        ];
      case 3:
        list = const [];
      case 4: // bob
        list = [
          ...cap(sides: false, back: false),
          b(-0.72, 0.72, -0.62, ct, -0.74, -0.56),
          ...both((a, c) => b(a, c, -0.62, ct, -0.56, 0.45), 0.57, 0.72),
        ];
      case 5: // ponytail
        list = [
          ...cap(),
          b(-0.15, 0.15, 0.2, 0.5, -0.92, -0.68, c: dark),
          b(-0.17, 0.17, -1.0, 0.2, -0.92, -0.68),
        ];
      case 6: // bun
        list = [...cap(), b(-0.28, 0.28, 0.70, 1.2, -0.38, 0.18)];
      case 7: // afro
        list = [
          b(-0.83, 0.83, 0.56, 1.05, -0.9, 0.7),
          b(-0.83, 0.83, 0.3, 0.56, 0.56, 0.7),
          b(-0.83, 0.83, -0.25, ct, -0.9, -0.56),
          ...both((a, c) => b(a, c, -0.25, ct, -0.56, 0.56), 0.57, 0.83),
        ];
      case 8: // mohawk
        list = [
          b(-0.14, 0.14, 0.58, 1.05, -0.6, 0.55),
          b(-0.14, 0.14, -0.1, ct, -0.68, -0.56),
          b(-0.58, 0.58, 0.56, 0.58, -0.58, 0.5, c: stubble),
          b(-0.58, 0.58, 0.0, ct, -0.58, -0.56, c: stubble),
          ...both(
            (a, c) => b(a, c, 0.0, ct, -0.56, 0.3, c: stubble),
            0.57,
            0.585,
          ),
        ];
      case 9: // side sweep
        list = [
          ...cap(),
          b(-0.6, 0.3, 0.3, 0.56, 0.62, 0.72),
          b(-0.6, -0.42, -0.1, 0.3, 0.56, 0.66),
        ];
      case 10: // pigtails
        list = [
          ...cap(),
          ...both(
            (a, c) => b(a, c, 0.12, 0.38, -0.3, -0.06, c: dark),
            0.63,
            0.87,
          ),
          ...both((a, c) => b(a, c, -0.88, 0.12, -0.32, -0.04), 0.65, 0.95),
        ];
      case 11: // spiky
        list = [
          ...cap(),
          b(-0.46, -0.2, 0.70, 1.1, -0.1, 0.16),
          b(-0.14, 0.14, 0.70, 1.26, -0.12, 0.16),
          b(0.2, 0.46, 0.70, 1.1, -0.1, 0.16),
          b(-0.3, -0.04, 0.70, 1.12, -0.42, -0.16),
          b(0.04, 0.3, 0.70, 1.12, -0.42, -0.16),
        ];
      case 12: // twin buns
        list = [
          ...cap(),
          ...both((a, c) => b(a, c, 0.70, 1.15, -0.4, 0.0), 0.2, 0.6),
        ];
      case 13: // braid
        list = [
          ...cap(),
          for (var i = 0; i < 5; i++)
            b(
              -0.15,
              0.15,
              0.1 - 0.3 * (i + 1),
              0.1 - 0.3 * i,
              -0.88,
              -0.68,
              c: i.isEven ? hair : dark,
            ),
          b(-0.17, 0.17, 0.1, 0.4, -0.9, -0.68, c: dark),
        ];
      case 14: // curly
        list = [
          ...cap(),
          b(-0.5, -0.18, 0.70, 1.02, -0.45, -0.13),
          b(0.18, 0.5, 0.70, 1.02, -0.45, -0.13),
          b(-0.16, 0.16, 0.70, 1.06, -0.1, 0.22),
          b(-0.5, -0.18, 0.70, 1.0, 0.1, 0.42),
          b(0.18, 0.5, 0.70, 1.0, 0.1, 0.42),
          ...both((a, c) => b(a, c, 0.0, 0.36, -0.3, 0.2), 0.63, 0.93),
          ...both((a, c) => b(a, c, -0.36, 0.0, -0.2, 0.2), 0.63, 0.9),
          b(-0.55, -0.05, -0.2, 0.4, -0.95, -0.68),
          b(0.05, 0.55, -0.2, 0.4, -0.95, -0.68),
        ];
      case 15: // pompadour
        list = [
          ...cap(),
          b(-0.5, 0.5, 0.70, 1.05, -0.5, 0.4),
          b(-0.5, 0.5, 0.70, 1.15, 0.4, 0.85),
        ];
      case 16: // swept back with height
        list = [
          ...cap(),
          b(-0.6, 0.6, 0.70, 0.98, -0.58, 0.34),
          b(-0.5, 0.5, 0.98, 1.2, -0.46, 0.06),
        ];
      case 17: // side part
        list = [
          ...cap(),
          b(-0.62, 0.62, 0.70, 0.84, -0.6, 0.5),
          b(-0.62, 0.0, 0.3, 0.7, 0.62, 0.72),
          b(0.0, 0.62, 0.56, 0.7, 0.62, 0.7),
        ];
      case 18: // topknot with a long tail
        list = [
          ...cap(),
          b(-0.2, 0.2, 0.70, 1.1, -0.2, 0.2),
          b(-0.08, 0.08, 0.0, 0.7, -0.82, -0.66, c: dark),
          b(-0.12, 0.12, -1.1, 0.0, -0.82, -0.66),
        ];
      case 19: // long with straight bangs
        list = [
          ...cap(sides: false, back: false),
          b(-0.65, 0.65, -1.55, ct, -0.68, -0.56),
          ...both((a, c) => b(a, c, -0.62, ct, -0.56, 0.56), 0.57, 0.77),
          ...both((a, c) => b(a, c, -1.35, -0.62, tf, tf + 0.18), 0.57, 0.77),
          b(-0.62, 0.62, 0.24, 0.56, 0.62, 0.7),
        ];
      case 20: // wavy long: the sides bow in and out
        list = [
          ...cap(sides: false, back: false),
          b(-0.65, 0.65, -1.55, ct, -0.68, -0.56),
          ...both((a, c) => b(a, c, -0.62, ct, -0.56, 0.56), 0.57, 0.77),
          ...both((a, c) => b(a, c, -0.92, -0.62, -0.56, 0.4), 0.57, 0.88),
          ...both((a, c) => b(a, c, -1.22, -0.92, -0.56, 0.4), 0.57, 0.74),
          ...both((a, c) => b(a, c, -1.5, -1.22, -0.56, 0.4), 0.57, 0.9),
        ];
      case 21: // pixie: short, with a swept front
        list = [
          ...cap(),
          b(-0.5, 0.5, 0.70, 0.98, -0.3, 0.4),
          b(-0.1, 0.5, 0.98, 1.15, 0.0, 0.4),
          b(0.1, 0.62, 0.3, 0.7, 0.62, 0.7),
        ];
      default: // short
        list = cap();
    }
    return list;
  }

  List<_Part> _accessory(
    int which,
    double hy,
    Color top,
    Color hair,
    List<_Part> hp,
  ) {
    _Part b(
      double x0,
      double x1,
      double y0,
      double y1,
      double z0,
      double z1,
      Color c,
    ) => _Part(x0, x1, hy + y0, hy + y1, z0, z1, c);
    double topAt(double x, double z) => _topAt(hp, hy, x, z);
    double plateau(double x0, double x1, double z0, double z1) =>
        _plateau(hp, hy, x0, x1, z0, z1);
    List<_Part> both(
      _Part Function(double x0, double x1) make,
      double x0,
      double x1,
    ) => [make(x0, x1), make(-x1, -x0)];
    const gold = Color(0xFFFFC53D);
    const pink = Color(0xFFFF9DB5);
    const frame = Color(0xFF2B323A);

    /// A flat flower or star standing on the hair, facing front.
    List<_Part> plus(double fx, double fz, Color petal, Color centre) {
      final t = plateau(fx - 0.2, fx + 0.2, fz, fz + 0.1);
      return [
        b(fx - 0.07, fx + 0.07, t, t + 0.14, fz, fz + 0.08, petal),
        b(fx - 0.2, fx - 0.07, t + 0.14, t + 0.28, fz, fz + 0.08, petal),
        b(fx + 0.07, fx + 0.2, t + 0.14, t + 0.28, fz, fz + 0.08, petal),
        b(fx - 0.07, fx + 0.07, t + 0.28, t + 0.42, fz, fz + 0.08, petal),
        b(fx - 0.07, fx + 0.07, t + 0.14, t + 0.28, fz, fz + 0.11, centre),
      ];
    }

    switch (which) {
      case 1: // cap
        final band = _shade(top, 0.85);
        return [
          b(-0.66, 0.66, 0.56, 0.9, -0.72, 0.66, top),
          b(-0.65, 0.65, 0.38, 0.56, 0.56, 0.64, band),
          b(-0.65, 0.65, 0.38, 0.56, -0.64, -0.56, band),
          ...both((a, c) => b(a, c, 0.38, 0.56, -0.56, 0.56, band), 0.57, 0.65),
          b(-0.5, 0.5, 0.4, 0.48, 0.64, 1.2, _shade(top, 0.7)),
        ];
      case 2: // shades
        return [
          b(-0.62, 0.62, -0.04, 0.22, 0.56, 0.63, _ink),
          b(-0.5, -0.24, 0.12, 0.17, 0.63, 0.65, const Color(0xFF3A4452)),
          b(0.24, 0.5, 0.12, 0.17, 0.63, 0.65, const Color(0xFF3A4452)),
        ];
      case 3: // headphones, worn over whatever hair there is
        final reach = _sideReach(hp, hy, -0.3, 0.3);
        final t = plateau(-reach, reach, -0.12, 0.12);
        return [
          b(-(reach + 0.12), reach + 0.12, t, t + 0.13, -0.11, 0.11, _ink),
          ...both(
            (a, c) => b(a, c, 0.3, t, -0.11, 0.11, _ink),
            reach,
            reach + 0.12,
          ),
          ...both(
            (a, c) => b(a, c, -0.3, 0.3, -0.31, 0.31, _ink),
            reach,
            reach + 0.28,
          ),
          ...both(
            (a, c) => b(a, c, -0.19, 0.19, -0.2, 0.2, top),
            reach + 0.28,
            reach + 0.32,
          ),
        ];
      case 4: // crown, resting on top of the hair
        final t = plateau(-0.5, 0.5, -0.5, 0.5);
        return [
          b(-0.5, 0.5, t, t + 0.24, -0.5, 0.5, gold),
          for (final x in [-0.5, 0.28])
            for (final z in [-0.5, 0.28])
              b(x, x + 0.22, t + 0.24, t + 0.52, z, z + 0.22, gold),
          b(-0.11, 0.11, t + 0.24, t + 0.66, 0.28, 0.5, gold),
          b(-0.11, 0.11, t + 0.24, t + 0.52, -0.5, -0.28, gold),
          b(
            -0.08,
            0.08,
            t + 0.06,
            t + 0.18,
            0.5,
            0.54,
            const Color(0xFFE5484D),
          ),
        ];
      case 5: // glasses with clear lenses
        const lens = Color(0x40BFE3FF);
        return [
          for (final cx in [-0.27, 0.27]) ...[
            b(cx - 0.16, cx + 0.16, -0.03, 0.23, 0.56, 0.565, lens),
            b(cx - 0.21, cx + 0.21, 0.23, 0.28, 0.56, 0.61, frame),
            b(cx - 0.21, cx + 0.21, -0.08, -0.03, 0.56, 0.61, frame),
            b(cx - 0.21, cx - 0.16, -0.03, 0.23, 0.56, 0.61, frame),
            b(cx + 0.16, cx + 0.21, -0.03, 0.23, 0.56, 0.61, frame),
          ],
          b(-0.06, 0.06, 0.1, 0.16, 0.56, 0.61, frame),
          ...both((a, c) => b(a, c, 0.14, 0.2, 0.56, 0.61, frame), 0.48, 0.68),
          ...both((a, c) => b(a, c, 0.14, 0.2, -0.25, 0.56, frame), 0.63, 0.68),
        ];
      case 17: // heart shades
        const lens = Color(0xB0FF5C8A);
        const rim = Color(0xFFD92F63);
        return [
          for (final cx in [-0.27, 0.27]) ...[
            b(cx - 0.2, cx - 0.01, 0.1, 0.26, 0.56, 0.6, lens),
            b(cx + 0.01, cx + 0.2, 0.1, 0.26, 0.56, 0.6, lens),
            b(cx - 0.2, cx + 0.2, -0.02, 0.1, 0.56, 0.6, lens),
            b(cx - 0.12, cx + 0.12, -0.12, -0.02, 0.56, 0.6, lens),
          ],
          b(-0.07, 0.07, 0.04, 0.1, 0.56, 0.6, rim),
          ...both((a, c) => b(a, c, 0.14, 0.2, 0.56, 0.6, rim), 0.47, 0.68),
          ...both((a, c) => b(a, c, 0.14, 0.2, -0.25, 0.56, rim), 0.63, 0.68),
        ];
      case 6: // beanie
        final rim = _shade(top, 0.75);
        return [
          b(-0.67, 0.67, 0.38, 0.56, 0.56, 0.66, rim),
          b(-0.67, 0.67, 0.38, 0.56, -0.66, -0.56, rim),
          ...both((a, c) => b(a, c, 0.38, 0.56, -0.56, 0.56, rim), 0.57, 0.67),
          b(-0.68, 0.68, 0.56, 1.02, -0.68, 0.68, top),
          b(-0.15, 0.15, 1.02, 1.3, -0.15, 0.15, _shade(top, 1.3)),
        ];
      case 7: // ribbon
        // On top of the hair, or on the front corner when the top is busy.
        final centre = plateau(-0.5, 0.5, -0.1, 0.1);
        final edge = plateau(-0.5, -0.4, -0.1, 0.1);
        final onTop = centre - edge < 0.25;
        final s = onTop ? 1.0 : 0.72;
        final cx = onTop ? 0.0 : -0.36;
        final cz = onTop ? -0.05 : 0.3;
        final t = onTop
            ? plateau(cx - 0.56 * s, cx + 0.56 * s, cz - 0.1, cz + 0.12)
            : plateau(cx - 0.4, cx + 0.4, cz - 0.1, cz + 0.12);
        final lite = _shade(top, 1.35);
        final dim = _shade(top, 0.72);
        List<_Part> loop(double d) {
          double x(double v) => cx + d * v * s;
          double lo(double a, double c) => d > 0 ? x(a) : x(c);
          double hi(double a, double c) => d > 0 ? x(c) : x(a);
          return [
            b(
              lo(0.3, 0.56),
              hi(0.3, 0.56),
              t,
              t + 0.42 * s,
              cz - 0.09,
              cz + 0.09,
              top,
            ),
            b(
              lo(0.11, 0.3),
              hi(0.11, 0.3),
              t + 0.07 * s,
              t + 0.35 * s,
              cz - 0.09,
              cz + 0.09,
              top,
            ),
            b(
              lo(0.34, 0.5),
              hi(0.34, 0.5),
              t + 0.08 * s,
              t + 0.34 * s,
              cz + 0.09,
              cz + 0.12,
              lite,
            ),
            b(
              lo(0.41, 0.46),
              hi(0.41, 0.46),
              t + 0.17 * s,
              t + 0.23 * s,
              cz + 0.12,
              cz + 0.14,
              Colors.white,
            ),
          ];
        }
        return [
          ...loop(-1),
          ...loop(1),
          b(
            cx - 0.11 * s,
            cx + 0.11 * s,
            t + 0.04 * s,
            t + 0.38 * s,
            cz - 0.1,
            cz + 0.12,
            dim,
          ),
        ];
      case 8: // cat ears
        return [
          for (final sd in [-1.0, 1.0])
            ...() {
              final tl = topAt(sd * 0.39, -0.09);
              double lo(double a, double c) => sd > 0 ? a : -c;
              double hi(double a, double c) => sd > 0 ? c : -a;
              return [
                b(
                  lo(0.22, 0.56),
                  hi(0.22, 0.56),
                  tl,
                  tl + 0.2,
                  -0.2,
                  0.02,
                  hair,
                ),
                b(
                  lo(0.28, 0.5),
                  hi(0.28, 0.5),
                  tl + 0.2,
                  tl + 0.4,
                  -0.16,
                  0.0,
                  hair,
                ),
                b(
                  lo(0.3, 0.48),
                  hi(0.3, 0.48),
                  tl + 0.02,
                  tl + 0.34,
                  0.02,
                  0.06,
                  pink,
                ),
              ];
            }(),
        ];
      case 9: // flower
        return plus(0.38, 0.28, const Color(0xFFFF7EB6), gold);
      case 22: // star clip
        return plus(-0.38, 0.3, gold, const Color(0xFFFFF3B0));
      case 10: // headband, wrapped around whatever hair there is
        var half = 0.57, front = 0.56, back = -0.56;
        for (final q in hp) {
          if (q.y1 - hy < 0.34 || q.y0 - hy > 0.52) continue;
          half = math.max(half, math.max(q.x1.abs(), q.x0.abs()));
          front = math.max(front, q.z1);
          back = math.min(back, q.z0);
        }
        const t = 0.06, y0 = 0.36, y1 = 0.5;
        return [
          b(-half - t, half + t, y0, y1, front, front + t, top),
          b(-half - t, half + t, y0, y1, back - t, back, top),
          b(half, half + t, y0, y1, back, front, top),
          b(-half - t, -half, y0, y1, back, front, top),
        ];
      case 11: // bunny ears
        const white = Color(0xFFF7F4F1);
        return [
          for (final sd in [-1.0, 1.0])
            ...() {
              final tl = topAt(sd * 0.28, 0);
              double lo(double a, double c) => sd > 0 ? a : -c;
              double hi(double a, double c) => sd > 0 ? c : -a;
              return [
                b(lo(0.16, 0.4), hi(0.16, 0.4), tl, tl + 0.5, -0.1, 0.1, white),
                b(
                  lo(0.2, 0.44),
                  hi(0.2, 0.44),
                  tl + 0.5,
                  tl + 0.95,
                  -0.1,
                  0.1,
                  white,
                ),
                b(
                  lo(0.22, 0.34),
                  hi(0.22, 0.34),
                  tl + 0.04,
                  tl + 0.46,
                  0.1,
                  0.14,
                  pink,
                ),
                b(
                  lo(0.26, 0.38),
                  hi(0.26, 0.38),
                  tl + 0.54,
                  tl + 0.88,
                  0.1,
                  0.14,
                  pink,
                ),
              ];
            }(),
        ];
      case 12: // halo
        final t = plateau(-0.5, 0.5, -0.5, 0.5) + 0.3;
        const glow = Color(0xFFFFE27A);
        return [
          b(-0.5, 0.5, t, t + 0.07, 0.41, 0.5, glow),
          b(-0.5, 0.5, t, t + 0.07, -0.5, -0.41, glow),
          b(0.41, 0.5, t, t + 0.07, -0.41, 0.41, glow),
          b(-0.5, -0.41, t, t + 0.07, -0.41, 0.41, glow),
        ];
      case 13: // devil horns
        const red = Color(0xFFC0392B);
        return [
          for (final sd in [-1.0, 1.0])
            ...() {
              final tl = topAt(sd * 0.3, 0);
              double lo(double a, double c) => sd > 0 ? a : -c;
              double hi(double a, double c) => sd > 0 ? c : -a;
              return [
                b(
                  lo(0.18, 0.42),
                  hi(0.18, 0.42),
                  tl,
                  tl + 0.2,
                  -0.1,
                  0.12,
                  red,
                ),
                b(
                  lo(0.26, 0.44),
                  hi(0.26, 0.44),
                  tl + 0.2,
                  tl + 0.36,
                  -0.06,
                  0.1,
                  red,
                ),
                b(
                  lo(0.34, 0.46),
                  hi(0.34, 0.46),
                  tl + 0.36,
                  tl + 0.48,
                  -0.03,
                  0.07,
                  _shade(red, 1.25),
                ),
              ];
            }(),
        ];
      case 14: // top hat
        const felt = Color(0xFF22262B);
        return [
          b(-0.95, 0.95, 0.56, 0.64, -0.95, 0.95, felt),
          b(-0.52, 0.52, 0.64, 1.38, -0.52, 0.52, felt),
          b(-0.555, 0.555, 0.68, 0.82, 0.52, 0.555, top),
          b(-0.555, 0.555, 0.68, 0.82, -0.555, -0.52, top),
          b(0.52, 0.555, 0.68, 0.82, -0.52, 0.52, top),
          b(-0.555, -0.52, 0.68, 0.82, -0.52, 0.52, top),
        ];
      case 25: // fedora
        const felt = Color(0xFF1B1D22);
        const band = Color(0xFF6B6F78);
        return [
          b(-0.88, 0.88, 0.56, 0.64, -0.88, 0.88, felt),
          b(-0.58, 0.58, 0.64, 1.2, -0.58, 0.58, felt),
          b(-0.14, 0.14, 1.2, 1.25, -0.5, 0.5, _shade(felt, 0.8)),
          b(-0.595, 0.595, 0.68, 0.84, 0.58, 0.595, band),
          b(-0.595, 0.595, 0.68, 0.84, -0.595, -0.58, band),
          b(0.58, 0.595, 0.68, 0.84, -0.58, 0.58, band),
          b(-0.595, -0.58, 0.68, 0.84, -0.58, 0.58, band),
        ];
      case 15: // party hat, perched on top of whatever the hair does
        final t = plateau(-0.3, 0.3, -0.3, 0.3);
        return [
          for (var i = 0; i < 4; i++)
            b(
              -(0.46 - i * 0.11),
              0.46 - i * 0.11,
              t + i * 0.2,
              t + 0.2 + i * 0.2,
              -(0.46 - i * 0.11),
              0.46 - i * 0.11,
              i.isEven ? top : _shade(top, 1.45),
            ),
          b(-0.1, 0.1, t + 0.8, t + 1.0, -0.1, 0.1, gold),
        ];
      case 16: // tiara
        final t = plateau(-0.45, 0.45, 0.1, 0.5);
        const silver = Color(0xFFE8EEF5);
        return [
          b(-0.45, 0.45, t, t + 0.1, 0.1, 0.5, silver),
          b(-0.35, -0.23, t + 0.1, t + 0.28, 0.3, 0.4, silver),
          b(0.23, 0.35, t + 0.1, t + 0.28, 0.3, 0.4, silver),
          b(-0.1, 0.1, t + 0.1, t + 0.42, 0.3, 0.4, silver),
          b(
            -0.05,
            0.05,
            t + 0.16,
            t + 0.28,
            0.4,
            0.43,
            const Color(0xFFFF5C8A),
          ),
        ];
      case 27: // wedding veil: a comb of flowers and a drape down the back
        {
          var back = -0.56;
          for (final q in hp) {
            if (q.y1 - hy < -1.2) continue;
            back = math.min(back, q.z0);
          }
          const veil = Color(0xFFF8F5EE);
          final veilDk = _shade(veil, 0.93);
          final t = topAt(0.0, 0.3);
          return [
            b(-0.6, 0.6, t - 0.02, t + 0.08, -0.05, 0.12, veil),
            ...plus(0.0, 0.3, const Color(0xFFFFFFFF), gold),
            b(-0.7, 0.7, -1.75, 0.42, back - 0.12, back - 0.02, veil),
            b(-0.8, 0.8, -1.75, -1.2, back - 0.2, back - 0.12, veilDk),
            b(-0.74, -0.6, -1.4, 0.4, back - 0.02, 0.5, veilDk),
            b(0.6, 0.74, -1.4, 0.4, back - 0.02, 0.5, veilDk),
          ];
        }
      case 29: // flower crown: a ring of blossoms around the head
        {
          var half = 0.57, front = 0.56, back = -0.56;
          for (final q in hp) {
            if (q.y1 - hy < 0.34 || q.y0 - hy > 0.52) continue;
            half = math.max(half, math.max(q.x1.abs(), q.x0.abs()));
            front = math.max(front, q.z1);
            back = math.min(back, q.z0);
          }
          const leaf = Color(0xFF4FA36B);
          const blooms = [
            Color(0xFFFF7EB6),
            Color(0xFFFFFFFF),
            Color(0xFFFFC857),
            Color(0xFFB69CFF),
          ];
          const t = 0.07, y0 = 0.38, y1 = 0.5;
          final out = <_Part>[
            b(-half - t, half + t, y0, y1, front, front + t, leaf),
            b(-half - t, half + t, y0, y1, back - t, back, leaf),
            b(half, half + t, y0, y1, back, front, leaf),
            b(-half - t, -half, y0, y1, back, front, leaf),
          ];
          for (var i = 0; i < 5; i++) {
            final x = -half + 0.1 + i * ((2 * half - 0.2) / 4);
            out.add(
              b(
                x - 0.09,
                x + 0.09,
                y0 - 0.04,
                y1 + 0.1,
                front + 0.02,
                front + t + 0.07,
                blooms[i % 4],
              ),
            );
          }
          for (final sd in [-1.0, 1.0]) {
            out.add(
              b(
                sd > 0 ? half + 0.02 : -half - t - 0.07,
                sd > 0 ? half + t + 0.07 : -half - 0.02,
                y0 - 0.04,
                y1 + 0.1,
                -0.12,
                0.06,
                blooms[sd > 0 ? 0 : 2],
              ),
            );
          }
          return out;
        }
      case 30: // cowboy hat: wide curled brim, dented crown, band and concho
        {
          const felt = Color(0xFFC9A66B);
          final band = _shade(felt, 0.55);
          return [
            b(-1.0, 1.0, 0.56, 0.64, -1.0, 1.0, felt),
            b(-1.0, -0.84, 0.64, 0.8, -0.8, 0.8, felt),
            b(0.84, 1.0, 0.64, 0.8, -0.8, 0.8, felt),
            b(-0.56, 0.56, 0.64, 1.02, -0.56, 0.56, felt),
            b(-0.56, -0.1, 1.02, 1.18, -0.56, 0.56, felt),
            b(0.1, 0.56, 1.02, 1.18, -0.56, 0.56, felt),
            b(-0.575, 0.575, 0.68, 0.8, 0.56, 0.575, band),
            b(-0.575, 0.575, 0.68, 0.8, -0.575, -0.56, band),
            b(0.56, 0.575, 0.68, 0.8, -0.56, 0.56, band),
            b(-0.575, -0.56, 0.68, 0.8, -0.56, 0.56, band),
            b(-0.07, 0.07, 0.7, 0.78, 0.575, 0.6, gold),
          ];
        }
      case 32: // heart earrings, hanging just outside the hair
        {
          final reach = _sideReach(hp, hy, -0.4, -0.1);
          const heart = Color(0xFFFF4F7B);
          return both(
            (a, c) => b(a, c, -0.3, -0.16, -0.07, 0.07, heart),
            reach,
            reach + 0.06,
          )..addAll(
            both(
              (a, c) => b(a, c, -0.36, -0.3, -0.03, 0.03, heart),
              reach,
              reach + 0.06,
            ),
          );
        }
      case 35: // face gems: three sparkles on the cheek
        return [
          b(0.3, 0.37, -0.08, -0.01, 0.56, 0.6, const Color(0xFF8FE3FF)),
          b(0.4, 0.46, -0.16, -0.1, 0.56, 0.6, const Color(0xFFFF9DD2)),
          b(0.28, 0.34, -0.2, -0.14, 0.56, 0.6, const Color(0xFFFFF3B0)),
        ];
      case 36: // butterfly clip
        {
          final t = plateau(-0.58, -0.22, 0.3, 0.4);
          return [
            b(-0.58, -0.42, t, t + 0.2, 0.3, 0.38, const Color(0xFF7FC8F8)),
            b(-0.42, -0.38, t, t + 0.24, 0.3, 0.38, _ink),
            b(
              -0.38,
              -0.22,
              t + 0.04,
              t + 0.24,
              0.3,
              0.38,
              const Color(0xFFFF9DD2),
            ),
          ];
        }
      case 37: // cat-eye glasses with winged frames
        {
          const lens = Color(0x40FFC8E0);
          const rim = Color(0xFFB0306A);
          return [
            for (final cx in [-0.27, 0.27]) ...[
              b(cx - 0.16, cx + 0.16, -0.03, 0.23, 0.56, 0.565, lens),
              b(cx - 0.21, cx + 0.21, 0.23, 0.3, 0.56, 0.61, rim),
              b(cx - 0.21, cx + 0.21, -0.08, -0.03, 0.56, 0.61, rim),
              b(cx - 0.21, cx - 0.16, -0.03, 0.23, 0.56, 0.61, rim),
              b(cx + 0.16, cx + 0.21, -0.03, 0.23, 0.56, 0.61, rim),
              b(
                cx < 0 ? cx - 0.3 : cx + 0.21,
                cx < 0 ? cx - 0.21 : cx + 0.3,
                0.23,
                0.36,
                0.56,
                0.61,
                rim,
              ),
            ],
            b(-0.06, 0.06, 0.1, 0.16, 0.56, 0.61, rim),
            ...both((a, c) => b(a, c, 0.14, 0.2, -0.25, 0.56, rim), 0.63, 0.68),
          ];
        }
      case 39: // beret
        {
          final rim = _shade(top, 0.75);
          return [
            b(-0.67, 0.67, 0.38, 0.56, 0.56, 0.66, rim),
            b(-0.67, 0.67, 0.38, 0.56, -0.66, -0.56, rim),
            ...both(
              (a, c) => b(a, c, 0.38, 0.56, -0.56, 0.56, rim),
              0.57,
              0.67,
            ),
            b(-0.8, 0.7, 0.56, 0.82, -0.78, 0.72, top),
            b(-0.06, 0.06, 0.82, 0.96, -0.06, 0.06, _shade(top, 0.7)),
          ];
        }
      case 40: // big bow
        {
          final t = plateau(-0.55, 0.55, -0.1, 0.1);
          final lite = _shade(top, 1.4);
          return [
            b(-0.55, -0.1, t, t + 0.4, -0.1, 0.1, top),
            b(0.1, 0.55, t, t + 0.4, -0.1, 0.1, top),
            b(-0.1, 0.1, t + 0.05, t + 0.35, -0.1, 0.1, _shade(top, 0.72)),
            b(-0.45, -0.2, t + 0.12, t + 0.28, 0.1, 0.13, lite),
            b(0.2, 0.45, t + 0.12, t + 0.28, 0.1, 0.13, lite),
          ];
        }
      case 18: // moustache
        final m = _shade(hair, 0.6);
        return [
          ...both((a, c) => b(a, c, -0.14, -0.06, 0.56, 0.62, m), 0.02, 0.32),
          ...both((a, c) => b(a, c, -0.18, -0.1, 0.56, 0.62, m), 0.32, 0.4),
        ];
      default: // scarf, backpack and wings are built with the body
        return const [];
    }
  }

  // ---- solid model -------------------------------------------------------

  static final _partCache = <AvatarConfig, List<_Part>>{};
  static final _treeCache = <(AvatarConfig, int), SolidTree?>{};

  static T _remember<K, T>(
    Map<K, T> cache,
    int limit,
    K key,
    T Function() make,
  ) {
    final hit = cache.remove(key);
    final value = hit ?? make();
    cache[key] = value;
    if (cache.length > limit) cache.remove(cache.keys.first);
    return value;
  }

  List<_Part> get _parts =>
      _remember(_partCache, 64, config, () => _buildStatic());

  bool get _atRest =>
      mood == null &&
      swing == 0 &&
      armsForward == 0 &&
      sit == 0 &&
      footPop == 0 &&
      arms == 0 &&
      holdLeft == 0 &&
      holdRight == 0 &&
      grip == 0 &&
      spread == 0 &&
      mouth == 0 &&
      bend == 0 &&
      roll == 0 &&
      nod == 0 &&
      turn == 0;

  static V3 _turn(V3 p, V3 pivot, double rx, double rz, [double ry = 0]) {
    final o = p - pivot;
    final cz = math.cos(rz), sz = math.sin(rz);
    final ox = o.x * cz - o.y * sz, oy = o.x * sz + o.y * cz;
    final cx = math.cos(rx), sx = math.sin(rx);
    final y = oy * cx - o.z * sx, z = oy * sx + o.z * cx;
    if (ry == 0) return V3(ox, y, z) + pivot;
    final cy = math.cos(ry), sy = math.sin(ry);
    return V3(ox * cy + z * sy, y, -ox * sy + z * cy) + pivot;
  }

  double _tuckOf(double side) => side < 0 ? tuckLeft : tuckRight;

  /// How far to the side somebody is with an arm folded in, whatever their
  /// build: two of them fit next to each other at twice this.
  static const narrow = 1.5;

  /// How far to the side [c] is with the arms hanging down.
  static double breadth(AvatarConfig c) => _armX(c) + _armW(c) / 2 + .03;

  /// How far out the shoulder on [side] is. Folded in it is drawn closer to the
  /// body, but it never leaves it: at least half of it is seen beside the chest.
  double _shoulderX(double side) {
    final fold = _tuckOf(side).clamp(0.0, 1.0);
    return _armX(config) - fold * math.max(0, breadth(config) - narrow);
  }

  /// How much of the way the hand on [side] is to the lap: all of it with the
  /// arm folded in, but not when the arms are up over the head.
  double _lapped(double side) {
    final tuck = _tuckOf(side).clamp(0.0, 1.0);
    if (tuck == 0) return 0;
    final share = side < 0 ? leftArm : rightArm;
    return tuck * (1 - ((armsForward * share - 1.15) / .55).clamp(0.0, 1.0));
  }

  /// Where a hand rests with the arm folded in: on the leg, or before the body.
  V3 _lap(double side) =>
      V3(side * .92, 2.72 + .26 * sit.clamp(0.0, 1.0), 1.02);

  /// How the arm on [side] hangs, swings or reaches: the turn at the shoulder,
  /// the bend of the elbow and how far it folds inwards.
  ({V3 Function(V3) root, double bend, double fold}) _arm(double side) {
    final share = side < 0 ? leftArm : rightArm;
    final up = arms * share, fwd = armsForward * share;
    final x = _armX(config), pivot = V3(side * x, 3.75, 0);
    final rz = side * (0.07 * (1 - _tuckOf(side)) + up * 2.6);
    final rx = -side * 0.65 * swing - fwd * 1.5;
    final ry = -side * wrap * fwd * 0.5;
    final near = V3(side * (_shoulderX(side) - x), 0, 0);
    return (
      root: (p) => _turn(p, pivot, rx, rz, ry) + near,
      bend:
          -(0.42 * swing.abs() + 0.5 * fwd * (1 - wrap) + 1.4 * up * (1 - up)),
      fold: wrap > 0 && fwd > 0 ? -side * wrap * fwd : 0,
    );
  }

  /// How far down an arm the palm is.
  static const _palm = 2.12;

  /// Where a hand holds something up before the chest, and at the mouth.
  static V3 _chest(double side) => V3(side * .66, 3.0, 1.2);
  static V3 _lips(double side) => V3(side * .16, 4.16, 1.0);

  /// On a rope that hangs beside the shoulder: [holdLeft] or [holdRight] at
  /// [onRope].
  static V3 _rope(double side) => V3(side * 1.4, 3.6, .5);
  static const onRope = 3.0;

  /// Where the hand on [side] was told to go, if anywhere.
  V3? _palmTo(double side) =>
      grip <= 0 ? null : (side < 0 ? handLeft : handRight);

  /// Where the hand on [side] is, before the body bends.
  V3 _handAt(double side) {
    final a = _arm(side), at = V3(side * _armX(config), _palm, 0);
    final hinge = V3(at.x, 3, 0);
    var free = a.root(
      a.fold != 0 ? _turn(at, hinge, 0, a.fold) : _turn(at, hinge, a.bend, 0),
    );
    free = free + (_lap(side) - free) * _lapped(side);
    final to = _palmTo(side);
    if (to != null) return free + (to - free) * grip;
    final h = side < 0 ? holdLeft : holdRight;
    if (h <= 0) return free;
    if (h >= onRope) return _rope(side);
    final k = h.clamp(0.0, 1.0), m = (h - 1).clamp(0.0, 1.0);
    final hold = free + (_chest(side) - free) * k;
    return hold + (_lips(side) - hold) * m;
  }

  /// The arm that brings its hand to [_handAt]: the elbow goes where it must.
  ({V3 Function(V3) upper, V3 Function(V3) lower}) _holding(double side) {
    const up = 3.75 - 3.0, low = 3.0 - _palm;
    final tuck = _tuckOf(side).clamp(0.0, 1.0);
    final s = V3(side * _shoulderX(side), 3.75, 0);
    final d = _handAt(side) - s;
    final far = d.length.clamp(.2, up + low - .004), way = d.unit;
    // Down and a little out, but not into somebody sitting there. With
    // something in the hands the elbows stay at the sides.
    final rope = (side < 0 ? holdLeft : holdRight) >= onRope;
    final wide = rope ? .1 : .35 - .3 * (_palmTo(side) == null ? 0 : grip);
    final hint = V3(side * wide * (1 - tuck), -1, -.5);
    final out = (hint - way * hint.dot(way)).unit;
    final along = (up * up - low * low + far * far) / (2 * far);
    final off = math.sqrt(math.max(0.0, up * up - along * along));
    final elbow = s + way * along + out * off, hand = s + way * far;
    final x = way.cross(out).unit;
    V3 Function(V3) bone(V3 from, V3 to, double top) {
      final y = (from - to).unit, z = x.cross(y);
      return (p) =>
          from + x * (p.x - side * _armX(config)) + y * (p.y - top) + z * p.z;
    }

    return (upper: bone(s, elbow, 3.75), lower: bone(elbow, hand, 3));
  }

  /// The palm of a hand in this pose, in the figure's own space.
  V3 palm({required bool left}) {
    final p = _handAt(left ? -1 : 1);
    return bend == 0 ? p : _turn(p, const V3(0, 2, 0), bend, 0);
  }

  /// Told about every block of the body as it is posed, for the tests: what it
  /// is a part of, on which side, and its eight corners.
  @visibleForTesting
  static void Function(String limb, double side, List<V3> corners)? watch;

  /// The blocks the figure is made of in this pose: what each is a part of
  /// (`head`, `arm`, `leg` or `none` for the body), its side, its corners.
  List<({String limb, double side, List<V3> at})> blocks({
    V3 Function(V3)? place,
  }) {
    final out = <({String limb, double side, List<V3> at})>[], was = watch;
    watch = (limb, side, at) => out.add((limb: limb, side: side, at: at));
    faces(place: place);
    watch = was;
    return out;
  }

  /// Every face of the figure in its current pose. [place] moves it into
  /// another space (the room); with [eye] only faces turned to it are kept.
  List<Poly> faces({V3 Function(V3)? place, V3? eye}) {
    final out = <Poly>[];
    V3 put(V3 p) => place == null ? p : place(p);
    void solid(_Part q, Color c, [V3 Function(V3)? pose]) {
      V3 at(V3 p) => put(pose == null ? p : pose(p));
      watch?.call(q.limb.name, q.side, [
        for (final x in [q.x0, q.x1])
          for (final y in [q.y0, q.y1])
            for (final z in [q.z0, q.z1]) at(V3(x, y, z)),
      ]);
      addBox(out, V3(q.x0, q.y0, q.z0), V3(q.x1, q.y1, q.z1), c, place: at);
    }

    V3 waist(V3 p) => bend == 0 ? p : _turn(p, const V3(0, 2, 0), bend, 0);
    V3 neck(V3 p) => waist(
      roll == 0 && nod == 0 && turn == 0
          ? p
          : _turn(p, const V3(0, 4.05, 0), nod, roll, turn),
    );

    /// A limb block, bent at the joint at height [joint].
    void limb(_Part q, double joint, double bend, V3 Function(V3) root) {
      final hinge = V3((q.x0 + q.x1) / 2, joint, 0);
      if (bend.abs() < 0.03 || q.y0 >= joint) {
        solid(q, q.color, root);
        return;
      }
      V3 lower(V3 p) => root(_turn(p, hinge, bend, 0));
      if (q.y1 <= joint) {
        solid(q, q.color, lower);
        return;
      }
      solid(q.between(joint, 99), q.color, root);
      solid(q.between(-99, joint), q.color, lower);
      // A rounded-off knuckle fills the wedge that opens on the outside.
      if (q.x1 - q.x0 > 0.5) {
        final r = math.min(0.34, math.min(q.y1 - joint, joint - q.y0));
        final k = _Part(
          q.x0 + 0.012,
          q.x1 - 0.012,
          joint - r,
          joint + r,
          q.z0 * 0.97,
          q.z1 * 0.97,
          q.color,
        ).on(q.limb, q.side);
        solid(k, q.color, (p) => root(_turn(p, hinge, bend / 2, 0)));
      }
    }

    for (final q in _parts) {
      switch (q.limb) {
        case _Limb.arm:
          if ((q.side < 0 ? holdLeft : holdRight) > 0 ||
              _lapped(q.side) > 0 ||
              _palmTo(q.side) != null) {
            final a = _holding(q.side);
            if (q.y1 > 3) {
              solid(q.between(3, 99), q.color, (p) => waist(a.upper(p)));
            }
            if (q.y0 < 3) {
              solid(q.between(-99, 3), q.color, (p) => waist(a.lower(p)));
            }
            continue;
          }
          final a = _arm(q.side);
          V3 root(V3 p) => waist(a.root(p));
          // Bent elbows fold inwards when the arms close round someone.
          if (a.fold != 0 && q.y0 < 3.0) {
            final hinge = V3((q.x0 + q.x1) / 2, 3.0, 0);
            V3 fore(V3 p) => root(_turn(p, hinge, 0, a.fold));
            if (q.y1 > 3.0) solid(q.between(3.0, 99), q.color, root);
            solid(q.between(-99, math.min(q.y1, 3.0)), q.color, fore);
          } else {
            limb(q, 3.0, a.bend, root);
          }
        case _Limb.leg:
          final rx =
              q.side * 0.75 * swing -
              sit * 1.5 +
              (q.side > 0 ? footPop * 0.35 : 0);
          final trailing = math.max(0.0, q.side * swing);
          final bend =
              0.95 * trailing + knee * 1.5 + (q.side > 0 ? footPop * 1.1 : 0);
          if (spread == 0) {
            limb(q, 1.0, bend, (p) => _turn(p, const V3(0, 2, 0), rx, 0));
          } else {
            final hip = V3(q.side * .5, 2, 0);
            limb(
              q,
              1.0,
              bend,
              (p) => _turn(
                _turn(p, const V3(0, 2, 0), rx, 0),
                hip,
                0,
                0,
                q.side * spread,
              ),
            );
          }
        case _Limb.head:
          solid(q, q.color, neck);
        case _Limb.none:
          if (sit > 0 && q.y0 < 1.95) {
            // Skirts and coat tails lie over the lap, bending with the legs.
            if (q.y1 > 2) solid(q.between(2, 99), q.color, waist);
            limb(
              q.between(-99, 2),
              1.0,
              knee * 1.5,
              (p) => _turn(p, const V3(0, 2, 0), -sit * 1.5, 0),
            );
          } else if (bend != 0 && q.y0 < 1.95 && q.y1 > 2.05) {
            solid(q.between(2, 99), q.color, waist);
            solid(q.between(-99, 2), q.color);
          } else {
            solid(q, q.color, q.y1 > 2.05 ? waist : null);
          }
      }
      if (q.head) {
        V3 on(V3 p) => put(neck(p));
        final m = mood;
        m == null ? _faceOn(out, on) : _feelOn(out, on, m);
      }
    }
    if (eye != null) out.removeWhere((q) => !q.facing(eye));
    return out;
  }

  /// The face, laid flat on the front of the head so it is part of the solid:
  /// whatever is in front (glasses, a raised hand) covers it exactly.
  void _faceOn(List<Poly> out, V3 Function(V3) put) {
    const cy = 4.62;
    final inside = put(const V3(0, cy, 0));
    V3 at(Offset o) =>
        put(V3(-0.57 + o.dx * 1.14, cy + 0.56 - o.dy * 1.12, 0.56));
    void shape(List<Offset> pts, Color c) {
      final q = Poly.from([for (final o in pts) at(o)], inside, c, Finish.flat);
      if (q != null) out.add(q);
    }

    void ellipse(double u, double v, double ru, double rv, Color c) => shape([
      for (var i = 0; i < 16; i++)
        Offset(
          u + math.cos(i / 16 * math.pi * 2) * ru,
          v + math.sin(i / 16 * math.pi * 2) * rv,
        ),
    ], c);

    /// A round-ended line that bows by [bend].
    void curve(
      double u0,
      double v0,
      double u1,
      double v1,
      double bend, {
      double width = 0.045,
      Color color = _ink,
    }) {
      final n = bend == 0 ? 1 : 8;
      final c = Offset((u0 + u1) / 2, (v0 + v1) / 2 + bend);
      final a = Offset(u0, v0), b = Offset(u1, v1);
      final pts = [
        for (var i = 0; i <= n; i++)
          () {
            final t = i / n, s = 1 - t;
            return a * (s * s) + c * (2 * s * t) + b * (t * t);
          }(),
      ];
      final half = width / 2;
      Offset normal(int i) {
        final d = pts[math.min(i + 1, n)] - pts[math.max(i - 1, 0)];
        return Offset(-d.dy, d.dx) / d.distance * half;
      }

      ellipse(u0, v0, half, half, color);
      ellipse(u1, v1, half, half, color);
      for (var i = 0; i < n; i++) {
        final na = normal(i), nb = normal(i + 1);
        shape([
          pts[i] + na,
          pts[i + 1] + nb,
          pts[i + 1] - nb,
          pts[i] - na,
        ], color);
      }
    }

    final skin = config.skinColor;
    final f = config.face;
    final talk = mouth;
    final fem = config.body == 1;
    final gaze = look * 0.022;

    // Cheeks go first, under everything.
    if (f == 5 || f == 7 || f == 12 || f == 13) {
      final blush = Color.lerp(skin, const Color(0xFFFF7B8F), 0.45)!;
      ellipse(0.17, 0.62, 0.075, 0.05, blush);
      ellipse(0.83, 0.62, 0.075, 0.05, blush);
    }

    // Eyes.
    final big = f == 7 || f == 12;
    final shiny = big || f == 4 || f == 5;
    final ru = big ? 0.075 : (shiny ? 0.062 : 0.05);
    final open = (1 - blink) * (1 - 0.35 * talk);
    final rv =
        (big
            ? 0.135
            : (shiny ? 0.115 : (f == 2 ? 0.065 : (f == 10 ? 0.07 : 0.095)))) *
        open;
    void heart(double u, double v) {
      const pink = Color(0xFFFF4F7B);
      ellipse(u - 0.035, v - 0.025, 0.04, 0.04, pink);
      ellipse(u + 0.035, v - 0.025, 0.04, 0.04, pink);
      shape([
        Offset(u - 0.072, v),
        Offset(u + 0.072, v),
        Offset(u, v + 0.075),
      ], pink);
    }

    void eye(double u) {
      if (rv < 0.02) {
        curve(u - ru, 0.43, u + ru, 0.43, 0.02, width: 0.035);
        return;
      }
      ellipse(u + gaze, 0.42, ru, rv, _ink);
      if (shiny && open > 0.6) {
        ellipse(u + gaze - 0.015, 0.39, 0.02, 0.035 * open, Colors.white);
        if (big) {
          ellipse(u + gaze + 0.02, 0.47, 0.014, 0.022 * open, Colors.white);
        }
      }
    }

    switch (f) {
      case 3:
        eye(0.3);
        curve(0.62, 0.43, 0.78, 0.43, -0.07);
      case 6:
        curve(0.2, 0.42, 0.4, 0.42, 0.1);
        curve(0.6, 0.42, 0.8, 0.42, 0.1);
      case 9:
        heart(0.3, 0.42);
        heart(0.7, 0.42);
      default:
        eye(0.3);
        eye(0.7);
    }
    if (f == 10) {
      curve(0.18, 0.26, 0.4, 0.34, 0);
      curve(0.6, 0.34, 0.82, 0.26, 0);
    }
    if (f == 8) {
      final whisker = Color.lerp(skin, _ink, 0.7)!;
      for (final dv in [-0.04, 0.04]) {
        for (final m in [false, true]) {
          double u(double x) => m ? 1 - x : x;
          curve(
            u(0.16),
            0.62 + dv,
            u(0.04),
            0.6 + dv * 2,
            0,
            width: 0.02,
            color: whisker,
          );
        }
      }
    }
    if (f == 2) {
      curve(0.2, 0.29, 0.4, 0.26, 0);
      curve(0.6, 0.26, 0.8, 0.29, 0);
    }
    if ((fem || f == 11) && f != 3 && f != 6 && f != 9 && blink < 0.5) {
      curve(0.22, 0.34, 0.17, 0.28, 0, width: 0.03);
      curve(0.78, 0.34, 0.83, 0.28, 0, width: 0.03);
    }

    // Mouth.
    if (talk > 0.05) {
      final open = 0.05 + 0.12 * talk;
      ellipse(0.5, 0.74, 0.14 + 0.05 * talk, open, _ink);
      if (talk > 0.4) {
        ellipse(
          0.5,
          0.74 + open * 0.5,
          0.09,
          open * 0.45,
          const Color(0xFFE5645F),
        );
      }
      return;
    }
    switch (f) {
      case 1: // grin
        shape([
          for (var i = 0; i <= 10; i++)
            () {
              final t = i / 10, s = 1 - t;
              return const Offset(0.7, 0.66) * (s * s) +
                  const Offset(0.5, 0.98) * (2 * s * t) +
                  const Offset(0.3, 0.66) * (t * t);
            }(),
        ], _ink);
        shape(const [
          Offset(0.34, 0.67),
          Offset(0.66, 0.67),
          Offset(0.63, 0.72),
          Offset(0.37, 0.72),
        ], Colors.white);
      case 2: // smirk
        curve(0.4, 0.74, 0.64, 0.7, 0.03);
      case 4: // wow
        ellipse(0.5, 0.76, 0.06, 0.08, _ink);
      case 5: // sweet
        curve(0.42, 0.72, 0.58, 0.72, 0.06);
      case 6: // sleepy: a tiny yawn
        ellipse(0.5, 0.75, 0.045, 0.055, _ink);
      case 8: // kitty :3
        curve(0.36, 0.71, 0.5, 0.71, 0.06);
        curve(0.5, 0.71, 0.64, 0.71, 0.06);
      case 10: // grumpy
        curve(0.38, 0.76, 0.62, 0.76, -0.07);
      case 11: // red lip
        curve(
          0.34,
          0.7,
          0.66,
          0.7,
          0.14,
          width: 0.085,
          color: const Color(0xFFD7263D),
        );
      case 13: // bashful: a tiny wobbly smile
        curve(0.42, 0.72, 0.5, 0.72, 0.05);
        curve(0.5, 0.72, 0.58, 0.72, 0.05);
      default: // happy, wink
        curve(0.34, 0.7, 0.66, 0.7, 0.14);
    }
  }

  // ---- rendering ---------------------------------------------------------

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final hy = jump * 0.55 - drop;
    var highest = 0.0;
    for (final p in _parts) {
      highest = math.max(highest, p.y1);
    }

    // Fit the figure (or just the head and shoulders) into the box, zooming
    // out just enough that tall hats and ears are never cut off.
    final double scale, focusY;
    if (crop) {
      final bottom = wide ? 1.75 : 3.43;
      final span = math.max(wide ? 3.9 : 2.25, highest + 0.25 - bottom);
      scale = math.min(size.width, size.height) / span;
      focusY = bottom + span / 2;
    } else {
      final span = math.max(6.9, highest + 0.55);
      scale = math.min(size.height / span, size.width / 4.5);
      focusY = -0.6 + span / 2;
    }

    final sy = math.sin(yaw), cyw = math.cos(yaw);
    final sp = math.sin(pitch), cp = math.cos(pitch);
    final st = math.sin(tilt), ct = math.cos(tilt);

    // The figure hops, leans round its feet, turns, then the view pitches.
    V3 view(V3 p) {
      final x0 = p.x * ct - (p.y + hy) * st;
      final y0 = p.x * st + (p.y + hy) * ct;
      final x1 = x0 * cyw + p.z * sy, z1 = -x0 * sy + p.z * cyw;
      final y1 = y0 - focusY;
      return V3(x1, y1 * cp - z1 * sp, y1 * sp + z1 * cp);
    }

    // The same thing seen from the figure: a camera moving around it.
    final o = view(const V3(0, 0, 0));
    final ax = view(const V3(1, 0, 0)) - o;
    final ay = view(const V3(0, 1, 0)) - o;
    final az = view(const V3(0, 0, 1)) - o;
    V3 back(V3 v) => V3(ax.dot(v), ay.dot(v), az.dot(v));
    final camera = SolidCamera(
      eye: back(const V3(0, 0, _camera) - o),
      right: back(const V3(1, 0, 0)),
      up: back(const V3(0, 1, 0)),
      forward: back(const V3(0, 0, -1)),
      focal: _camera * scale,
      center: Offset(size.width / 2, size.height / 2),
    );

    // Soft shadow under the feet. It stays on the ground when they hop.
    if (shadow && !crop) {
      final c = camera.project(V3(0, -hy, 0));
      final k = 1 - 0.45 * jump.clamp(0.0, 1.0);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.scale(1, 0.27);
      canvas.drawCircle(
        Offset.zero,
        scale * 1.9 * k,
        Paint()
          ..shader =
              RadialGradient(
                colors: [
                  Colors.black.withValues(
                    alpha: (AppPalette.current.dark ? 0.6 : 0.32) * k,
                  ),
                  Colors.black.withValues(alpha: 0),
                ],
                stops: const [0.35, 1],
              ).createShader(
                Rect.fromCircle(center: Offset.zero, radius: scale * 1.9 * k),
              ),
      );
      canvas.restore();
    }

    final batch = SolidBatch(camera, light: back(const V3(-0.42, 0.72, 0.62)));
    if (_atRest && !still) {
      // Same pose as last frame: the tree is reused and only the view changes.
      final key = (config, (blink * 3).round() * 3 + look.round() + 1);
      final tree = _remember(
        _treeCache,
        24,
        key,
        () => SolidTree.build(faces()),
      );
      SolidTree.visit(tree, camera.eye, batch.add);
    } else {
      SolidTree.visit(
        SolidTree.build(faces(eye: camera.eye)),
        camera.eye,
        batch.add,
      );
    }
    batch.flush(canvas);

    // Soundwave rings from the mouth.
    if (rings.isNotEmpty && !crop) {
      final m = camera.project(const V3(0, 4.4, 0.6));
      final k = scale / 31;
      for (final p in rings) {
        if (p < 0 || p > 1) continue;
        final eased = Curves.easeOutCubic.transform(p);
        canvas.drawCircle(
          m,
          (26 + 330 * eased) * k,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = (3 + 5 * (1 - eased)) * k
            ..color = AppColors.accent.withValues(alpha: (1 - p) * 0.9),
        );
      }
    }
  }

  @override
  bool shouldRepaint(BlockyCharacterPainter old) =>
      old.jump != jump ||
      old.mouth != mouth ||
      old.arms != arms ||
      old.swing != swing ||
      old.armsForward != armsForward ||
      old.sit != sit ||
      old.knee != knee ||
      old.footPop != footPop ||
      old.drop != drop ||
      old.tilt != tilt ||
      old.yaw != yaw ||
      old.pitch != pitch ||
      old.blink != blink ||
      old.look != look ||
      old.leftArm != leftArm ||
      old.rightArm != rightArm ||
      old.bend != bend ||
      old.wrap != wrap ||
      old.tuckLeft != tuckLeft ||
      old.tuckRight != tuckRight ||
      old.holdLeft != holdLeft ||
      old.holdRight != holdRight ||
      old.handLeft != handLeft ||
      old.handRight != handRight ||
      old.grip != grip ||
      old.spread != spread ||
      old.roll != roll ||
      old.nod != nod ||
      old.turn != turn ||
      old.crop != crop ||
      old.wide != wide ||
      old.mood != mood ||
      old.clock != clock ||
      old.config != config ||
      old.rings != rings;
}

/// The character standing around: it breathes, sways, glances about and blinks.
/// When [interactive] is on, drag it to spin it and tap it for a wave.
class IdleBlockyCharacter extends StatefulWidget {
  const IdleBlockyCharacter({
    super.key,
    this.height = 260,
    this.config = AvatarConfig.defaults,
    this.animate = true,
    this.interactive = false,
  });

  final double height;
  final AvatarConfig config;

  /// Lists draw many characters at once, so they pass `false`: a still
  /// character costs nothing per frame.
  final bool animate;
  final bool interactive;

  @override
  State<IdleBlockyCharacter> createState() => _IdleBlockyCharacterState();
}

/// How closed the eyes are at [t] seconds: a quick blink every few seconds.
/// [seed] keeps two characters from blinking together.
double blinkAt(double t, [double seed = 0]) {
  final s = (t + seed * 1.7) % 3.7;
  if (s > 0.18) return 0;
  return math.sin(s / 0.18 * math.pi);
}

class _IdleBlockyCharacterState extends State<IdleBlockyCharacter>
    with SingleTickerProviderStateMixin {
  // One full loop holds a whole number of every movement, so it never jumps.
  static const _loop = 44.4;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 44400),
  );
  double _drag = 0;
  double _spin = 0;
  double _last = 0;
  double _waveFrom = -10;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _moveOrRest();
  }

  @override
  void didUpdateWidget(IdleBlockyCharacter old) {
    super.didUpdateWidget(old);
    if (old.animate != widget.animate) _moveOrRest();
  }

  void _moveOrRest() {
    if (widget.animate && !MediaQuery.disableAnimationsOf(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = Size(widget.height * 0.72, widget.height);
    final still = !widget.animate || MediaQuery.disableAnimationsOf(context);
    Widget paint;
    if (still) {
      paint = CustomPaint(
        size: size,
        painter: BlockyCharacterPainter(
          config: widget.config,
          yaw: -0.42 + _drag,
        ),
      );
    } else {
      paint = AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final s = _c.value * _loop;
          final dt = (s - _last).clamp(0.0, 0.05);
          // Round again: without this it waves at the same moment every time.
          if (s < _last) _waveFrom -= _loop;
          _last = s;
          // A flick keeps turning and slows down on its own.
          _drag += _spin * dt;
          _spin *= math.exp(-dt * 3.2);
          final t = s / 2.4 * 2 * math.pi;
          final breath = (math.sin(t) + 1) / 2;
          final w = (s - _waveFrom) / 1.5;
          final waving = w >= 0 && w < 1;
          final up = waving ? math.sin(w * math.pi).clamp(0.0, 1.0) : 0.0;
          return CustomPaint(
            size: size,
            painter: BlockyCharacterPainter(
              jump: breath * 0.05 + (waving ? up * up * 0.35 : 0),
              tilt: math.sin(t / 2) * 0.012,
              yaw: -0.3 + math.sin(t / 2) * 0.1 + _drag,
              blink: waving ? 0 : blinkAt(s),
              look: math.sin(s * 2 * math.pi / 7.4) > 0.86 ? 1 : 0,
              arms: up * (0.8 + 0.1 * math.sin(w * 26)),
              leftArm: 0,
              mouth: up * 0.7,
              config: widget.config,
            ),
          );
        },
      );
    }
    if (widget.interactive) {
      paint = GestureDetector(
        excludeFromSemantics: true,
        onTap: still
            ? null
            : () {
                HapticFeedback.lightImpact();
                _waveFrom = _c.value * _loop;
              },
        onHorizontalDragDown: (_) => _spin = 0,
        onHorizontalDragUpdate: (d) =>
            setState(() => _drag += d.delta.dx * 0.014),
        onHorizontalDragEnd: (d) =>
            _spin = (d.velocity.pixelsPerSecond.dx * 0.01).clamp(-14.0, 14.0),
        child: paint,
      );
    }
    return Semantics(
      label: 'HUSS character',
      image: true,
      child: RepaintBoundary(child: paint),
    );
  }
}

/// A round portrait of a character: head and shoulders on a soft colour.
class AvatarBadge extends StatelessWidget {
  const AvatarBadge({
    super.key,
    required this.config,
    this.size = 48,
    this.ring = false,
    this.background,
    this.crop = true,
  });

  final AvatarConfig config;
  final double size;

  /// Draw an accent ring (selected, online).
  final bool ring;
  final Color? background;

  /// Zoom on the head (true) or show head and torso (false).
  final bool crop;

  @override
  Widget build(BuildContext context) {
    final bg =
        background ??
        Color.lerp(
          config.shirtColor,
          AppColors.surface,
          AppPalette.current.dark ? 0.72 : 0.6,
        )!;
    return Semantics(
      label: 'Avatar',
      image: true,
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(ring ? 2.5 : 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.32),
          border: ring ? Border.all(color: AppColors.accent, width: 2.5) : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * (ring ? 0.25 : 0.32)),
          child: ColoredBox(
            color: bg,
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size.square(size),
                painter: BlockyCharacterPainter(
                  config: config,
                  crop: crop,
                  wide: !crop,
                  yaw: -0.38,
                  pitch: 0.08,
                  shadow: false,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
