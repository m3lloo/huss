part of 'food.dart';

// What goes on and into a dish: half an egg, a slice of pork, a leaf.

const _white = 0xF7F5F0, _ink = 0x2B2F3A, _wood = 0x3A2418, _bun = 0xE3A857;
const _nori = 0x22382B, _cream = 0xFFF7EC, _fudge = 0x5E3420;
const _leaf = 0x5DAA4E, _berry = 0xE5304F, _sesame = 0xF6E3B4;
const _yolk = 0xFFA82E, _gold = 0xD98E3A;

Box _m(double x, double z, double w, double d, double y, double h, int c) =>
    Box(
      x - w / 2,
      x + w / 2,
      y,
      y + h,
      z - d / 2,
      z + d / 2,
      Color(0xFF000000 | c),
    );

int _mix(int a, int b, double k) {
  int one(int s) {
    final p = a >> s & 255, q = b >> s & 255;
    return (p + (q - p) * k).round() << s;
  }

  return one(16) | one(8) | one(0);
}

int _dark(int c, [double k = .16]) => _mix(c, 0x20140C, k);
int _light(int c, [double k = .25]) => _mix(c, 0xFFFFFF, k);

// --- what it is served on ---------------------------------------------------------

/// A plate, round when it is as wide as it is deep, or a wooden board.
List<Box> _plate(double w, double d, [int c = _white]) => c == _wood
    ? [
        _sheet(_card(w, d, .04), .018, .032, 0x5A3A26, side: _wood),
        for (final x in [-w * .34, w * .34]) _m(x, 0, .1, d * .8, 0, .018, c),
      ]
    : [_dish(0, 0, w / 2, d / 2, c)];

Shaped _dish(double x, double z, double rx, double rz, int c, {int n = 18}) =>
    _lathe(
      x,
      z,
      const [(0, 0), (.62, 0), (1, .042), (.97, .05), (.72, .032), (0, .032)],
      c,
      n: n,
      sx: rx,
      sz: rz,
      cs: [_dark(c), _dark(c), _light(c, .4), _dark(c, .07), c],
    );

/// A bowl [r] wide and [h] high with a foot, and [band] painted round it.
Shaped _bowl(
  double x,
  double z,
  int c, {
  double r = .28,
  double h = .19,
  int? band,
  int inner = 0xF3EDE2,
}) => _lathe(
  x,
  z,
  [
    (0, 0),
    (r * .46, 0),
    (r * .46, h * .16),
    (r * .76, h * .3),
    (r * .94, h * .66),
    (r * .985, h * .86),
    (r, h),
    (r * .93, h * 1.02),
    (r * .82, h * .62),
    (r * .5, h * .34),
    (0, h * .32),
  ],
  c,
  n: 16,
  paint: (s, i) => s == 4 && band != null
      ? (i.isEven ? band : _light(band, .7))
      : s >= 7
      ? (s == 7 ? inner : _dark(inner, .06))
      : s == 6
      ? _light(c, .3)
      : s == 5 && band != null
      ? _light(c, .15)
      : c,
);

/// For both of us: the same at each side, bite by bite.
_Bites _two(_Bites Function(double x, int who) food, [double at = .42]) {
  final a = food(-at, 0), b = food(at, 1);
  return [
    for (var i = 0; i < a.length; i++) [...a[i], ...b[i]],
  ];
}

// --- strands ------------------------------------------------------------------------

/// Noodles, [strands] of them in a heap [w] by [d], in [bites].
_Bites _nest(
  double x,
  double z,
  double w,
  double d,
  double y,
  int c, {
  int strands = 10,
  int bites = 4,
  double r = .013,
  double high = .05,
  int seed = 0,
  int? other,
}) => [
  for (var b = 0; b < bites; b++)
    [
      for (var i = b; i < strands; i += bites)
        () {
          // From one side to the other, over and under the ones before it.
          final k = strands == 1 ? 0.0 : i / (strands - 1) * 2 - 1;
          final turn = _around(seed + i * 3, .5);
          final half = math.sqrt(math.max(.12, 1 - k * k * .8));
          return _tube(
            [
              for (var j = 0; j <= 4; j++)
                () {
                  final t = j / 4 * 2 - 1;
                  final bow = 1 - t * t;
                  final px = t * w / 2 * half;
                  final pz =
                      k * d * .42 + math.sin(j * 1.9 + i + seed) * d * .07;
                  return V3(
                    x + px * math.cos(turn) - pz * math.sin(turn) * .6,
                    y +
                        bow * high * (.45 + .55 * _any(seed + i)) +
                        .008 * math.sin(j * 2.3 + i),
                    z + pz + px * math.sin(turn) * .35,
                  );
                }(),
            ],
            r,
            i % 3 == 0
                ? _dark(c, .1)
                : other != null && i.isOdd
                ? other
                : c,
            n: 3,
            caps: false,
            under: false,
          );
        }(),
    ],
];

