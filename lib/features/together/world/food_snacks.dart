part of 'food.dart';

// Everything one holds in a hand: Sunny Cafe and the stalls.

// --- ice --------------------------------------------------------------------------

/// A waffle cone with [scoops], the lowest first.
FoodModel _cone(
  List<int> scoops, {
  int? chips,
  int? sauce,
  int? cherry,
  int? leaf,
}) => FoodModel([
  [_waffle(0, .13, .012, .062)],
  [_waffle(.13, .28, .062, .118)],
  for (final (i, c) in scoops.indexed) ...[
    [
      ..._scoop(0, .27 + i * .165, 0, .135 - i * .012, c),
      if (chips != null)
        for (var k = 0; k < 8; k++)
          () {
            final a = k * 2.4 + i, up = .35 + .5 * _any(k + i * 5);
            final r = (.142 - i * .012) * math.cos(up);
            return _cut(
              .026,
              .012,
              .016,
              chips,
              _to(
                math.cos(a) * r,
                .345 + i * .165 + .13 * math.sin(up),
                math.sin(a) * r,
                turn: a,
                tip: .8,
              ),
            );
          }(),
      if (sauce != null && i == scoops.length - 1)
        _lathe(
          0,
          0,
          [
            (.112, .4 + i * .165),
            (.098, .435 + i * .165),
            (.055, .478 + i * .165),
            (0, .5 + i * .165),
          ],
          sauce,
          n: 11,
          bump: (k) => .78 + .5 * _any(k + 3),
        ),
    ],
  ],
  // The one drip that is always there, a wafer, and what goes on top.
  [
    _tube(
      const [V3(.03, .3, .125), V3(.03, .24, .122), V3(.028, .2, .108)],
      .018,
      scoops.first,
      fat: (t) => .8 + .5 * t,
    ),
    if (cherry != null)
      ..._cherry(
        0,
        .27 +
            (scoops.length - 1) * .165 +
            (.135 - (scoops.length - 1) * .012) * 1.52,
        0,
      )
    else if (leaf != null)
      for (final t in [.4, 2.6])
        _leafAt(0, .49, 0, turn: t, tip: -.5, k: .7, c: leaf)
    else
      _tube(
        [
          V3(-.05, .4 + (scoops.length - 1) * .16, -.05),
          V3(-.12, .57 + (scoops.length - 1) * .16, -.1),
        ],
        .021,
        0xE8B56A,
        n: 6,
        paint: (s, k) => k.isEven ? 0xE8B56A : 0xC98A3E,
      ),
  ],
]);

/// A piece of a cone, baked in squares.
Shaped _waffle(double y0, double y1, double r0, double r1) => _lathe(
  0,
  0,
  [(0, y0), (r0, y0), (r0 + (r1 - r0) * .5, (y0 + y1) / 2), (r1, y1), (0, y1)],
  0xD9A05B,
  n: 12,
  paint: (s, i) => (s + i).isEven ? 0xE3B06C : 0xC98A44,
);

// --- to drink ---------------------------------------------------------------------

/// A tall cup to walk with: [drink] in it, and a straw.
FoodModel _tall(
  int drink, {
  int cup = 0xE6F1F6,
  int straw = 0xE5484D,
  int? pearls,
  int? top,
  int? cherry,
  int? low,
  int? slice,
  bool ice = true,
}) => FoodModel(
  [
    for (final (i, sip) in _sips(
      0,
      .1,
      .135,
      .03,
      .42,
      drink,
      low: low,
    ).indexed)
      [
        ...sip,
        if (i == 0 && pearls != null)
          for (var k = 0; k < 16; k++)
            () {
              final a = k * 2.4, up = (k % 4) * .034;
              return _ball(
                math.cos(a) * (.094 + up * .08),
                math.sin(a) * (.094 + up * .08),
                .021,
                .03 + up,
                k % 5 == 0 ? _light(pearls, .2) : pearls,
                n: 6,
                rings: 3,
              );
            }(),
        if (i == 3 && ice && top == null) ...[
          _cube(-.045, .425, .04, .075, 0xF2FBFF, .4),
          _cube(.05, .42, -.03, .065, 0xE3F4FC, 1.1),
          _cube(.02, .43, .07, .055, 0xF2FBFF, .1),
        ],
      ],
    if (top != null)
      [
        _swirl(0, 0, .44, .085, .13, top, turns: 2.6, thick: .055),
        if (cherry != null) ..._cherry(0, .6, 0, .95),
        ..._bits(
          0,
          .53,
          0,
          const [0xFF8FB8, 0x9ED2F0],
          n: 6,
          r: .09,
          size: .009,
        ),
      ],
  ],
  [
    ..._glass(0, .1, .14, .5, cup),
    if (slice != null) ..._citrus(-.14, .48, .03, slice, turn: .4),
    _straw(.03, -.05, .08, .66, straw),
  ],
);

/// A mug of something hot with a picture in the foam.
FoodModel _mug(
  int cup,
  int drink, {
  int? top,
  int? sleeve,
  bool cream = false,
}) => FoodModel(
  [
    for (var i = 0; i < 3; i++)
      [_disc(0, 0, .112 + i * .003, .09 + i * .055, drink, n: 14)],
    [
      _disc(0, 0, .122, .26, cream ? drink : _mix(drink, 0xFFE9C9, .35), n: 14),
      if (cream)
        _swirl(0, 0, .25, .065, .08, 0xFFFFFF, turns: 2.2, thick: .04)
      else ...[
        _disc(0, 0, .096, .262, _mix(drink, 0xFFE9C9, .6), n: 12),
        ..._heart(0, 0, .1, .262, top ?? 0xFFF7EC),
      ],
    ],
  ],
  [
    _lathe(
      0,
      0,
      const [
        (0, 0),
        (.09, 0),
        (.11, .02),
        (.138, .13),
        (.142, .285),
        (.134, .295),
        (.124, .285),
        (.112, .06),
        (0, .05),
      ],
      cup,
      n: 16,
      cs: [
        _dark(cup),
        _dark(cup, .1),
        sleeve ?? cup,
        cup,
        _light(cup, .5),
        _light(cup, .3),
        _dark(cup, .12),
        _dark(cup, .2),
      ],
    ),
    _handle(.136, .16, .075, cup),
  ],
);

// --- sweets -----------------------------------------------------------------------

/// A cloud of sugar on a stick.
FoodModel _floss(int a, int b, int c) => FoodModel(
  [
    for (final (i, (x, y, z, r, col)) in [
      (.0, .3, .0, .17, a),
      (-.09, .37, .04, .16, a),
      (.1, .4, .0, .165, b),
      (.0, .47, .05, .18, b),
      (-.06, .56, -.02, .155, c),
      (.06, .6, .02, .13, c),
    ].indexed)
      [
        _ball(
          x,
          z,
          r,
          y,
          col,
          n: 10,
          squash: .85,
          bump: (k) => .88 + .22 * _any(i * 11 + k),
          paint: (s, k) => (s * 2 + k) % 5 == 0 ? _light(col, .4) : col,
        ),
      ],
  ],
  [
    _tube(const [V3(0, 0, 0), V3(0, .5, 0)], .02, 0xF3EDE2),
  ],
);

/// One popped kernel.
List<Box> _kernel(double x, double y, double z, int c, int i) => [
  _lump(x, z, .043, y, c, seed: i, n: 5, squash: .85),
  _bead(x + .012, y + .036, z + .012, .024, _light(c, .45), n: 4),
];

/// A striped bucket heaped with [one] after the other.
FoodModel _bucket(
  int paper,
  int inside,
  List<Box> Function(int i, double x, double y, double z) one, {
  double r = .165,
  int n = 20,
  double high = .3,
}) => FoodModel(
  [
    [_lathe(0, 0, _can(r * .74, r * .93, .02, high - .03), inside, n: 12)],
    for (var b = 0; b < 5; b++)
      [
        // From the rim to the top of the heap.
        for (var i = b * n ~/ 5; i < (b + 1) * n ~/ 5; i++)
          () {
            final t = i / n, a = i * 2.4;
            final out = r * .84 * math.sqrt(1 - t);
            return one(
              i,
              math.cos(a) * out,
              high - .03 + t * r * .62,
              math.sin(a) * out,
            );
          }(),
      ].expand((e) => e).toList(),
  ],
  [
    _lathe(
      0,
      0,
      [(0, 0), (r * .76, 0), (r * .99, high), (r * .96, high + .004)],
      paper,
      n: 16,
      paint: (s, i) => s == 1 ? (i.isEven ? paper : 0xFFFFFF) : paper,
    ),
  ],
);

// --- on a stick -------------------------------------------------------------------

Box _pick(double top, [int c = 0xE8CFA0, double r = .016]) =>
    _tube([const V3(0, 0, 0), V3(0, top, 0)], r, c, n: 5);

/// Something long and round on a stick, dipped or grilled: [line] from below,
/// in [parts] bites.
FoodModel _dipped(
  _Line line,
  List<int> cs, {
  double sx = 1,
  double sz = 1,
  int n = 10,
  double from = .2,
  double Function(int side)? bump,
  int Function(int step, int side)? paint,
  List<Box> on = const [],
  int stick = 0xE8CFA0,
}) => FoodModel(
  [
    for (var i = 0; i + 1 < line.length; i++)
      [
        _lathe(
          0,
          0,
          [(0, line[i].$2), line[i], line[i + 1], (0, line[i + 1].$2)],
          cs[i % cs.length],
          n: n,
          sx: sx,
          sz: sz,
          bump: bump,
          paint: paint == null ? null : (s, k) => paint(i, k),
        ),
        for (final b in on)
          if ((b.y0 + b.y1) / 2 >= line[i].$2 &&
              ((b.y0 + b.y1) / 2 < line[i + 1].$2 || i + 2 == line.length))
            b,
      ],
  ],
  [_pick(from + .04, stick)],
);

