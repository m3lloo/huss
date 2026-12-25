part of 'food.dart';

// Everything that comes to a table: Hiromitsu and our own kitchen.

// --- the sushi counter ----------------------------------------------------------

/// The rice a slice lies on: [w] by [d], round at the corners.
Shaped _riceBed(double x, double z, double w, double d, double y, double h) =>
    _lathe(
      x,
      z,
      [
        (0, y),
        (.94, y),
        (1.04, y + h * .4),
        (.94, y + h * .84),
        (.7, y + h),
        (0, y + h),
      ],
      _white,
      n: 10,
      sx: w / 2,
      sz: d / 2,
      paint: (s, i) => (s + i) % 3 == 0 ? 0xE9E4DA : _white,
    );

/// A slice that hangs over both ends, with [stripe]s of fat across it.
Shaped _drape(
  double x,
  double z,
  double w,
  double d,
  double y,
  int c, {
  int? stripe,
  double t = .032,
}) => _form(c, (put) {
  final out = <Poly>[];
  // Where the colour changes, from one end to the other.
  final xs = stripe == null
      ? [-1.0, -.72, -.3, .3, .72, 1.0]
      : [-1.0, -.74, -.62, -.34, -.22, .1, .22, .54, .66, 1.0];
  double up(double u) => y + t - .055 * u * u * u * u - .012 * u * u;
  final side = d / 2, skew = stripe == null ? 0.0 : .09;
  V3 p(double u, double z1, double low) =>
      V3(x + (u + z1 * skew / side) * w / 2, up(u) - low, z + z1);
  void face(List<V3> v, V3 inside, int c) {
    final q = Poly.from(
      [for (final e in v) put(e)],
      put(inside),
      Color(0xFF000000 | c),
    );
    if (q != null) out.add(q);
  }

  for (var i = 0; i + 1 < xs.length; i++) {
    final a = xs[i], b = xs[i + 1], m = (a + b) / 2;
    final line = stripe != null && i.isOdd;
    final inside = V3(x + m * w / 2, up(m) - t / 2, z);
    face(
      [p(a, -side, 0), p(b, -side, 0), p(b, side, 0), p(a, side, 0)],
      inside,
      line ? stripe : c,
    );
    for (final s in [-side, side]) {
      face(
        [p(a, s, 0), p(b, s, 0), p(b, s, t), p(a, s, t)],
        inside,
        line ? _dark(stripe, .1) : _dark(c, .1),
      );
    }
  }
  for (final u in [-1.0, 1.0]) {
    face(
      [p(u, -side, 0), p(u, side, 0), p(u, side, t), p(u, -side, t)],
      V3(x, y, z),
      _dark(c, .12),
    );
  }
  return out;
});

/// Green mustard and pink ginger at the end of the board.
List<Box> _garnish(double x, double z) => [
  _lathe(
    x,
    z - .1,
    [(0, .05), (.04, .05), (.03, .08), (0, .1)],
    0x9CC25A,
    n: 7,
  ),
  for (var i = 0; i < 3; i++)
    _strip(
      x,
      .05 + i * .014,
      z + .08 + i * .016,
      0xF9B9B4,
      len: .09,
      wide: .07,
      turn: i * .9,
      seed: i,
    ),
];

FoodModel _nigiri(
  List<int> tops, {
  int? stripe,
  bool belt = false,
  int? dot,
  bool glaze = false,
  bool tail = false,
  int n = 8,
}) => FoodModel(
  [
    for (var i = 0; i < n; i++)
      () {
        final cols = n ~/ 2, w = 1.1 / cols;
        final x = -.61 + w * (i % cols + .5), z = i < cols ? -.16 : .16;
        final c = tops[i % tops.length];
        final long = math.min(.23, w * .84);
        return [
          _riceBed(x, z, long * .86, .19, .05, .09),
          _drape(x, z, long, .2, .135, c, stripe: stripe ?? _fat[c]),
          if (glaze) _bead(x, .165, z, .012, 0xF4E0B0),
          if (tail)
            for (final d in [-.4, .4])
              _sheet(
                const [(-.006, 0), (.006, 0), (.022, .06), (-.014, .06)],
                0,
                .012,
                0xE5502E,
                at: _to(x + long * .5, .1, z, turn: math.pi / 2 + d),
              ),
          if (belt) _m(x, z, long * .24, .215, .05, .132, _nori),
          if (dot != null)
            for (var k = 0; k < 3; k++)
              _bead(x + (k - 1) * .03, .162, z, .011, dot),
        ];
      }(),
  ],
  [..._plate(1.34, .7, _wood), ..._garnish(.58, 0)],
);

/// What runs through which fish.
const _fat = <int, int>{
  0xFF7F50: 0xFFC9A8,
  0xE5484D: 0xF2868A,
  0xFFB08A: 0xFFDCC8,
  0xFFE3D3: 0xFF8A5C,
};

FoodModel _gunkan(int a, int b, {bool long = false}) => FoodModel(
  [
    for (var i = 0; i < 6; i++)
      () {
        final x = -.42 + (i % 3) * .34, z = i < 3 ? -.16 : .16;
        return [
          _lathe(
            x,
            z,
            const [
              (0, .05),
              (1, .05),
              (1, .2),
              (.88, .2),
              (.88, .175),
              (0, .175),
            ],
            _nori,
            n: 12,
            sx: .135,
            sz: .1,
            cs: const [_nori, _nori, 0x33503F, 0x1B2C22, _white],
          ),
          if (long)
            for (var k = 0; k < 4; k++)
              _ball(
                x - .066 + k * .044,
                z,
                .03,
                .175,
                k.isEven ? a : b,
                n: 6,
                rings: 4,
                sz: 2.1,
                squash: .8,
              )
          else
            for (var k = 0; k < 11; k++)
              _bead(
                x + math.cos(k * 2.4) * .026 * math.sqrt(k),
                .172 + .014 * (1 - k / 11),
                z + math.sin(k * 2.4) * .019 * math.sqrt(k),
                .023,
                k % 3 == 0 ? _light(a, .35) : (k.isEven ? a : b),
                n: 5,
              ),
          if (!long) _leafAt(x + .07, .2, z - .05, turn: 1, tip: -.9, k: .5),
        ];
      }(),
  ],
  [..._plate(1.34, .7, _wood), ..._garnish(.56, 0)],
);

/// Eight slices with [cores] in the middle. [outer] is rice or nori, and [tops]
/// lie over them.
FoodModel _roll(
  List<int> cores, {
  bool riceOut = false,
  List<int> tops = const [],
  int? seeds,
  double k = 1,
}) => FoodModel(
  [
    for (var i = 0; i < 8; i++)
      () {
        final x = -.52 + (i % 4) * .29, z = i < 4 ? -.17 : .17, r = .125 * k;
        const y = .05, h = .16;
        return [
          _lathe(
            x,
            z,
            [
              (0, y),
              (r, y),
              (r * 1.02, y + h * .5),
              (r, y + h),
              (r * .9, y + h + .004),
              (0, y + h + .004),
            ],
            riceOut ? _white : _nori,
            n: 12,
            paint: (s, j) => s == 4
                ? _white
                : riceOut
                ? (seeds != null && (s + j * 2) % 5 == 0
                      ? seeds
                      : (s + j) % 3 == 0
                      ? 0xE9E4DA
                      : _white)
                : _nori,
          ),
          // Rice inside rice needs the leaf between them.
          if (riceOut)
            _lathe(
              x,
              z,
              [
                (r * .7, y + h),
                (r * .7, y + h + .008),
                (r * .6, y + h + .009),
                (0, y + h + .009),
              ],
              _nori,
              n: 10,
              cs: const [_nori, _nori, _white],
            ),
          for (final (j, c) in cores.indexed)
            () {
              final a = j * _tau / cores.length + .6;
              final o = cores.length == 1 ? 0.0 : r * .3;
              return _lathe(
                x + math.cos(a) * o,
                z + math.sin(a) * o,
                _can(r * .27, r * .25, y + h, .016),
                c,
                n: 6,
                cs: [c, c, _light(c, .2)],
              );
            }(),
          if (tops.isNotEmpty)
            _drape(
              x,
              z,
              r * 2.15,
              r * 1.5,
              y + h + .008,
              tops[i % tops.length],
              stripe: _light(tops[i % tops.length], .35),
              t: .028,
            ),
        ];
      }(),
  ],
  [..._plate(1.4, .76, _wood), ..._garnish(.6, 0)],
);

/// A cone of seaweed one holds, full to the brim.
_Bites _handRoll(double x, double z, int fish) {
  final at = _to(x, .1, z, tip: -.75);
  return [
    [
      _lathe(
        0,
        0,
        const [(0, -.05), (.03, -.02), (.095, .2), (.08, .2), (0, .16)],
        _nori,
        n: 10,
        cs: const [_nori, _nori, 0x33503F, 0x1B2C22],
        at: at,
      ),
    ],
    [_ball(0, 0, .074, .12, _white, n: 8, rings: 4, at: at)],
    [
      for (final (i, c) in [fish, 0x7DBF6B, fish].indexed)
        _tube(
          [V3(-.035 + i * .035, .16, 0), V3(-.05 + i * .05, .31, .01)],
          .02,
          c,
          at: at,
        ),
    ],
  ];
}

// --- bowls ------------------------------------------------------------------------

/// Two bowls of soup [c] with [noodle]s and what is [on] top, thing by thing.
FoodModel _soups(
  int c,
  List<List<Box> Function(double x)> on, {
  int bowl = 0xC23B3B,
  int? band,
  int? noodle,
  double thick = .015,
}) => FoodModel(
  _two(
    (x, who) => [
      _soup(x, 0, .235, .148, c),
      if (noodle != null)
        ..._nest(
          x,
          .01,
          .38,
          .36,
          .148,
          noodle,
          strands: thick > .015 ? 7 : 9,
          r: thick,
          seed: 5,
        ),
      for (final f in on) f(x),
    ],
  ),
  [
    for (final x in [-.42, .42]) _bowl(x, 0, bowl, band: band),
  ],
);

/// Two bowls of rice with something good over it.
FoodModel _rice(
  List<List<Box> Function(double x)> on, {
  int bowl = _ink,
  int? band,
  int rice = _white,
  double heap = .1,
}) => FoodModel(
  _two(
    (x, who) => [
      ..._mound(x, 0, .235, .13, heap, rice),
      for (final f in on) f(x),
    ],
  ),
  [
    for (final x in [-.42, .42]) _bowl(x, 0, bowl, band: band),
  ],
);

/// Sticks laid side by side with [on] each of them; balls, or bits of meat.
FoodModel _sticks(
  List<int> on, {
  int plate = _white,
  int n = 5,
  bool balls = false,
  int? sauce,
}) => FoodModel([
  for (var i = 0; i < n; i++)
    () {
      final x = -.44 + i * (.88 / (n - 1));
      return [
        _tube([V3(x, .085, .34), V3(x, .085, -.29)], .009, 0xE8CFA0, n: 4),
        for (final (j, c) in on.indexed)
          if (balls) ...[
            _ball(x, -.2 + j * .125, .064, .035, c, n: 9),
            if (sauce != null)
              _lathe(
                x,
                -.2 + j * .125,
                const [(.05, .13), (.034, .158), (0, .168)],
                sauce,
                n: 8,
                bump: (k) => .8 + .45 * _any(i * 5 + j + k),
              ),
          ] else if (c == _leaf)
            _lathe(
              0,
              0,
              _can(.034, .034, -.05, .1),
              0x9CCB6E,
              n: 7,
              cs: const [0xE4F0C4, 0x7DB84E, 0xE4F0C4],
              at: _to(x, .085, -.2 + j * .105, roll: math.pi / 2),
            )
          else
            _lump(
              x,
              -.2 + j * .105,
              .066,
              .035,
              j.isEven ? c : _light(c, .1),
              seed: i * 7 + j,
              sz: .85,
            ),
      ];
    }(),
], _plate(1.2, .74, plate));

/// [n] small things in two rows on a plate.
FoodModel _rows(
  int n,
  List<Box> Function(int i, double x, double z) one, {
  int plate = _white,
  double wide = 1.2,
  double deep = .74,
  double gap = .15,
  List<Box> more = const [],
}) {
  final cols = (n / 2).ceil();
  return FoodModel(
    [
      for (var i = 0; i < n; i++)
        one(
          i,
          -wide * .33 + (i % cols) * (wide * .66 / math.max(1, cols - 1)),
          i < cols ? -gap : gap,
        ),
    ],
    [..._plate(wide, deep, plate), ...more],
  );
}