/// Whipped cream or soft ice, round and round to a point: [turns] of it from
/// [r] out.
Shaped _swirl(
  double x,
  double z,
  double y,
  double r,
  double h,
  int c, {
  double turns = 3,
  double thick = .05,
  double from = 0,
  double to = 1,
}) {
  final steps = math.max(4, (turns * 8 * (to - from)).round());
  return _tube(
    [
      for (var i = 0; i <= steps; i++)
        () {
          final t = from + (to - from) * i / steps;
          final a = t * turns * _tau, out = r * (1 - t);
          return V3(
            x + math.cos(a) * out,
            y + thick + t * h,
            z + math.sin(a) * out,
          );
        }(),
    ],
    thick,
    c,
    n: 6,
    fat: (t) => 1.15 - .75 * (from + (to - from) * t),
    paint: (s, k) => k == 1 || k == 2 ? _light(c, .5) : c,
  );
}

// --- toppings -----------------------------------------------------------------------

/// Half an egg, cut side up.
List<Box> _egg(
  double x,
  double y,
  double z, {
  double turn = 0,
  double tip = 0,
}) {
  final at = _to(x, y, z, turn: turn, tip: tip);
  return [
    _lathe(
      0,
      0,
      const [(0, 0), (.6, .004), (.96, .024), (1, .04), (0, .04)],
      0xFFFFFF,
      n: 12,
      sx: .074,
      sz: .056,
      cs: const [0xE9C9A0, 0xE9C9A0, 0xF3DDBE, 0xFFFDF8],
      at: at,
    ),
    _lathe(.006, 0, _bump(.036, .04, .009), _yolk, n: 9, at: at),
  ];
}

/// A fried one: white, with a round yolk.
List<Box> _friedEgg(double x, double y, double z, [double k = 1]) => [
  _lathe(
    x,
    z,
    [(0, y), (.105 * k, y), (.09 * k, y + .014), (0, y + .016)],
    0xFFFDF8,
    n: 11,
    bump: (i) => .88 + .24 * _any(i + 3),
  ),
  _lathe(x, z, _bump(.042 * k, y + .012, .032 * k), _yolk, n: 9),
];

/// A slice of rolled pork.
List<Box> _pork(
  double x,
  double y,
  double z, {
  double tip = 0,
  double turn = 0,
}) {
  final at = _to(x, y, z, tip: tip, turn: turn);
  return [
    _lathe(
      0,
      0,
      const [(0, 0), (.082, 0), (.086, .012), (.08, .022), (0, .022)],
      0xD9A07E,
      n: 11,
      cs: const [0x7A3F22, 0x7A3F22, 0x8A4A2A, 0xDDA684],
      bump: (i) => .95 + .1 * _any(i),
      at: at,
    ),
    _tube(
      [
        for (var i = 0; i <= 11; i++)
          V3(
            math.cos(i * .85) * (.062 - i * .0046),
            .022,
            math.sin(i * .85) * (.062 - i * .0046),
          ),
      ],
      .0065,
      0xF6DCC4,
      n: 4,
      caps: false,
      at: at,
    ),
  ];
}

/// A sheet of seaweed that stands in the bowl.
Box _seaweed(
  double x,
  double y,
  double z, {
  double turn = 0,
  double tip = -.3,
}) => _cut(.15, .19, .008, _nori, _to(x, y, z, turn: turn, tip: tip));

/// The white fish cake with the pink swirl.
List<Box> _naruto(double x, double y, double z, {double tip = 0}) {
  final at = _to(x, y, z, tip: tip);
  return [
    _lathe(
      0,
      0,
      _can(.046, .046, 0, .018),
      0xFFFFFF,
      n: 14,
      bump: (i) => i.isEven ? 1 : .86,
      at: at,
    ),
    _tube(
      [
        for (var i = 0; i <= 8; i++)
          V3(
            math.cos(i * .95) * (.028 - i * .0028),
            .019,
            math.sin(i * .95) * (.028 - i * .0028),
          ),
      ],
      .005,
      0xFF6F9A,
      n: 3,
      caps: false,
      at: at,
    ),
  ];
}