/// Chunks of meat and vegetables on a stick, the lowest first.
FoodModel _skewered(
  List<Box> Function(int i, double y) one,
  int n,
  double step,
) => FoodModel(
  [for (var i = 0; i < n; i++) one(i, .2 + i * step)],
  [_pick(.24 + n * step, 0xE8CFA0, .011)],
);

// --- in paper ----------------------------------------------------------------------

/// A paper cone or sleeve, [h] high.
Shaped _paper(int c, double r0, double r1, double h, {int? dots}) => _lathe(
  0,
  0,
  [(0, 0), (r0, 0), ((r0 + r1) / 2, h / 2), (r1, h), (r1 * .95, h + .004)],
  c,
  n: 12,
  paint: (s, i) => s == 0
      ? _dark(c)
      : (s + i).isEven
      ? c
      : dots ?? _light(c, .35),
);

/// A churro: a star seen from its end, all sugar.
FoodModel _churros(int paper, {int? dip}) => FoodModel(
  [
    for (var i = 0; i < 4; i++)
      [
        for (final (k, x) in const [-.045, .045].indexed)
          _tube(
            [
              for (var j = 0; j <= 2; j++)
                V3(
                  x * (1 + (i * 2 + j) * .06),
                  .06 + (i + j / 2) * .125 + k * .03,
                  .012 * math.sin((i * 2 + j) * .8),
                ),
            ],
            .048,
            dip != null && i > 1 ? dip : 0xC98A4A,
            n: 8,
            paint: (s, a) => dip != null && i > 1
                ? (a.isEven ? dip : _light(dip, .12))
                : (a.isEven ? 0xD99A5A : 0xA8662C),
          ),
        ..._bits(
          0,
          .1 + i * .125,
          .05,
          const [0xFFFFFF],
          n: 5,
          r: .05,
          size: .007,
          seed: i,
        ),
      ],
  ],
  [_paper(paper, .06, .11, .22)],
);

// --- all of it --------------------------------------------------------------------