/// A round one, cut into [n]: the [line] of a slice with its [cs], and what is
/// [on] each, where the middle of the slice is.
FoodModel _pie(
  _Line line,
  List<int> cs, {
  int n = 6,
  double size = .7,
  int plate = _white,
  double gap = .008,
  List<Box> Function(int i, double a, double x, double z)? on,
  double Function(int side)? bump,
  int sides = 18,
}) => FoodModel([
  for (var i = 0; i < n; i++)
    () {
      final a = (i + .5) * _tau / n;
      // The next slice is already pulled out a little.
      final o = i == n - 1 ? .05 : gap;
      final x = math.cos(a) * o, z = math.sin(a) * o;
      return [
        _lathe(
          x,
          z,
          line,
          cs.last,
          n: sides,
          from: i * _tau / n,
          to: (i + 1) * _tau / n,
          cs: cs,
          bump: bump,
        ),
        ...?on?.call(i, a, x, z),
      ];
    }(),
], _plate(size + .26, size + .26, plate));

/// The same thing for each of the two, on its own round plate.
FoodModel _each(
  _Bites Function(double x) food, {
  int plate = _white,
  double size = .7,
}) => FoodModel(_two((x, _) => food(x), .38), [
  for (final x in [-.38, .38]) _dish(x, 0, size / 2, size / 2, plate),
]);

// --- to drink ---------------------------------------------------------------------

/// A handle on the right of a cup.
Box _handle(double x, double y, double r, int c, {double z = 0}) => _tube(
  [
    for (var i = 0; i <= 5; i++)
      V3(
        x + math.sin(i / 5 * math.pi) * r * .9,
        y + math.cos(i / 5 * math.pi) * r,
        z,
      ),
  ],
  .016,
  c,
  caps: false,
);

/// What is left of a drink in a round cup, in four sips.
_Bites _sips(
  double x,
  double r0,
  double r1,
  double y,
  double h,
  int c, {
  int? low,
}) => [
  for (var i = 0; i < 4; i++)
    [
      _lathe(
        x,
        0,
        [
          if (i == 0) (0, y),
          (r0 + (r1 - r0) * i / 4, y + h * i / 4),
          (r0 + (r1 - r0) * (i + 1) / 4, y + h * (i + 1) / 4),
          (0, y + h * (i + 1) / 4),
        ],
        i == 0 ? low ?? c : c,
        n: 12,
        cs: i == 0
            ? [low ?? c, low ?? c, _light(low ?? c, .15)]
            : [i == 1 && low != null ? _mix(c, low, .4) : c, _light(c, .2)],
      ),
    ],
];

/// A glass round it: the foot, the rim, and light on its sides.
List<Box> _glass(
  double x,
  double r0,
  double r1,
  double h, [
  int c = 0xE6F1F6,
]) => [
  _lathe(x, 0, _can(r0 + .012, r0 + .012, 0, .03), c, n: 12),
  _lathe(
    x,
    0,
    [
      (r1, h - .035),
      (r1 + .01, h - .035),
      (r1 + .014, h),
      (r1 + .002, h),
      (r1 - .004, h - .035),
    ],
    c,
    n: 12,
  ),
  for (final a in [.5, 2.3, 3.6, 5.4])
    _tube(
      [
        V3(x + math.cos(a) * (r0 + .012), .02, math.sin(a) * (r0 + .012)),
        V3(x + math.cos(a) * (r1 + .01), h - .02, math.sin(a) * (r1 + .01)),
      ],
      .006,
      0xFFFFFF,
      n: 3,
      caps: false,
    ),
];

Box _straw(double x, double z, double y, double h, int c) => _tube(
  [
    V3(x, y, z),
    V3(x + h * .12, y + h * .78, z - h * .04),
    V3(x + h * .34, y + h, z - h * .04),
  ],
  .015,
  c,
  n: 5,
  paint: (s, k) => k.isEven ? c : _light(c, .55),
);

/// Two small cups with something hot.
FoodModel _teacups(int cup, int drink, {int? cup2, int? foam}) => FoodModel(
  [
    for (var i = 0; i < 4; i++)
      [
        for (final x in [-.26, .26]) ...[
          if (i < 3)
            _disc(x, 0, .09 + i * .013, .085 + i * .038, drink)
          else ...[
            _disc(x, 0, .135, .2, foam ?? _light(drink, .12)),
            for (var k = 0; k < 5; k++)
              _disc(
                x + _around(k * 2 + 1, .08),
                _around(k * 2 + 2, .08),
                .012,
                .202,
                _light(foam ?? drink, .5),
                n: 5,
              ),
          ],
        ],
      ],
  ],
  [
    for (final (x, c) in [(-.26, cup), (.26, cup2 ?? cup)]) ...[
      _dish(x, 0, .21, .21, _wood),
      _lathe(
        x,
        0,
        const [
          (0, .03),
          (.075, .03),
          (.08, .05),
          (.13, .08),
          (.15, .16),
          (.152, .25),
          (.138, .25),
          (.134, .16),
          (.09, .062),
          (0, .058),
        ],
        c,
        n: 14,
        paint: (s, i) => s == 4 && i % 5 == 0
            ? _light(c, .22)
            : s == 5
            ? _light(c, .3)
            : s > 5
            ? _dark(c, .1)
            : c,
      ),
    ],
  ],
);

/// Two mugs of cocoa.
FoodModel _mugs(int cup, int cup2, int drink) => FoodModel(
  [
    for (var i = 0; i < 3; i++)
      [
        for (final x in [-.26, .26])
          _disc(x, 0, .115, .09 + i * .06, i == 2 ? _light(drink, .1) : drink),
      ],
    [
      for (final x in [-.26, .26])
        for (var i = 0; i < 5; i++)
          _cut(
            .05,
            .04,
            .05,
            i.isEven ? 0xFFFFFF : 0xFFE3EC,
            _to(
              x + math.cos(i * 1.4) * .055,
              .205,
              math.sin(i * 1.4) * .055,
              turn: i * 1.1,
            ),
          ),
    ],
  ],
  [
    for (final (x, c) in [(-.26, cup), (.26, cup2)]) ...[
      _lathe(
        x,
        0,
        const [
          (0, 0),
          (.12, 0),
          (.138, .03),
          (.138, .27),
          (.13, .28),
          (.12, .27),
          (.116, .06),
          (0, .05),
        ],
        c,
        n: 14,
        paint: (s, i) => s == 3 || s == 4
            ? _light(c, .35)
            : s > 4
            ? _dark(c, .2)
            : c,
      ),
      _handle(x + .135, .14, .075, c),
    ],
  ],
);

/// Two tall glasses with ice in them.
FoodModel _glasses(
  int drink, {
  int? low,
  int? slice,
  int? top,
  int straw = 0xE5484D,
}) => FoodModel(
  [
    for (final (i, sip) in _two(
      (x, _) => _sips(x, .095, .125, .03, .4, drink, low: low),
      .26,
    ).indexed)
      [
        ...sip,
        if (i == 3)
          for (final x in [-.26, .26]) ...[
            _cube(x - .04, .4, .03, .07, 0xF2FBFF, .4),
            _cube(x + .045, .395, -.03, .06, 0xE3F4FC, 1.1),
          ],
      ],
    if (top != null)
      [
        for (final x in [-.26, .26])
          _lathe(x, 0, _bump(.115, .42, .07), top, n: 10),
      ],
  ],
  [
    for (final x in [-.26, .26]) ...[
      ..._glass(x, .095, .13, .5),
      if (slice != null) ..._citrus(x - .13, .47, .03, slice, turn: .4),
      _straw(x + .02, -.04, .06, .64, straw),
    ],
  ],
);

// --- kitchen helpers ----------------------------------------------------------------

/// Spaghetti turned to a little hill on a plate.
_Bites _pastaHill(double x, int c, {int seed = 1}) => [
  for (var i = 0; i < 4; i++)
    [
      _tube(
        [
          for (var k = 0; k <= 9; k++)
            () {
              final a = k * .82 + i * 1.7 + seed;
              final r = (.2 - i * .042) * (1 - .12 * math.sin(k * 1.7 + i));
              return V3(
                x + math.cos(a) * r,
                .05 + i * .038 + .01 * math.sin(k * 2.1),
                math.sin(a) * r,
              );
            }(),
        ],
        .024,
        i.isEven ? c : _dark(c, .07),
        n: 4,
        caps: false,
        under: false,
      ),
      _lathe(
        x,
        0,
        _bump(.17 - i * .035, .032 + i * .03, .055),
        _dark(c, .12),
        n: 9,
      ),
    ],
];

List<Box> _sauce(
  double x,
  double z,
  double r,
  double y,
  double h,
  int c, {
  int seed = 0,
}) => [
  _lathe(
    x,
    z,
    [(0, y), (r, y), (r * .82, y + h * .7), (r * .3, y + h), (0, y + h)],
    c,
    n: 11,
    bump: (i) => .78 + .4 * _any(seed + i),
    cs: [_dark(c), _dark(c, .1), c, _light(c, .08)],
  ),
];

/// A slice of toast.
Shaped _toast(
  double x,
  double y,
  double z,
  double w,
  double h,
  int c, {
  double turn = 0,
}) => _sheet(
  [
    (-w * .46, -w * .1),
    (-w * .52, -w * .32),
    (-w * .3, -w * .5),
    (w * .3, -w * .5),
    (w * .52, -w * .32),
    (w * .46, -w * .1),
    (w * .46, w * .46),
    (-w * .46, w * .46),
  ],
  0,
  h,
  _light(c, .3),
  side: _dark(c, .1),
  at: _to(x, y, z, turn: turn),
);

/// A stack of round, soft layers: colour, radius and height.
_Bites _stackOf(
  double x,
  List<(int, double, double)> layers, [
  double y = .034,
]) {
  var at = y;
  return [
    for (final (c, r, h) in layers)
      [
        _lathe(
          x,
          0,
          _pill(r, (at += h) - h, h),
          c,
          n: 14,
          cs: [c, _light(c, .2), _light(c, .35), _light(c, .12), c],
        ),
      ],
  ];
}

/// A burger, from the bun below to the bun on top.
_Bites _burger(double x, [double k = 1, double y = .034]) => [
  [_lathe(x, 0, _pill(.165 * k, y, .055 * k), _bun, n: 14)],
  [
    _lathe(
      x,
      0,
      _pill(.175 * k, y + .055 * k, .06 * k),
      0x6E3A20,
      n: 12,
      bump: (i) => .96 + .08 * _any(i),
    ),
    // The cheese runs over the edge.
    _sheet(
      [(-.17 * k, 0), (0, -.17 * k), (.17 * k, 0), (0, .17 * k)],
      0,
      .014 * k,
      0xFFC23A,
      at: _to(x, y + .114 * k, 0, turn: .4),
    ),
  ],
  [
    _lathe(
      x,
      0,
      [
        (0, y + .126 * k),
        (.19 * k, y + .122 * k),
        (.185 * k, y + .138 * k),
        (0, y + .142 * k),
      ],
      0x6FBF4A,
      n: 14,
      bump: (i) => i.isEven ? 1.03 : .9,
      cs: const [0x4F9A34, 0x8CD45E, 0x6FBF4A],
    ),
    for (final d in [-.07, .07])
      _lathe(
        x + d * k,
        .02,
        _can(.075 * k, .075 * k, y + .14 * k, .02 * k),
        _berry,
        n: 10,
      ),
  ],
  [
    _lathe(
      x,
      0,
      _bump(.172 * k, y + .16 * k, .125 * k),
      _gold,
      n: 14,
      cs: const [0xF6DDA8, _gold, _gold, 0xE09A48, 0xE8A655],
    ),
    for (var i = 0; i < 11; i++)
      () {
        final a = i * 2.4, r = .032 * k * math.sqrt(i + .4);
        return _bead(
          x + math.cos(a) * r,
          y + (.276 - .62 * r * r / (k * k) * 3.2) * k,
          math.sin(a) * r,
          .009 * k,
          _sesame,
        );
      }(),
  ],
];