/// Rings of spring onion, strewn about.
List<Box> _onion(
  double x,
  double y,
  double z, {
  int n = 6,
  double r = .07,
  int seed = 0,
}) => [
  for (var i = 0; i < n; i++)
    _lathe(
      x + _around(seed + i * 2, r),
      z + _around(seed + i * 2 + 1, r),
      [(.015, y), (.015, y + .01), (.006, y + .01), (0, y + .006)],
      i % 3 == 0 ? 0xA8D67A : 0x4F9E3E,
      n: 6,
      cs: [i % 3 == 0 ? 0x8CC45E : 0x3F8F34, 0xC8E8A0, 0x5A9A44],
    ),
];

/// Little bits: corn, sesame, sprinkles, peas.
List<Box> _bits(
  double x,
  double y,
  double z,
  List<int> colors, {
  int n = 8,
  double r = .07,
  double size = .013,
  int seed = 0,
}) => [
  for (var i = 0; i < n; i++)
    _bead(
      x + _around(seed + i * 2, r),
      y,
      z + _around(seed + i * 2 + 1, r),
      size,
      colors[i % colors.length],
    ),
];

/// A prawn, curled up, with its tail.
List<Box> _prawn(
  double x,
  double y,
  double z, {
  double turn = 0,
  double k = 1,
  int c = 0xFF9A76,
}) {
  final at = _to(x, y, z, turn: turn, k: k);
  V3 on(double t) {
    final a = -2.3 + t * 3.9;
    return V3(math.cos(a) * .052, .028, math.sin(a) * .052);
  }

  return [
    _tube(
      [for (var i = 0; i <= 7; i++) on(i / 7)],
      .029,
      c,
      n: 6,
      fat: (t) => 1.05 - .55 * t,
      paint: (s, k) => s.isEven ? c : 0xFFE0CF,
      at: at,
    ),
    for (final d in [-.35, .35])
      _sheet(
        const [(-.008, 0), (.008, 0), (.02, .05), (-.012, .05)],
        .02,
        .01,
        0xE5502E,
        at: (p) => at(_to(on(1).x, .004, on(1).z, turn: -1.35 + d)(p)),
      ),
  ];
}

/// A cube of tofu, butter, or anything that is one.
Box _cube(double x, double y, double z, double s, int c, [double turn = .5]) =>
    _cut(s, s * .8, s, c, _to(x, y, z, turn: turn), side: _dark(c, .07));

/// A leaf that lies or stands.
Box _leafAt(
  double x,
  double y,
  double z, {
  double turn = 0,
  double tip = 0,
  double k = 1,
  int c = _leaf,
}) => _sheet(
  [
    (0, -.075 * k),
    (.032 * k, -.03 * k),
    (.034 * k, .02 * k),
    (0, .08 * k),
    (-.034 * k, .02 * k),
    (-.032 * k, -.03 * k),
  ],
  0,
  .009,
  c,
  side: _dark(c),
  at: _to(x, y, z, turn: turn, tip: tip),
);

/// Pak choi: white stalks and green on top.
List<Box> _greens(double x, double y, double z, {double turn = 0}) => [
  for (final d in [-.3, .1, .5]) ...[
    _tube(
      [const V3(0, .01, -.05), const V3(0, .02, .02)],
      .014,
      0xDDEBC0,
      n: 4,
      at: _to(x, y, z, turn: turn + d),
    ),
    _leafAt(
      x + math.sin(turn + d) * .06,
      y + .02,
      z + math.cos(turn + d) * .06,
      turn: turn + d,
      k: .75,
      c: d > .3 ? 0x4A9440 : 0x3F8536,
    ),
  ],
];

/// A little tree of broccoli.
List<Box> _broccoli(double x, double y, double z, [double k = 1]) => [
  _lathe(x, z, _can(.018 * k, .026 * k, y, .05 * k), 0xA9CF7A, n: 6),
  _lump(x, z, .046 * k, y + .035 * k, 0x3F8F3E, seed: 3),
  _lump(x + .026 * k, z + .018 * k, .032 * k, y + .05 * k, 0x4FA34A, seed: 5),
  _lump(x - .026 * k, z + .012 * k, .032 * k, y + .052 * k, 0x479A44, seed: 7),
];

