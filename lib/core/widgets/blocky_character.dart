import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/avatar_config.dart';
import '../theme/app_colors.dart';

class _V {
  const _V(this.x, this.y, this.z);
  final double x, y, z;
  _V operator +(_V o) => _V(x + o.x, y + o.y, z + o.z);
  _V operator -(_V o) => _V(x - o.x, y - o.y, z - o.z);
}

/// One block of the character, in model units (the figure is about 5.4 tall,
/// feet at y = 0, facing +z).
class _Part {
  const _Part(
    this.c,
    this.s,
    this.color, {
    this.pivot,
    this.rz = 0,
    this.bias = 0,
    this.hatSensitive = false,
    this.head = false,
  });

  final _V c; // centre
  final _V s; // full size
  final Color color;
  final _V? pivot;
  final double rz;

  /// Draw-order nudge for blocks that sit on top of others at the same depth.
  final double bias;

  /// Hair that a hat would cover.
  final bool hatSensitive;
  final bool head;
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
/// 3D, perspective projected, lit from the top left and depth sorted by a
/// [CustomPainter]. Style reference only: chunky blocks, big expressive faces.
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
  });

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

  List<_Part> _build() {
    final cfg = config;
    final skin = cfg.skinColor;
    final hair = cfg.hairColorValue;
    final top = cfg.shirtColor;
    final bottomC = cfg.pantsColor;
    final fem = cfg.body == 1;
    final masc = cfg.body == 0;
    final torsoW = fem ? 1.75 : (masc ? 2.1 : 1.9);
    final torsoD = fem ? 0.95 : 1.05;
    final armW = fem ? 0.8 : (masc ? 0.98 : 0.88);
    final legW = fem ? 0.86 : (masc ? 0.98 : 0.92);
    final legX = legW / 2 + 0.02;
    final armX = torsoW / 2 + armW / 2 + 0.02;
    const shoulderY = 3.95;
    const headY = 4.62;
    final parts = <_Part>[];
    final dress = cfg.top == 5;

    // ---- legs and bottoms ----
    final legsBare = dress || cfg.bottom == 1 || cfg.bottom == 2;
    for (final side in [-1.0, 1.0]) {
      final x = side * legX;
      if (legsBare) {
        parts.add(_Part(_V(x, 1.0, 0), _V(legW, 2.0, torsoD * 0.95), skin));
      }
      if (!dress) {
        switch (cfg.bottom) {
          case 0: // jeans
            parts.add(
              _Part(_V(x, 1.15, 0), _V(legW + 0.04, 1.75, torsoD), bottomC),
            );
          case 1: // shorts
            parts.add(
              _Part(
                _V(x, 1.5, 0),
                _V(legW + 0.06, 1.0, torsoD + 0.04),
                bottomC,
              ),
            );
          case 3: // joggers
            parts.add(
              _Part(_V(x, 1.15, 0), _V(legW + 0.04, 1.75, torsoD), bottomC),
            );
            parts.add(
              _Part(
                _V(x, 0.44, 0),
                _V(legW + 0.1, 0.14, torsoD + 0.06),
                _shade(bottomC, 0.7),
                bias: 0.01,
              ),
            );
          case 4: // cargo: jeans with front pockets and cuffs
            parts.add(
              _Part(_V(x, 1.15, 0), _V(legW + 0.04, 1.75, torsoD), bottomC),
            );
            parts.add(
              _Part(
                _V(x, 1.35, torsoD / 2 + 0.03),
                _V(legW * 0.7, 0.5, 0.07),
                _shade(bottomC, 0.82),
                bias: 0.03,
              ),
            );
            parts.add(
              _Part(
                _V(x, 1.5, torsoD / 2 + 0.05),
                _V(legW * 0.7, 0.1, 0.05),
                _shade(bottomC, 0.65),
                bias: 0.04,
              ),
            );
            parts.add(
              _Part(
                _V(x, 0.44, 0),
                _V(legW + 0.1, 0.12, torsoD + 0.06),
                _shade(bottomC, 0.75),
                bias: 0.01,
              ),
            );
          default: // skirt: only a short under layer
            parts.add(
              _Part(
                _V(x, 1.9, 0),
                _V(legW + 0.02, 0.25, torsoD + 0.02),
                bottomC,
              ),
            );
        }
      }
      // ---- shoes ----
      switch (cfg.shoes) {
        case 1: // boots
          parts.add(
            _Part(
              _V(x, 0.42, 0.1),
              _V(legW + 0.1, 0.84, torsoD + 0.3),
              const Color(0xFF4A3426),
            ),
          );
          parts.add(
            _Part(
              _V(x, 0.04, 0.1),
              _V(legW + 0.12, 0.12, torsoD + 0.34),
              const Color(0xFF241812),
              bias: 0.01,
            ),
          );
        case 2: // slides
          parts.add(
            _Part(_V(x, 0.1, 0.12), _V(legW + 0.02, 0.2, torsoD + 0.3), skin),
          );
          parts.add(
            _Part(
              _V(x, 0.05, 0.12),
              _V(legW + 0.04, 0.1, torsoD + 0.34),
              _ink,
              bias: 0.01,
            ),
          );
          parts.add(
            _Part(
              _V(x, 0.24, 0.2),
              _V(legW + 0.04, 0.1, 0.38),
              _ink,
              bias: 0.02,
            ),
          );
        case 3: // hi-tops
          parts.add(
            _Part(_V(x, 0.34, 0.08), _V(legW + 0.1, 0.68, torsoD + 0.26), top),
          );
          parts.add(
            _Part(
              _V(x, 0.15, 0.3),
              _V(legW + 0.12, 0.3, 0.5),
              Colors.white,
              bias: 0.01,
            ),
          );
          parts.add(
            _Part(
              _V(x, 0.04, 0.1),
              _V(legW + 0.14, 0.1, torsoD + 0.36),
              const Color(0xFFE9E7E0),
              bias: 0.02,
            ),
          );
        default: // sneakers
          parts.add(
            _Part(
              _V(x, 0.2, 0.1),
              _V(legW + 0.08, 0.4, torsoD + 0.3),
              const Color(0xFFF4F3EE),
            ),
          );
          parts.add(
            _Part(
              _V(x, 0.05, 0.1),
              _V(legW + 0.1, 0.1, torsoD + 0.34),
              top,
              bias: 0.01,
            ),
          );
      }
    }
    if (dress || cfg.bottom == 2) {
      final flareC = dress ? top : bottomC;
      parts.add(
        _Part(
          _V(0, dress ? 1.55 : 1.7, 0),
          _V(
            torsoW + (dress ? 0.55 : 0.4),
            dress ? 1.0 : 0.8,
            torsoD + (dress ? 0.45 : 0.35),
          ),
          flareC,
          bias: 0.02,
        ),
      );
    }

    // ---- torso ----
    void torso(double y0, double y1, double w, Color c, {double bias = 0}) {
      parts.add(
        _Part(_V(0, (y0 + y1) / 2, 0), _V(w, y1 - y0, torsoD), c, bias: bias),
      );
    }

    if (cfg.top == 3) {
      // Stripes: alternate bands.
      for (var i = 0; i < 5; i++) {
        final y0 = 2.0 + i * 0.4;
        torso(y0, y0 + 0.4, torsoW, i.isEven ? top : const Color(0xFFF2F1EC));
      }
    } else if (fem) {
      torso(2.0, 3.0, torsoW - 0.22, top);
      torso(3.0, 4.0, torsoW, top);
    } else {
      torso(2.0, 4.0, torsoW, top);
    }
    switch (cfg.top) {
      case 1: // hoodie: hood, pocket, strings
        parts.add(
          _Part(
            _V(0, 4.08, -torsoD / 2 - 0.12),
            _V(torsoW * 0.62, 0.55, 0.45),
            _shade(top, 0.82),
          ),
        );
        parts.add(
          _Part(
            _V(0, 2.55, torsoD / 2 + 0.01),
            _V(torsoW * 0.62, 0.5, 0.06),
            _shade(top, 0.82),
            bias: 0.03,
          ),
        );
        parts.add(
          _Part(
            _V(-0.2, 3.65, torsoD / 2 + 0.02),
            _V(0.07, 0.6, 0.05),
            Colors.white,
            bias: 0.04,
          ),
        );
        parts.add(
          _Part(
            _V(0.2, 3.65, torsoD / 2 + 0.02),
            _V(0.07, 0.6, 0.05),
            Colors.white,
            bias: 0.04,
          ),
        );
      case 2: // jacket: collar and zip
        parts.add(
          _Part(
            _V(0, 3.96, 0),
            _V(torsoW + 0.04, 0.2, torsoD + 0.06),
            _shade(top, 0.78),
            bias: 0.03,
          ),
        );
        parts.add(
          _Part(
            _V(0, 3.0, torsoD / 2 + 0.01),
            _V(0.08, 2.0, 0.05),
            _shade(top, 0.6),
            bias: 0.04,
          ),
        );
        parts.add(
          _Part(
            _V(0, 3.0, 0),
            _V(torsoW * 0.3, 2.0, torsoD + 0.04),
            const Color(0xFFF2F1EC),
            bias: 0.02,
          ),
        );
      case 6: // overalls: bib and straps over a tee
        final bib = _shade(bottomC, 1.0);
        parts.add(
          _Part(
            _V(0, 2.65, 0),
            _V(torsoW * 0.62, 1.3, torsoD + 0.05),
            bib,
            bias: 0.03,
          ),
        );
        for (final side in [-1.0, 1.0]) {
          parts.add(
            _Part(
              _V(side * torsoW * 0.22, 3.62, 0),
              _V(0.2, 0.76, torsoD + 0.05),
              bib,
              bias: 0.03,
            ),
          );
        }
        parts.add(
          _Part(
            _V(0, 2.75, torsoD / 2 + 0.05),
            _V(torsoW * 0.36, 0.34, 0.05),
            _shade(bib, 0.8),
            bias: 0.05,
          ),
        );
      case 5: // dress belt
        parts.add(
          _Part(
            _V(0, 2.12, 0),
            _V(torsoW + 0.03, 0.14, torsoD + 0.04),
            _shade(top, 0.7),
            bias: 0.04,
          ),
        );
    }

    // ---- arms ----
    final sleeve = switch (cfg.top) {
      0 || 3 || 6 => 0.85,
      1 || 2 => 1.65,
      _ => 0.0,
    };
    const armLen = 1.95;
    final a = 0.07 + arms * 2.6;
    for (final side in [-1.0, 1.0]) {
      final pivot = _V(side * armX, shoulderY, 0);
      final rz = side * a;
      if (sleeve > 0) {
        parts.add(
          _Part(
            _V(side * armX, shoulderY - sleeve / 2, 0),
            _V(armW + 0.06, sleeve, armW + 0.06),
            top,
            pivot: pivot,
            rz: rz,
            bias: 0.01,
          ),
        );
      }
      final skinLen = armLen - sleeve;
      parts.add(
        _Part(
          _V(side * armX, shoulderY - sleeve - skinLen / 2, 0),
          _V(armW, skinLen, armW),
          skin,
          pivot: pivot,
          rz: rz,
        ),
      );
    }

    // ---- head ----
    parts.add(
      _Part(
        const _V(0, headY, 0),
        const _V(1.14, 1.12, 1.12),
        skin,
        head: true,
      ),
    );
    // Only caps and beanies cover the hair. Everything else (bow, crown,
    // ears, flower, headband, headphones) is mounted on the hair that is
    // actually there, so no accessory can ever leave a bald patch.
    final hidesHair = cfg.accessory == 1 || cfg.accessory == 6;
    final hairParts = _hair(headY, hair, hidesHair);
    parts.addAll(hairParts);
    parts.addAll(_accessory(headY, top, hair, hairParts));
    return parts;
  }

  /// Height of the hair above the head's centre at column ([x], [z]). A bare
  /// head tops out at 0.56.
  static double _topAt(List<_Part> hair, double hy, double x, double z) {
    var t = 0.56;
    for (final q in hair) {
      if ((x - q.c.x).abs() <= q.s.x / 2 && (z - q.c.z).abs() <= q.s.z / 2) {
        t = math.max(t, q.c.y - hy + q.s.y / 2);
      }
    }
    return t;
  }

  /// Highest hair over a square footprint of half-size [r] around the crown.
  static double _plateau(List<_Part> hair, double hy, double r) {
    var t = _topAt(hair, hy, 0, 0);
    for (final sx in [-r, r]) {
      for (final sz in [-r, r]) {
        t = math.max(t, _topAt(hair, hy, sx, sz));
      }
    }
    return t;
  }

  /// Widest the hair gets sideways between heights [y0] and [y1] (relative to
  /// the head's centre).
  static double _sideReach(List<_Part> hair, double hy, double y0, double y1) {
    var w = 0.57;
    for (final q in hair) {
      final lo = q.c.y - hy - q.s.y / 2, hi = q.c.y - hy + q.s.y / 2;
      if (hi < y0 || lo > y1) continue;
      w = math.max(w, q.c.x.abs() + q.s.x / 2);
    }
    return w;
  }

  List<_Part> _hair(double hy, Color hair, bool hide) {
    final h = hair;
    final dark = _shade(h, 0.85);
    _Part p(
      double x,
      double y,
      double z,
      double w,
      double hh,
      double d, {
      Color? c,
      double bias = 0.05,
      bool hat = false,
    }) => _Part(
      _V(x, hy + y, z),
      _V(w, hh, d),
      c ?? h,
      bias: bias,
      hatSensitive: hat,
    );
    final cap = [
      p(0, 0.5, 0, 1.24, 0.3, 1.24, hat: true),
      p(0, 0.18, -0.55, 1.24, 0.75, 0.2),
      p(-0.6, 0.2, -0.02, 0.1, 0.5, 1.0, c: dark),
      p(0.6, 0.2, -0.02, 0.1, 0.5, 1.0, c: dark),
      p(0, 0.44, 0.57, 1.18, 0.2, 0.12, hat: true),
    ];
    final List<_Part> list;
    switch (config.hair) {
      case 0:
        list = cap;
      case 1: // flat top
        list = [...cap, p(0, 0.78, 0, 1.2, 0.35, 1.2, hat: true)];
      case 2: // long
        list = [
          ...cap,
          p(0, -0.65, -0.58, 1.3, 1.9, 0.26),
          p(-0.66, -0.35, 0.0, 0.2, 1.4, 1.0),
          p(0.66, -0.35, 0.0, 0.2, 1.4, 1.0),
        ];
      case 3:
        list = const [];
      case 4: // bob
        list = [
          ...cap,
          p(0, -0.2, -0.58, 1.32, 1.0, 0.3),
          p(-0.66, -0.12, 0.0, 0.22, 0.9, 1.1),
          p(0.66, -0.12, 0.0, 0.22, 0.9, 1.1),
        ];
      case 5: // ponytail
        list = [
          ...cap,
          p(0, 0.35, -0.74, 0.3, 0.3, 0.3, c: dark),
          p(0, -0.35, -0.82, 0.34, 1.3, 0.34),
        ];
      case 6: // bun
        list = [...cap, p(0, 0.95, -0.1, 0.55, 0.5, 0.55, hat: true)];
      case 7: // afro
        list = [
          p(0, 0.45, -0.1, 1.65, 1.15, 1.6, bias: 0.04, hat: true),
          p(0, 0.05, -0.6, 1.5, 0.9, 0.5),
        ];
      case 8: // mohawk
        list = [
          p(0, 0.72, -0.05, 0.28, 0.55, 1.15, hat: true),
          p(0, 0.2, -0.58, 0.28, 0.7, 0.2),
        ];
      case 10: // pigtails
        list = [
          ...cap,
          for (final s in [-1.0, 1.0]) ...[
            p(s * 0.74, 0.32, -0.12, 0.26, 0.26, 0.26, c: dark),
            p(s * 0.8, -0.2, -0.12, 0.3, 0.9, 0.3),
          ],
        ];
      case 11: // spiky
        list = [
          ...cap,
          p(-0.4, 0.82, 0.05, 0.26, 0.4, 0.26, hat: true),
          p(0, 0.9, 0.05, 0.28, 0.56, 0.28, hat: true),
          p(0.4, 0.82, 0.05, 0.26, 0.4, 0.26, hat: true),
          p(-0.2, 0.84, -0.32, 0.26, 0.42, 0.26, hat: true),
          p(0.2, 0.84, -0.32, 0.26, 0.42, 0.26, hat: true),
        ];
      default: // side sweep
        list = [
          ...cap,
          p(-0.12, 0.35, 0.58, 1.0, 0.42, 0.12, hat: true),
          p(-0.5, 0.05, 0.58, 0.18, 0.5, 0.1),
        ];
    }
    return hide
        ? [
            for (final q in list)
              if (!q.hatSensitive) q,
          ]
        : list;
  }

  List<_Part> _accessory(
    double hy,
    Color top,
    Color hair,
    List<_Part> hairParts,
  ) {
    _Part p(
      double x,
      double y,
      double z,
      double w,
      double h,
      double d,
      Color c, {
      double bias = 0.08,
    }) => _Part(_V(x, hy + y, z), _V(w, h, d), c, bias: bias);
    double topAt(double x, double z) => _topAt(hairParts, hy, x, z);
    switch (config.accessory) {
      case 1: // cap
        return [
          p(0, 0.55, 0, 1.28, 0.32, 1.28, top),
          p(0, 0.38, 0.8, 1.0, 0.09, 0.6, _shade(top, 0.7)),
          p(0, 0.2, -0.57, 1.28, 0.34, 0.16, top),
        ];
      case 2: // shades
        return [
          p(0, 0.1, 0.58, 1.16, 0.26, 0.08, _ink),
          p(0, 0.1, 0.6, 0.18, 0.06, 0.06, _ink, bias: 0.09),
        ];
      case 3: // headphones, worn over whatever hair there is
        final reach = _sideReach(hairParts, hy, -0.3, 0.3);
        final ex = math.max(0.7, reach + 0.07);
        final bandY = _plateau(hairParts, hy, 0.6) + 0.06;
        final stemTop = bandY - 0.06;
        const stemBottom = 0.13;
        final stemH = stemTop - stemBottom;
        return [
          p(0, bandY, 0, ex * 2 + 0.04, 0.13, 0.22, _ink),
          p(-(ex - 0.04), stemBottom + stemH / 2, 0, 0.13, stemH, 0.22, _ink),
          p(ex - 0.04, stemBottom + stemH / 2, 0, 0.13, stemH, 0.22, _ink),
          p(-ex, 0, 0, 0.28, 0.6, 0.62, _ink),
          p(ex, 0, 0, 0.28, 0.6, 0.62, _ink),
          p(-(ex + 0.02), 0, 0, 0.3, 0.38, 0.4, top, bias: 0.1),
          p(ex + 0.02, 0, 0, 0.3, 0.38, 0.4, top, bias: 0.1),
        ];
      case 4: // crown, resting on top of the hair
        const gold = Color(0xFFFFC53D);
        final t = _plateau(hairParts, hy, 0.5);
        return [
          p(0, t + 0.01, 0, 1.02, 0.26, 1.02, gold),
          p(-0.37, t + 0.27, 0, 0.22, 0.3, 0.22, gold),
          p(0, t + 0.33, 0, 0.22, 0.42, 0.22, gold),
          p(0.37, t + 0.27, 0, 0.22, 0.3, 0.22, gold),
        ];
      case 5: // glasses
        return [
          p(-0.27, 0.1, 0.59, 0.42, 0.36, 0.05, _ink),
          p(0.27, 0.1, 0.59, 0.42, 0.36, 0.05, _ink),
          p(
            -0.27,
            0.1,
            0.62,
            0.3,
            0.24,
            0.05,
            const Color(0xFFBFE3FF),
            bias: 0.1,
          ),
          p(
            0.27,
            0.1,
            0.62,
            0.3,
            0.24,
            0.05,
            const Color(0xFFBFE3FF),
            bias: 0.1,
          ),
          p(0, 0.14, 0.6, 0.14, 0.06, 0.05, _ink, bias: 0.09),
        ];
      case 6: // beanie
        return [
          p(0, 0.5, 0, 1.3, 0.46, 1.3, top),
          p(0, 0.32, 0, 1.34, 0.16, 1.34, _shade(top, 0.75)),
          p(0, 0.86, 0, 0.3, 0.26, 0.3, _shade(top, 1.2)),
        ];
      case 7: // bow, tied on the front corner of the hair
        const bx = -0.34, bz = 0.28;
        final y = topAt(bx, bz) + 0.1;
        return [
          p(bx - 0.17, y, bz, 0.3, 0.3, 0.14, top),
          p(bx + 0.17, y, bz, 0.3, 0.3, 0.14, top),
          p(bx, y, bz, 0.14, 0.16, 0.18, _shade(top, 0.7), bias: 0.12),
        ];
      case 8: // cat ears
        const pink = Color(0xFFFF9DB5);
        return [
          for (final s in [-1.0, 1.0]) ...[
            p(
              s * 0.4,
              topAt(s * 0.4, -0.05) + 0.1,
              -0.05,
              0.34,
              0.26,
              0.22,
              hair,
            ),
            p(
              s * 0.4,
              topAt(s * 0.4, -0.05) + 0.3,
              -0.05,
              0.2,
              0.22,
              0.2,
              hair,
            ),
            p(
              s * 0.4,
              topAt(s * 0.4, -0.05) + 0.12,
              0.06,
              0.18,
              0.2,
              0.04,
              pink,
              bias: 0.1,
            ),
          ],
        ];
      case 9: // flower
        const petal = Color(0xFFFF7EB6);
        const gold = Color(0xFFFFC53D);
        const fx = 0.36, fz = 0.28;
        final y = topAt(fx, fz) + 0.14;
        return [
          p(fx - 0.14, y, fz, 0.17, 0.17, 0.08, petal),
          p(fx + 0.14, y, fz, 0.17, 0.17, 0.08, petal),
          p(fx, y - 0.14, fz, 0.17, 0.17, 0.08, petal),
          p(fx, y + 0.14, fz, 0.17, 0.17, 0.08, petal),
          p(fx, y, fz + 0.02, 0.16, 0.16, 0.08, gold, bias: 0.12),
        ];
      case 10: // headband, wrapped around the hair
        var half = 0.66, front = 0.66, back = -0.66;
        for (final q in hairParts) {
          final lo = q.c.y - hy - q.s.y / 2, hi = q.c.y - hy + q.s.y / 2;
          if (hi < 0.33 || lo > 0.5) continue;
          half = math.max(half, q.c.x.abs() + q.s.x / 2 + 0.04);
          front = math.max(front, q.c.z + q.s.z / 2 + 0.04);
          back = math.min(back, q.c.z - q.s.z / 2 - 0.04);
        }
        const by = 0.42;
        final mid = (front + back) / 2, len = front - back;
        return [
          p(0, by, front - 0.05, half * 2, 0.14, 0.1, top),
          p(0, by, back + 0.05, half * 2, 0.14, 0.1, top),
          p(-(half - 0.05), by, mid, 0.1, 0.14, len, top),
          p(half - 0.05, by, mid, 0.1, 0.14, len, top),
        ];
      default:
        return const [];
    }
  }

  // ---- rendering ---------------------------------------------------------

  static const _faces = <(_V, List<int>)>[
    (_V(0, 0, 1), [6, 7, 5, 4]),
    (_V(0, 0, -1), [3, 2, 0, 1]),
    (_V(1, 0, 0), [1, 3, 7, 5]),
    (_V(-1, 0, 0), [0, 2, 6, 4]),
    (_V(0, 1, 0), [2, 3, 7, 6]),
    (_V(0, -1, 0), [0, 1, 5, 4]),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final parts = _build();
    final hy = jump * 0.55;

    // Fit the figure (or just the head and shoulders) into the box.
    final double scale;
    final double focusY;
    if (crop) {
      scale = math.min(size.width, size.height) / (wide ? 3.9 : 2.25);
      focusY = wide ? 3.7 : 4.55;
    } else {
      scale = math.min(size.height / 6.9, size.width / 4.5);
      focusY = 2.85;
    }
    final cx = size.width / 2;
    final cy = size.height / 2;

    final sy = math.sin(yaw), cyw = math.cos(yaw);
    final sp = math.sin(pitch), cp = math.cos(pitch);
    final st = math.sin(tilt), ct = math.cos(tilt);

    _V world(_V p) {
      var q = _V(p.x, p.y + hy, p.z);
      // lean around the feet
      q = _V(q.x * ct - q.y * st, q.x * st + q.y * ct, q.z);
      // yaw about the vertical axis
      q = _V(q.x * cyw + q.z * sy, q.y, -q.x * sy + q.z * cyw);
      // pitch about the figure's middle
      final y0 = q.y - focusY;
      q = _V(q.x, y0 * cp - q.z * sp, y0 * sp + q.z * cp);
      return q;
    }

    Offset project(_V p) {
      final f = _camera / (_camera - p.z);
      return Offset(cx + p.x * f * scale, cy - p.y * f * scale);
    }

    Offset groundPoint(double x, double z) {
      final w = world(_V(x, -hy, z));
      return project(w);
    }

    // Soft shadow under the feet.
    if (shadow && !crop) {
      final c = groundPoint(0, 0);
      final k = 1 - 0.3 * jump;
      canvas.drawOval(
        Rect.fromCenter(
          center: c.translate(0, scale * 0.02),
          width: scale * 3.0 * k,
          height: scale * 0.55 * k,
        ),
        Paint()
          ..color = Colors.black.withValues(
            alpha: AppPalette.current.dark ? 0.5 : 0.22,
          )
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, scale * 0.12),
      );
    }

    // Where the camera sits in model space, for exact block ordering.
    final cam3 = () {
      // Undo the pitch, then the yaw, then the lean, for a camera at
      // (0, 0, _camera) in world space.
      final y = _camera * sp + focusY;
      final z = _camera * cp;
      final x = -z * sy;
      final zr = z * cyw;
      return _V(x * ct + y * st, -x * st + y * ct - hy, zr);
    }();

    // Transform every block, then draw far to near.
    final drawn = <({_Part part, List<_V> v, double depth, _V lo, _V hi})>[];
    for (final part in parts) {
      final hx = part.s.x / 2, hyy = part.s.y / 2, hz = part.s.z / 2;
      final v = <_V>[];
      var lo = const _V(1e9, 1e9, 1e9), hi = const _V(-1e9, -1e9, -1e9);
      for (var i = 0; i < 8; i++) {
        var p = _V(
          part.c.x + ((i & 1) != 0 ? hx : -hx),
          part.c.y + ((i & 2) != 0 ? hyy : -hyy),
          part.c.z + ((i & 4) != 0 ? hz : -hz),
        );
        if (part.pivot != null && part.rz != 0) {
          final o = p - part.pivot!;
          final cz = math.cos(part.rz), szn = math.sin(part.rz);
          p = _V(o.x * cz - o.y * szn, o.x * szn + o.y * cz, o.z) + part.pivot!;
        }
        lo = _V(math.min(lo.x, p.x), math.min(lo.y, p.y), math.min(lo.z, p.z));
        hi = _V(math.max(hi.x, p.x), math.max(hi.y, p.y), math.max(hi.z, p.z));
        v.add(world(p));
      }
      final c = world(_pivoted(part));
      drawn.add((part: part, v: v, depth: c.z + part.bias, lo: lo, hi: hi));
    }
    final order = _drawOrder(
      [for (final d in drawn) d.lo],
      [for (final d in drawn) d.hi],
      [for (final d in drawn) d.depth],
      cam3,
    );

    const light = _V(-0.45, 0.75, 0.5);
    final ln = math.sqrt(
      light.x * light.x + light.y * light.y + light.z * light.z,
    );
    final cam = const _V(0, 0, _camera);

    for (final di in order) {
      final d = drawn[di];
      final v = d.v;
      final center = _V(
        (v[0].x + v[7].x) / 2,
        (v[0].y + v[7].y) / 2,
        (v[0].z + v[7].z) / 2,
      );
      final faces = <({List<int> idx, double k, double z, int n})>[];
      for (final f in _faces) {
        final idx = f.$2;
        // Outward normal from the transformed geometry.
        final a = v[idx[0]], b = v[idx[1]], c = v[idx[2]];
        var n = _cross(b - a, c - b);
        final fc = _V((a.x + c.x) / 2, (a.y + c.y) / 2, (a.z + c.z) / 2);
        // Make it point away from the block's centre.
        final out = fc - center;
        if (n.x * out.x + n.y * out.y + n.z * out.z < 0) {
          n = _V(-n.x, -n.y, -n.z);
        }
        final nl = math.sqrt(n.x * n.x + n.y * n.y + n.z * n.z);
        if (nl == 0) continue;
        final toCam = cam - fc;
        if (n.x * toCam.x + n.y * toCam.y + n.z * toCam.z <= 0) continue;
        final dot = (n.x * light.x + n.y * light.y + n.z * light.z) / (nl * ln);
        final k = 0.66 + 0.4 * dot.clamp(-0.4, 1.0);
        faces.add((idx: idx, k: k, z: fc.z, n: faces.length));
      }
      // Dart's sort is not stable; the index keeps equal depths from flipping.
      faces.sort((a, b) {
        final c = a.z.compareTo(b.z);
        return c != 0 ? c : a.n.compareTo(b.n);
      });
      for (final f in faces) {
        final path = Path();
        for (var i = 0; i < 4; i++) {
          final o = project(v[f.idx[i]]);
          i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
        }
        path.close();
        final col = _shade(d.part.color, f.k);
        canvas.drawPath(
          path,
          Paint()
            ..color = col
            ..isAntiAlias = true,
        );
        // A hairline of the same colour hides anti-aliasing seams between
        // flush faces without bleeding over neighbouring blocks.
        canvas.drawPath(
          path,
          Paint()
            ..color = col
            ..style = PaintingStyle.stroke
            ..strokeWidth = scale * 0.022
            ..strokeJoin = StrokeJoin.round,
        );
      }
      if (d.part.head) {
        // Draw the features when the front face turns towards the camera.
        if (_frontVisible(v[6], v[7], v[4])) {
          _paintFace(
            canvas,
            project(v[6]),
            project(v[7]),
            project(v[4]),
            project(v[5]),
          );
        }
      }
    }

    // Soundwave rings from the mouth.
    if (rings.isNotEmpty && !crop) {
      final m = project(world(const _V(0, 4.4, 0.6)));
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

  /// Draw order for the blocks, far to near.
  ///
  /// Blocks are axis aligned boxes, so for two blocks that do not overlap there
  /// is a plane between them and whichever side the camera is on is in front.
  /// That is exact, and it does not change when the figure turns, which is what
  /// made the old centre-depth sort pop. Blocks that overlap (clothes on a
  /// body, hair on a head) fall back to centre depth plus their bias. A
  /// topological pass keeps the result consistent, with ties broken by index.
  static List<int> _drawOrder(
    List<_V> lo,
    List<_V> hi,
    List<double> depth,
    _V cam,
  ) {
    final n = lo.length;
    final after = List.generate(n, (_) => <int>[]);
    final indeg = List<int>.filled(n, 0);
    double get(_V v, int k) => k == 0 ? v.x : (k == 1 ? v.y : v.z);
    for (var i = 0; i < n; i++) {
      for (var j = i + 1; j < n; j++) {
        var first = 0; // -1: i first, 1: j first
        for (var k = 0; k < 3 && first == 0; k++) {
          final ihi = get(hi[i], k), jlo = get(lo[j], k);
          final jhi = get(hi[j], k), ilo = get(lo[i], k);
          final c = get(cam, k);
          if (ihi <= jlo) {
            first = c > (ihi + jlo) / 2 ? -1 : 1;
          } else if (jhi <= ilo) {
            first = c > (jhi + ilo) / 2 ? 1 : -1;
          }
        }
        if (first == 0) first = depth[i] <= depth[j] ? -1 : 1;
        if (first < 0) {
          after[i].add(j);
          indeg[j]++;
        } else {
          after[j].add(i);
          indeg[i]++;
        }
      }
    }
    final done = List<bool>.filled(n, false);
    final out = <int>[];
    for (var s = 0; s < n; s++) {
      var pick = -1;
      for (var i = 0; i < n; i++) {
        if (done[i] || indeg[i] != 0) continue;
        if (pick < 0 || depth[i] < depth[pick]) pick = i;
      }
      if (pick < 0) {
        // A cycle (possible only between overlapping blocks): break it.
        for (var i = 0; i < n; i++) {
          if (done[i]) continue;
          if (pick < 0 || depth[i] < depth[pick]) pick = i;
        }
      }
      done[pick] = true;
      out.add(pick);
      for (final j in after[pick]) {
        indeg[j]--;
      }
    }
    return out;
  }

  _V _pivoted(_Part p) {
    if (p.pivot == null || p.rz == 0) return p.c;
    final o = p.c - p.pivot!;
    final cz = math.cos(p.rz), s = math.sin(p.rz);
    return _V(o.x * cz - o.y * s, o.x * s + o.y * cz, o.z) + p.pivot!;
  }

  static _V _cross(_V a, _V b) =>
      _V(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x);

  /// The face is visible when its outward normal has a positive z (towards
  /// the camera) after the transform.
  bool _frontVisible(_V tl, _V tr, _V bl) {
    // Outward normal of the front face = (tr - tl) x (tl - bl) for this winding.
    final n = _cross(tr - tl, tl - bl);
    return n.z > 0;
  }

  void _paintFace(Canvas canvas, Offset tl, Offset tr, Offset bl, Offset br) {
    Offset at(double u, double v) {
      final top = Offset.lerp(tl, tr, u)!;
      final bot = Offset.lerp(bl, br, u)!;
      return Offset.lerp(top, bot, v)!;
    }

    final w = (tr - tl).distance;
    final fem = config.body == 1;
    final talk = mouth;
    final ink = Paint()
      ..color = _ink
      ..isAntiAlias = true;
    Path ellipse(double u, double v, double ru, double rv) {
      final path = Path();
      for (var i = 0; i < 20; i++) {
        final t = i / 20 * math.pi * 2;
        final o = at(u + math.cos(t) * ru, v + math.sin(t) * rv);
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      return path..close();
    }

    Path curve(double u0, double v0, double u1, double v1, double bend) {
      final c = at((u0 + u1) / 2, (v0 + v1) / 2 + bend);
      return Path()
        ..moveTo(at(u0, v0).dx, at(u0, v0).dy)
        ..quadraticBezierTo(c.dx, c.dy, at(u1, v1).dx, at(u1, v1).dy);
    }

    final stroke = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * 0.045;
    final squint = 1 - 0.55 * talk;
    final f = config.face;
    // Eyes
    final eyeRu = f == 4 || f == 5 ? 0.062 : 0.05;
    final eyeRv =
        (f == 4 || f == 5 ? 0.115 : (f == 2 ? 0.065 : 0.095)) * squint;
    if (f == 3) {
      canvas.drawPath(ellipse(0.3, 0.42, eyeRu, eyeRv), ink);
      canvas.drawPath(curve(0.62, 0.43, 0.78, 0.43, -0.07), stroke);
    } else {
      canvas.drawPath(ellipse(0.3, 0.42, eyeRu, eyeRv), ink);
      canvas.drawPath(ellipse(0.7, 0.42, eyeRu, eyeRv), ink);
    }
    if (f == 4 || f == 5) {
      final hl = Paint()..color = Colors.white;
      canvas.drawPath(ellipse(0.285, 0.39, 0.02, 0.035), hl);
      canvas.drawPath(ellipse(0.685, 0.39, 0.02, 0.035), hl);
    }
    if (f == 2) {
      canvas.drawPath(curve(0.2, 0.29, 0.4, 0.26, 0), stroke);
      canvas.drawPath(curve(0.6, 0.26, 0.8, 0.29, 0), stroke);
    }
    if (fem && f != 3) {
      final lash = Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w * 0.03;
      canvas.drawPath(curve(0.22, 0.34, 0.17, 0.28, 0), lash);
      canvas.drawPath(curve(0.78, 0.34, 0.83, 0.28, 0), lash);
    }
    if (f == 5) {
      final blush = Paint()
        ..color = const Color(0xFFFF7B8F).withValues(alpha: 0.45);
      canvas.drawPath(ellipse(0.17, 0.62, 0.075, 0.05), blush);
      canvas.drawPath(ellipse(0.83, 0.62, 0.075, 0.05), blush);
    }
    // Mouth
    if (talk > 0.05) {
      final rv = 0.05 + 0.12 * talk;
      canvas.drawPath(ellipse(0.5, 0.74, 0.14 + 0.05 * talk, rv), ink);
      if (talk > 0.4) {
        canvas.drawPath(
          ellipse(0.5, 0.74 + rv * 0.5, 0.09, rv * 0.45),
          Paint()..color = const Color(0xFFE5645F),
        );
      }
      return;
    }
    switch (f) {
      case 1: // grin
        final m = Path()
          ..moveTo(at(0.3, 0.66).dx, at(0.3, 0.66).dy)
          ..lineTo(at(0.7, 0.66).dx, at(0.7, 0.66).dy)
          ..quadraticBezierTo(
            at(0.5, 0.98).dx,
            at(0.5, 0.98).dy,
            at(0.3, 0.66).dx,
            at(0.3, 0.66).dy,
          );
        canvas.drawPath(m, ink);
        canvas.drawPath(
          Path()
            ..moveTo(at(0.34, 0.67).dx, at(0.34, 0.67).dy)
            ..lineTo(at(0.66, 0.67).dx, at(0.66, 0.67).dy)
            ..lineTo(at(0.63, 0.72).dx, at(0.63, 0.72).dy)
            ..lineTo(at(0.37, 0.72).dx, at(0.37, 0.72).dy)
            ..close(),
          Paint()..color = Colors.white,
        );
      case 2: // smirk
        canvas.drawPath(curve(0.4, 0.74, 0.64, 0.7, 0.03), stroke);
      case 4: // wow
        canvas.drawPath(ellipse(0.5, 0.76, 0.06, 0.08), ink);
      case 5: // sweet
        canvas.drawPath(curve(0.42, 0.72, 0.58, 0.72, 0.06), stroke);
      default: // happy / wink
        canvas.drawPath(curve(0.34, 0.7, 0.66, 0.7, 0.14), stroke);
    }
  }

  @override
  bool shouldRepaint(BlockyCharacterPainter old) =>
      old.jump != jump ||
      old.mouth != mouth ||
      old.arms != arms ||
      old.tilt != tilt ||
      old.yaw != yaw ||
      old.pitch != pitch ||
      old.crop != crop ||
      old.wide != wide ||
      old.config != config ||
      old.rings != rings;
}

/// The character with a gentle idle bounce and a slow sway. Drag it to turn it
/// all the way round when [interactive] is on.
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

class _IdleBlockyCharacterState extends State<IdleBlockyCharacter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  double _drag = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (widget.animate && !reduce) {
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
          final t = _c.value * 2 * math.pi;
          final wave = (math.sin(t) + 1) / 2;
          return CustomPaint(
            size: size,
            painter: BlockyCharacterPainter(
              jump: wave * 0.12,
              tilt: math.sin(t) * 0.015,
              yaw: -0.3 + math.sin(t) * 0.14 + _drag,
              config: widget.config,
            ),
          );
        },
      );
    }
    if (widget.interactive) {
      paint = GestureDetector(
        onHorizontalDragUpdate: (d) =>
            setState(() => _drag += d.delta.dx * 0.018),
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
          shape: BoxShape.circle,
          border: ring ? Border.all(color: AppColors.accent, width: 2.5) : null,
        ),
        child: ClipOval(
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