/// Golden sticks of potato, lying about.
List<Box> _chips(double x, double y, double z, {int n = 9, int seed = 0}) => [
  for (var i = 0; i < n; i++)
    _cut(
      .026,
      .026,
      .15,
      i % 3 == 0 ? 0xFFDF7A : 0xF7C843,
      _to(
        x + _around(seed + i, .035),
        y + (i ~/ 3) * .022,
        z + _around(seed + i + 20, .02),
        turn: _around(seed + i + 40, .7),
      ),
    ),
];

/// One taco: a folded shell with everything in it, on its round side.
List<Box> _taco(double x, double z, int i, {double k = 1}) => [
  for (final s in [-1.0, 1.0])
    _sheet(
      [
        for (var j = 0; j <= 8; j++)
          (
            math.cos(math.pi * j / 8) * .19 * k,
            math.sin(math.pi * j / 8) * .19 * k,
          ),
      ],
      0,
      .012,
      s < 0 ? 0xE8B04A : 0xF6CB66,
      side: 0xD99A3A,
      at: _to(x, .036, z + s * .03 * k, tip: -math.pi / 2 + s * .22),
    ),
  _lump(x, z, .12 * k, .05, 0x7A4224, seed: i, sz: .5, squash: .75),
  for (var j = 0; j < 5; j++)
    _leafAt(
      x - .12 * k + j * .06 * k,
      .19 * k - (j - 2) * (j - 2) * .012 * k,
      z,
      turn: j * 1.1,
      k: .5 * k,
      c: j.isEven ? 0x6FBF4A : 0x4F9E3E,
    ),
  ..._bits(
    x,
    .2 * k,
    z,
    const [_berry, 0xFFC93A],
    n: 7,
    r: .075 * k,
    size: .016,
    seed: i,
  ),
];