/// A strip of meat, wavy.
Box _strip(
  double x,
  double y,
  double z,
  int c, {
  double turn = 0,
  double len = .17,
  double wide = .06,
  int seed = 0,
}) => _form(c, (put) {
  final at = _to(x, y, z, turn: turn), out = <Poly>[];
  double up(int i) => .014 * math.sin(i * 1.9 + seed) + .014;
  for (var i = 0; i < 4; i++) {
    final a = -len / 2 + len * i / 4, b = a + len / 4;
    final w = wide / 2 * (.85 + .3 * _any(seed + i));
    final v = [
      V3(a, up(i), -w),
      V3(b, up(i + 1), -w),
      V3(b, up(i + 1), w),
      V3(a, up(i), w),
    ];
    for (final (h, flip) in const [(.012, false), (0.0, true)]) {
      final q = Poly.from(
        [for (final p in v) put(at(V3(p.x, p.y + h, p.z)))],
        put(at(V3((a + b) / 2, up(i) + (flip ? .02 : -.02), 0))),
        Color(0xFF000000 | (i.isEven ? c : _light(c, .16))),
      );
      if (q != null) out.add(q);
    }
    for (final s in [-1.0, 1.0]) {
      final q = Poly.from(
        [
          put(at(V3(a, up(i), s * w))),
          put(at(V3(b, up(i + 1), s * w))),
          put(at(V3(b, up(i + 1) + .012, s * w))),
          put(at(V3(a, up(i) + .012, s * w))),
        ],
        put(at(V3((a + b) / 2, up(i), 0))),
        Color(0xFF000000 | _light(c, .35)),
      );
      if (q != null) out.add(q);
    }
  }
  return out;
});

/// A strawberry, point up, with its seeds.
List<Box> _strawberry(
  double x,
  double y,
  double z, {
  double k = 1,
  bool leaf = false,
  double tip = 0,
}) {
  final at = _to(x, y, z, tip: tip, k: k);
  return [
    _lathe(
      0,
      0,
      const [(0, 0), (.03, .003), (.042, .024), (.03, .058), (0, .084)],
      _berry,
      n: 8,
      paint: (s, i) => s == 2 && i.isEven ? 0xF25C70 : _berry,
      at: at,
    ),
    if (leaf)
      _lathe(
        0,
        0,
        const [(.034, -.004), (.034, .008), (0, .01)],
        _leaf,
        n: 8,
        bump: (i) => i.isEven ? 1.1 : .5,
        at: at,
      ),
  ];
}

/// A cherry on its stalk.
List<Box> _cherry(double x, double y, double z, [double k = 1]) => [
  _ball(
    x,
    z,
    .036 * k,
    y,
    _berry,
    n: 8,
    rings: 4,
    paint: (s, i) => s == 2 && i == 1 ? 0xFF8FA0 : _berry,
  ),
  _tube(
    [
      V3(x, y + .066 * k, z),
      V3(x + .008, y + .1 * k, z),
      V3(x + .03, y + .13 * k, z),
    ],
    .005,
    0x5A8A34,
    n: 3,
    caps: false,
  ),
];

/// A slice of lemon, orange or lime on the rim of a glass.
List<Box> _citrus(double x, double y, double z, int c, {double turn = 0}) {
  final at = _to(x, y, z, turn: turn, tip: math.pi / 2);
  return [
    _lathe(
      0,
      0,
      const [(0, 0), (.06, 0), (.06, .016), (.05, .016), (0, .016)],
      c,
      n: 12,
      paint: (s, i) => s == 3
          ? (i.isEven ? c : _light(c, .3))
          : s == 2
          ? _light(c, .8)
          : _dark(c, .08),
      at: at,
    ),
  ];
}

/// A mound of rice, in four spoonfuls.
_Bites _mound(
  double x,
  double z,
  double r,
  double y,
  double h,
  int c, {
  double sz = 1,
}) => [
  for (var i = 0; i < 4; i++)
    [
      _lathe(
        x,
        z,
        _bump(r, y, h),
        c,
        n: 12,
        sz: sz,
        from: i * _tau / 4 + .4,
        to: (i + 1) * _tau / 4 + .4,
        paint: (s, k) => (s * 3 + k + i) % 3 == 0 ? _dark(c, .05) : c,
      ),
    ],
];

/// The top of a soup, with a few drops of oil on it.
List<Box> _soup(double x, double z, double r, double y, int c) => [
  _disc(x, z, r, y, c, n: 16),
  for (var i = 0; i < 6; i++)
    _disc(
      x + math.cos(i * 1.3 + 1) * r * (.55 + .3 * _any(i)),
      z + math.sin(i * 1.3 + 1) * r * (.55 + .3 * _any(i)),
      .014 + .01 * _any(i + 9),
      y + .002,
      _light(c, .3),
      n: 6,
    ),
];
