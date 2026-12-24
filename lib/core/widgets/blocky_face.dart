part of 'blocky_character.dart';

/// The face of somebody who feels something: brows, lids, tears and a mouth
/// that follow a [Mood], in the style of the face the character was given.
extension on BlockyCharacterPainter {
  void _feelOn(List<Poly> out, V3 Function(V3) put, Mood m) {
    const cy = 4.62;
    final inside = put(const V3(0, cy, 0));
    V3 at(Offset o) =>
        put(V3(-0.57 + o.dx * 1.14, cy + 0.56 - o.dy * 1.12, 0.56));

    void shape(List<Offset> pts, Color c) {
      // Corners that fell together would leave it without a direction.
      final p = <Offset>[];
      for (final o in pts) {
        if (p.isEmpty || (o - p.last).distanceSquared > 1e-7) p.add(o);
      }
      while (p.length > 1 && (p.first - p.last).distanceSquared <= 1e-7) {
        p.removeLast();
      }
      if (p.length < 3) return;
      // The first three corners set its plane: start where it bends most.
      var best = 0, most = -1.0;
      for (var i = 0; i < p.length; i++) {
        final a = p[(i + 1) % p.length] - p[i];
        final b = p[(i + 2) % p.length] - p[(i + 1) % p.length];
        final turn = (a.dx * b.dy - a.dy * b.dx).abs();
        if (turn > most) (best, most) = (i, turn);
      }
      if (most < 1e-6) return;
      final q = Poly.from(
        [for (var i = 0; i < p.length; i++) at(p[(best + i) % p.length])],
        inside,
        c,
        Finish.flat,
      );
      if (q != null) out.add(q);
    }

    List<Offset> round(double u, double v, double ru, double rv) => [
      for (var i = 0; i < 14; i++)
        Offset(
          u + math.cos(i / 14 * math.pi * 2) * ru,
          v + math.sin(i / 14 * math.pi * 2) * rv,
        ),
    ];

    /// A line through [pts], [width] thick in the middle and [ends] of that at
    /// both ends.
    void line(List<Offset> pts, double width, Color c, {double ends = 1}) {
      final n = pts.length - 1;
      Offset side(int i) {
        final d = pts[math.min(i + 1, n)] - pts[math.max(i - 1, 0)];
        final k = math.sin(i / n * math.pi);
        return Offset(-d.dy, d.dx) /
            math.max(d.distance, 1e-6) *
            (width / 2 * (ends + (1 - ends) * k));
      }

      if (ends > .6) {
        for (final o in [pts.first, pts.last]) {
          shape(round(o.dx, o.dy, width / 2 * ends, width / 2 * ends), c);
        }
      }
      for (var i = 0; i < n; i++) {
        final a = side(i), b = side(i + 1);
        shape([pts[i] + a, pts[i + 1] + b, pts[i + 1] - b, pts[i] - a], c);
      }
    }

    List<Offset> bow(Offset a, Offset b, double bend, [int n = 8]) {
      final c = (a + b) / 2 + Offset(0, bend);
      return [
        for (var i = 0; i <= n; i++)
          () {
            final t = i / n, s = 1 - t;
            return a * (s * s) + c * (2 * s * t) + b * (t * t);
          }(),
      ];
    }

    final skin = config.skinColor, f = config.face;
    final fem = config.body == 1;
    final hair = Color.lerp(config.hairColorValue, _ink, .68)!;

    if (m.blush > .04 || f == 5 || f == 7 || f == 12 || f == 13) {
      final k = math.max(m.blush, .55);
      final c = Color.lerp(
        skin,
        const Color(0xFFFF6B86),
        .5 * (m.blush > .04 ? m.blush : k),
      )!;
      for (final u in [.155, .845]) {
        shape(round(u, .61, .085, .055), c);
        if (m.blush > .7) {
          // Two little strokes, as in a comic.
          final ink = Color.lerp(c, const Color(0xFFE23F66), .6)!;
          for (final d in [-.022, .022]) {
            line(
              [Offset(u + d - .01, .63), Offset(u + d + .01, .59)],
              .014,
              ink,
            );
          }
        }
      }
    }

    // --- the eyes
    final big = f == 7 || f == 12 || f == 9;
    final glossy = big || f == 4 || f == 5 || m.shine > .3;
    final ru0 = big ? .084 : (glossy ? .076 : .068);
    final rv0 = big ? .14 : (glossy ? .128 : .115);
    final open = m.open * (1 - blink);
    final gaze = Offset(look * .03, -m.up * .028);
    for (final side in [-1.0, 1.0]) {
      final u = .5 + side * .2;
      const v = .42;
      if (open < .16) {
        // Closed: bowed up when laughing, down at rest.
        line(
          bow(
            Offset(u - ru0 * 1.25, v + .02),
            Offset(u + ru0 * 1.25, v + .02),
            m.arc > 0 ? -.13 * m.arc : .03 - .05 * m.arc,
          ),
          .044,
          _ink,
        );
        if (fem && m.arc <= 0) {
          line(
            [
              Offset(u + side * ru0 * 1.2, v + .02),
              Offset(u + side * (ru0 * 1.2 + .045), v + .055),
            ],
            .024,
            _ink,
          );
        }
        continue;
      }
      final ru = ru0 * (1 + .32 * m.wide), rv = rv0 * open * (1 + .1 * m.wide);
      // The lids: everything above one line and below the other is hidden.
      double upper(double x) =>
          v -
          rv +
          2 * rv * (.62 * m.heavy) +
          // Down at the nose when angry, at the temple when sad.
          rv *
              (m.slant > 0
                  ? m.slant * (.55 - .5 * (x - u) * side / ru)
                  : -m.slant * (.45 + .5 * (x - u) * side / ru));
      double lower(double x) =>
          v + rv - rv * .75 * m.low * (1 - .45 * math.pow((x - u) / ru, 2));
      List<Offset> lidded(List<Offset> pts) => [
        for (final o in pts)
          Offset(
            o.dx,
            math.min(
              math.max(o.dy, upper(o.dx)),
              math.max(lower(o.dx), upper(o.dx)),
            ),
          ),
      ];
      final w = m.wide;
      if (w > .06) {
        shape(lidded(round(u, v, ru + .014, rv + .014)), _ink);
        shape(lidded(round(u, v, ru, rv)), Colors.white);
      }
      final pu = ru * (1 - .5 * w), pv = rv * (1 - .5 * w);
      final eye = Offset(u, v) + gaze * (1 + .5 * w);
      shape(lidded(round(eye.dx, eye.dy, pu, pv)), _ink);
      if ((glossy || m.shine > .3) && open > .5 && w < .6) {
        final k = .8 + .5 * m.shine;
        final top = math.max(eye.dy - pv * .42, upper(eye.dx) + .03);
        shape(round(eye.dx - pu * .3, top, .02 * k, .03 * k), Colors.white);
        if (m.shine > .3 && m.low < .6) {
          shape(
            round(eye.dx + pu * .34, eye.dy + pv * .3, .012 * k, .016 * k),
            Colors.white,
          );
        }
      }
      if (m.shine > .3 && m.tears > .3) {
        // Water standing in the eye.
        final y = lower(u) - .012;
        line(
          [Offset(u - ru * .7, y), Offset(u + ru * .7, y)],
          .026,
          const Color(0xFFA9DEFA),
        );
      }
      if (fem || f == 11) {
        final y = upper(u + side * ru);
        for (final (dx, dy) in [(.0, .0), (.02, .035)]) {
          line(
            [
              Offset(u + side * ru * .92, math.max(y, v - rv * .5) + dy),
              Offset(
                u + side * (ru + .05 + dx),
                math.max(y, v - rv * .5) - .05 + dy,
              ),
            ],
            .024,
            _ink,
          );
        }
      }
    }

    // --- the brows
    for (final side in [-1.0, 1.0]) {
      final up = .055 * m.lift + (side > 0 ? .06 * m.quirk : -.012 * m.quirk);
      final high =
          .42 -
          rv0 * math.max(.75, math.min(open, 1.25)) -
          .05 -
          (fem ? .012 : 0);
      final v = math.max(.09, high - up);
      final tilt = .05 * m.brow;
      line(
        bow(
          Offset(.5 + side * .095, v + tilt * 1.15),
          Offset(.5 + side * .3, v - tilt * .55 + (m.brow < 0 ? .012 : 0)),
          -.022 * (1 - m.brow.abs() * .4),
          5,
        ),
        fem ? .042 : .056,
        hair,
        ends: .55,
      );
    }

    if (f == 8) {
      final whisker = Color.lerp(skin, _ink, .7)!;
      for (final side in [-1.0, 1.0]) {
        for (final dv in [-.04, .04]) {
          line(
            [
              Offset(.5 + side * .34, .64 + dv),
              Offset(.5 + side * .46, .62 + dv * 2),
            ],
            .02,
            whisker,
          );
        }
      }
    }

    // --- the mouth
    final gape = math.max(m.gape, mouth * (.75 + .35 * m.gape));
    final half = (.175 + .025 * m.smile.abs()) * m.broad * (1 - .12 * mouth);
    final tremble = m.wobble * .012 * math.sin(clock * 21);
    const v0 = .74;
    final corner = v0 - .035 * m.smile;
    if (gape > .07) {
      final h = .035 + .12 * gape;
      // A smile is flat above and round below; grief is the other way round.
      final top = -h * (1 - math.max(0, m.smile)) * 1.25;
      final bottom = h * (1 - math.max(0, -m.smile) * .75) * 2;
      final l = Offset(.5 - half, corner + tremble);
      final r = Offset(.5 + half, corner - tremble);
      final roof = bow(l, r, top), floor = bow(l, r, bottom);
      shape([...roof, ...floor.reversed], const Color(0xFF3A1620));
      final low = floor[4].dy, high = roof[4].dy;
      if (gape > .3) {
        // The tongue, resting on the lower lip.
        final y = low - (low - high) * .2;
        final wide = half * .5;
        shape([
          Offset(.5 - wide, y),
          Offset(.5 - wide * .5, y - (low - high) * .16),
          Offset(.5 + wide * .5, y - (low - high) * .16),
          Offset(.5 + wide, y),
          Offset(.5 + wide * .55, low - .008),
          Offset(.5 - wide * .55, low - .008),
        ], const Color(0xFFE8646A));
      }
      if (m.teeth > .4) {
        final d = math.min(.034, (low - high) * .34);
        shape([
          Offset(roof[1].dx, roof[1].dy + .004),
          Offset(roof[3].dx, roof[3].dy + .004),
          Offset(roof[5].dx, roof[5].dy + .004),
          Offset(roof[7].dx, roof[7].dy + .004),
          Offset(roof[7].dx - .02, roof[7].dy + d),
          Offset(roof[1].dx + .02, roof[1].dy + d),
        ], Colors.white);
      }
    } else {
      final lip = f == 11 ? const Color(0xFFD7263D) : _ink;
      final width = f == 11 ? .064 : .046;
      if (m.wobble > .5) {
        // Lips that shake.
        const n = 12;
        line(
          [
            for (var i = 0; i <= n; i++)
              Offset(
                .5 - half + 2 * half * i / n,
                corner +
                    .17 * m.smile * (i / n) * (1 - i / n) * 2 +
                    .014 * math.sin(i * 1.9 + clock * 9),
              ),
          ],
          width,
          lip,
        );
      } else if (f == 8 && m.smile > .2) {
        line(
          bow(Offset(.5 - half, .71), const Offset(.5, .71), .06, 5),
          width,
          lip,
        );
        line(
          bow(const Offset(.5, .71), Offset(.5 + half, .71), .06, 5),
          width,
          lip,
        );
      } else {
        final skew = .02 * m.quirk;
        line(
          bow(
            Offset(.5 - half, corner + skew),
            Offset(.5 + half, corner - skew),
            .17 * m.smile,
          ),
          width,
          lip,
        );
      }
    }

    // --- what runs down a face
    const water = Color(0xFF7CC8F2), light = Color(0xFFD9F2FF);
    void drop(double u, double v, double k) {
      shape([
        Offset(u, v - .055 * k),
        Offset(u + .024 * k, v),
        Offset(u + .016 * k, v + .022 * k),
        Offset(u, v + .03 * k),
        Offset(u - .016 * k, v + .022 * k),
        Offset(u - .024 * k, v),
      ], water);
      shape(round(u - .006 * k, v + .004 * k, .007 * k, .01 * k), light);
    }

    if (m.tears > .15) {
      for (final (i, side) in const [-1.0, 1.0].indexed) {
        for (var n = 0; n < 2; n++) {
          final fall = (clock * .45 + i * .37 + n * .5) % 1;
          drop(
            .5 + side * (.23 + .03 * fall),
            .53 + .36 * fall * fall,
            m.tears * (fall < .12 ? fall / .12 : 1) * (1 - .3 * fall),
          );
        }
      }
    }
    if (m.sweat > .25) {
      final fall = (clock * .33) % 1;
      drop(.885, .2 + .22 * fall, 1.15 * m.sweat * (fall < .1 ? fall * 10 : 1));
    }
  }
}