/// Everything one can walk around with.
final _snacks = <String, FoodModel Function()>{
  // --- Sunny Cafe ------------------------------------------------------------------
  'latte': () => _mug(0xFFFFFF, 0xB98254, top: 0xFFF7EC, sleeve: 0xF7E3E8),
  'cappuccino': () => _mug(0xE8C9A0, 0x9A6038),
  'mocha': () => _mug(0x7A4B30, _fudge, cream: true),
  'cocoa': () => _mug(0xE5484D, _fudge, cream: true),
  'matchalatte': () => _mug(0xDDEBD0, 0x8FBF5A, top: 0xF3FAE8),
  'chai': () => _mug(0xF2A93B, 0xC98A4A, top: 0xFFF0D8),
  'icedcoffee': () => _tall(0x8A5A34, low: 0x4E2A18, straw: 0x2A2E38),
  'berrymilk': () => _tall(0xFFC2D4, low: 0xFF5C84, straw: 0xFFFFFF),
  'peachtea': () =>
      _tall(0xF5B060, low: 0xE88F3A, straw: 0x4FA36B, slice: 0xFFB06A),
  'milkshake': () => _tall(0xFFF3DC, top: 0xFFFFFF, cherry: _berry),
  'croissant': () => FoodModel([
    // The folds, from one point to the other: each lies over the one that is
    // further from the middle.
    for (var i = 0; i < 7; i++)
      () {
        V3 on(double t) {
          final u = t * 2 - 1;
          return V3(u * .235, .075 - .02 * u * u, .13 * u * u - .06);
        }

        double fat(double t) => .3 + .8 * math.cos((t * 2 - 1) * 1.35);
        final a = i / 7, b = (i + 1) / 7, m = (a + b) / 2;
        final deep = i.isEven;
        return [
          _tube(
            [on(a), on(m), on(b)],
            .083,
            0xE3A552,
            n: 9,
            fat: (t) {
              final at = a + (b - a) * t;
              // Bigger where it ends towards the middle.
              final step = i == 3
                  ? 1.06
                  : (at < .5 ? .94 + .16 * t : 1.1 - .16 * t);
              return fat(at) * step;
            },
            paint: (s, k) => k == 1 || k == 2 || k == 3
                ? (deep ? 0xEDB866 : 0xE0A048)
                : k == 0 || k == 4
                ? (deep ? 0xDFA04C : 0xCE8C3A)
                : 0xB87430,
          ),
        ];
      }(),
  ]),
  'cinnamon': () => FoodModel(
    [
      for (var i = 0; i < 3; i++)
        [
          _tube(
            [
              for (var k = i * 6; k <= (i + 1) * 6; k++)
                V3(
                  math.cos(k * .72) * (.028 + k * .0082),
                  .1,
                  math.sin(k * .72) * (.028 + k * .0082),
                ),
            ],
            .046,
            0xE0AC68,
            n: 6,
            fat: (t) => 1.05,
            paint: (s, k) => k == 1
                ? 0xF0C888
                : k == 0 || k == 2
                ? 0xE0AC68
                : 0x9A5A2C,
          ),
        ],
      [
        _lathe(
          0,
          0,
          const [(.15, .13), (.135, .155), (.06, .165), (0, .166)],
          _cream,
          n: 12,
          bump: (i) => .72 + .5 * _any(i + 5),
          cs: const [0xF3E6D2, _cream, 0xFFFFFF],
        ),
        _tube(
          const [V3(.1, .14, .1), V3(.13, .1, .13), V3(.135, .06, .135)],
          .018,
          _cream,
          fat: (t) => .8 + .5 * t,
        ),
        ..._bits(0, .163, 0, const [0xA8602E], n: 9, r: .1, size: .007),
      ],
    ],
    [_dish(0, 0, .24, .24, 0xFFFFFF)],
  ),
  'muffin': () => FoodModel(
    [
      [_lathe(0, 0, _can(.095, .13, .02, .15), 0xE8C48A, n: 14)],
      for (final s in [0.0, math.pi])
        [
          _lathe(
            0,
            0,
            const [
              (0, .165),
              (.15, .165),
              (.175, .2),
              (.16, .255),
              (.1, .3),
              (0, .315),
            ],
            0xD99C4E,
            n: 14,
            from: s,
            to: s + math.pi,
            cs: const [0xC98436, 0xC98436, 0xD99C4E, 0xE3AE62, 0xEBBC74],
          ),
          for (var i = 0; i < 4; i++)
            _ball(
              math.cos(s + .4 + i * .75) * (.06 + (i % 2) * .06),
              math.sin(s + .4 + i * .75) * (.06 + (i % 2) * .06),
              .024,
              .268 - (i % 2) * .03,
              0x4A5AB8,
              n: 6,
              rings: 4,
            ),
        ],
      [
        _leafAt(.02, .315, .02, turn: .8, tip: -.3, k: .6),
        _ball(-.02, 0, .028, .3, 0x4A5AB8, n: 7, rings: 4),
        ..._bits(0, .3, 0, const [0xFFF3D8], n: 8, r: .09, size: .009),
      ],
    ],
    [
      _lathe(
        0,
        0,
        const [(0, 0), (.095, 0), (.14, .175)],
        0x9ED2F0,
        n: 20,
        paint: (s, i) => i.isEven ? 0x7FC0E8 : 0xD0EAF8,
      ),
    ],
  ),
  'donut': () => FoodModel([
    for (var i = 0; i < 4; i++)
      () {
        final a0 = i * _tau / 4 + .4;
        V3 on(double a, double r, double z) =>
            V3(math.cos(a) * r, .235 + math.sin(a) * r, z);
        List<V3> arc(double r, double z) => [
          for (var k = 0; k <= 4; k++) on(a0 + k * _tau / 16, r, z),
        ];
        return [
          _tube(
            arc(.14, 0),
            .078,
            0xE0A24A,
            n: 8,
            paint: (s, k) => k.isEven ? 0xE8B25C : 0xD9963F,
          ),
          _tube(
            arc(.14, .022),
            .07,
            0xFF8FB8,
            n: 8,
            fat: (t) => 1 + .08 * math.sin(t * 9 + i),
            paint: (s, k) => k == 1 ? 0xFFC2D8 : 0xFF8FB8,
          ),
          for (var k = 0; k < 5; k++)
            _tube(
              [
                on(a0 + k * .3 + .1, .11 + (k % 3) * .028, .09),
                on(a0 + k * .3 + .22, .125 + (k % 2) * .02, .093),
              ],
              .0075,
              const [0xFFFFFF, 0x6CCBFF, 0xFFE27A, 0x5CE8C0][k % 4],
              n: 3,
            ),
        ];
      }(),
  ]),
  'cookie': () => FoodModel(
    [
      for (var i = 0; i < 4; i++)
        [
          _lathe(
            0,
            0,
            const [
              (0, .04),
              (.2, .04),
              (.212, .07),
              (.19, .1),
              (.09, .112),
              (0, .112),
            ],
            0xCB9250,
            n: 16,
            from: i * _tau / 4,
            to: (i + 1) * _tau / 4,
            bump: (k) => .96 + .07 * _any(k + i * 4),
            cs: const [0xA8702E, 0xB87E3A, 0xCB9250, 0xD9A464, 0xDCA96C],
          ),
          for (var k = 0; k < 3; k++)
            _cut(
              .045,
              .035,
              .04,
              k.isEven ? 0x4A2618 : 0x6B3A22,
              _to(
                math.cos(i * _tau / 4 + .35 + k * .42) * (.07 + k * .045),
                .096,
                math.sin(i * _tau / 4 + .35 + k * .42) * (.07 + k * .045),
                turn: k * 1.3 + i,
              ),
            ),
        ],
    ],
    [_sheet(_card(.4, .36, .02), .015, .012, 0xF3E8D6)],
  ),
  'bagel': () => FoodModel(
    [
      for (var i = 0; i < 4; i++)
        () {
          List<V3> arc(double y) => [
            for (var k = 0; k <= 4; k++)
              V3(
                math.cos(i * _tau / 4 + k * _tau / 16) * .125,
                y,
                math.sin(i * _tau / 4 + k * _tau / 16) * .125,
              ),
          ];
          return [
            _tube(
              arc(.075),
              .075,
              0xC98436,
              n: 8,
              paint: (s, k) => k < 2 || k == 2 ? 0xF3D8A8 : 0xC98436,
            ),
            _tube(
              arc(.13),
              .062,
              _cream,
              n: 7,
              fat: (t) => 1.02 + .08 * math.sin(t * 8 + i),
            ),
            _tube(
              arc(.18),
              .074,
              0xD9963F,
              n: 8,
              paint: (s, k) => k == 1 || k == 2 ? 0xE8AE58 : 0xC98436,
            ),
            for (var k = 0; k < 6; k++)
              _bead(
                math.cos(i * _tau / 4 + k * .27) * (.1 + (k % 3) * .025),
                .246,
                math.sin(i * _tau / 4 + k * .27) * (.1 + (k % 3) * .025),
                .0085,
                k.isEven ? _sesame : _ink,
              ),
          ];
        }(),
    ],
    [_sheet(_card(.42, .38, .02), 0, .01, 0xF3E8D6)],
  ),
  'toastie': () => FoodModel(
    [
      for (var i = 0; i < 4; i++)
        () {
          final x = (i.isEven ? -1 : 1) * .096, z = (i < 2 ? -1 : 1) * .09;
          return [
            _sheet(
              _card(.188, .176, .02),
              0,
              .055,
              0xD9963F,
              side: 0xB8702E,
              at: _to(x, .05, z),
            ),
            _sheet(
              _card(.205, .192, .02),
              0,
              .028,
              0xFFC23A,
              side: 0xFFAE1E,
              at: _to(x, .105, z),
            ),
            _sheet(
              _card(.19, .178, .02),
              0,
              .055,
              0xD08A34,
              side: 0xB8702E,
              at: _to(x, .133, z),
            ),
            for (final d in [-.05, .02])
              _cut(.012, .004, .15, 0x7A3F1A, _to(x + d, .188, z, turn: .6)),
          ];
        }(),
      [
        for (final (x, d) in const [(-.1, .07), (.05, .1), (.13, .05)])
          _tube(
            [V3(x, .118, .18), V3(x, .1, .2), V3(x, .118 - d, .2)],
            .018,
            0xFFC23A,
            fat: (t) => .9 + .35 * t,
          ),
      ],
    ],
    [_sheet(_card(.46, .42, .02), .03, .016, 0xF3E8D6)],
  ),
  'waffle': () => FoodModel([
    for (var i = 0; i < 4; i++)
      () {
        final x = (i.isEven ? -1 : 1) * .165, z = (i < 2 ? -1 : 1) * .15;
        return [
          _sheet(
            _card(.32, .29, .04),
            .034,
            .05,
            0xC98436,
            side: 0xB8702E,
            at: _to(x, 0, z),
          ),
          // The walls of its little pools, some of them full of syrup.
          for (final d in [-.135, -.045, .045, .135])
            _m(x + d, z, .03, .28, .084, .035, 0xE8B25C),
          for (final d in [-.12, -.04, .04, .12])
            _m(x, z + d, .3, .028, .084, .034, 0xE3A84E),
          for (final (a, b) in const [(-.09, -.08), (.0, .0), (.09, .08)])
            _m(x + a, z + b, .06, .052, .084, .018, 0x8A4210),
        ];
      }(),
    [
      ..._scoop(0, .115, 0, .115, 0xFFF3DC),
      for (final (x, z) in const [(-.18, .08), (.17, .12), (.14, -.13)])
        ..._strawberry(x, .118, z, k: 1.05, leaf: true),
      for (final (x, z) in const [(-.13, -.1), (-.18, -.04), (.05, .19)])
        _ball(x, z, .028, .118, 0x4A5AB8, n: 7, rings: 4),
      ..._bits(0, .125, 0, const [0xFFFFFF], n: 14, r: .26, size: .008),
    ],
  ], _plate(.94, .84)),
  'parfait': () => FoodModel(
    [
      for (final (i, (c, r0, r1)) in const [
        (0xFF5C84, .085, .105),
        (0xFFF7F0, .105, .122),
        (0xD9A05B, .122, .135),
        (0xFFF7F0, .135, .147),
        (0xFF5C84, .147, .157),
      ].indexed)
        [
          _lathe(
            0,
            0,
            [
              (0, .1 + i * .085),
              (r0, .1 + i * .085),
              (r1, .185 + i * .085),
              (0, .185 + i * .085),
            ],
            c,
            n: 14,
            paint: (s, k) => i == 2 && k.isEven
                ? 0xC08040
                : i.isOdd
                ? c
                : (k % 3 == 0 ? _light(c, .25) : c),
          ),
        ],
      [_swirl(0, 0, .515, .1, .14, 0xFFFFFF, turns: 2.6, thick: .06)],
      [
        ..._strawberry(.02, .69, 0, k: 1.15, leaf: true),
        _tube(
          const [V3(-.07, .55, -.05), V3(-.13, .8, -.1)],
          .024,
          0xE8B56A,
          n: 6,
          paint: (s, k) => k.isEven ? 0xE8B56A : 0xC98A3E,
        ),
        for (final (x, z) in const [(.09, .06), (-.05, .1)])
          _ball(x, z, .028, .57, 0x4A5AB8, n: 7, rings: 4),
      ],
    ],
    [
      _lathe(
        0,
        0,
        const [
          (0, 0),
          (.1, 0),
          (.1, .014),
          (.024, .034),
          (.024, .08),
          (.086, .1),
        ],
        0xDDEBFA,
        n: 14,
      ),
      _lathe(
        0,
        0,
        const [(.158, .5), (.172, .5), (.176, .53), (.16, .53)],
        0xDDEBFA,
        n: 14,
      ),
      for (final a in [.5, 2.3, 3.6, 5.4])
        _tube(
          [
            V3(math.cos(a) * .094, .1, math.sin(a) * .094),
            V3(math.cos(a) * .17, .51, math.sin(a) * .17),
          ],
          .006,
          0xFFFFFF,
          n: 3,
          caps: false,
        ),
    ],
  ),
  'stack': () => FoodModel([
    for (var i = 0; i < 3; i++)
      [
        _lathe(
          i.isEven ? .014 : -.014,
          0,
          _pill(.26, .034 + i * .13, .125),
          0xF2CE86,
          n: 16,
          cs: const [0xB8702E, 0xF9E3B0, 0xFDEFC8, 0xF7DDA0, 0xD08E42],
        ),
      ],
    [
      _lathe(
        0,
        0,
        const [(.18, .424), (.19, .436), (0, .44)],
        0x9A4E14,
        n: 14,
        bump: (i) => .75 + .45 * _any(i + 2),
        cs: const [0x8A4210, 0xB8661E],
      ),
      for (final (a, d) in const [(.6, .22), (1.6, .14), (2.7, .25)])
        _tube(
          [
            V3(math.cos(a) * .18, .434, math.sin(a) * .18),
            V3(math.cos(a) * .268, .41, math.sin(a) * .268),
            V3(math.cos(a) * .28, .41 - d, math.sin(a) * .28),
          ],
          .02,
          0xA8571A,
        ),
      _cube(0, .438, 0, .1, 0xFFF0A8, .5),
      ..._bits(0, .445, 0, const [0xFFFFFF], n: 10, r: .18, size: .008),
    ],
  ], _plate(.86, .8)),
  'cheesecake': () => _pie(
    const [
      (0, .034),
      (.25, .034),
      (.255, .08),
      (.25, .22),
      (.25, .235),
      (.24, .25),
      (0, .25),
    ],
    const [0xA8703A, 0xB8804A, 0xFFF0C4, 0xFFF0C4, 0xD9203E, _berry, _berry],
    size: .52,
    n: 5,
    sides: 20,
    on: (i, a, x, z) =>
        _strawberry(x + math.cos(a) * .16, .25, z + math.sin(a) * .16, k: 1),
  ),
  'tiramisu': () => FoodModel([
    for (var i = 0; i < 4; i++)
      [
        for (final (k, (c, h)) in const [
          (0x9A6A3E, .06),
          (_cream, .055),
          (0x8A5A34, .05),
          (_cream, .055),
          (0x5E3420, .016),
        ].indexed)
          _m(
            (i.isEven ? -1 : 1) * .118,
            (i < 2 ? -1 : 1) * .1,
            .23,
            .195,
            .034 + const [0.0, .06, .115, .165, .22][k],
            h,
            c,
          ),
        for (final d in [-.05, .05])
          _bead(
            (i.isEven ? -1 : 1) * .118 + d,
            .234,
            (i < 2 ? -1 : 1) * .1 + d * .6,
            .012,
            0x3A1E12,
          ),
      ],
    [
      _leafAt(.02, .245, .02, turn: .8, tip: -.3, k: .9, c: 0x4FB06F),
      _swirl(-.04, -.02, .235, .03, .04, _cream, turns: 2, thick: .022),
    ],
  ], _plate(.76, .68)),
  'shortcake': () => _pie(
    const [
      (0, .034),
      (.27, .034),
      (.27, .11),
      (.272, .14),
      (.27, .215),
      (.278, .225),
      (.278, .255),
      (.25, .27),
      (0, .27),
    ],
    const [
      0xE9C080,
      0xF6D9A8,
      0xFFFFFF,
      0xF6D9A8,
      0xFFFFFF,
      0xFFFFFF,
      0xFFFFFF,
      0xFFFFFF,
    ],
    size: .56,
    n: 5,
    sides: 20,
    on: (i, a, x, z) => [
      _swirl(
        x + math.cos(a) * .17,
        z + math.sin(a) * .17,
        .26,
        .03,
        .035,
        0xFFFFFF,
        turns: 1.6,
        thick: .022,
      ),
      ..._strawberry(x + math.cos(a) * .17, .3, z + math.sin(a) * .17, k: 1),
    ],
  ),
  'brunch': () => _each(
    (x) => [
      [_toast(x - .07, .034, -.09, .28, .05, 0xC98A4A, turn: -.2)],
      [
        _lathe(
          x - .07,
          -.08,
          _bump(.12, .084, .03),
          0x9CC95A,
          n: 11,
          bump: (i) => .85 + .25 * _any(i + 2),
        ),
      ],
      [..._friedEgg(x + .1, .036, .06, 1.05)],
      [
        for (var i = 0; i < 2; i++)
          _tube(
            [
              V3(x - .16 + i * .06, .056, .07),
              V3(x - .15 + i * .06, .062, .15),
              V3(x - .12 + i * .06, .056, .22),
            ],
            .024,
            0xB5552F,
            n: 7,
            paint: (s, k) => s == 0 && k == 1 ? 0xD9805A : 0xB5552F,
          ),
      ],
      [
        for (var i = 0; i < 3; i++)
          _strip(
            x + .13,
            .04 + i * .012,
            -.1 + i * .035,
            i.isEven ? 0xB5402F : 0xC95A46,
            len: .2,
            wide: .034,
            seed: i,
          ),
        _lathe(x + .02, .2, _bump(.036, .034, .05), _berry, n: 8),
      ],
    ],
    size: .72,
  ),

  // --- the stalls -------------------------------------------------------------------
  'burger': () => FoodModel(_burger(0, 1, .04), [
    _paper(0xE5484D, .13, .19, .09),
    _sheet(_card(.34, .32, .06), .02, .012, 0xFFFFFF),
  ]),
  'fries': () => FoodModel(
    [
      for (var i = 0; i < 6; i++)
        [
          for (var k = 0; k < 3; k++)
            _cut(
              .034,
              .32 + .1 * _any(i * 3 + k),
              .034,
              (i + k) % 3 == 0 ? 0xFFE08A : 0xF7C843,
              _to(
                -.1 + ((i * 3 + k) % 6) * .04,
                .07,
                -.045 + (k * .042),
                roll: ((i * 3 + k) % 6 - 2.5) * -.07,
                tip: (k - 1) * .1,
              ),
              side: (i + k).isEven ? 0xF2B832 : 0xF7CC55,
            ),
        ],
    ],
    [
      _sheet(
        const [(-.12, -.07), (.12, -.07), (.13, .07), (-.13, .07)],
        0,
        .02,
        0xC93A3E,
      ),
      _sheet(
        const [
          (-.125, 0),
          (.125, 0),
          (.165, -.27),
          (.06, -.22),
          (-.06, -.22),
          (-.165, -.27),
        ],
        0,
        .014,
        0xE5484D,
        at: _to(0, 0, .085, tip: math.pi / 2),
      ),
      _sheet(
        const [(-.125, 0), (.125, 0), (.165, -.32), (-.165, -.32)],
        0,
        .012,
        0xD03A3F,
        at: _to(0, 0, -.075, tip: math.pi / 2),
      ),
      ..._heart(
        0,
        0,
        .1,
        0,
        0xFFD84D,
      ).map((b) => _placed(b, _to(0, .13, .096, tip: math.pi / 2))),
    ],
  ),
  'hotdog': () => FoodModel(
    [
      for (var i = 0; i < 4; i++)
        () {
          final a = -.24 + i * .12, b = a + .12;
          double at(double x) =>
              math.sqrt(math.max(.12, 1 - math.pow(x / .25, 4)));
          return [
            for (final s in [-1.0, 1.0])
              _tube(
                [
                  V3(a, .075, s * .066),
                  V3((a + b) / 2, .075, s * .068),
                  V3(b, .075, s * .066),
                ],
                .064,
                0xE0A652,
                n: 8,
                fat: (t) => at(a + (b - a) * t),
                paint: (st, k) => k == 1 || k == 2 ? 0xE8B25C : 0xD08E3C,
              ),
            _tube(
              [V3(a * 1.14, .125, 0), V3(b * 1.14, .125, 0)],
              .047,
              0xB5452F,
              n: 8,
              fat: (t) => i == 0 && t == 0 || i == 3 && t == 1 ? .55 : 1,
              paint: (st, k) => k == 1 ? 0xD9705A : 0xB5452F,
            ),
            _tube(
              [
                V3(a, .176, .02),
                V3(a + .03, .18, -.022),
                V3(a + .06, .18, .022),
                V3(a + .09, .18, -.022),
                V3(b, .176, .02),
              ],
              .012,
              0xFFD84D,
              n: 4,
            ),
            if (i.isEven)
              _leafAt(
                a + .06,
                .135,
                .055,
                turn: 1.4,
                tip: .2,
                k: .7,
                c: 0x6FBF4A,
              ),
          ];
        }(),
    ],
    [_sheet(_card(.5, .24, .03), 0, .012, 0xFFFFFF, side: 0xE5484D)],
  ),
  'pizzaslice': () => FoodModel([
    [
      _tube(
        [
          for (var i = 0; i <= 4; i++)
            V3(-.19 + .022 * math.cos((i - 2) * .5) * 2, .075, -.18 + i * .09),
        ],
        .042,
        0xD99A4A,
        n: 7,
        paint: (s, k) => k == 1 ? 0xF0C070 : 0xD08E3C,
      ),
    ],
    for (final (i, (x0, x1)) in const [
      (-.16, -.04),
      (-.04, .08),
      (.08, .21),
    ].indexed)
      () {
        double half(double x) => .175 * (.21 - x) / .37 + .006;
        return [
          _sheet(
            [(x0, -half(x0)), (x1, -half(x1)), (x1, half(x1)), (x0, half(x0))],
            .03,
            .026,
            0xE3A857,
            side: 0xC98A3E,
          ),
          _sheet(
            [
              (x0, -half(x0) * .94),
              (x1, -half(x1) * .94),
              (x1, half(x1) * .94),
              (x0, half(x0) * .94),
            ],
            .056,
            .014,
            0xFFC93A,
            side: 0xF0A82A,
          ),
          if (i < 2)
            for (final (a, b)
                in i == 0 ? const [(-.1, .07), (-.1, -.07)] : const [(.02, .0)])
              _lathe(
                a,
                b,
                const [(.046, .068), (.046, .082), (.036, .08), (0, .08)],
                0xC4301E,
                n: 9,
                cs: const [0x9A2418, 0xB02A1C, 0xD04030],
              ),
          if (i > 0)
            _leafAt(
              x0 + .03,
              .076,
              i == 1 ? .06 : .0,
              turn: i * 1.3,
              tip: -.15,
              k: .55,
              c: 0x3F8F3E,
            ),
          // It is still hot.
          if (i == 1)
            _tube(
              [
                V3(.0, .06, half(0)),
                V3(.0, .03, half(0) + .014),
                V3(.0, -.03, half(0) + .014),
              ],
              .013,
              0xFFC93A,
              fat: (t) => 1.1 - .4 * t,
            ),
        ];
      }(),
  ]),
  'taco': () => FoodModel(
    [
      for (final (i, (a, b)) in const [
        (math.pi * .75, math.pi),
        (math.pi * .5, math.pi * .75),
        (math.pi * .25, math.pi * .5),
        (.0, math.pi * .25),
      ].indexed)
        [
          for (final s in [-1.0, 1.0])
            _sheet(
              [
                (0, 0),
                for (var j = 0; j <= 3; j++)
                  (
                    math.cos(a + (b - a) * j / 3) * .21,
                    math.sin(a + (b - a) * j / 3) * .21,
                  ),
              ],
              0,
              .014,
              s < 0 ? 0xE8B04A : 0xF6CB66,
              side: 0xD99A3A,
              at: _to(0, .02, s * .035, tip: -math.pi / 2 + s * .2),
            ),
          _lump(
            math.cos((a + b) / 2) * .11,
            0,
            .06,
            .06 + math.sin((a + b) / 2) * .05,
            0x7A4224,
            seed: i,
            sz: .75,
          ),
          for (var k = 0; k < 2; k++)
            _leafAt(
              math.cos((a + b) / 2) * .16 + k * .04 - .02,
              .05 + math.sin((a + b) / 2) * .165,
              .0,
              turn: i + k * 1.5,
              k: .6,
              c: k == 0 ? 0x6FBF4A : 0x4F9E3E,
            ),
          ..._bits(
            math.cos((a + b) / 2) * .16,
            .075 + math.sin((a + b) / 2) * .16,
            0,
            const [_berry, 0xFFC93A],
            n: 4,
            r: .04,
            size: .016,
            seed: i,
          ),
        ],
    ],
    [_sheet(_card(.44, .2, .03), 0, .012, 0xF3E8D6)],
  ),
  'nuggets': () => _bucket(
    0xFFC857,
    0xC97A32,
    (i, x, y, z) => [
      _lump(
        x,
        z,
        .056,
        y,
        const [0xC97A32, 0xD98E3A, 0xB8692A][i % 3],
        seed: i,
        sx: 1.2,
        n: 8,
      ),
    ],
    n: 15,
  ),
  'nachos': () => _bucket(
    0x4FA36B,
    0xE5A52E,
    (i, x, y, z) => [
      _sheet(
        _three(.085),
        0,
        .012,
        i.isEven ? 0xF7C843 : 0xF2B632,
        side: 0xD99A2A,
        at: _to(
          x,
          y + .03,
          z,
          turn: i * 1.3,
          tip: -.7 + .5 * _any(i),
          roll: _around(i, .5),
        ),
      ),
      if (i % 3 == 0)
        _lump(x, z, .036, y + .045, 0xFFA81E, seed: i, squash: .5),
      if (i % 4 == 1)
        _bead(x, y + .06, z, .018, i % 8 == 1 ? _berry : 0x4F9E3E, n: 5),
    ],
    n: 20,
  ),
  'wrap': () => FoodModel(
    [
      for (var i = 0; i < 3; i++)
        [
          _lathe(
            0,
            0,
            _can(.1 + i * .003, .1 + i * .003, .04 + i * .12, .12),
            0xF1DDB0,
            n: 12,
            paint: (s, k) => (s + k + i) % 4 == 0 ? 0xD9B87A : 0xF1DDB0,
          ),
        ],
      [
        _disc(0, 0, .104, .4, 0xF6E6C4),
        for (var i = 0; i < 6; i++)
          _leafAt(
            math.cos(i * 1.05) * .05,
            .41,
            math.sin(i * 1.05) * .05,
            turn: i * 1.05,
            tip: -.9,
            k: .75,
            c: i.isEven ? 0x6FBF4A : 0x8CD45E,
          ),
        _lump(0, 0, .05, .395, 0xC9804A, seed: 3),
        ..._bits(0, .43, 0, const [_berry, 0xFFC93A], n: 6, r: .06, size: .018),
      ],
    ],
    [_paper(0xF3E8D6, .1, .118, .2, dots: 0xE5484D)],
  ),
  'onionrings': () => _bucket(
    0xB3E0FF,
    0xD99A4A,
    (i, x, y, z) => [
      _tube(
        [
          for (var k = 0; k <= 8; k++)
            V3(math.cos(k * _tau / 8) * .056, 0, math.sin(k * _tau / 8) * .056),
        ],
        .022,
        i.isEven ? 0xE0A24A : 0xD08E3C,
        n: 5,
        caps: false,
        fat: (t) => .9 + .25 * _any(i + (t * 8).round() % 8),
        at: _to(x, y + .045, z, turn: i * 1.7, tip: _around(i, 1.0)),
      ),
    ],
    n: 13,
  ),
  'soda': () => _tall(0x6A2E1C, cup: 0xE5484D),
  'cola': () => _tall(0x4A2418, top: 0xFFF3DC, cherry: _berry),
  'orangejuice': () => _tall(0xFF9A3C, straw: 0x4FA36B, slice: 0xFF9A3C),
  'icecream': () => _cone(const [0xFFF3DC, 0xFFB3CE]),
  'icevanilla': () => _cone(const [0xFFF3DC], chips: 0xB98A50),
  'iceberry': () => _cone(const [0xFF8FB8], chips: _berry, sauce: 0xD9304A),
  'icechoco': () => _cone(const [0x7A4B30], chips: 0x3A1E12, sauce: 0x4A2618),
  'icemint': () => _cone(const [0xA8E6CF], chips: 0x4A2A1A, leaf: 0x4FB06F),
  'icematcha': () => _cone(const [0x9CC77A], sauce: 0x6B9438),
  'icemango': () => _cone(const [0xFFB84D], chips: 0xFF9A1E, sauce: 0xFF9A1E),
  'iceube': () => _cone(const [0x9A6BD0], chips: 0xD9C2F6),
  'icerainbow': () =>
      _cone(const [0xFF8FB8, 0xFFE27A, 0xA8E6CF, 0x9ED2F0], cherry: _berry),
  'softserve': () => FoodModel([
    [_waffle(0, .13, .012, .062)],
    [_waffle(.13, .28, .062, .118)],
    // Round and round, and a tip that falls over.
    for (var i = 0; i < 4; i++)
      [
        _swirl(
          0,
          0,
          .27,
          .1,
          .34,
          0xFFFDF5,
          turns: 3.6,
          thick: .062,
          from: i / 4,
          to: (i + 1) / 4,
        ),
      ],
  ]),
  'sundae': () => FoodModel(
    [
      _scoop(-.08, .1, -.03, .105, 0xFFB3CE),
      _scoop(.09, .1, -.02, .105, 0x7A4B30),
      _scoop(0, .13, .06, .105, 0xFFF3DC),
      [
        _lathe(
          0,
          .05,
          const [(.085, .25), (.07, .29), (.03, .31), (0, .312)],
          _fudge,
          n: 10,
          bump: (k) => .72 + .5 * _any(k + 3),
        ),
        _tube(
          const [V3(.03, .28, .13), V3(.035, .24, .16), V3(.035, .19, .165)],
          .016,
          _fudge,
          fat: (t) => .8 + .5 * t,
        ),
      ],
      [
        _swirl(0, .03, .29, .05, .08, 0xFFFFFF, turns: 2.2, thick: .035),
        ..._cherry(0, .4, .03, .95),
        _tube(
          const [V3(-.1, .2, -.08), V3(-.17, .42, -.14)],
          .02,
          0xE8B56A,
          n: 6,
          paint: (s, k) => k.isEven ? 0xE8B56A : 0xC98A3E,
        ),
        ..._bits(
          0,
          .31,
          .05,
          const [0xFF5C84, 0x6CCBFF, 0xFFE27A],
          n: 8,
          r: .08,
          size: .009,
        ),
      ],
    ],
    [
      _lathe(
        0,
        0,
        const [
          (0, 0),
          (.1, 0),
          (.1, .014),
          (.03, .03),
          (.03, .05),
          (.18, .08),
          (.24, .19),
          (.23, .195),
          (.17, .1),
          (0, .09),
        ],
        0xCFE6F4,
        n: 16,
        cs: const [
          0xB8D8EC,
          0xCFE6F4,
          0xCFE6F4,
          0xCFE6F4,
          0xDDEFF8,
          0xE3F2FA,
          0xFFFFFF,
          0xDDEFF8,
          0xDDEFF8,
        ],
      ),
    ],
  ),
  'halohalo': () => FoodModel(
    [
      [
        _lathe(
          0,
          0,
          _can(.095, .108, .03, .09),
          0x7A2E22,
          n: 12,
          paint: (s, k) => k % 3 == 0 ? 0x9A3E2E : 0x7A2E22,
        ),
        for (var k = 0; k < 6; k++)
          _ball(
            math.cos(k * 1.05) * .1,
            math.sin(k * 1.05) * .1,
            .02,
            .05 + (k % 2) * .035,
            k.isEven ? 0x5A1E18 : 0xD9304A,
            n: 6,
            rings: 3,
          ),
      ],
      [
        _lathe(
          0,
          0,
          _can(.108, .119, .12, .08),
          0xFFD24D,
          n: 12,
          paint: (s, k) => k.isEven ? 0xFFD24D : 0x7DD0A0,
        ),
      ],
      [
        _lathe(
          0,
          0,
          _can(.119, .133, .2, .11),
          0xF4F8FF,
          n: 12,
          paint: (s, k) => k % 3 == 0 ? 0xDDE9F6 : 0xF4F8FF,
        ),
      ],
      [
        _lathe(
          0,
          0,
          const [(0, .31), (.133, .31), (.14, .36), (.1, .42), (0, .44)],
          0xF7FAFF,
          n: 11,
          bump: (i) => .9 + .18 * _any(i),
          cs: const [0xDDE9F6, 0xEAF2FC, 0xF7FAFF, 0xFFFFFF],
        ),
      ],
      [..._scoop(-.03, .405, 0, .092, 0x9A6BD0)],
      [
        _cut(
          .085,
          .05,
          .06,
          0xF2B23E,
          _to(.08, .4, .03, turn: .5, roll: -.3),
          side: 0xC97A1E,
        ),
        _cube(.05, .39, .1, .05, 0x5CD07A, .3),
        _cube(-.07, .39, .1, .045, _berry, .9),
        ..._bits(0, .45, .05, const [0xF7E3B0], n: 6, r: .08, size: .014),
      ],
    ],
    [
      ..._glass(0, .095, .136, .4),
      _tube(
        const [V3(.06, .1, -.06), V3(.13, .62, -.12)],
        .012,
        0xD8DEE6,
        n: 5,
      ),
    ],
  ),
  'popsicle': () => _dipped(
    const [
      (.105, .2),
      (.115, .31),
      (.115, .41),
      (.115, .51),
      (.1, .58),
      (.05, .63),
    ],
    const [0x9ED2F0, 0xA8E6CF, 0xFFE27A, 0xFFB06A, 0xFF8FB8],
    sz: .5,
    n: 12,
    paint: (i, k) {
      final c = const [0x9ED2F0, 0xA8E6CF, 0xFFE27A, 0xFFB06A, 0xFF8FB8][i];
      return k % 6 == 2 ? _light(c, .45) : c;
    },
  ),
  'melonpop': () => FoodModel(
    [
      for (final (i, (y, h, w0, w1, c)) in const [
        (.2, .035, .17, .172, 0x3F8F3E),
        (.235, .025, .165, .155, 0xE6F4D8),
        (.26, .1, .155, .11, 0xFF5C5C),
        (.36, .1, .11, .062, 0xFF6B6B),
        (.46, .09, .062, .012, 0xFF7A7A),
      ].indexed)
        [
          _sheet(
            [(-w0, -y), (w0, -y), (w1, -y - h), (-w1, -y - h)],
            -.05,
            .1,
            c,
            side: _dark(c, .08),
            at: _to(0, 0, 0, tip: math.pi / 2),
          ),
          if (i > 1)
            for (final s in [-1.0, 1.0])
              for (final d in i == 4 ? const [.0] : const [-.05, .05])
                _ball(
                  0,
                  0,
                  .013,
                  0,
                  _ink,
                  n: 5,
                  rings: 3,
                  sz: .6,
                  at: _to(d, y + h * .3, s * .046),
                ),
        ],
    ],
    [_pick(.25)],
  ),
  'icesandwich': () => FoodModel(
    [
      for (var i = 0; i < 4; i++)
        () {
          final x = -.165 + i * .11;
          return [
            _m(x, 0, .108, .25, .05, .055, 0x5A3220),
            _m(x, 0, .108, .245, .105, .11, 0xFFF3DC),
            _m(x, 0, .108, .25, .215, .055, 0x5A3220),
            for (final z in [-.07, .0, .07]) _bead(x, .264, z, .01, 0x3A1E12),
          ];
        }(),
    ],
    [_sheet(_card(.5, .3, .02), .03, .012, 0xFFFFFF)],
  ),
  'candy': () => _floss(0xFFB3E0, 0xFFC0E6, 0xFFD6EF),
  'candyblue': () => _floss(0x9ED2F0, 0xB3E0FF, 0xCDEBFF),
  'candyrainbow': () => _floss(0xFFB3E0, 0xFFF0B0, 0xB3E0FF),
  'lollipop': () => FoodModel(
    [
      for (var i = 0; i < 4; i++)
        [
          _lathe(
            0,
            0,
            const [(0, -.026), (.16, -.026), (.18, 0), (.16, .026), (0, .026)],
            0xFF5C84,
            n: 16,
            from: i * _tau / 4,
            to: (i + 1) * _tau / 4,
            paint: (s, k) =>
                const [0xFF5C84, 0xFFFFFF, 0x6CCBFF, 0xFFE27A][(k + i * 4) % 4],
            at: _to(0, .46, 0, tip: math.pi / 2),
          ),
          // The swirl that runs through it.
          _tube(
            [
              for (var k = 0; k <= 5; k++)
                V3(
                  math.cos(i * _tau / 4 + k * .3) * (.03 + k * .025),
                  .46 + math.sin(i * _tau / 4 + k * .3) * (.03 + k * .025),
                  .03,
                ),
            ],
            .01,
            0xFFFFFF,
            n: 3,
          ),
        ],
      _bow(0, .27, .02, 0xFF8FB8),
    ],
    [_pick(.32, 0xFFFFFF)],
  ),
  'candyapple': () => _dipped(
    const [(.05, .2), (.13, .25), (.162, .34), (.15, .43), (.08, .485)],
    const [0xB8202E],
    n: 13,
    from: .22,
    paint: (i, k) => k == 2 && i > 0
        ? 0xFFB3C0
        : k == 1 || k == 3
        ? 0xE5485A
        : 0xC8283C,
    on: [
      _lathe(
        0,
        0,
        const [(.1, .19), (.11, .204), (0, .206)],
        0xB01E2C,
        n: 9,
        bump: (i) => .8 + .4 * _any(i),
      ),
    ],
  ),
  'chocobanana': () => FoodModel(
    [
      for (var i = 0; i < 4; i++)
        [
          _tube(
            [for (var j = 0; j <= 2; j++) _bent((i + j / 2) / 4)],
            .066,
            i == 0 ? 0xFFE58A : _fudge,
            n: 9,
            fat: (t) => (i == 3 ? 1 - .5 * t * t : 1) * (i == 0 ? .92 : 1.08),
            paint: (s, k) => i == 0
                ? 0xFFE58A
                : k == 1
                ? 0x8A5638
                : _fudge,
          ),
          if (i > 0)
            for (var k = 0; k < (i == 3 ? 4 : 7); k++)
              () {
                final m = _bent((i + .15 + k * .11) / 4), a = .2 + k * 1.1;
                return _tube(
                  [
                    m + V3(math.sin(a) * .068, 0, math.cos(a) * .068),
                    m +
                        V3(
                          math.sin(a + .2) * .072,
                          .024,
                          math.cos(a + .2) * .072,
                        ),
                  ],
                  .007,
                  const [0xFF5C84, 0x6CCBFF, 0xFFE27A, 0x5CE8C0, 0xFFFFFF][k %
                      5],
                  n: 3,
                );
              }(),
        ],
    ],
    [_pick(.25)],
  ),
  'marshmallows': () => FoodModel(
    [
      for (var i = 0; i < 3; i++)
        [
          _lathe(
            0,
            0,
            _pill(.098, .2 + i * .14, .13),
            0xFFF7EC,
            n: 12,
            paint: (s, k) => s == 0 || s == 4
                ? 0xE8C48A
                : (k + i) % 4 == 0
                ? 0xC98A4A
                : (k + i) % 4 == 1
                ? 0xEBCB9A
                : 0xFFF7EC,
          ),
        ],
      [
        _tube(const [V3(0, .6, 0), V3(.005, .64, 0)], .02, 0xFFE9C9),
      ],
    ],
    [_pick(.62, 0x8A6238)],
  ),
  'gummies': () => _bucket(
    0x9ED2F0,
    0xFFB3CE,
    (i, x, y, z) {
      final c = const [0xE5484D, 0x4FA36B, 0xFFC857, 0xFF9A3C, 0xFF8FB8][i % 5];
      // Bears: a body, a head and two ears.
      return [
        _ball(x, z, .036, y, c, n: 6, rings: 3, squash: 1.1),
        _ball(x, z + .008, .027, y + .06, _light(c, .15), n: 6, rings: 3),
        for (final d in [-.018, .018]) _bead(x + d, y + .1, z, .01, c),
      ];
    },
    r: .145,
    n: 16,
  ),
  'strawstick': () => FoodModel(
    [
      for (var i = 0; i < 4; i++)
        [
          ..._strawberry(0, .19 + i * .115, 0, k: 1.75 - i * .12),
          if (i.isOdd)
            _lathe(
              0,
              0,
              [
                (.06 - i * .004, .25 + i * .115),
                (.046, .3 + i * .115),
                (0, .338 + i * .115),
              ],
              i == 1 ? _fudge : 0xFFFDF5,
              n: 9,
              bump: (k) => .9 + .3 * _any(k + i),
            ),
          for (var k = 0; k < 5; k++)
            _bead(
              math.cos(k * 1.26 + i) * .062,
              .235 + i * .115 + (k % 2) * .024,
              math.sin(k * 1.26 + i) * .062,
              .006,
              0xFFE9A0,
            ),
        ],
    ],
    [_pick(.66, 0xE8CFA0, .011)],
  ),
  'popcorn': () => _bucket(
    0xE5484D,
    0xFFE9A8,
    (i, x, y, z) => _kernel(x, y, z, i % 3 == 0 ? 0xFFE08A : 0xFFF4D0, i),
    n: 21,
  ),
  'popcaramel': () => _bucket(
    0x8A4A24,
    0xC97A32,
    (i, x, y, z) =>
        _kernel(x, y, z, const [0xD98E3A, 0xE8A84A, 0xC97A32][i % 3], i),
    n: 21,
  ),
  'popcheese': () => _bucket(
    0xFF9A3C,
    0xFFB02E,
    (i, x, y, z) => _kernel(x, y, z, i.isEven ? 0xFFB02E : 0xFFC94D, i),
    n: 21,
  ),
  'poprainbow': () => _bucket(
    0x6CCBFF,
    0xFFF0D0,
    (i, x, y, z) => _kernel(
      x,
      y,
      z,
      const [0xFF8FB8, 0xFFE27A, 0xA8E6CF, 0x9ED2F0, 0xC9A6F0][i % 5],
      i,
    ),
    n: 21,
  ),
  'bignachos': () => _bucket(
    _ink,
    0xE5A52E,
    (i, x, y, z) => [
      _sheet(
        _three(.1),
        0,
        .012,
        i.isEven ? 0xF7C843 : 0xF2B632,
        side: 0xD99A2A,
        at: _to(
          x,
          y + .035,
          z,
          turn: i * 1.3,
          tip: -.7 + .5 * _any(i),
          roll: _around(i, .5),
        ),
      ),
      if (i % 3 != 1)
        _lump(x, z, .045, y + .045, 0xFFA81E, seed: i, squash: .5),
      if (i % 3 == 1)
        _lathe(
          0,
          0,
          const [(.024, 0), (.024, .01), (.012, .01), (0, .006)],
          0x4F9E3E,
          n: 7,
          at: _to(x, y + .075, z, tip: .3),
        ),
    ],
    r: .19,
    n: 22,
  ),
  'pretzelbites': () => _bucket(
    0xE8CFA0,
    0xB87038,
    (i, x, y, z) => [
      _ball(
        x,
        z,
        .05,
        y,
        i.isEven ? 0x9A5A2A : 0xB06A34,
        n: 7,
        rings: 4,
        sx: 1.15,
      ),
      _tube(
        [V3(x - .03, y + .088, z), V3(x + .03, y + .088, z)],
        .008,
        0xF0D2A0,
        n: 3,
      ),
      ..._bits(
        x,
        y + .085,
        z,
        const [0xFFFFFF],
        n: 3,
        r: .035,
        size: .008,
        seed: i,
      ),
    ],
    n: 15,
  ),
  'lemonsoda': () => _tall(0xFFF08A, straw: 0x4FA36B, slice: 0xFFD23A),
  'slush': () => FoodModel(
    [
      ..._sips(0, .1, .135, .03, .42, 0x4DA6F0, low: 0x2E86D8),
      [
        _lathe(
          0,
          0,
          _bump(.135, .45, .14),
          0x8CCBFF,
          n: 11,
          bump: (i) => .9 + .18 * _any(i),
          paint: (s, k) => (s + k) % 3 == 0
              ? 0xCDEBFF
              : (s + k) % 3 == 1
              ? 0x6CB8F8
              : 0x9AD4FF,
        ),
        ..._bits(0, .56, 0, const [0xE6F6FF], n: 9, r: .09, size: .014),
      ],
    ],
    [..._glass(0, .1, .14, .5), _straw(.03, -.05, .08, .72, 0xE5484D)],
  ),
  'churro': () => _churros(0xE5484D),
  'chocochurro': () => _churros(0xFFC857, dip: _fudge),
  'pretzel': () {
    // The rope of it: up both sides, over, and crossed in the middle.
    const rope = [
      V3(-.075, .06, .0),
      V3(-.03, .16, .03),
      V3(.055, .26, .03),
      V3(.14, .34, .0),
      V3(.19, .26, .0),
      V3(.17, .14, .0),
      V3(.09, .06, -.01),
      V3(.0, .035, -.01),
      V3(-.09, .06, -.01),
      V3(-.17, .14, .0),
      V3(-.19, .26, .0),
      V3(-.14, .34, .0),
      V3(-.055, .26, -.03),
      V3(.03, .16, -.03),
      V3(.075, .06, .0),
    ];
    return FoodModel([
      for (final (a, b) in const [(0, 3), (3, 6), (6, 8), (8, 11), (11, 14)])
        [
          _tube(
            rope.sublist(a, b + 1),
            .042,
            0xA8622C,
            n: 7,
            fat: (t) => a == 0
                ? .72 + .36 * t
                : b == 14
                ? 1.08 - .36 * t
                : 1.08,
            paint: (s, k) => k == 1 || k == 2 ? 0xC07A3C : 0x9A5426,
          ),
          for (var i = a; i < b; i++)
            _bead(
              rope[i].x * 1.01,
              rope[i].y + .012,
              rope[i].z + .036,
              .011,
              0xFFFFFF,
            ),
        ],
    ]);
  },
  'corndog': () => _dipped(
    const [
      (.05, .19),
      (.088, .22),
      (.092, .32),
      (.092, .42),
      (.086, .52),
      (.045, .575),
    ],
    const [0xC97A32],
    n: 11,
    paint: (i, k) => k % 4 == 1
        ? 0xE3A552
        : (i + k).isEven
        ? 0xD08A34
        : 0xC47A2A,
    on: [
      for (final (i, y) in const [.25, .31, .37, .43, .49].indexed)
        _tube(
          [
            V3(-.055, y, .074),
            V3(0, y + .03 * (i.isEven ? 1 : -1), .096),
            V3(.055, y, .074),
          ],
          .012,
          0xFFD84D,
          n: 4,
        ),
    ],
  ),
  'funnel': () => FoodModel(
    [
      for (var i = 0; i < 4; i++)
        [
          // One thin line of batter, round and round and over itself.
          _tube(
            [
              for (var k = 0; k <= 9; k++)
                () {
                  final a = k * .78 + i * 1.6;
                  final r = .185 - i * .034 + .022 * math.sin(k * 2.3 + i);
                  return V3(
                    math.cos(a) * r,
                    .05 + i * .024 + .014 * math.sin(k * 1.9),
                    math.sin(a) * r * .94,
                  );
                }(),
            ],
            .026,
            i.isEven ? 0xE0A24A : 0xD08E3C,
            n: 4,
            under: false,
          ),
          _tube(
            [
              for (var k = 0; k <= 4; k++)
                V3(
                  -.17 + k * .085,
                  .066 + i * .022 + .02 * math.sin(k * 2.0 + i),
                  -.1 + i * .066 + .03 * math.sin(k * 1.9 + i),
                ),
            ].map(_to(0, 0, 0, turn: i * .9)).toList(),
            .023,
            i.isEven ? 0xD9963F : 0xE8B25C,
            n: 4,
            under: false,
          ),
        ],
      [
        ..._bits(0, .165, 0, const [0xFFFFFF], n: 16, r: .16, size: .012),
        for (final (x, z) in const [(-.05, .04), (.07, -.02), (.0, -.09)])
          ..._strawberry(x, .15, z, k: 1, leaf: true),
      ],
    ],
    [_dish(0, 0, .25, .23, 0xF3E8D6)],
  ),
  'wafflestick': () => FoodModel(
    [
      for (var i = 0; i < 4; i++)
        [
          _m(0, 0, .15, .075, .2 + i * .115, .112, i > 1 ? _fudge : 0xD99A44),
          for (final s in [-1.0, 1.0]) ...[
            for (final d in [-.055, .0, .055])
              _m(
                d,
                s * .042,
                .018,
                .014,
                .202 + i * .115,
                .108,
                i > 1 ? 0x7A4A30 : 0xEBBC68,
              ),
            _m(
              0,
              s * .043,
              .148,
              .014,
              .245 + i * .115,
              .018,
              i > 1 ? 0x7A4A30 : 0xEBBC68,
            ),
          ],
          if (i > 1)
            for (var k = 0; k < 6; k++)
              _bead(
                -.055 + (k % 3) * .055,
                .225 + i * .115 + (k ~/ 3) * .05,
                .052,
                .0095,
                const [
                  0xFF5C84,
                  0x6CCBFF,
                  0xFFE27A,
                  0x5CE8C0,
                  0xFFFFFF,
                ][(k + i) % 5],
              ),
        ],
    ],
    [_pick(.24)],
  ),
  'crepe': () => FoodModel(
    [
      [
        _lathe(
          0,
          0,
          const [(0, .1), (.06, .1), (.11, .24), (0, .24)],
          0xF0D090,
          n: 12,
          paint: (s, k) => k % 3 == 0 ? 0xDDB468 : 0xF3D89A,
        ),
      ],
      [
        _lathe(
          0,
          0,
          const [
            (0, .24),
            (.11, .24),
            (.16, .4),
            (.15, .41),
            (.09, .36),
            (0, .35),
          ],
          0xF5DCA0,
          n: 14,
          bump: (i) => i.isEven ? 1.04 : .95,
          paint: (s, k) => k % 4 == 0 ? 0xDDB468 : 0xF5DCA0,
        ),
      ],
      [_swirl(0, -.01, .36, .085, .1, 0xFFFFFF, turns: 2.4, thick: .05)],
      [
        ..._strawberry(-.07, .44, .06, k: 1.15, tip: .3),
        ..._strawberry(.06, .45, .07, k: 1.15, tip: .3),
        ..._strawberry(0, .5, -.01, k: 1.15),
        _lathe(
          0,
          0,
          _can(.035, .035, 0, .016),
          0xFFE99A,
          n: 9,
          at: _to(.1, .44, -.03, tip: .5),
        ),
        _tube(
          const [
            V3(-.09, .43, .1),
            V3(-.03, .46, .12),
            V3(.03, .44, .125),
            V3(.09, .45, .1),
          ],
          .011,
          _fudge,
          n: 4,
        ),
        _tube(
          const [V3(-.05, .42, -.08), V3(-.1, .64, -.13)],
          .02,
          0xE8B56A,
          n: 6,
          paint: (s, k) => k.isEven ? 0xE8B56A : 0xC98A3E,
        ),
      ],
    ],
    [_paper(0xFFB3CE, .045, .115, .26, dots: 0xFFFFFF)],
  ),
  'bubbletea': () =>
      _tall(0xD8A878, low: 0xB8804A, pearls: 0x2A1A14, straw: 0x2A2E38),
  'tarotea': () =>
      _tall(0xC9A6F0, low: 0xA884DC, pearls: 0x2A1A14, straw: 0x9A6BD0),
  'mangoshake': () =>
      _tall(0xFFB84D, low: 0xFF9A1E, top: 0xFFF3DC, straw: 0x4FA36B),
  'lemonade': () => _tall(0xFFF3A0, straw: 0xE5484D, slice: 0xFFD23A),
  'melonsoda': () =>
      _tall(0x5CD07A, low: 0x35B05A, top: 0xFFF3DC, cherry: _berry),
  'strawshake': () => _tall(
    0xFF9DBF,
    low: 0xFF6F9A,
    top: 0xFFFFFF,
    cherry: _berry,
    straw: 0xFFFFFF,
  ),
  'cococup': () => FoodModel(
    [
      for (var i = 0; i < 4; i++)
        [
          _disc(
            0,
            0,
            .11 + i * .008,
            .1 + i * .035,
            i == 3 ? 0xF4F8FF : 0xE3ECF6,
            n: 14,
          ),
        ],
    ],
    [
      // Cut open: green outside, white in it.
      _lathe(
        0,
        0,
        const [
          (0, 0),
          (.09, 0),
          (.17, .06),
          (.19, .14),
          (.165, .235),
          (.145, .24),
          (.13, .235),
          (.115, .1),
          (0, .08),
        ],
        0x6FA84A,
        n: 14,
        cs: const [
          0x5A8A38,
          0x5F963E,
          0x6FA84A,
          0x7DB858,
          0xF7F3E8,
          0xFFFFFF,
          0xF4F0E4,
          0xEDE8DA,
        ],
      ),
      _straw(.05, -.03, .12, .38, 0xE5484D),
      // A paper umbrella.
      _tube(const [V3(-.06, .1, .0), V3(-.1, .46, .02)], .007, 0xE8CFA0, n: 4),
      _lathe(
        0,
        0,
        const [(.12, 0), (0, .05)],
        0xFF8FB8,
        n: 8,
        paint: (s, k) => k.isEven ? 0xFF8FB8 : 0xFFFFFF,
        at: _to(-.097, .41, .02, roll: .1),
      ),
      ..._citrus(.15, .23, .05, 0xFF9A3C, turn: -.4),
    ],
  ),
  'skewer': () => _skewered(
    (i, y) => switch (i) {
      1 => [
        _lathe(
          0,
          0,
          _pill(.07, y + .015, .05),
          0x6FB04A,
          n: 8,
          cs: const [0x5A9A3C, 0x6FB04A, 0x8CD45E, 0x7DC052, 0xBFE09A],
        ),
      ],
      3 => [
        _lathe(
          0,
          0,
          _pill(.07, y + .015, .05),
          _berry,
          n: 8,
          cs: const [0xB8202E, _berry, 0xF25C5C, _berry, 0xF58A80],
        ),
      ],
      _ => [
        _lump(
          0,
          0,
          .085,
          y - .012,
          i == 2 ? 0x9A4A2A : 0x8A3F24,
          seed: i,
          n: 8,
        ),
        for (final d in [-.02, .02])
          _tube(
            [V3(-.05, y + .05 + d, .064), V3(.05, y + .064 + d, .064)],
            .008,
            0x4A1E10,
            n: 3,
          ),
      ],
    },
    5,
    .088,
  ),
  'chickenstick': () => _skewered(
    (i, y) => [
      _lump(
        0,
        0,
        .086,
        y - .012,
        i.isEven ? 0xC97A32 : 0xD98E3A,
        seed: i * 3 + 1,
        n: 8,
      ),
      _lathe(
        0,
        0,
        [(.078, y + .06), (.06, y + .1), (0, y + .12)],
        0x8A4216,
        n: 8,
        bump: (k) => .7 + .5 * _any(k + i * 5),
      ),
      ..._bits(
        0,
        y + .1,
        .03,
        const [_sesame],
        n: 4,
        r: .045,
        size: .008,
        seed: i,
      ),
    ],
    4,
    .108,
  ),
  'corncob': () => _dipped(
    [
      (.05, .19),
      (.084, .23),
      (.09, .29),
      (.09, .35),
      (.09, .41),
      (.086, .47),
      (.07, .53),
      (.03, .575),
    ],
    const [0xFFD24D],
    n: 14,
    paint: (i, k) => (i * 5 + k * 3) % 11 == 0
        ? 0x9A5A24
        : (i + k).isEven
        ? 0xFFDC5E
        : 0xF2B832,
    on: [
      _cube(.03, .43, .085, .045, 0xFFF0A8, .3),
      for (final (i, y) in const [.27, .38, .49].indexed)
        _bead(-.03 + i * .03, y, .09, .01, 0xC4301E),
    ],
  ),
  'squid': () => FoodModel(
    [
      [
        for (var i = 0; i < 6; i++)
          _tube(
            [
              V3(-.05 + i * .02, .27, .0),
              V3(-.09 + i * .036, .2, .03 * (i.isEven ? 1 : -1)),
              V3(-.11 + i * .044, .15, .012),
            ],
            .017,
            0xE8A898,
            n: 5,
            fat: (t) => 1.1 - .6 * t,
          ),
      ],
      for (final (i, (y, h, w0, w1)) in const [
        (.26, .1, .075, .11),
        (.36, .1, .11, .1),
        (.46, .09, .1, .06),
        (.55, .06, .12, .012),
      ].indexed)
        [
          _lathe(
            0,
            0,
            [(0, y), (w0, y), (w1, y + h), (0, y + h)],
            i.isEven ? 0xF0C0A8 : 0xE8B09A,
            n: 10,
            sz: .45,
          ),
          if (i < 3)
            for (final d in [.03, .07])
              _tube(
                [V3(-w0 * .7, y + d, .04), V3(w0 * .7, y + d + .022, .04)],
                .007,
                0x7A3A1E,
                n: 3,
              ),
        ],
    ],
    [_pick(.3)],
  ),
  'sausage': () => _dipped(
    const [
      (.035, .19),
      (.062, .215),
      (.066, .3),
      (.066, .39),
      (.064, .48),
      (.035, .53),
    ],
    const [0xB5452F],
    n: 10,
    paint: (i, k) => k == 2
        ? 0xE08A6A
        : (k + i) % 5 == 0
        ? 0x8A2E1E
        : 0xB5452F,
    on: [
      for (final y in [.26, .33, .4, .46])
        _tube(
          [V3(-.045, y, .05), V3(0, y + .015, .066), V3(.045, y + .03, .05)],
          .01,
          0xE8A080,
          n: 3,
        ),
      _tube(
        [
          for (var i = 0; i <= 6; i++)
            V3(i.isEven ? -.02 : .022, .24 + i * .038, .07),
        ],
        .009,
        0xFFD84D,
        n: 4,
      ),
    ],
  ),
  'fishstick': () => FoodModel(
    [
      for (final (i, shape) in const [
        [(-.1, -.13), (.1, -.13), (.03, -.24), (-.03, -.24)],
        [(-.03, -.23), (.03, -.23), (.085, -.34), (-.085, -.34)],
        [(-.085, -.34), (.085, -.34), (.08, -.45), (-.08, -.45)],
        [(-.08, -.45), (.08, -.45), (.02, -.56), (-.02, -.56)],
      ].indexed)
        [
          _sheet(
            shape,
            -.032,
            .064,
            i == 2
                ? 0xC9A070
                : i == 0
                ? 0x7A8A9A
                : 0xA8B8C4,
            side: 0x8FA0B0,
            at: _to(0, 0, 0, tip: math.pi / 2),
          ),
          if (i == 1 || i == 2)
            for (final d in [.03, .075])
              _tube(
                [
                  V3(-.06, -shape[0].$2 + d, .034),
                  V3(.06, -shape[0].$2 + d + .02, .034),
                ],
                .007,
                0x5A3018,
                n: 3,
              ),
          if (i == 3)
            _ball(
              0,
              0,
              .015,
              0,
              0xFFFFFF,
              n: 6,
              rings: 3,
              at: _to(.028, .475, .03),
            ),
          if (i == 3) _bead(.028, .482, .046, .007, _ink),
        ],
    ],
    [_pick(.62, 0xE8CFA0, .011)],
  ),
  'sweetpotato': () => FoodModel(
    [
      for (final (i, (y, h, r0, r1)) in const [
        (.05, .1, .07, .105),
        (.15, .1, .105, .112),
        (.25, .08, .112, .105),
      ].indexed)
        [
          _lathe(
            0,
            0,
            [(0, y), (r0, y), (r1, y + h), (0, y + h)],
            0x8A3A5A,
            n: 11,
            bump: (k) => .93 + .12 * _any(k),
            paint: (s, k) => (s + k + i) % 5 == 0 ? 0x6E2A46 : 0x8A3A5A,
          ),
        ],
      [
        _lathe(
          0,
          0,
          const [(0, .33), (.1, .33), (.085, .39), (.04, .43), (0, .44)],
          0xF7B23A,
          n: 11,
          bump: (k) => .85 + .22 * _any(k + 3),
          cs: const [0xE89A22, 0xF2A52E, 0xF7B23A, 0xFFC85A],
        ),
        _cube(0, .425, .01, .055, 0xFFF0A8, .4),
        _lathe(
          0,
          0,
          const [(.1, .31), (.128, .37), (.12, .374), (.095, .33)],
          0x7A304E,
          n: 11,
          bump: (k) => k.isEven ? 1.1 : .92,
        ),
      ],
    ],
    [_paper(0xF3E8D6, .08, .125, .2, dots: 0xE8D3B0)],
  ),
};

V3 _bent(double t) => V3(.05 * math.sin(t * math.pi) - .02, .19 + t * .42, 0);

/// A ribbon tied round something.
List<Box> _bow(double x, double y, double z, int c) => [
  for (final s in [-1.0, 1.0])
    _sheet(
      [(0, -.008), (s * .07, -.035), (s * .07, .035), (0, .008)],
      0,
      .014,
      c,
      side: _dark(c),
      at: _to(x, y, z, tip: math.pi / 2),
    ),
  _ball(x, z + .006, .016, y - .016, _light(c, .3), n: 6, rings: 3),
];