/// Everything one eats at a table.
final _dishes = <String, FoodModel Function()>{
  // --- Hiromitsu ------------------------------------------------------------------
  'sushi': () => _nigiri(const [
    0xFF7F50,
    0xE5484D,
    0xF7C948,
    0xFFE3D3,
    0x8CCB6E,
    0xFFB08A,
  ], n: 12),
  'nsalmon': () => _nigiri(const [0xFF8450], stripe: 0xFFD0B4),
  'ntuna': () => _nigiri(const [0xC4283C], stripe: 0xDB5264),
  'nprawn': () => _nigiri(const [0xFFE3D3], stripe: 0xFF8A5C, tail: true),
  'neel': () =>
      _nigiri(const [0x7A3F1E], belt: true, stripe: 0xA8602E, glaze: true),
  'ntamago': () => _nigiri(const [0xFFD24D], belt: true),
  'nscallop': () => _nigiri(const [0xFFF3E0], dot: 0xFF9A3C),
  'noctopus': () => _nigiri(const [0xF0D5D2], stripe: 0xB0405A),
  'gsalmon': () => _gunkan(0xFF6A1E, 0xFF8A3D),
  'gurchin': () => _gunkan(0xF2A52E, 0xE58F1E, long: true),
  'california': () => _roll(
    const [0xFF7A6B, 0x9CC05A, 0xFFF3E0],
    riceOut: true,
    seeds: 0xFF8A3D,
  ),
  'salmonroll': () => _roll(const [0xFF8450, 0x9CC05A]),
  'spicytuna': () =>
      _roll(const [0xC4283C, 0xFF7A2E], riceOut: true, seeds: 0xE5484D),
  'cucumberroll': () => _roll(const [0x7DBF6B]),
  'rainbow': () => _roll(
    const [0xFF7A6B, 0x9CC05A],
    riceOut: true,
    tops: const [0xFF8450, 0xC4283C, 0x9CC05A, 0xFFE3D3, 0xF7C948],
  ),
  'dragon': () => _roll(
    const [0x7A3F1E, 0x7DBF6B],
    riceOut: true,
    tops: const [0x7FB044, 0x9CC05A],
  ),
  'prawnroll': () =>
      _roll(const [0xE9B65B, 0xFFA98A], riceOut: true, seeds: 0xE9B65B),
  'futomaki': () =>
      _roll(const [0xFFD24D, 0xFF7A6B, 0x4FA36B, 0xC9A88A], k: 1.14),
  'temaki': () => _each(
    (x) => [
      ..._handRoll(x - .11, .1, 0xFF8450),
      ..._handRoll(x + .12, .1, 0xC4283C),
    ],
    plate: _ink,
  ),
  'ramen': () => _soups(
    0xD9963F,
    [
      (x) => [_seaweed(x + .1, .13, -.2, turn: -.25)],
      (x) => _greens(x + .16, .15, .04, turn: 1.9),
      (x) => _pork(x - .12, .17, -.08, tip: .3),
      (x) => _pork(x - .02, .175, -.13, tip: .45),
      (x) => _naruto(x + .03, .19, .15, tip: .15),
      (x) => _egg(x - .11, .175, .11, turn: .5, tip: .12),
      (x) => _onion(x + .06, .2, .03),
    ],
    noodle: 0xF6DC8A,
    band: 0xFFF3DC,
  ),
  'misoramen': () => _soups(
    0xC27F3C,
    [
      (x) => [_seaweed(x - .1, .13, -.2, turn: .25)],
      (x) => _pork(x + .1, .17, -.1, tip: .35),
      (x) => _egg(x + .11, .175, .11, turn: -.5, tip: .12),
      (x) => _bits(
        x - .11,
        .18,
        .06,
        const [0xFFD84D, 0xFFC93A],
        n: 16,
        r: .075,
        size: .018,
      ),
      (x) => _onion(x + .01, .2, .03, n: 5),
      (x) => [_cube(x - .02, .2, -.02, .065, 0xFFE99A)],
    ],
    noodle: 0xF6DC8A,
    bowl: 0x3F6FA8,
    band: 0xFFFFFF,
  ),
  'spicyramen': () => _soups(
    0xC4301E,
    [
      (x) => _greens(x - .15, .15, .02, turn: -1.8),
      (x) => _pork(x + .11, .17, -.07, tip: .3),
      (x) => _sauce(x - .02, -.06, .09, .17, .05, 0x7A3420, seed: 4),
      (x) => _egg(x + .08, .175, .13, turn: -.3, tip: .1),
      (x) => [
        for (final (i, d) in const [-.1, -.02, .05].indexed)
          _tube(
            [
              V3(x + d, .2, .02),
              V3(x + d + .03, .212, .06),
              V3(x + d + .035, .2, .11),
            ],
            .014,
            0xE02B20,
            fat: (t) => 1.1 - .9 * t,
            at: _to(0, i * .006, 0),
          ),
      ],
      (x) => _onion(x - .02, .215, -.06, r: .06),
    ],
    noodle: 0xF2C96A,
    bowl: _ink,
    band: 0xE5484D,
  ),
  'udon': () => _soups(
    0xD9B878,
    [
      (x) => _greens(x + .14, .15, .06, turn: 1.6),
      // Two sheets of sweet fried tofu, and a prawn in batter.
      (x) => [
        _sheet(
          _three(.13),
          0,
          .035,
          0xD99A4A,
          side: 0xF0CE8A,
          at: _to(x - .1, .17, -.06, turn: .3, tip: .12),
        ),
      ],
      (x) => [..._battered(x + .03, .19, -.02, .26, turn: .5, seed: 3)],
      (x) => _naruto(x - .08, .185, .13, tip: .1),
      (x) => _onion(x + .04, .19, .14, n: 6),
    ],
    noodle: 0xFFF6E2,
    thick: .022,
    bowl: 0x5A7A6A,
  ),
  'soba': () => FoodModel(
    [
      ..._nest(
        -.2,
        0,
        .62,
        .44,
        .07,
        0x9A7A5E,
        strands: 12,
        bites: 6,
        r: .015,
        high: .07,
        other: 0x8A6A50,
      ),
      [
        for (var i = 0; i < 9; i++)
          _cut(
            .05,
            .004,
            .012,
            _nori,
            _to(
              -.2 + _around(i, .1),
              .155 + i * .002,
              _around(i + 30, .07),
              turn: i * 1.3,
            ),
          ),
      ],
      [
        _disc(.46, 0, .125, .105, 0x4A2A1A),
        ..._onion(.46, .106, 0, n: 4, r: .05),
      ],
    ],
    [
      _sheet(
        _card(.84, .6, .02),
        0,
        .03,
        0xB98A50,
        side: 0x7A5230,
        at: _to(-.2, 0, 0),
      ),
      for (var i = 0; i < 11; i++)
        _tube(
          [V3(-.57 + i * .074, .042, -.26), V3(-.57 + i * .074, .042, .26)],
          .013,
          0xE8CFA0,
          n: 4,
        ),
      _bowl(.46, 0, _ink, r: .16, h: .13, inner: 0x4A3A34),
    ],
  ),
  'yakisoba': () => FoodModel([
    ..._nest(
      -.02,
      0,
      .84,
      .5,
      .05,
      0xB8743A,
      strands: 15,
      bites: 6,
      r: .015,
      high: .1,
      other: 0xC98A4A,
    ),
    [
      for (var i = 0; i < 5; i++)
        _strip(
          -.24 + i * .13,
          .13,
          _around(i, .1),
          0xB56A44,
          turn: i * 1.0,
          seed: i,
        ),
    ],
    [
      for (var i = 0; i < 6; i++)
        _leafAt(
          -.28 + i * .11,
          .14,
          _around(i + 8, .12),
          turn: i * 1.7,
          k: .7,
          c: i.isEven ? 0xBFE09A : 0x7DBF6B,
        ),
      for (var i = 0; i < 5; i++)
        _cut(
          .09,
          .012,
          .02,
          0xF28C38,
          _to(-.2 + i * .1, .155, _around(i + 3, .12), turn: i * 1.2),
        ),
    ],
    [
      for (var i = 0; i < 7; i++)
        _tube(
          [
            V3(.02 + _around(i, .03), .16, -.02),
            V3(.02 + _around(i + 9, .06), .185, _around(i + 4, .05)),
          ],
          .007,
          0xE5304F,
          n: 3,
        ),
      ..._bits(-.02, .165, 0, const [0x3F7A3A], n: 12, r: .2, size: .007),
    ],
  ], _plate(1.16, .76, 0x3F6FA8)),
  'tempura': () => FoodModel(
    [
      [
        for (final x in [-.42, -.3])
          _lathe(
            0,
            0,
            _pill(.11, 0, .035),
            0xF0C070,
            n: 10,
            bump: (i) => .9 + .2 * _any(i),
            at: _to(x, .06, -.1, tip: -.35),
          ),
      ],
      [_leafAt(-.2, .07, -.14, turn: .4, tip: -.3, k: 1.9, c: 0x7FA84A)],
      for (var i = 0; i < 5; i++)
        [
          ..._battered(
            -.28 + i * .13,
            .06 + (i.isEven ? 0 : .02),
            .02,
            .42,
            seed: i * 3,
          ),
        ],
    ],
    [
      ..._plate(1.24, .72, _wood),
      _sheet(
        _card(.9, .52, .01),
        .05,
        .003,
        0xFFFFFF,
        at: _to(-.12, 0, 0, turn: .05),
      ),
      _bowl(.46, .06, _ink, r: .115, h: .1, inner: 0x5A3A24),
      _disc(.46, .06, .09, .1, 0x7A4A2A),
    ],
  ),
  'gyoza': () => _rows(8, (i, x, z) {
    final at = _to(x, .034, z, turn: .25);
    return [
      _lathe(
        0,
        -.03,
        const [(0, 0), (1, 0), (1.03, .035), (.72, .1), (.2, .125), (0, .125)],
        0xF4DCAA,
        n: 16,
        sx: .115,
        sz: .1,
        to: math.pi,
        // Fried brown below, folded on top.
        paint: (s, k) => s < 2
            ? (s == 0 ? 0x9A5A24 : 0xD99A4A)
            : k.isEven
            ? 0xF7E3B8
            : 0xE9C888,
        at: at,
      ),
      for (var k = 0; k < 5; k++)
        _tube(
          [V3(-.07 + k * .035, .124, -.022), V3(-.074 + k * .037, .085, .03)],
          .011,
          0xFBEBC8,
          n: 4,
          at: at,
        ),
    ];
  }, plate: 0x3F6FA8),
  'takoyaki': () => FoodModel(
    [
      for (var i = 0; i < 8; i++)
        () {
          final x = -.42 + (i % 4) * .28, z = i < 4 ? -.14 : .14;
          return [
            _ball(
              x,
              z,
              .112,
              .045,
              0xD2924A,
              n: 8,
              rings: 5,
              paint: (s, k) => (s + k) % 4 == 0 ? 0xB8742E : 0xD9A05B,
            ),
            _lathe(
              x,
              z,
              const [
                (.1, .175),
                (.106, .19),
                (.075, .25),
                (.03, .274),
                (0, .276),
              ],
              0x54240F,
              n: 8,
              bump: (k) => .82 + .36 * _any(i * 3 + k),
            ),
            for (final d in [-.025, .035])
              _tube(
                [
                  V3(x - .07, .245, z + d),
                  V3(x - .02, .272, z + d - .014),
                  V3(x + .03, .272, z + d + .014),
                  V3(x + .075, .24, z + d),
                ],
                .008,
                _cream,
                n: 3,
                caps: false,
              ),
            ..._bits(
              x,
              .268,
              z,
              const [0x4F9E3E],
              n: 5,
              r: .05,
              size: .007,
              seed: i,
            ),
            _leafAt(
              x + .02,
              .275,
              z,
              turn: i * 1.0,
              tip: -.9,
              k: .62,
              c: 0xF0C9A0,
            ),
          ];
        }(),
    ],
    [
      _sheet(_card(1.24, .66, .08), 0, .05, 0xF3DDB0, side: 0xD9B87A),
      for (final z in [-.32, .32]) _m(0, z, 1.06, .015, .05, .05, 0xE8CFA0),
    ],
  ),
  'okonomiyaki': () => _pie(
    const [
      (0, .034),
      (.36, .034),
      (.385, .06),
      (.37, .1),
      (.33, .112),
      (.3, .122),
      (0, .126),
    ],
    const [0xB8702E, 0xE0AC58, 0xE0AC58, 0xC98A3E, 0x5E2A12, 0x6B3216],
    size: .74,
    plate: _ink,
    sides: 24,
    on: (i, a, x, z) => [
      for (final r in [.11, .19, .27])
        _tube(
          [
            for (final d in [-.46, -.2, .1, .44])
              V3(x + math.cos(a + d) * r, .128, z + math.sin(a + d) * r),
          ],
          .009,
          _cream,
          n: 3,
          caps: false,
        ),
      ..._bits(
        x + math.cos(a) * .2,
        .126,
        z + math.sin(a) * .2,
        const [0x4F9E3E, 0x6FBF4A],
        n: 6,
        r: .07,
        size: .008,
        seed: i,
      ),
      _leafAt(
        x + math.cos(a) * .16,
        .13,
        z + math.sin(a) * .16,
        turn: i * 1.4,
        tip: -.7,
        k: .8,
        c: 0xF0C9A0,
      ),
    ],
  ),
  'katsu': () => _each(
    (x) => [
      ..._mound(x - .1, -.1, .16, .034, .12, _white),
      [
        ..._sauce(x + .02, .1, .21, .034, .03, 0x8A4A20, seed: 2),
        for (final (d, e) in const [(-.1, .16), (.1, .17)])
          _cube(x + d, .05, e, .055, 0xF28C38, d * 9),
        _cube(x + .01, .05, .2, .055, 0xE8C27A, 1),
      ],
      for (var i = 0; i < 5; i++)
        [
          _cut(
            .058,
            .055,
            .24,
            0xD08A34,
            _to(x - .07 + i * .07, .075, .02, roll: .35),
            side: 0xE0A04A,
          ),
          _cut(
            .004,
            .036,
            .2,
            0xF6DDC0,
            _to(x - .099 + i * .07, .088, .02, roll: .35),
          ),
        ],
    ],
  ),
  'gyudon': () => _rice(
    [
      (x) => [
        for (var i = 0; i < 4; i++)
          _strip(
            x + _around(i, .11),
            .215,
            _around(i + 5, .1),
            0x7A4028,
            turn: i * .9,
            seed: i,
            len: .19,
            wide: .08,
          ),
      ],
      (x) => [
        for (var i = 0; i < 4; i++)
          _strip(
            x + _around(i + 11, .1),
            .235,
            _around(i + 17, .1),
            0x8F4F32,
            turn: 1 + i * .8,
            seed: i + 4,
            len: .18,
            wide: .075,
          ),
      ],
      (x) => [
        for (var i = 0; i < 4; i++)
          _tube(
            [
              for (var k = 0; k <= 4; k++)
                V3(
                  x + _around(i + 2, .11) + math.cos(k * .7) * .045,
                  .258,
                  _around(i + 7, .1) + math.sin(k * .7) * .045,
                ),
            ],
            .009,
            0xF3E3C4,
            n: 4,
          ),
      ],
      (x) => [
        ..._onion(x - .08, .26, .09, n: 7, r: .05),
        for (var i = 0; i < 5; i++)
          _tube(
            [
              V3(x + .12, .24, .09),
              V3(x + .12 + _around(i, .05), .268, .09 + _around(i + 4, .05)),
            ],
            .007,
            0xF25C6E,
            n: 3,
          ),
      ],
      (x) => [
        _ball(
          x,
          0,
          .058,
          .245,
          _yolk,
          n: 10,
          squash: .85,
          paint: (s, i) => s == 3 && i == 1 ? 0xFFE0A0 : _yolk,
        ),
      ],
    ],
    band: 0xE5484D,
    heap: .06,
  ),
  'yakitori': () =>
      _sticks(const [0xB5652E, _leaf, 0xB5652E, _leaf, 0xB5652E], plate: _ink),
  'karaage': () => _rows(
    7,
    (i, x, z) => [
      _lump(x, z, .115, .034, i.isEven ? 0xC97A32 : 0xB8692A, seed: i, n: 8),
      _lump(x + .05, z + .03, .066, .09, 0xD98E3A, seed: i + 9),
    ],
    more: [
      _leafAt(.44, .04, .06, turn: .7, k: 2, c: 0x6FBF4A),
      _leafAt(.4, .045, .14, turn: 1.6, k: 1.7, c: 0x8CD45E),
      ..._wedge(.46, .06, .02),
    ],
  ),
  'teriyaki': () => _each(
    (x) => [
      ..._mound(x - .04, -.12, .15, .034, .11, _white),
      _broccoli(x + .17, .034, -.1, 1.3),
      for (var i = 0; i < 4; i++)
        [
          _cut(
            .07,
            .05,
            .2,
            0xB5521E,
            _to(x - .12 + i * .076, .04, .1, roll: .3, turn: .1),
            side: 0x8A3A14,
          ),
          _cut(
            .05,
            .004,
            .17,
            0xE08A3E,
            _to(x - .125 + i * .076, .092, .1, roll: .3, turn: .1),
          ),
        ],
      _bits(x, .1, .1, const [_sesame], n: 12, r: .13, size: .007),
    ],
    plate: _ink,
  ),
  'bento': () => FoodModel(
    [
      // Rice with a plum, black sesame round it.
      [
        _sheet(_card(.37, .18), .05, .06, _white, at: _to(-.42, 0, -.22)),
        _ball(-.42, -.22, .035, .105, 0xD9304A, n: 7, rings: 4),
        ..._bits(-.42, .108, -.22, const [_ink], n: 9, r: .07, size: .006),
      ],
      [
        _drape(0, -.22, .33, .16, .1, 0xFF8450, stripe: 0xFFD0B4, t: .04),
        _leafAt(.1, .1, -.2, turn: 1, c: 0x7FA84A),
      ],
      _broccoli(.36, .06, -.22, 1.1) + _broccoli(.48, .06, -.21),
      [
        for (final x in [-.52, -.42, -.32])
          _lathe(
            0,
            0,
            _can(.055, .055, -.045, .09),
            0xFFD24D,
            n: 10,
            cs: const [0xFFE58A, 0xF7C23A, 0xFFE58A],
            at: _to(x, .115, 0, turn: .3, tip: math.pi / 2),
          ),
      ],
      [
        for (final (i, x) in const [-.09, .02, .11].indexed)
          _lump(x, 0, .065, .06, 0xC97A32, seed: i),
      ],
      [
        _sheet(_card(.35, .17), .05, .055, 0xF6EFE0, at: _to(.42, 0, 0)),
        ..._onion(.42, .106, 0, n: 8),
      ],
      // Two little sausages cut like an octopus.
      [
        for (final x in [-.5, -.36]) ..._octopus(x, .06, .22),
      ],
      [
        for (var i = 0; i < 4; i++)
          ..._pod(
            -.12 + i * .08,
            .06 + (i.isEven ? 0 : .02),
            .22,
            turn: 1.3 + i * .2,
          ),
      ],
      [
        for (final x in [.32, .44, .54])
          ..._strawberry(x, .06, .22, k: 1.05, leaf: true),
      ],
    ],
    [
      _sheet(_card(1.34, .74, .05), 0, .05, 0x5A1418, side: 0x7A1F24),
      for (final x in [-.65, -.21, .21, .65])
        _m(x, 0, .022, .66, .05, .1, 0x9A2A30),
      for (final z in [-.345, -.11, .11, .345])
        _m(0, z, 1.24, .022, .05, .1, 0x9A2A30),
    ],
  ),
  'hotpot': () => FoodModel(
    [
      _soup(0, 0, .37, .2, 0xB87A42),
      _nest(
        .2,
        .16,
        .22,
        .18,
        .2,
        0xFFF6E2,
        strands: 5,
        bites: 1,
        r: .02,
      ).first,
      [
        for (var i = 0; i < 3; i++)
          _cube(-.22 + i * .07, .2, -.2 + i * .02, .08, 0xFBF6EA, .2 * i),
      ],
      [
        for (var i = 0; i < 5; i++)
          _leafAt(
            -.24 + i * .035,
            .22,
            .02 + i * .03,
            turn: -1 + i * .3,
            tip: -.4,
            k: 1.3,
            c: i.isEven ? 0xD8EBB0 : 0x7DBF6B,
          ),
      ],
      [
        for (var i = 0; i < 4; i++)
          _strip(
            .12 + i * .045,
            .215,
            -.18 + i * .045,
            0xB5452F,
            turn: .6,
            seed: i,
            len: .17,
            wide: .09,
          ),
      ],
      [
        for (final (x, z) in const [(-.02, -.05), (.07, .02), (-.06, .06)])
          _lathe(
            x,
            z,
            const [(0, .2), (.04, .2), (.036, .235), (0, .24)],
            0xF28C38,
            n: 10,
            bump: (i) => i.isEven ? 1 : .7,
          ),
      ],
      [
        for (final (x, z) in const [(-.06, .2), (.03, .23), (-.14, .24)])
          ..._mushroom(x, .2, z),
      ],
      _naruto(.26, .22, .02, tip: .2) + _onion(.1, .235, .12, n: 7),
    ],
    [
      _lathe(0, 0, _can(.24, .24, 0, .05), 0x8A6238, n: 14),
      _lathe(
        0,
        0,
        const [
          (0, .05),
          (.32, .05),
          (.41, .12),
          (.425, .24),
          (.395, .24),
          (.37, .12),
          (0, .1),
        ],
        0x4A3A34,
        n: 18,
        cs: const [0x4A3A34, 0x4A3A34, 0x5E4A42, 0x7A6258, 0x3A2C28, 0x3A2C28],
      ),
      for (final s in [-1.0, 1.0])
        _tube(
          [
            for (var i = 0; i <= 4; i++)
              V3(
                s * (.42 + .09 * math.sin(i / 4 * math.pi)),
                .2,
                -.09 + i * .045,
              ),
          ],
          .02,
          0x3A2C28,
        ),
    ],
  ),
  'miso': () => _soups(
    0xC08A48,
    [
      (x) => [
        for (var i = 0; i < 3; i++)
          _leafAt(
            x - .08 + i * .05,
            .15,
            -.09 + i * .03,
            turn: i * 1.0,
            k: 1.2,
            c: 0x2F6B3E,
          ),
      ],
      (x) => [
        for (var i = 0; i < 6; i++)
          _cube(
            x + math.cos(i * 1.1) * .1,
            .145,
            math.sin(i * 1.1) * .1,
            .06,
            0xFBF6EA,
            i * .6,
          ),
      ],
      (x) => _onion(x, .16, .02, n: 9, r: .1),
    ],
    bowl: 0x7A1F24,
    band: 0xD9A43A,
  ),
  'edamame': () => FoodModel(
    [
      for (var i = 0; i < 12; i++)
        [
          // Heaped up: the first ones on top, in the middle.
          ..._pod(
            math.cos(i * 2.4) * (.05 + i * .02),
            .19 - i * .0095,
            math.sin(i * 2.4) * (.04 + i * .014),
            turn: i * 1.9 + _around(i, .5),
            k: 1.5,
          ),
          if (i.isEven)
            ..._bits(
              math.cos(i * 2.4) * (.05 + i * .02),
              .247 - i * .0095,
              math.sin(i * 2.4) * (.04 + i * .014),
              const [0xFFFFFF],
              n: 3,
              r: .04,
              size: .007,
              seed: i,
            ),
        ],
    ],
    [
      _lathe(
        0,
        0,
        const [
          (0, 0),
          (.24, 0),
          (.37, .14),
          (.355, .15),
          (.25, .06),
          (0, .055),
        ],
        _ink,
        n: 16,
        sz: .8,
        cs: const [_ink, 0x3A3F4C, 0x5A6070, 0x353945, 0x353945],
      ),
    ],
  ),
  'mochi': () => FoodModel([
    for (final (x, c) in const [
      (-.29, 0x9CC77A),
      (.0, 0xFFF6EC),
      (.29, 0xFFB3CE),
    ])
      for (final s in [0.0, math.pi])
        [
          _lathe(
            x,
            0,
            const [
              (0, .05),
              (.115, .05),
              (.128, .1),
              (.104, .165),
              (.055, .195),
              (0, .2),
            ],
            c,
            n: 12,
            from: s,
            to: s + math.pi,
            cs: [c, c, c, _light(c, .3), _light(c, .5)],
          ),
          if (s > 0)
            ..._bits(x, .195, 0, [_light(c, .7)], n: 6, r: .05, size: .008),
        ],
  ], _plate(.96, .44, _wood)),
  'dango': () => _sticks(
    const [0xFFB3CE, 0xFFFDF6, 0x9CC77A, 0xFFB3CE],
    plate: _ink,
    n: 4,
    balls: true,
    sauce: 0xB8702E,
  ),
  'taiyaki': () => FoodModel([
    for (final (i, x) in const [-.27, .27].indexed) ..._fishCake(x, .036, i),
  ], _plate(1.12, .56, 0x3F6FA8)),
  'dorayaki': () => _each(
    (x) => [
      ..._stackOf(x, const [
        (0xB8702E, .19, .06),
        (0x4A1E18, .165, .035),
        (0xB8702E, .19, .065),
      ]),
      [
        _disc(x, 0, .125, .196, 0x9A5522),
        _lathe(x, 0, const [(.05, .197), (0, .2)], 0xC98A4A, n: 8),
      ],
    ],
    plate: _ink,
    size: .62,
  ),
  'matchacake': () => FoodModel([
    for (var i = 0; i < 4; i++)
      [
        for (final (k, c) in const [
          0x86AE48,
          _cream,
          0x9CC05A,
          _cream,
          0x86AE48,
        ].indexed)
          _m(-.3 + i * .2, 0, .165, .34, .05 + k * .055, .055, c),
        _sheet(
          _card(.165, .34, .008),
          .325,
          .014,
          0x6B9438,
          at: _to(-.3 + i * .2, 0, 0),
        ),
        if (i.isEven)
          ..._strawberry(-.3 + i * .2, .34, -.05, k: .9)
        else
          _swirl(
            -.3 + i * .2,
            -.05,
            .335,
            .035,
            .05,
            _cream,
            turns: 2,
            thick: .02,
          ),
      ],
  ], _plate(1.04, .54, _ink)),
  'mochiice': () => _rows(
    6,
    (i, x, z) {
      final c = const [0xFFB3CE, 0xA8E6CF, 0xFFF3DC, 0xC9A6F0][i % 4];
      return [
        _lathe(
          x,
          z,
          _bump(.125, .034, .17),
          c,
          n: 12,
          cs: [c, c, c, _light(c, .35), _light(c, .55)],
        ),
        ..._bits(
          x,
          .195,
          z,
          const [0xFFFFFF],
          n: 5,
          r: .05,
          size: .008,
          seed: i,
        ),
      ];
    },
    plate: _ink,
    wide: 1.04,
  ),
  'matcha': () => _teacups(0x4B5D4F, 0x7FAF4A, cup2: 0x6B4B3A, foam: 0xA8D070),
  'greentea': () => _teacups(0xE8E2D4, 0xB8C86A, cup2: 0xB8CCD8),
  'ramune': () =>
      FoodModel(_two((x, _) => _sips(x, .085, .085, .03, .3, 0xBFE8F8), .22), [
        for (final (x, c) in const [(-.22, 0x6CC0E8), (.22, 0xFF9DBF)]) ...[
          _lathe(x, 0, const [(0, 0), (.095, 0), (.095, .03)], c, n: 12),
          // The neck with the marble in it.
          _lathe(
            x,
            0,
            const [
              (.098, .3),
              (.092, .36),
              (.05, .4),
              (.062, .44),
              (.05, .48),
              (.05, .56),
              (.042, .56),
            ],
            0x9ADCF2,
            n: 12,
            cs: const [
              0xB8E8F6,
              0x9ADCF2,
              0x7FCBE8,
              0x9ADCF2,
              0xB8E8F6,
              0xE6F7FC,
            ],
          ),
          _ball(x, 0, .03, .53, 0xE6FBFF, n: 8, rings: 4),
          _lathe(
            x,
            0,
            const [(.0955, .11), (.0955, .25)],
            c,
            n: 12,
            paint: (s, i) => i % 4 == 0 ? 0xFFFFFF : c,
          ),
          for (final a in [.6, 2.4, 3.8, 5.5])
            _tube(
              [
                V3(x + math.cos(a) * .094, .02, math.sin(a) * .094),
                V3(x + math.cos(a) * .096, .32, math.sin(a) * .096),
              ],
              .007,
              0xFFFFFF,
              n: 3,
              caps: false,
            ),
        ],
      ]),
  'yuzu': () =>
      _glasses(0xFFE45C, low: 0xFFC93A, slice: 0xFFD23A, straw: 0x4FA36B),

  // --- from our own kitchen --------------------------------------------------------
  'omelette': () => FoodModel([
    for (var i = 0; i < 4; i++)
      [
        _lathe(
          0,
          -.06,
          const [
            (0, .034),
            (1, .034),
            (1.04, .08),
            (.86, .145),
            (.5, .175),
            (0, .18),
          ],
          0xFFD24D,
          n: 24,
          sx: .34,
          sz: .24,
          from: i * math.pi / 4,
          to: (i + 1) * math.pi / 4,
          cs: const [0xE8A93A, 0xF2BE45, 0xFFD763, 0xFFDF7A, 0xFFE48C],
        ),
        if (i == 1) ..._heart(0, .07, .16, .166, 0xE5304F),
        if (i == 2)
          ..._bits(-.12, .15, .06, const [0x4F9E3E], n: 6, r: .06, size: .009),
      ],
    [
      ..._broccoli(.32, .034, -.1),
      _lathe(.3, .12, _bump(.045, .034, .06), _berry, n: 8),
      _lathe(-.33, -.05, _bump(.045, .034, .06), _berry, n: 8),
    ],
  ], _plate(1.0, .76)),
  'onigiri': () => FoodModel(
    [
      for (final (i, x) in const [-.375, -.125, .125, .375].indexed)
        [
          _sheet(
            _three(.128, .22),
            0,
            .1,
            _white,
            side: 0xEFEAE0,
            top: .9,
            at: _to(x, .112, .05, tip: -math.pi / 2 + .1),
          ),
          _cut(.09, .125, .1, _nori, _to(x, .034, 0, tip: .1)),
          if (i.isEven) _bead(x, .222, .0, .019, 0xE5304F),
        ],
    ],
    [
      ..._plate(1.04, .5, _wood),
      for (final z in [.17, .19])
        _tube([V3(-.1, .06, z), V3(.4, .06, z)], .007, 0xF7D23A, n: 4),
    ],
  ),
  'pancakes': () => FoodModel([
    for (var i = 0; i < 4; i++)
      [
        _lathe(
          i.isEven ? .012 : -.012,
          0,
          _pill(.29 - i * .008, .034 + i * .072, .07),
          0xE8B25C,
          n: 16,
          cs: const [0xB8702E, 0xF7DDA0, 0xFBE8BC, 0xF0C878, 0xC98038],
        ),
      ],
    [
      // Syrup that runs down the side.
      _lathe(
        0,
        0,
        const [(.2, .322), (.21, .332), (0, .336)],
        0x9A4E14,
        n: 14,
        bump: (i) => .75 + .45 * _any(i + 2),
        cs: const [0x8A4210, 0xB8661E],
      ),
      for (final a in [.7, 1.7, 2.9])
        _tube(
          [
            V3(math.cos(a) * .2, .33, math.sin(a) * .2),
            V3(math.cos(a) * .295, .31, math.sin(a) * .295),
            V3(math.cos(a) * .305, .2 - a * .02, math.sin(a) * .305),
          ],
          .02,
          0xA8571A,
          n: 5,
        ),
      _cube(0, .334, 0, .1, 0xFFF0A8, .5),
      ..._strawberry(-.12, .33, .08, k: .9, leaf: true),
      for (final (x, z) in const [(.13, .05), (.1, .12)])
        _ball(x, z, .026, .33, 0x4A5AB8, n: 6, rings: 4),
    ],
  ], _plate(.86, .86)),
  'salad': () => FoodModel(
    [
      for (var i = 0; i < 7; i++)
        [
          for (var k = 0; k < 3; k++)
            _leafAt(
              math.cos(i * 1.1 + k) * (.09 + k * .06),
              .13 + k * .02 + (i % 2) * .02,
              math.sin(i * 1.1 + k) * (.09 + k * .06),
              turn: i * 1.3 + k * 2,
              tip: -.5 + k * .35,
              k: 1.7,
              c: const [0x5DB06F, 0x8CD45E, 0x4F9E3E][(i + k) % 3],
            ),
        ],
      [
        for (final (x, z) in const [
          (-.13, .1),
          (.1, .13),
          (.14, -.08),
          (-.06, -.13),
        ])
          _lathe(
            x,
            z,
            _bump(.05, .19, .045),
            _berry,
            n: 8,
            cs: const [_berry, _berry, 0xF25C5C, 0xF25C5C, 0xFF8A80],
          ),
      ],
      [
        for (final (i, (x, z)) in const [
          (.0, .05),
          (.15, .05),
          (-.16, -.03),
          (.03, -.05),
        ].indexed)
          _lathe(
            0,
            0,
            _can(.055, .055, 0, .014),
            0xDDF2B8,
            n: 10,
            cs: const [0x3F8F3E, 0x3F8F3E, 0xDDF2B8],
            at: _to(x, .21, z, tip: .3 - i * .15),
          ),
      ],
      [
        for (var i = 0; i < 6; i++)
          _cube(
            math.cos(i * 1.05) * .1,
            .225,
            math.sin(i * 1.05) * .1,
            .04,
            i.isEven ? 0xFFFDF5 : 0xE3B06C,
            i * 1.0,
          ),
      ],
    ],
    [
      _lathe(
        0,
        0,
        const [
          (0, 0),
          (.18, 0),
          (.3, .07),
          (.37, .19),
          (.35, .2),
          (.28, .09),
          (0, .05),
        ],
        0xC99A5E,
        n: 18,
        cs: const [0xA87A42, 0xB98A50, 0xC99A5E, 0xE8C48A, 0xB0824A, 0xB0824A],
      ),
    ],
  ),
  'pasta': () => FoodModel([
    ..._pastaHill(0, 0xF6D77A, seed: 3),
    _sauce(0, 0, .15, .19, .05, 0xD23A26, seed: 3),
    [
      for (final (x, z) in const [(-.07, .03), (.06, .05), (.01, -.07)])
        _lump(x, z, .05, .21, 0x7A3F22, seed: 3, squash: .9),
    ],
    [
      _leafAt(-.02, .29, .02, turn: .4, tip: -.3, k: .9),
      _leafAt(.04, .285, .0, turn: 1.8, tip: -.3, k: .9),
      ..._bits(0, .24, 0, const [0xFFF6D8], n: 9, r: .12, size: .01),
    ],
  ], _plate(.86, .86)),
  'curry': () => _each(
    (x) => [
      _sauce(x + .06, .04, .22, .034, .045, 0xA0561E, seed: 7),
      ..._mound(x - .1, -.04, .15, .034, .12, _white),
      [
        _cube(x + .06, .065, .12, .07, 0xF28C38, .3),
        _cube(x + .17, .06, .03, .065, 0xF28C38, 1),
      ],
      [
        _cube(x + .13, .06, -.08, .075, 0xEBCB7E, .7),
        _cube(x - .03, .06, .17, .07, 0xEBCB7E, .2),
      ],
      [
        _lump(x + .06, .02, .05, .06, 0x6E3A20, seed: 4),
        ..._bits(x + .08, .085, .05, const [0x6FBF4A], n: 6, r: .1, size: .014),
      ],
    ],
  ),
  'cake': () => _pie(
    const [
      (0, .034),
      (.3, .034),
      (.3, .1),
      (.3, .125),
      (.3, .19),
      (.31, .2),
      (.31, .235),
      (.27, .25),
      (0, .25),
    ],
    const [
      0xE9C080,
      0xF6D9A8,
      0xFF9DB8,
      0xF6D9A8,
      _cream,
      _cream,
      0xFFFFFF,
      0xFFFFFF,
    ],
    size: .64,
    sides: 24,
    on: (i, a, x, z) => [
      _swirl(
        x + math.cos(a) * .2,
        z + math.sin(a) * .2,
        .24,
        .035,
        .04,
        _cream,
        turns: 1.6,
        thick: .024,
      ),
      ..._strawberry(x + math.cos(a) * .2, .29, z + math.sin(a) * .2, k: .85),
    ],
  ),
  'brownies': () => _rows(
    6,
    (i, x, z) => [
      _sheet(
        _card(.25, .22, .012),
        0,
        .1,
        0x54281A,
        side: 0x4A2216,
        at: _to(x, .034, z, turn: _around(i, .15)),
      ),
      _sheet(
        _card(.24, .21, .03),
        0,
        .014,
        0x7A4026,
        at: _to(x, .134, z, turn: _around(i, .15)),
      ),
      ..._bits(
        x,
        .146,
        z,
        const [0xD9A46A, 0x3A1A10],
        n: 6,
        r: .08,
        size: .017,
        seed: i,
      ),
    ],
    wide: 1.06,
  ),
  'friedrice': () => _rice(
    [
      (x) => _bits(
        x,
        .2,
        0,
        const [0xF28C38, 0x6FBF4A, 0xFFD24D],
        n: 16,
        r: .16,
        size: .018,
      ),
      (x) => [
        for (var i = 0; i < 4; i++)
          _lump(
            x + math.cos(i * 1.6) * .1,
            math.sin(i * 1.6) * .1,
            .036,
            .215,
            0xFFD763,
            seed: i,
          ),
      ],
      (x) => [
        ..._prawn(x - .06, .228, .03),
        ..._prawn(x + .08, .226, -.04, turn: 2.4),
      ],
      (x) => _onion(x, .24, .04, n: 7, r: .11),
    ],
    bowl: 0x3F6FA8,
    band: 0xFFFFFF,
    rice: 0xF3D58E,
  ),
  'omurice': () => _each(
    (x) => [
      for (var i = 0; i < 4; i++)
        [
          _lathe(
            x,
            -.01,
            const [
              (0, .034),
              (.96, .034),
              (1.04, .09),
              (.84, .16),
              (.45, .2),
              (0, .205),
            ],
            0xFFD24D,
            n: 16,
            sx: .235,
            sz: .155,
            from: i * _tau / 4,
            to: (i + 1) * _tau / 4,
            cs: const [0xE0502E, 0xF2BE45, 0xFFD763, 0xFFDF7A, 0xFFE48C],
          ),
          if (i == 1)
            _tube(
              [
                for (var k = 0; k <= 8; k++)
                  V3(
                    x - .14 + k * .035,
                    .205 - math.pow((k - 4) * .035, 2) * 3.0,
                    .02 + (k.isEven ? -.045 : .045),
                  ),
              ],
              .013,
              0xE5304F,
              n: 4,
            ),
        ],
      [
        _leafAt(x + .2, .05, .16, turn: .6, k: 1.1),
        _lathe(x - .22, .15, _bump(.04, .034, .055), _berry, n: 8),
      ],
    ],
  ),
  'burgers': () => _each(
    (x) => [
      ..._burger(x - .05, 1.02),
      _chips(x + .2, .036, .06, seed: x < 0 ? 0 : 7),
    ],
  ),
  'pizza': () => _pie(
    const [
      (0, .03),
      (.42, .03),
      (.445, .055),
      (.43, .088),
      (.385, .088),
      (.37, .066),
      (.33, .068),
      (0, .07),
    ],
    const [
      0xC98A3E,
      0xD99A4A,
      0xE3A857,
      0xE8B56A,
      0xD99A4A,
      0xC8382A,
      0xFFCB52,
    ],
    n: 8,
    size: .86,
    sides: 24,
    plate: 0xB98552,
    on: (i, a, x, z) => [
      _lathe(
        x + math.cos(a) * .25,
        z + math.sin(a) * .25,
        const [(.056, .068), (.056, .08), (.045, .078), (0, .078)],
        0xC4301E,
        n: 9,
        cs: const [0x9A2418, 0xB02A1C, 0xD04030],
      ),
      if (i.isOdd)
        _lathe(
          x + math.cos(a - .15) * .14,
          z + math.sin(a - .15) * .14,
          const [(.036, .068), (.036, .079), (0, .078)],
          0xC4301E,
          n: 8,
        ),
      if (i.isEven)
        _leafAt(
          x + math.cos(a) * .14,
          .074,
          z + math.sin(a) * .14,
          turn: i * 1.0,
          tip: -.12,
          k: .6,
          c: 0x3F8F3E,
        ),
      ..._bits(
        x + math.cos(a + .2) * .3,
        .068,
        z + math.sin(a + .2) * .3,
        const [0xFFE9A0],
        n: 3,
        r: .04,
        size: .014,
        seed: i,
      ),
    ],
  ),
  'spaghetti': () => _each(
    (x) => [
      ..._pastaHill(x, 0xF6D77A),
      _sauce(x, 0, .13, .19, .04, 0xD23A26, seed: 5),
      [
        _lump(x - .06, .03, .055, .205, 0x7A3F22, seed: 1, squash: .95),
        _lump(x + .07, -.02, .055, .205, 0x86482A, seed: 2, squash: .95),
        _lump(x + .0, .1, .05, .185, 0x7A3F22, seed: 6, squash: .95),
      ],
      [
        _leafAt(x, .285, .0, turn: .5, tip: -.3, k: .8),
        ..._bits(x, .24, 0, const [0xFFF6D8], n: 6, r: .1, size: .01),
      ],
    ],
  ),
  'carbonara': () => _each(
    (x) => [
      ..._pastaHill(x, 0xFBE9AE),
      [
        for (var i = 0; i < 6; i++)
          _strip(
            x + math.cos(i * 1.05) * .09,
            .19,
            math.sin(i * 1.05) * .09,
            0xC9604E,
            turn: i * 1.0,
            len: .075,
            wide: .04,
            seed: i,
          ),
      ],
      [
        _ball(x, 0, .045, .2, _yolk, n: 9, squash: .85),
        ..._bits(x, .21, 0, const [_ink, 0xFFFFFF], n: 10, r: .12, size: .007),
      ],
    ],
    plate: 0x3F6FA8,
  ),
  'tacotable': () => FoodModel(
    [
      for (var i = 0; i < 4; i++)
        _turned(_taco(0, 0, i, k: .95), -.42 + i * .27, 0, 1.2),
    ],
    [..._plate(1.26, .7, 0x3F8FBF), ..._wedge(.5, .04, .2)],
  ),
  'sandwich': () => _rows(
    4,
    (i, x, z) => _triangle(x, z, i, const [0xFFC93A, 0x6FBF4A, _berry]),
    wide: 1.1,
  ),
  'grilledcheese': () => _rows(
    4,
    (i, x, z) => [
      ..._triangle(x, z, i, const [0xFFB92E], toasted: true),
      for (final d in [-.05, .04])
        _tube(
          [
            V3(x + d, .1, z + .075),
            V3(x + d + .01, .06, z + .1),
            V3(x + d, .042, z + .115),
          ],
          .016,
          0xFFC23A,
          n: 5,
        ),
    ],
    wide: 1.1,
  ),
  'steak': () => _each(
    (x) => [
      for (var i = 0; i < 4; i++)
        [
          _lathe(
            x - .02,
            -.07,
            _pill(1, .034, .075),
            0x5E2C1C,
            n: 16,
            sx: .21,
            sz: .13,
            from: i * _tau / 4,
            to: (i + 1) * _tau / 4,
            bump: (k) => .93 + .12 * _any(k),
            cs: const [0x5E2C1C, 0x6E3422, 0xC4564A, 0x7A3A26, 0x6A3220],
          ),
          // The marks of the grill.
          _cut(
            .012,
            .004,
            .13,
            0x32150E,
            _to(x - .125 + i * .07, .109, -.07, turn: .6),
          ),
        ],
      [
        for (var i = 0; i < 4; i++)
          _tube(
            [
              V3(x + .02 + i * .032, .046, .1),
              V3(x + .05 + i * .032, .05, .25),
            ],
            .013,
            i.isEven ? 0x6FAF4A : 0x5A9A3C,
            fat: (t) => t < .7 ? .85 : 1.25,
          ),
      ],
      _chips(x - .13, .036, .16, n: 9, seed: 3),
      [
        _lathe(
          x,
          -.07,
          const [(.045, .11), (.04, .135), (0, .138)],
          0xFFF0A8,
          n: 8,
        ),
        ..._bits(x, .136, -.07, const [0x4F9E3E], n: 4, r: .02, size: .007),
      ],
    ],
  ),
  'roast': () => FoodModel([
    [
      for (final (x, z) in const [(-.42, -.1), (-.36, .15), (.42, .12)])
        _lump(x, z, .075, .034, 0xE8C070, seed: 4),
    ],
    [
      for (final (x, z, t) in const [
        (-.44, .05, .6),
        (.4, -.12, -.5),
        (.3, .2, 1.2),
      ])
        _tube(
          [const V3(-.06, .03, 0), const V3(.07, .03, 0)],
          .035,
          0xF28C38,
          fat: (t) => 1.1 - .7 * t,
          at: _to(x, .036, z, turn: t),
        ),
    ],
    [
      _leafAt(-.3, .05, -.2, turn: 1, k: 1.4, c: 0x3F8536),
      _leafAt(.24, .05, -.23, turn: 2, k: 1.4, c: 0x3F8536),
      _leafAt(.1, .05, .25, turn: .3, k: 1.3, c: 0x4F9E3E),
    ],
    // Two legs with their bones, two wings, and the rest.
    [
      for (final s in [-1.0, 1.0]) ...[
        _tube(
          [V3(s * .1, .12, .1), V3(s * .19, .15, .17), V3(s * .22, .17, .22)],
          .062,
          0xB5652A,
          n: 7,
          fat: (t) => 1.1 - .55 * t,
        ),
        _tube([V3(s * .22, .17, .22), V3(s * .25, .19, .27)], .016, 0xFBF3E2),
      ],
    ],
    [
      for (final s in [-1.0, 1.0])
        _tube(
          [V3(s * .2, .15, -.1), V3(s * .27, .11, .0), V3(s * .22, .1, .07)],
          .038,
          0xC47632,
          n: 6,
          fat: (t) => 1 - .4 * t,
        ),
    ],
    for (final s in [0.0, math.pi])
      [
        _lathe(
          0,
          -.02,
          const [
            (0, .034),
            (.72, .036),
            (1, .11),
            (.96, .19),
            (.68, .265),
            (.3, .295),
            (0, .3),
          ],
          0xC98040,
          n: 14,
          sx: .22,
          sz: .2,
          from: s,
          to: s + math.pi,
          cs: const [
            0xA85E28,
            0xB5682C,
            0xC47632,
            0xD28A44,
            0xDE9C58,
            0xE4A866,
          ],
        ),
      ],
  ], _plate(1.2, .76)),
  'salmonplate': () => _each(
    (x) => [
      ..._mound(x - .13, -.12, .12, .034, .1, _white),
      [
        for (var i = 0; i < 4; i++)
          _tube(
            [
              V3(x + .06 + i * .034, .046, -.2),
              V3(x + .08 + i * .034, .05, -.06),
            ],
            .013,
            i.isEven ? 0x6FAF4A : 0x5A9A3C,
          ),
      ],
      for (final d in [-.075, .075])
        [
          // A fillet: its skin, the meat, and the pale lines through it.
          _sheet(
            _card(.142, .22, .03),
            .034,
            .014,
            0x8A8F9A,
            at: _to(x + d, 0, .09),
          ),
          _sheet(
            _card(.14, .216, .03),
            .048,
            .062,
            0xFF8450,
            side: 0xF27440,
            top: .9,
            at: _to(x + d, 0, .09),
          ),
          for (var k = 0; k < 4; k++)
            _tube(
              [
                V3(x + d - .054, .108, .022 + k * .045),
                V3(x + d, .111, .034 + k * .045),
                V3(x + d + .054, .108, .022 + k * .045),
              ],
              .006,
              0xFFC9A8,
              n: 3,
            ),
        ],
      _citrus(x, .15, .1, 0xFFD23A, turn: .4),
    ],
  ),
  'adobo': () => _each(
    (x) => [
      ..._mound(x - .12, -.03, .15, .034, .13, _white),
      _sauce(x + .1, .03, .18, .034, .025, 0x4A2010, seed: 9),
      [
        _lump(x + .07, -.07, .08, .045, 0x7A3A1C, seed: 2),
        _lump(x + .17, .0, .07, .045, 0x8A4622, seed: 3),
      ],
      [
        _lump(x + .08, .1, .08, .045, 0x8A4622, seed: 5),
        ..._bits(
          x + .1,
          .115,
          .02,
          const [_ink, 0xE8D3A8],
          n: 7,
          r: .08,
          size: .011,
        ),
      ],
      [
        _leafAt(x + .02, .1, .1, turn: 1, tip: -.2, k: 1.1, c: 0x6B7A34),
        ..._onion(x + .12, .12, .04, n: 5),
      ],
    ],
  ),
  'stirfry': () => _rice(
    [
      (x) => [
        for (var i = 0; i < 3; i++)
          _cube(
            x + math.cos(i * 2.1) * .11,
            .2,
            math.sin(i * 2.1) * .11,
            .075,
            0xE8C27A,
            i * 1.0,
          ),
      ],
      (x) => [
        ..._broccoli(x - .07, .2, .07, 1.1),
        ..._broccoli(x + .1, .2, -.04, 1.1),
      ],
      (x) => [
        for (var i = 0; i < 4; i++)
          _lathe(
            0,
            0,
            _can(.036, .036, 0, .012),
            0xF28C38,
            n: 8,
            at: _to(
              x + math.cos(i * 1.6 + .6) * .1,
              .22,
              math.sin(i * 1.6 + .6) * .1,
              tip: .4,
            ),
          ),
      ],
      (x) => [
        for (var i = 0; i < 4; i++)
          _tube(
            [
              V3(x + _around(i, .08) - .04, .235, _around(i + 5, .07)),
              V3(x + _around(i, .08), .25, _around(i + 5, .07) + .02),
              V3(x + _around(i, .08) + .04, .235, _around(i + 5, .07)),
            ],
            .013,
            i.isEven ? 0xE5304F : 0xFFC93A,
          ),
        ..._bits(x, .23, 0, const [_sesame], n: 7, r: .12, size: .007),
      ],
    ],
    bowl: 0x7A1F24,
    band: 0xD9A43A,
  ),
  'prawncurry': () => _soups(
    0xEFA63E,
    [
      (x) => [
        _leafAt(x - .1, .15, -.08, turn: .7, k: 1.2, c: 0x3F8F3E),
        _leafAt(x + .12, .15, .09, turn: 2, k: 1.1, c: 0x3F8F3E),
      ],
      (x) => _prawn(x - .09, .15, .05, k: 1.25),
      (x) => _prawn(x + .08, .15, -.06, turn: 2.2, k: 1.25),
      (x) => _prawn(x + .05, .15, .12, turn: 4, k: 1.15),
      (x) => [
        _tube(
          [
            for (var i = 0; i <= 8; i++)
              V3(
                x + math.cos(i * .8) * (.02 + i * .012),
                .152,
                math.sin(i * .8) * (.02 + i * .012),
              ),
          ],
          .007,
          0xFFF6E2,
          n: 3,
        ),
        ..._bits(x, .152, 0, const [0xE02B20], n: 5, r: .12, size: .012),
      ],
    ],
    bowl: 0x3F8FBF,
    band: 0xFFFFFF,
  ),
  'cornsoup': () => _soups(
    0xFFDC6E,
    [
      (x) => _bits(
        x,
        .15,
        0,
        const [0xFFC93A, 0xFFE58A],
        n: 14,
        r: .13,
        size: .018,
      ),
      (x) => [
        for (var i = 0; i < 4; i++)
          _cube(
            x + math.cos(i * 1.5) * .08,
            .15,
            math.sin(i * 1.5) * .08,
            .05,
            0xD99A4A,
            i * .9,
          ),
      ],
      (x) => [
        _tube(
          [
            for (var i = 0; i <= 8; i++)
              V3(
                x + math.cos(i * .8) * (.03 + i * .014),
                .152,
                math.sin(i * .8) * (.03 + i * .014),
              ),
          ],
          .008,
          _cream,
          n: 3,
        ),
        ..._bits(x, .16, 0, const [0x4F9E3E], n: 6, r: .08, size: .008),
      ],
    ],
    bowl: 0xF7F5F0,
    band: 0xFFC93A,
  ),
  'mushroomsoup': () => _soups(0xD8C4A8, [
    (x) => [..._mushroom(x - .08, .15, .03), ..._mushroom(x + .09, .15, -.05)],
    (x) => [..._mushroom(x + .05, .15, .1), ..._mushroom(x - .04, .15, -.1)],
    (x) => [
      _tube(
        [
          for (var i = 0; i <= 8; i++)
            V3(
              x + math.cos(i * .8) * (.03 + i * .014),
              .152,
              math.sin(i * .8) * (.03 + i * .014),
            ),
        ],
        .008,
        _cream,
        n: 3,
      ),
      ..._bits(x, .158, 0, const [0x4F9E3E, _ink], n: 8, r: .13, size: .008),
    ],
  ], bowl: 0x5A7A6A),
  'mash': () => FoodModel(
    _two(
      (x, _) => [
        for (var i = 0; i < 3; i++)
          [
            _lathe(
              x,
              0,
              _bump(.23 - i * .045, .12 + i * .04, .07),
              0xFFF0C4,
              n: 12,
              bump: (k) => .94 + .1 * _any(k + i * 5),
              cs: const [0xF3DFA8, 0xF7E6B4, 0xFFF0C4, 0xFFF4D2, 0xFFF7DE],
            ),
          ],
        [
          _cube(x, .262, 0, .075, 0xFFDD6A),
          _lathe(
            x,
            0,
            const [(.09, .255), (.09, .262), (0, .264)],
            0xFFE58A,
            n: 9,
            bump: (k) => .7 + .5 * _any(k),
          ),
        ],
        _onion(x, .265, .03, n: 6, r: .1),
      ],
    ),
    [
      for (final x in [-.42, .42]) _bowl(x, 0, 0x3F6FA8, band: 0xFFFFFF),
    ],
  ),
  'avotoast': () => _each(
    (x) => [
      [_toast(x, .034, 0, .4, .05, 0xC98A4A, turn: .1)],
      [
        _lathe(
          x,
          .01,
          _bump(.17, .084, .035),
          0x9CC95A,
          n: 12,
          bump: (i) => .86 + .24 * _any(i + 2),
          cs: const [0x6FA03A, 0x7FB044, 0x9CC95A, 0xAAD468, 0xB8DE7A],
        ),
      ],
      _friedEgg(x, .112, .0, 1.05),
      _bits(x, .13, .0, const [_ink, 0xE5304F], n: 9, r: .13, size: .007) +
          [
            for (final d in [-.17, .18])
              _lathe(x + d, .2, _bump(.036, .034, .05), _berry, n: 8),
          ],
    ],
  ),
  'frenchtoast': () => _each(
    (x) => [
      [_toast(x - .03, .034, -.02, .37, .06, 0xC98038, turn: -.12)],
      [_toast(x + .02, .094, .01, .36, .06, 0xD08A40, turn: .2)],
      [
        _lathe(
          x,
          0,
          const [(.13, .154), (.13, .162), (0, .165)],
          0xB8661E,
          n: 12,
          bump: (i) => .75 + .45 * _any(i + 4),
          cs: const [0x9A4E14, 0xC4742A],
        ),
      ],
      [
        _cube(x + .06, .164, -.04, .06, 0xFFF0A8),
        ..._strawberry(x - .06, .16, .02, k: 1, leaf: true),
        for (final (a, b) in const [(.05, .07), (.1, .04), (.0, .1)])
          _ball(x + a, b, .024, .16, 0x4A5AB8, n: 6, rings: 4),
        ..._bits(x, .17, 0, const [0xFFFFFF], n: 8, r: .14, size: .007),
      ],
    ],
  ),
  'applepie': () => _pie(
    const [
      (0, .034),
      (.32, .034),
      (.36, .13),
      (.385, .135),
      (.38, .165),
      (.33, .165),
      (0, .175),
    ],
    const [0xC98038, 0xD99A4A, 0xE0A652, 0xE8B56A, 0xE8B56A, 0xD98A2E],
    size: .76,
    sides: 24,
    on: (i, a, x, z) => [
      // The lattice on top.
      for (final r in [.1, .19, .28])
        _tube(
          [
            for (final d in [-.48, 0.0, .48])
              V3(x + math.cos(a + d) * r, .18, z + math.sin(a + d) * r),
          ],
          .015,
          0xF0C070,
          n: 4,
        ),
      for (final d in [-.3, .3])
        _tube(
          [
            V3(x + math.cos(a + d) * .06, .184, z + math.sin(a + d) * .06),
            V3(x + math.cos(a + d) * .34, .178, z + math.sin(a + d) * .34),
          ],
          .015,
          0xF6D08A,
          n: 4,
        ),
    ],
  ),
  'cookieplate': () => _rows(
    8,
    (i, x, z) => _cookie(
      x,
      .034 + (i % 3) * .008,
      z,
      .115,
      seed: i,
      tip: (i % 3 - 1) * .12,
    ),
    wide: 1.16,
  ),
  'cupcakes': () => _rows(6, (i, x, z) {
    final c = const [0xFFB3CE, 0xFFFDF6, 0xA8E6CF][i % 3];
    return [
      _lathe(
        x,
        z,
        _can(.075, .1, .034, .11),
        0x9ED2F0,
        n: 10,
        paint: (s, k) => k.isEven ? 0x6CC0E8 : 0xD8F0FC,
      ),
      _swirl(x, z, .135, .065, .12, c, turns: 2.6, thick: .045),
      ...i.isEven
          ? _cherry(x, .3, z, .8)
          : _bits(
              x,
              .24,
              z,
              const [0xFF5C84, 0x6CCBFF, 0xFFE27A],
              n: 8,
              r: .07,
              size: .009,
              seed: i,
            ),
    ];
  }, wide: 1.1),
  'split': () => FoodModel(
    [
      for (final z in [-.15, .15])
        [
          _tube(
            [
              V3(-.42, .15, z * .8),
              V3(-.25, .1, z),
              V3(0, .085, z * 1.08),
              V3(.25, .1, z),
              V3(.42, .15, z * .8),
            ],
            .055,
            0xFFE99A,
            n: 7,
            fat: (t) => .55 + .55 * math.sin(math.pi * t),
          ),
        ],
      for (final (i, (x, c)) in const [
        (-.24, 0xFFF3DC),
        (.0, 0x7A4B30),
        (.24, 0xFFB3CE),
      ].indexed)
        [
          ..._scoop(x, .07, 0, .125, c),
          _lathe(
            x,
            0,
            const [(.1, .235), (.085, .275), (.04, .3), (0, .305)],
            i == 1 ? 0xFFF3DC : _fudge,
            n: 10,
            bump: (k) => .75 + .4 * _any(k + i),
          ),
          ..._bits(
            x,
            .29,
            0,
            const [0xFF5C84, 0x6CCBFF, 0xFFE27A],
            n: 6,
            r: .05,
            size: .009,
            seed: i,
          ),
        ],
      [
        for (final x in [-.12, .12])
          _swirl(x, .02, .2, .04, .07, 0xFFFFFF, turns: 2, thick: .03),
      ],
      _cherry(0, .3, 0, 1),
    ],
    [
      _lathe(
        0,
        0,
        const [
          (0, 0),
          (.6, 0),
          (1, .09),
          (1.03, .13),
          (.98, .13),
          (.9, .07),
          (0, .04),
        ],
        0xCFE6F4,
        n: 18,
        sx: .52,
        sz: .25,
        cs: const [0xB8D8EC, 0xCFE6F4, 0xE3F2FA, 0xFFFFFF, 0xDDEFF8, 0xDDEFF8],
      ),
    ],
  ),
  'fruitsalad': () => FoodModel(
    _two(
      (x, _) => [
        [
          for (var i = 0; i < 4; i++)
            _cube(
              x + math.cos(i * 1.6) * .1,
              .12,
              math.sin(i * 1.6) * .1,
              .085,
              i.isEven ? 0xFFC93A : 0xFFE08A,
              i * .7,
            ),
        ],
        [
          for (var i = 0; i < 4; i++)
            _ball(
              x + math.cos(i * 1.6 + .8) * .13,
              math.sin(i * 1.6 + .8) * .13,
              .04,
              .15,
              i.isEven ? 0x8A4AA0 : 0x9CC95A,
              n: 7,
              rings: 4,
            ),
        ],
        [
          for (final (a, b) in const [(-.08, .06), (.09, .03), (.0, -.1)])
            ..._strawberry(x + a, .18, b, k: .95, leaf: true),
        ],
        [
          for (final (a, b) in const [(-.1, -.06), (.05, .11)])
            _lathe(
              0,
              0,
              _can(.05, .05, 0, .02),
              0xB8E07A,
              n: 9,
              cs: const [0x7A5A34, 0x7A5A34, 0xA8D65E],
              at: _to(x + a, .2, b, tip: .35),
            ),
          for (final (a, b) in const [(.0, .0), (.13, -.05), (-.04, .13)])
            _ball(x + a, b, .024, .21, 0x4A5AB8, n: 6, rings: 4),
        ],
        [
          _leafAt(x + .01, .245, .02, turn: .6, tip: -.5, k: .6, c: 0x4FB06F),
          _leafAt(x - .02, .245, .02, turn: 2.4, tip: -.5, k: .6, c: 0x4FB06F),
        ],
      ],
    ),
    [
      for (final x in [-.42, .42]) _bowl(x, 0, 0xCFE6F4, inner: 0xE6F4FB),
    ],
  ),
  'smoothies': () => _glasses(
    0xFFB84D,
    low: 0xFF7A8A,
    slice: 0xFF9A3C,
    straw: 0x4FA36B,
    top: 0xFFD07A,
  ),
  'lemonades': () => _glasses(0xFFC2CC, low: 0xFF9DB0, slice: 0xFFD23A),
  'homecocoa': () => _mugs(0xE5484D, 0x3F6FD8, _fudge),
};

/// Whatever [parts] are, turned by [turn] and put at [x], [z].
List<Box> _turned(List<Box> parts, double x, double z, double turn) => [
  for (final b in parts) _placed(b, _to(x, 0, z, turn: turn)),
];

Box _placed(Box b, _Put at) => _form(b.color.toARGB32() & 0xFFFFFF, (put) {
  final out = <Poly>[];
  addBlock(out, b, place: (p) => put(at(p)));
  return out;
});

/// Something long in light batter with a red tail.
List<Box> _battered(
  double x,
  double y,
  double z,
  double len, {
  double turn = 0,
  int seed = 0,
}) {
  final at = _to(x, y, z, turn: turn);
  return [
    _tube(
      [
        for (var i = 0; i <= 6; i++)
          V3(
            _around(seed + i, .012),
            .045 + _around(seed + i + 9, .008),
            -len / 2 + i * len / 7,
          ),
      ],
      .05,
      0xF0C878,
      n: 7,
      fat: (t) =>
          (.72 + .3 * math.sin(math.pi * (t * .8 + .15))) *
          (.9 + .25 * _any(seed + (t * 6).round())),
      paint: (s, k) => (s * 3 + k + seed) % 4 == 0
          ? 0xFBE3A8
          : (s + k).isEven
          ? 0xF0C878
          : 0xE5B45C,
      at: at,
    ),
    for (final d in [-.35, .35])
      _sheet(
        const [(-.012, 0), (.012, 0), (.03, .08), (-.018, .08)],
        .03,
        .014,
        0xE5502E,
        at: (p) => at(_to(0, 0, len * .36, turn: d)(p)),
      ),
  ];
}

/// A wedge of lemon.
List<Box> _wedge(double x, double y, double z) => [
  _lathe(
    0,
    0,
    const [(0, -.05), (.05, -.034), (.062, 0), (.05, .034), (0, .05)],
    0xFFD23A,
    n: 12,
    to: 1.6,
    cs: const [0xFFE98A, 0xFFE98A, 0xFFE98A, 0xFFE98A],
    paint: (s, i) => 0xF7C52A,
    at: _to(x, y, z, roll: math.pi / 2, turn: .5),
  ),
];

/// A pod with three beans in it.
List<Box> _pod(double x, double y, double z, {double turn = 0, double k = 1}) =>
    [
      _tube(
        [
          for (var i = 0; i <= 8; i++)
            V3(
              -.09 + i * .0225,
              .02 + .012 * math.sin(i / 8 * math.pi),
              .014 * math.sin(i / 8 * math.pi),
            ),
        ],
        .026,
        0x7DBB4E,
        n: 6,
        fat: (t) =>
            t == 0 || t == 1 ? .3 : .9 + .13 * math.cos(t * math.pi * 8),
        paint: (s, i) => i == 1 ? 0xA4D672 : (s.isEven ? 0x7DBB4E : 0x6FAE42),
        at: _to(x, y, z, turn: turn, k: k),
      ),
    ];

/// A mushroom, cap up.
List<Box> _mushroom(double x, double y, double z) => [
  _lathe(x, z, _can(.018, .02, y, .035), 0xF3E6D0, n: 6),
  _lathe(
    x,
    z,
    _bump(.05, y + .028, .04),
    0xB08A64,
    n: 9,
    cs: const [0xEAD9BC, 0x9A744E, 0xB08A64, 0xBE9870, 0xC8A47C],
  ),
];

/// A sausage with eight legs, the way it comes in a lunch box.
List<Box> _octopus(double x, double y, double z) => [
  _ball(x, z, .045, y + .03, 0xE0533E, n: 8, squash: 1.1),
  for (var i = 0; i < 6; i++)
    _tube(
      [
        V3(x, y + .05, z),
        V3(
          x + math.cos(i * 1.05) * .045,
          y + .022,
          z + math.sin(i * 1.05) * .045,
        ),
        V3(
          x + math.cos(i * 1.05) * .062,
          y + .03,
          z + math.sin(i * 1.05) * .062,
        ),
      ],
      .013,
      0xE8705A,
      n: 4,
    ),
  for (final d in [-.015, .015]) _bead(x + d, y + .085, z + .036, .007, _ink),
];

/// A cake shaped like a fish, in four bites from the tail to the head.
_Bites _fishCake(double x, double y, int who) {
  final at = _to(x, y, 0, turn: who == 0 ? .12 : -.1);
  const brown = 0xC9843A, dark = 0xA8642A;
  Box part(List<(double, double)> shape) =>
      _sheet(shape, 0, .085, brown, side: dark, top: .93, at: at);
  return [
    [
      part(const [
        (.11, -.02),
        (.21, -.12),
        (.23, -.04),
        (.23, .04),
        (.21, .12),
        (.11, .02),
      ]),
      for (final z in [-.05, .0, .05])
        _cut(.07, .006, .008, dark, (p) => at(_to(.18, .085, z)(p))),
    ],
    [
      part(const [
        (-.06, -.12),
        (.05, -.095),
        (.13, -.035),
        (.13, .035),
        (.05, .095),
        (-.06, .12),
      ]),
      for (var i = 0; i < 5; i++)
        _lathe(
          0,
          0,
          const [(.03, 0), (.03, .008), (.018, .006), (0, .006)],
          0xDDA052,
          n: 8,
          at: (p) => at(
            _to(
              -.02 + (i % 3) * .05,
              .085,
              -.04 + (i % 2) * .08 * (i > 2 ? .5 : 1),
            )(p),
          ),
        ),
    ],
    [
      part(const [
        (-.23, -.04),
        (-.18, -.1),
        (-.06, -.12),
        (-.06, .12),
        (-.18, .1),
        (-.23, .04),
      ]),
      _lathe(
        0,
        0,
        const [(.026, 0), (.026, .01), (0, .011)],
        0xF3D49A,
        n: 8,
        at: (p) => at(_to(-.15, .085, .03)(p)),
      ),
      _bead(0, 0, 0, .011, _ink, n: 5).put(at, -.15, .094, .03),
      _tube(
        [
          const V3(-.09, .088, -.09),
          const V3(-.07, .09, 0),
          const V3(-.09, .088, .09),
        ],
        .008,
        dark,
        n: 3,
        at: at,
      ),
    ],
  ];
}

extension on Shaped {
  Box put(_Put at, double x, double y, double z) =>
      _placed(this, (p) => at(_to(x, y, z)(p)));
}

/// Half a sandwich standing on its crust, with what is between the bread.
List<Box> _triangle(
  double x,
  double z,
  int i,
  List<int> between, {
  bool toasted = false,
}) {
  final bread = toasted ? 0xD9963F : 0xF6E3BC,
      crust = toasted ? 0x9A5A24 : 0xC98A4A;
  const shape = [(-.17, .11), (.17, .11), (.02, -.13), (-.02, -.13)];
  final at = _to(x, .034, z, turn: _around(i, .2));
  var y = 0.0;
  return [
    _sheet(shape, (y += .045) - .045, .045, bread, side: crust, at: at),
    for (final c in between)
      _sheet(
        [for (final (a, b) in shape) (a * 1.05, b * 1.05)],
        (y += .022) - .022,
        .022,
        c,
        side: _dark(c, .06),
        at: at,
      ),
    _sheet(shape, y, .045, bread, side: crust, at: at),
    if (!toasted) ...[
      _tube([V3(0, y, .02), V3(0, y + .16, .02)], .006, 0xE8CFA0, n: 4, at: at),
      _ball(0, .02, .024, y + .1, 0x6B8A34, n: 7, rings: 4, at: at),
    ],
  ];
}

/// A cookie with its chips.
List<Box> _cookie(
  double x,
  double y,
  double z,
  double r, {
  int seed = 0,
  double tip = 0,
}) {
  final at = _to(x, y, z, tip: tip, turn: seed * 1.0);
  return [
    _lathe(
      0,
      0,
      [
        (0, 0),
        (r * .95, 0),
        (r, r * .16),
        (r * .88, r * .32),
        (r * .4, r * .4),
        (0, r * .4),
      ],
      0xCB9250,
      n: 11,
      bump: (i) => .95 + .09 * _any(seed + i),
      cs: const [0xA8702E, 0xB87E3A, 0xCB9250, 0xD9A464, 0xDCA96C],
      at: at,
    ),
    for (var i = 0; i < 6; i++)
      _cut(
        r * .2,
        r * .16,
        r * .18,
        i.isEven ? 0x4A2618 : 0x5E3420,
        (p) => at(
          _to(
            math.cos(i * 2.4 + seed) * r * (.18 + .1 * i),
            r * .34,
            math.sin(i * 2.4 + seed) * r * (.18 + .1 * i),
            turn: i * 1.0,
          )(p),
        ),
      ),
  ];
}

/// One scoop of ice cream, with the ruffled edge the spoon leaves.
List<Box> _scoop(double x, double y, double z, double r, int c) => [
  _lathe(
    x,
    z,
    [
      (0, y),
      (r * .98, y),
      (r * 1.1, y + r * .16),
      (r * .96, y + r * .36),
      (0, y + r * .36),
    ],
    _dark(c, .05),
    n: 13,
    bump: (i) => .9 + .2 * _any(i * 3 + 1),
    cs: [_dark(c, .12), _dark(c, .06), c, c],
  ),
  _lathe(
    x,
    z,
    [
      (r * .95, y + r * .3),
      (r, y + r * .7),
      (r * .82, y + r * 1.24),
      (r * .45, y + r * 1.56),
      (0, y + r * 1.66),
    ],
    c,
    n: 12,
    bump: (i) => .97 + .05 * _any(i + 7),
    cs: [_dark(c, .04), c, _light(c, .18), _light(c, .36)],
  ),
];
