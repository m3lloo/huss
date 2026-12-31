part of 'films.dart';

// --- The Distance Between Us ---------------------------------------------------------
//
// A wrong number, and a walk together every evening at seven, each in their own
// place. The clue is there all along: the hills behind {a} get lower in every
// walk, and the boots get muddier.

const _distanceCountryLight = _Light(0x6E86B8, 0xF2C08A, 0x6FA05A, 0x679756);
const _distanceHarbourLight = _Light(0x5A78B0, 0xF0B59A, 0xB7A691, 0xAD9C87);
const _distanceSplitLight = _Light(0x647FB4, 0xF1BB92, 0x6FA05A, 0x679756);
const _distanceGreyLight = _Light(0x56617E, 0x9AA0B0, 0x9E958A, 0x958C82);
const _distanceDuskLight = _Light(
  0x23295C,
  0xD98578,
  0xB7A691,
  0xAD9C87,
  dark: true,
  stars: .35,
);
const _distanceDuskLand = _Light(
  0x2B2F66,
  0xE59A74,
  0x6FA05A,
  0x679756,
  dark: true,
  stars: .3,
);
const _distanceGoldLight = _Light(0x6FA0DC, 0xFFDFA6, 0x82B05C, 0x79A756);
const _distanceRoseLight = _Light(0x6355A6, 0xFFA98A, 0x3F86B8, 0x3B80B2);
const _distanceRoseLand = _Light(0x6355A6, 0xFFA98A, 0xBFA592, 0xB59B88);
const _distanceStormLight = _Light(0x46536A, 0x93A0AC, 0x5F8A56, 0x59824F);
const _distancePaleLight = _Light(0x6FA3CE, 0xF8E2C0, 0xA2AC6C, 0x9AA566);
const _distanceSeaLight = _Light(0x4F86CC, 0xFFC48A, 0x82AC5C, 0x7AA456);
const _distanceEbbLight = _Light(0x4E5580, 0xC79CA0, 0x9E958A, 0x958C82);
const _distanceSplitNight = _Light(
  0x10183E,
  0x54508C,
  0x5E8350,
  0x57794A,
  dark: true,
  stars: .9,
);
const _distanceRoomLight = _Light(
  0x10142A,
  0x2A2E4A,
  0x8A6B58,
  0x80624F,
  wall: 'distance_homewall',
  dark: true,
);
const _distanceNightLight = _Light(
  0x121A33,
  0x3A3F63,
  0x5E8350,
  0x57794A,
  dark: true,
  stars: .5,
);

// --- what only this film has ----------------------------------------------------------

final _distanceProps = <String, List<Box>>{
  // The thin line down the middle of the picture.
  'distance_split': [_b(0, 0, .12, .12, 0, 14, 0xFFF6EC)],
  'distance_phone': [
    _b(0, 0, .26, .05, 0, .46, 0x3F6FD8),
    _b(0, .035, .21, .02, .04, .38, 0xE9F6FF, true),
  ],
  // A phone laid down, its screen up.
  'distance_lying': [
    _b(0, 0, .36, .62, 0, .07, 0x3F6FD8),
    _b(0, 0, .29, .52, .07, .012, 0xE9F6FF, true),
  ],
  'distance_cup': [
    _b(0, 0, .24, .24, 0, .34, 0xF6EFE4),
    _b(0, 0, .25, .25, .08, .14, 0xB98652),
    _b(0, 0, .27, .27, .34, .06, 0x5A3E2B),
  ],
  'distance_mile': [
    _b(0, 0, .6, .4, 0, .8, 0xB9BBBF),
    _b(0, 0, .46, .36, .8, .16, 0xB9BBBF),
    _b(0, .21, .42, .02, .34, .34, 0xF6F4EE),
    _b(0, .23, .26, .02, .52, .06, 0x3A3F4A),
    _b(0, .23, .18, .02, .4, .06, 0x3A3F4A),
  ],
  // The old bridge, three arches of stone.
  'distance_oldbridge': [
    for (final x in [-2.7, -.9, .9, 2.7]) _b(x, 0, .5, 1.3, 0, 1.0, 0x8E877C),
    for (final x in [-1.8, 0.0, 1.8]) ...[
      _b(x - .5, 0, .34, 1.3, .7, .3, 0x9A9388),
      _b(x + .5, 0, .34, 1.3, .7, .3, 0x9A9388),
    ],
    _b(0, 0, 6.4, 1.4, 1.0, .34, 0xA8A095),
    _b(0, .62, 6.4, .16, 1.34, .36, 0xBAB2A6),
    _b(0, -.62, 6.4, .16, 1.34, .36, 0xBAB2A6),
    for (var i = 0; i < 7; i++)
      _b(-2.85 + i * .95, .63, .24, .22, 1.7, .2, 0x8E877C),
  ],
  'distance_oak': [
    _b(0, 0, .6, .6, 0, 1.7, 0x6B4A33),
    _b(0, 0, 2.6, 1.8, 1.5, 1.1, 0x4E8A4C),
    _b(-.3, 0, 1.8, 1.5, 2.6, .8, 0x5D9B57),
    _b(.7, .2, 1.3, 1.3, 2.3, .7, 0x67A55E),
  ],
  'distance_hay': [
    _b(0, 0, 1.3, .9, 0, .8, 0xD9B45C),
    _b(-.3, 0, .1, .94, 0, .82, 0x9A7A3A),
    _b(.3, 0, .1, .94, 0, .82, 0x9A7A3A),
  ],
  'distance_rock': [
    _b(0, 0, 1.3, .8, 0, .5, 0x8B8D92),
    _b(0, .05, 1.0, .65, .5, .24, 0x9A9CA2),
  ],
  // A signpost with a board that points the way.
  'distance_post': [
    _b(0, -.05, .16, .12, 0, 2.7, 0x6B4A33),
    _b(0, .02, 1.5, .06, 1.86, .74, 0xF6F1E4),
    _b(.86, .02, .24, .06, 2.02, .42, 0xF6F1E4),
  ],
  // The bakery: a striped awning, loaves in a lit window and a big bun for
  // a sign.
  'distance_bakery': [
    _b(0, 0, 4.4, 1.6, 0, 3.6, 0xF2DDB4),
    _b(0, 0, 4.8, 2.0, 3.6, .3, 0xA8503F),
    _b(0, 0, 3.6, 1.6, 3.9, .3, 0x93453A),
    _b(-1.45, .82, .9, .06, 0, 2.0, 0x6A4530),
    _b(.55, .82, 2.3, .06, .7, 1.3, 0xFFE2A0, true),
    _b(.55, .9, 2.4, .2, .6, .12, 0x6A4530),
    for (final x in [-.2, .55, 1.3]) ...[
      _b(x, .9, .56, .2, .74, .24, 0xC27C3C),
      _b(x, .92, .36, .2, .98, .1, 0xD9974F),
    ],
    for (var i = 0; i < 8; i++)
      _b(
        -1.93 + i * .55,
        1.0,
        .55,
        .5,
        2.2,
        .24,
        i.isEven ? 0xE5484D : 0xFFF9EC,
      ),
    _b(0, .84, 1.2, .08, 2.7, .6, 0xD9974F),
    _b(0, .9, .8, .08, 3.3, .18, 0xD9974F),
    for (final x in [-.3, 0.0, .3]) _b(x, .92, .1, .06, 2.85, .34, 0xF2D08A),
  ],
  // The old clock tower, its clock at seven and its bell hung open above.
  'distance_tower': [
    _b(0, 0, 2.3, 2.3, 0, .4, 0x8E877C),
    _b(0, 0, 1.9, 1.9, .4, 3.0, 0xD7C3A0),
    _b(0, 0, 2.2, 2.2, 3.4, .22, 0x8E877C),
    _b(0, .97, 1.4, .06, 1.9, 1.4, 0x4E3F3C),
    _b(0, 1.0, 1.2, .06, 2.0, 1.2, 0xFFF6DC, true),
    // The long hand up, the short one at seven.
    _b(0, 1.05, .09, .03, 2.6, .5, 0x23262E),
    for (var i = 1; i < 5; i++)
      _b(-.05 * i, 1.06, .1, .03, 2.55 - .087 * i, .1, 0x23262E),
    for (final (x, z) in [(-.85, -.85), (.85, -.85), (-.85, .85), (.85, .85)])
      _b(x, z, .22, .22, 3.62, 1.4, 0xD7C3A0),
    _b(0, 0, 2.3, 2.3, 5.02, .2, 0x8E877C),
    _b(0, 0, 2.0, 2.0, 5.22, .4, 0x4F7FA0),
    _b(0, 0, 1.3, 1.3, 5.62, .4, 0x4F7FA0),
    _b(0, 0, .6, .6, 6.02, .4, 0x466F8C),
  ],
  // A baker's sign by the road: a big bun on a post.
  'distance_bunsign': [
    _b(0, -.06, .14, .1, 0, 1.9, 0x6B4A33),
    _b(0, 0, 1.3, .1, 1.7, .6, 0xD9974F),
    _b(0, 0, .9, .1, 2.3, .22, 0xD9974F),
    for (final x in [-.35, 0.0, .35]) _b(x, .06, .11, .04, 1.9, .46, 0xF2D08A),
  ],
  // Names too far gone to read.
  'distance_scrawl': [
    _b(-.05, .06, 1.0, .02, 2.34, .08, 0x5A6472),
    _b(-.2, .06, .7, .02, 2.06, .08, 0x5A6472),
  ],
  'distance_boat': [
    _b(0, 0, 2.6, 1.0, 0, .5, 0x3F6FD8),
    _b(0, 0, 2.8, 1.1, .5, .12, 0xF6F4EE),
    _b(.2, 0, .1, .1, .6, 2.6, 0x6B4A33),
    _b(.85, 0, 1.2, .05, 1.1, 1.7, 0xF6EFE4),
    _b(-.2, 0, .7, .05, 1.1, 1.1, 0xE0708E),
  ],
  // Crates of the morning's catch on the quay.
  'distance_crates': [
    _b(-.4, 0, .8, .7, 0, .5, 0x9A6A43),
    _b(.45, .05, .7, .6, 0, .45, 0x8A5C3A),
    _b(-.2, 0, .7, .6, .5, .45, 0xA87A50),
  ],
  // A stretch of the old bridge to walk over: the wall at the back of it, and
  // the low one in front.
  'distance_span': [
    _b(0, 0, 7.0, .4, 0, 1.0, 0x9A9388),
    _b(0, 0, 7.2, .54, 1.0, .18, 0xBAB2A6),
    for (final x in [-3.3, -1.1, 1.1, 3.3]) ...[
      _b(x, 0, .6, .6, 0, 1.4, 0xA8A095),
      _b(x, 0, .74, .74, 1.4, .16, 0xBAB2A6),
    ],
    for (var i = 0; i < 6; i++)
      _b(-2.7 + i * 1.08, .21, .5, .04, .25 + (i % 2) * .34, .22, 0x8E877C),
  ],
  'distance_kerb': [
    _b(0, 0, 7.0, .3, 0, .3, 0xA8A095),
    for (final x in [-3.3, 3.3]) _b(x, 0, .5, .5, 0, .6, 0xBAB2A6),
  ],
  'distance_well': [
    _b(0, 0, 1.4, 1.4, 0, .8, 0x9A9388),
    _b(0, 0, 1.0, 1.0, .8, .02, 0x2F5A78),
    for (final x in [-.6, .6]) _b(x, 0, .12, .12, .8, 1.3, 0x6B4A33),
    _b(0, 0, 1.8, 1.4, 2.1, .16, 0xA8503F),
    _b(0, 0, 1.4, .8, 2.26, .2, 0x93453A),
    _b(0, 0, .26, .26, 1.2, .26, 0x9A6A43),
  ],
  'distance_dune': [
    _b(0, 0, 5.0, 2.6, 0, .5, 0xE0C98F),
    _b(-.3, 0, 3.6, 2.0, .5, .4, 0xE8D49E),
    _b(-.6, 0, 2.0, 1.4, .9, .3, 0xEEDCAC),
    for (final (x, h) in [(-1.0, .7), (-.7, .9), (-.4, .6), (.6, .4)])
      _b(x, .3, .07, .07, 1.0, h, 0x9DB06A),
  ],
  // A small tent, its front open.
  'distance_tent': [
    for (var i = 0; i < 5; i++)
      _b(0, 0, 2.6 - i * .5, 2.0, i * .36, .37, i.isEven ? 0xE8863C : 0xF29A50),
    for (var i = 0; i < 4; i++)
      _b(0, 1.01, 1.4 - i * .34, .03, i * .36, .37, 0x3A2A2E),
    _b(0, 0, .16, 2.2, 1.8, .1, 0xFFF3DC),
  ],
  // Wood in a ring of stones, for a fire.
  'distance_logs': [
    for (var i = 0; i < 6; i++)
      _b(
        .55 * math.cos(i * 1.05),
        .55 * math.sin(i * 1.05),
        .26,
        .26,
        0,
        .18,
        0x8B8D92,
      ),
    _b(0, 0, .8, .16, .04, .14, 0x6B4A33),
    _b(0, 0, .16, .8, .1, .14, 0x7A5638),
  ],
  // The soup, over the fire.
  'distance_pot': [
    for (final x in [-.62, .62]) _b(x, 0, .1, .1, 0, 1.7, 0x5A3E2B),
    _b(0, 0, 1.4, .1, 1.62, .1, 0x5A3E2B),
    _b(0, 0, .04, .04, 1.3, .34, 0x3A3F4A),
    _b(0, 0, .62, .56, .78, .5, 0x3A3F4A),
    _b(0, 0, .72, .66, 1.24, .08, 0x545B69),
    _b(0, 0, .52, .46, 1.32, .02, 0xE08A3C),
  ],
  // Nets hung up to dry.
  'distance_net': [
    for (final x in [-1.2, 1.2]) _b(x, 0, .12, .12, 0, 2.2, 0x6B4A33),
    _b(0, 0, 2.6, .08, 2.1, .1, 0x7A5638),
    for (var i = 0; i < 8; i++)
      _b(-1.05 + i * .3, .02, .04, .03, .7, 1.4, 0x4F8F8A),
    for (var i = 0; i < 4; i++)
      _b(0, .03, 2.3, .03, .75 + i * .4, .04, 0x4F8F8A),
    for (final x in [-.8, .1, .9]) _b(x, .06, .18, .14, .62, .18, 0xE5734A),
  ],
  // The posts of a pier, with ropes from one to the next and lamps on some.
  'distance_piles': [
    for (final x in [-1.5, 1.5])
      for (var i = 0; i < 7; i++) ...[
        _b(x, -12.0 + i * 3.0, .24, .24, 0, 1.24, 0x6B4A33),
        if (i.isOdd && x > 0) ...[
          _b(x, -12.0 + i * 3.0, .1, .1, 1.24, 1.5, 0x4A3A30),
          _b(x, -12.0 + i * 3.0, .34, .34, 2.74, .36, 0xFFE2A0, true),
          _b(x, -12.0 + i * 3.0, .44, .44, 3.1, .1, 0x4A3A30),
        ],
        if (i < 6)
          for (var j = 0; j < 3; j++)
            _b(
              x,
              -11.5 + i * 3.0 + j,
              .06,
              1.02,
              j == 1 ? .78 : .92,
              .06,
              0xE9D9B4,
            ),
      ],
  ],
  // The same boat with no water under it.
  'distance_wreckboat': [
    for (var i = 0; i < 5; i++) ...[
      _b(-1.1 + i * .55, 0, .56, 1.0, i * .1, .5, 0x3F6FD8),
      _b(-1.1 + i * .55, 0, .56, 1.1, .5 + i * .1, .12, 0xF6F4EE),
    ],
    for (var i = 0; i < 6; i++)
      _b(.1 - i * .12, 0, .13, .1, .8 + i * .42, .44, 0x6B4A33),
    _b(.7, 0, .2, .3, 0, .3, 0x6B4A33),
  ],
  'distance_table': [
    _b(0, 0, 3.4, 1.9, .84, .14, 0xA87A50),
    for (final x in [-1.4, 1.4]) ...[
      _b(x, 0, .8, .8, 0, .84, 0x8A5A34),
      _b(x, 0, .86, .86, .2, .1, 0x4A4F5C),
      _b(x, 0, .86, .86, .6, .1, 0x4A4F5C),
    ],
  ],
  // The whole way on one sheet: hills, a bridge, dunes, a bakery, the sea.
  'distance_map': [
    _b(0, 0, 3.0, 1.6, 0, .012, 0xF1E4C4),
    _b(-.95, 0, .9, 1.4, .012, .004, 0xA9C98A),
    _b(-.1, 0, .8, 1.4, .012, .004, 0xC9D69A),
    _b(.55, 0, .5, 1.4, .012, .004, 0xE8D49E),
    _b(1.1, 0, .6, 1.4, .012, .004, 0x7CC0E0),
    // The river, and the bridge over it.
    _b(-.68, 0, .1, 1.4, .016, .003, 0x7CC0E0),
    _b(-.68, .12, .28, .12, .02, .03, 0x8E877C),
    for (final (x, z, k) in const [
      (-1.2, -.3, 1.0),
      (-1.0, -.42, .8),
      (-1.28, .02, .7),
    ]) ...[
      _b(x, z, .26 * k, .16 * k, .016, .04, 0x5F8F5C),
      _b(x, z, .16 * k, .1 * k, .056, .04, 0x4E7A4C),
    ],
    for (final (x, z) in const [(-.3, -.42), (.0, .44), (-.16, -.2)])
      _b(x, z, .1, .1, .016, .08, 0x3F7F4C),
    // The bakery and the tower.
    _b(.44, .3, .2, .14, .016, .1, 0xF2DDB4),
    _b(.44, .3, .24, .18, .116, .04, 0xE5484D),
    _b(.8, -.3, .12, .12, .016, .2, 0xD7C3A0),
    _b(.8, -.3, .16, .16, .216, .05, 0x4F7FA0),
    _b(1.12, .2, .16, .08, .016, .05, 0xFFFFFF),
  ],
  'distance_loaf': [
    _b(0, 0, .5, .24, 0, .2, 0xC27C3C),
    _b(0, 0, .36, .18, .2, .07, 0xD9974F),
    for (final x in [-.12, .04, .2])
      _b(x - .04, 0, .05, .2, .24, .04, 0xF2D08A),
  ],
  'distance_tray': [
    _b(0, 0, 1.0, .5, 0, .05, 0x8A6A52),
    for (final x in [-.3, 0.0, .3]) _b(x, 0, .26, .34, .05, .18, 0xC27C3C),
  ],
  'distance_brolly': [
    _b(0, 0, .06, .06, -.2, 1.7, 0x3A3F4A),
    _b(0, 0, 1.7, 1.7, 1.44, .12, 0x35507A),
    _b(0, 0, 1.2, 1.2, 1.56, .14, 0x3F5F90),
    _b(0, 0, .6, .6, 1.7, .1, 0x35507A),
  ],
  'distance_homewall': [
    _b(0, 0, 24, .3, 0, 5.6, 0x5A6E8C),
    _b(0, .2, 24, .1, 0, 1.0, 0x44546E),
  ],
};

// --- the acting -------------------------------------------------------------------------

/// [p] with the phone to the ear: [side] -1 in the left of the picture's two
/// hands, 1 in the other. [low] takes it down again.
(Actor, Body) _distanceCall(Actor p, int side, {double low = 0}) => _inHands(
  p,
  'distance_phone',
  side: side,
  up: .42 - .5 * low,
  out: -.3 + .2 * low,
  drop: .2,
  k: 1.15,
);

/// Where the strokes are, seen from the hand that has the phone.
const _distanceRung = V3(0, .12, .12);

/// Little yellow strokes round a ringing phone at [at].
Body _distanceRing(V3 at, double t) {
  final polys = <Poly>[];
  if ((t * 1.1) % 1.0 < .62) {
    for (final s in [-1.0, 1.0]) {
      for (final (dx, dy) in const [(.26, .12), (.33, .0), (.26, -.12)]) {
        addBox(
          polys,
          V3(at.x + s * dx - .035, at.y + dy - .025, at.z),
          V3(at.x + s * dx + .035, at.y + dy + .025, at.z + .04),
          const Color(0xFFFFE066),
          finish: Finish.glow,
        );
      }
    }
  }
  return Body(polys);
}

/// Mud on the boots and up the legs of [p], [k] from 0 to 1: caked on the
/// front and the sides of whatever of them is near the ground.
Body _distanceMud(Actor p, double k) {
  final legs = [
    for (final q in p.blocks)
      if (q.limb == 'leg') q.at,
  ];
  if (legs.isEmpty) return Body(const []);
  final ground = legs.expand((at) => at).map((v) => v.y).reduce(math.min);
  final high = .14 + .34 * k;
  final ahead = V3(math.sin(p.facing), 0, math.cos(p.facing));
  final polys = <Poly>[];
  for (final at in legs) {
    final ex = at[1] - at[0], ey = at[2] - at[0], ez = at[4] - at[0];
    if (at[0].y > ground + high || ey.y < .02) continue;
    final top = ((ground + high - at[0].y) / ey.y).clamp(0.0, 1.0);
    V3 put(V3 v) => at[0] + ex * v.x + ey * v.y + ez * v.z;
    final gx = .016 / ex.length, gz = .016 / ez.length;
    void slab(V3 lo, V3 hi, int c) =>
        addBox(polys, lo, hi, Color(0xFF000000 | c), place: put);
    final (z0, z1) = ez.dot(ahead) > 0 ? (1.0, 1 + gz) : (-gz, 0.0);
    slab(V3(0, 0, z0), V3(1, top, z1), 0x6A4A2C);
    slab(V3(-gx, 0, 0), V3(0, top * .8, 1), 0x5C3F25);
    slab(V3(1, 0, 0), V3(1 + gx, top * .8, 1), 0x5C3F25);
    // Splashes higher up.
    if (top == 1) continue;
    slab(V3(.15, top, z0), V3(.45, top + .1 / ey.length, z1), 0x7C5A37);
  }
  return Body(polys);
}

/// One walking with the phone, from [from] to [to] between [t0] and [t1].
Moment _distanceStroll(
  double t,
  AvatarConfig c,
  Offset from,
  Offset to,
  double t0,
  double t1,
  bool talk, {
  double then = 0,
}) {
  final (who, phone) = _distanceCall(
    _walks(c, from, to, t0, t1, t, then: then, talk: talk),
    to.dx >= from.dx ? -1 : 1,
  );
  return _cut(actors: [who], bodies: [phone]);
}

/// The bell of the tower at ([x], [z]), swinging by [swing] radians.
Body _distanceBell(double x, double z, double swing) {
  final polys = <Poly>[];
  final c = math.cos(swing), s = math.sin(swing);
  const top = 4.95;
  V3 put(V3 v) => V3(x + v.x * c - v.y * s, top + v.x * s + v.y * c, z + v.z);
  void box(double w, double y0, double y1, int colour) => addBox(
    polys,
    V3(-w, y0, -w),
    V3(w, y1, w),
    Color(0xFF000000 | colour),
    place: put,
  );
  box(.05, -.3, 0, 0x3A3F4A);
  box(.24, -.55, -.3, 0xE8B64A);
  box(.34, -.85, -.55, 0xE8B64A);
  box(.46, -1.0, -.85, 0xD99F36);
  box(.08, -1.14, -1.0, 0x8A6A2A);
  return Body(polys);
}

double _distanceToll(double t, double from, double to) =>
    .45 *
    math.sin((t - from) * 4.2) *
    _ease(from, from + 1, t) *
    (1 - _ease(to - 1, to, t));

/// SEA, in letters on the board of the signpost at ([x], [z]).
Body _distanceSign(double x, double z) => Body([
  for (final q in _painted(
    const ['SEA'],
    2.42,
    z + .06,
    dot: .1,
    color: const Color(0xFF1F4E79),
  ).polys)
    q.moved(V3(x, 0, 0)),
]);

// --- moving about -------------------------------------------------------------------------

/// One stretch of a way: when it begins and ends, where to, and which way to
/// look there.
typedef _DistanceLeg = (double from, double to, Offset at, double? then);

/// [c] at [start], looking [face], and then going along [legs]: turning before
/// setting off, and standing still between them.
Actor _distanceGo(
  AvatarConfig c,
  Offset start,
  double face,
  List<_DistanceLeg> legs,
  double t, {
  bool talk = false,
  double nod = 0,
  double turn = 0,
  double seed = 0,
}) {
  var at = start, way = face;
  for (final (t0, t1, to, then) in legs) {
    if (t < t0) {
      way = turnToward(way, headingOf(at, to), _ease(t0 - .5, t0, t));
      break;
    }
    if (t < t1 + .45) {
      return _walks(c, at, to, t0, t1, t, then: then, talk: talk);
    }
    way = then ?? headingOf(at, to);
    at = to;
  }
  return _stands(
    c,
    at.dx,
    at.dy,
    way,
    t,
    talk: talk,
    nod: nod,
    turn: turn,
    seed: seed,
  );
}

/// Somebody going to and fro between [p] and [q], [each] seconds a way.
Actor _distancePace(
  AvatarConfig c,
  Offset p,
  Offset q,
  double each,
  double t, {
  double size = 1,
}) {
  final k = t % (2 * each + 3);
  return _distanceGo(c, p, headingOf(q, p), [
    (1, 1 + each, q, null),
    (2.5 + each, 2.5 + 2 * each, p, null),
  ], k).copyWith(size: size);
}

/// The baker of Larkport, all in white. [wave] lifts a hand.
Actor _distanceBaker(
  double x,
  double z,
  double face,
  double t, [
  double w = 0,
]) => _stands(
  const AvatarConfig(skin: 3, hair: 4, hairColor: 5, shirt: 21, pants: 9),
  x,
  z,
  face,
  t,
  seed: 5,
  reach: 1.7 * w + .12 * w * math.sin(t * 9),
  left: 0,
  nod: .08 * math.sin(t * 1.3),
);

/// Somebody with a rod at the edge of the quay, back to the town.
Actor _distanceFisher(double x, double z, double t) => _stands(
  _passer(7),
  x,
  z,
  _pi,
  t,
  seed: 3,
  reach: .8 + .05 * math.sin(t * 1.7),
  left: .7,
  turn: .5 * _ease(.5, .9, math.sin(t * .5)),
);

/// What is in the hands of whoever fishes at ([x], [z]).
Body _distanceRod(double x, double z) =>
    _prop(On('fishrod', x + .1, z - .75, y: .5));

/// Who else is on the quay: somebody fishing, and two children after each other.
List<Actor> _distanceFolk(double t, {double fish = 0, double kids = 0}) => [
  _distanceFisher(fish, -5.4, t),
  _distancePace(
    _kid(0),
    Offset(kids - 2.2, -3.0),
    Offset(kids + 2.2, -3.0),
    2.6,
    t,
    size: _childSize,
  ),
  _distancePace(
    _kid(3),
    Offset(kids + 2.4, -2.0),
    Offset(kids - 1.8, -2.0),
    3.1,
    t,
    size: _childSize,
  ),
];

/// Somebody going by under an umbrella.
(Actor, Body) _distanceUnder(Actor p) =>
    _inHands(p, 'distance_brolly', side: 1, up: .1, drop: .1);

/// Water thrown up round the feet of whoever wades.
Body _distanceSplash(Actor p, double t) {
  final polys = <Poly>[];
  if (p.swing.abs() > .05) {
    for (var i = 0; i < 7; i++) {
      final k = (t * 2.3 + i / 7) % 1.0, a = i * 2.4;
      final x = p.pos.x + (.3 + .5 * k) * math.sin(a);
      final z = p.pos.z + (.3 + .5 * k) * math.cos(a);
      final y = 1.2 * k * (1 - k) + .04;
      addBox(
        polys,
        V3(x - .05, y - .05, z - .05),
        V3(x + .05, y + .05, z + .05),
        i.isEven ? const Color(0xFFA9BFD6) : const Color(0xFF7A5A3A),
      );
    }
  }
  return Body(polys);
}

/// A gull at [at], its wings going when it is [up] in the air.
Body _distanceGull(V3 at, double face, double t, {bool up = false}) {
  final polys = <Poly>[];
  final c = math.cos(face), s = math.sin(face);
  V3 put(V3 v) =>
      V3(at.x + v.x * c + v.z * s, at.y + v.y, at.z - v.x * s + v.z * c);
  void box(V3 lo, V3 hi, int colour) =>
      addBox(polys, lo, hi, Color(0xFF000000 | colour), place: put);
  box(const V3(-.13, .16, -.3), const V3(.13, .42, .24), 0xFFFFFF);
  box(const V3(-.1, .36, .16), const V3(.1, .6, .4), 0xFFFFFF);
  box(const V3(-.05, .42, .4), const V3(.05, .5, .56), 0xF2A03D);
  box(const V3(-.08, .26, -.52), const V3(.08, .34, -.3), 0x3A3F4A);
  final flap = up ? .3 * math.sin(t * 13) : 0.0;
  for (final m in [-1.0, 1.0]) {
    if (up) {
      box(
        V3(m < 0 ? -.8 : .13, .3 + flap, -.2),
        V3(m < 0 ? -.13 : .8, .36 + flap, .14),
        0xC9CED8,
      );
    } else {
      box(
        V3(m < 0 ? -.18 : .13, .22, -.36),
        V3(m < 0 ? -.13 : .18, .38, .12),
        0xC9CED8,
      );
      box(V3(m * .07 - .02, 0, 0), V3(m * .07 + .02, .16, .04), 0xF2A03D);
    }
  }
  return Body(polys);
}

/// The sun, or with [moon] the moon, low over everything.
Body _distanceDisc(double x, double y, double r, int c, [double z = -40]) {
  final polys = <Poly>[];
  for (final (i, w) in const [.5, .8, .95, 1.0, .95, .8, .5].indexed) {
    addBox(
      polys,
      V3(x - w * r, y + (i - 3.5) * r * 2 / 7, z),
      V3(x + w * r, y + (i - 2.5) * r * 2 / 7, z + .1),
      Color(0xFF000000 | c),
      finish: Finish.glow,
    );
  }
  return Body(polys);
}

/// A boat under sail out on the water, going from the left to the right.
Body _distanceSail(
  double t,
  double z,
  double at,
  double pace, [
  double k = 1,
]) => _prop(
  On(
    'distance_boat',
    (at + t * pace + 20) % 40 - 20,
    z,
    y: .06 * math.sin(t * 1.4 + at),
    k: k,
  ),
);

/// Steam over a pot, in little puffs.
Body _distanceSteam(double x, double y, double z, double t) {
  final polys = <Poly>[];
  for (var i = 0; i < 5; i++) {
    final k = (t * .35 + i / 5) % 1.0, w = .05 + .09 * k * (1.4 - k);
    final dx = x + .16 * math.sin(k * 5 + i);
    addBox(
      polys,
      V3(dx - w, y + 1.1 * k - w, z - w),
      V3(dx + w, y + 1.1 * k + w, z + w),
      const Color(0xFFF6EFE4),
      finish: Finish.flat,
    );
  }
  return Body(polys);
}

/// A fire that burns at ([x], [z]), [high] times as high as a big one.
Body _distanceFire(double x, double z, double t, [double high = 1]) {
  final polys = <Poly>[];
  for (var i = 0; i < 5; i++) {
    final h = (.5 + .4 * math.sin(t * 9 + i * 2).abs()) * high;
    const w = .13;
    final dx = (i - 2) * .16, dz = .12 * math.sin(i * 2.6);
    addBox(
      polys,
      V3(x + dx - w, .16, z + dz - w),
      V3(x + dx + w, .16 + h, z + dz + w),
      Color(i.isEven ? 0xFFFF9F1C : 0xFFFFE066),
      finish: Finish.glow,
    );
  }
  return Body(polys);
}

// --- the sets ---------------------------------------------------------------------------

const _distanceSplitSet = [
  On('distance_split', 0, 2.0),
  On('distance_oak', -5.0, -3.6),
  On('distance_mile', -3.9, -1.6),
  On('distance_bakery', 5.2, -4.4, k: .9),
  On('distance_tower', 2.0, -6.0, k: .9),
];

/// The boat that leaks, up on two crates.
const _distanceLeakSet = [
  On('distance_split', 0, 2.0),
  On('distance_hay', -4.6, -2.4, r: .3),
  On('distance_mile', -.9, -2.2),
  On('distance_crates', 4.4, -1.5),
  On('distance_crates', 6.0, -1.5),
  On('rowboat', 5.2, -1.5, y: .52),
  On('distance_tower', 2.2, -6.0, k: .9),
];

const _distanceMealSet = [
  On('distance_split', 0, 2.0),
  On('distance_tent', -5.6, -3.0, r: .5),
  On('log', -1.9, -.9, r: -.3, k: .8),
  On('distance_logs', -3.5, -.3),
  On('distance_pot', -3.5, -.3),
  On('distance_bakery', 4.6, -3.6),
];

const _distanceStarsSet = [
  On('distance_split', 0, 2.0),
  On('distance_hay', -2.4, -.5),
  On('distance_hay', -4.0, -1.0, r: .4),
  On('distance_oak', -6.0, -3.6),
  On('parkbench', 2.4, -.5),
  On('distance_tower', 5.4, -4.6, k: .9),
];

const _distanceBridgeSet = [
  On('distance_span', 0, -.9),
  On('distance_kerb', 0, 2.2),
  On('distance_oldbridge', 0, -8.6, k: 1.25),
  On('distance_mile', 5.6, -1.4),
  On('distance_oak', 8.4, -4.0),
  On('distance_oak', -6.6, -4.2),
  On('distance_hay', -5.2, -2.0, r: .3),
];

const _distanceFieldSet = [
  On('distance_mile', 1.4, -1.4),
  On('distance_hay', 5.2, -2.6, r: .3),
  On('distance_hay', 6.8, -3.4, r: -.4),
  On('distance_oak', -8.4, -4.4),
  On('fence', -6.2, -5.6),
  On('fence', -2.2, -5.6),
];

const _distanceMudSet = [
  On('distance_mile', 1.4, -1.2),
  On('distance_rock', -3.0, -2.0),
  On('distance_rock', 5.6, -2.4),
  On('pine', 4.0, -4.0),
  On('pine', -5.6, -3.4),
  On('distance_oak', 9.0, -4.4),
];

const _distanceDuneSet = [
  On('distance_post', -3.4, -1.6),
  On('distance_scrawl', -3.4, -1.6),
  On('distance_mile', 1.7, -.7),
  On('reeds', 3.0, -1.6, k: 1.3),
  On('reeds', -1.4, -2.2, k: 1.4),
  On('distance_dune', 5.2, -4.4),
  On('distance_dune', -6.8, -5.0),
];

const _distanceLaneSet = [
  On('cottage', -7.0, -4.2),
  On('cottage', -1.4, -4.6, r: .12),
  On('distance_bakery', 4.6, -4.4, k: .86),
  On('distance_bunsign', 2.0, -1.7),
  On('distance_well', -4.2, -2.2),
  On('cottage', 10.4, -4.4, r: -.2),
  On('flowertub', .6, -2.6),
];

const _distanceDoorSet = [
  On('cottage', .9, -3.5, k: 1.35),
  On('distance_mile', -3.6, -1.8),
  On('flowertub', -1.7, -1.6),
  On('flowertub', 2.4, -1.4),
  On('distance_oak', -5.8, -4.4),
];

const _distancePostSet = [
  On('distance_post', 1.9, -1.3),
  On('distance_scrawl', 1.9, -1.3),
  On('distance_mile', -3.4, -1.6),
  On('bush', -5.0, -2.8),
  On('distance_rock', 4.6, -2.4),
];

const _distanceNightSet = [
  On('distance_rock', 0, -.6),
  On('distance_tent', 3.2, -2.6, r: -.4),
  On('distance_logs', -2.0, .4),
  On('distance_oak', -4.6, -3.4),
];

const _distanceSeaSet = [
  On('distance_post', 2.5, -1.9),
  On('distance_mile', -2.3, -3.4),
  On('reeds', -3.0, -5.0, k: 1.3),
  On('reeds', 3.6, -6.4, k: 1.2),
  On('distance_dune', -6.4, -6.0),
  On('distance_dune', 7.0, -7.4),
];

/// Past the boats and the bakery to the tower.
const _distanceQuaySet = [
  On('distance_tower', -5.4, -4.4),
  On('distance_bakery', 1.2, -4.2),
  On('distance_crates', 5.2, -3.6),
  On('distance_boat', 6.4, -8.2),
  On('distance_boat', 10.6, -8.8, k: 1.1),
  On('distance_net', 8.4, -3.4),
];

const _distanceLampSet = [
  On('lamppost', -6.4, -2.4),
  On('lamppost', -1.4, -2.4),
  On('lamppost', 3.6, -2.4),
  On('lamppost', 8.6, -2.4),
  On('distance_net', -4.0, -3.6),
  On('distance_crates', 1.0, -3.8),
  On('distance_boat', -5.0, -8.2),
  On('distance_boat', 5.4, -8.4),
];

const _distanceStillSet = [
  On('distance_bakery', -3.2, -4.2),
  On('distance_crates', 1.8, -3.6),
  On('distance_net', 4.2, -3.4),
  On('distance_boat', 7.6, -8.4),
  On('distance_boat', 2.0, -8.6),
];

const _distancePierSet = [
  On('distance_piles', 0, 0),
  On('distance_crates', -.9, -11.2),
  On('buoy', 6.0, -8.0),
  On('buoy', -5.4, -13.0),
];

/// The boats lie on the sand: the water has gone.
const _distanceEbbSet = [
  On('parkbench', 0, -1.0),
  On('distance_wreckboat', -4.2, -7.6),
  On('distance_wreckboat', 5.0, -8.6, r: _pi),
  On('distance_net', 3.4, -3.2),
  On('lamppost', -3.4, -2.6),
  On('anchor', 6.2, -7.0, y: -1.2, r: .4),
];

const _distanceBenchSet = [
  On('parkbench', 0, -1.0),
  On('distance_tower', 5.0, -4.6),
  On('distance_crates', -4.6, -2.6),
  On('flowertub', 2.6, -1.6),
  On('lamppost', -2.8, -2.8),
];

const _distanceClockSet = [
  On('distance_tower', 2.8, -4.2),
  On('distance_bakery', -4.4, -4.4),
  On('lamppost', -1.2, -3.2),
  On('distance_boat', 6.6, -8.2),
];

const _distanceMapSet = [
  On('distance_table', 0, .2),
  On('distance_map', 0, .2, y: .98),
  On('distance_bakery', -4.8, -4.4),
  On('distance_boat', 3.4, -8.4),
  On('flagline', 0, -4.6),
  On('distance_crates', 4.8, -3.0),
];

const _distanceLeaveSet = [
  On('parkbench', 0, -.6),
  On('distance_tower', 3.0, -5.6),
  On('distance_bakery', -5.0, -4.6),
];

const _distanceTownSet = [
  On('distance_bakery', -5.0, -4.4),
  On('distance_tower', 4.6, -4.6),
  On('distance_boat', 0, -8.6),
  On('flagline', 0, -5.6, k: 1.2),
];

const _distancePhonesSet = [
  On('parkbench', 0, -.6),
  On('distance_tower', 3.0, -5.9),
  On('distance_boat', -3.6, -8.4),
  On('lamppost', -2.6, -2.4),
];

/// Where {b} lives: one room over the harbour.
const _distanceRoomSet = [
  On('window', -2.2, -3.3, k: 1.2, y: -.4),
  On('curtainblue', -2.2, -3.2, k: 1.2, y: -.4),
  On('distance_table', 1.7, -.7, k: .62),
  On('armchair', 3.6, -1.6, r: -.7),
  On('cornerlamp', 4.6, -2.8),
  On('seamap', 1.4, -3.3),
  On('guestbed', -6.0, -1.6),
  On('tallbooks', 6.6, -3.0),
];

// --- the film -----------------------------------------------------------------------------

final FilmShot _distanceOpen = _taleShot(
  light: _distanceSplitLight,
  seconds: 25,
  set: _distanceSplitSet,
  title: 'The Distance Between Us',
  from: const Shot(-4.6, -.4, .55, .12, 5.2, y: 1.9),
  to: const Shot(0, -.5, 0, .1, 10.4, y: 2.2),
  lines: const [
    FilmLine(6, '', '{a} lived where the hills are.'),
    FilmLine(12, '', '{b} lived where the boats come in.'),
    FilmLine(18.4, '', 'Neither knew the other was there.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-7.0, .5),
        const Offset(-2.3, .5),
        1,
        13,
        t,
        then: .3,
      ),
      _walks(
        b,
        const Offset(8.0, .5),
        const Offset(2.3, .5),
        3,
        17,
        t,
        then: -.3,
      ),
    ],
    bodies: [_distanceSail(t, -10, 4, .35)],
  ),
);

/// Water running out of the boat that leaks.
Body _distanceLeak(double x, double z, double t) {
  final polys = <Poly>[];
  addBox(
    polys,
    V3(x - .9, .0, z - .2),
    V3(x + .9, .03, z + .5),
    const Color(0xFF6FB4DC),
  );
  for (final (n, dx) in const [-.6, 0.0, .5].indexed) {
    for (var i = 0; i < 3; i++) {
      final k = (t * (1.3 + n * .2) + i / 3 + n * .2) % 1.0;
      addBox(
        polys,
        V3(x + dx - .04, .62 * (1 - k), z - .04),
        V3(x + dx + .04, .62 * (1 - k) + .16, z + .04),
        const Color(0xFF9FD8F5),
        finish: Finish.glow,
      );
    }
  }
  return Body(polys);
}

final FilmShot _distanceWrong = _taleShot(
  light: _distanceSplitLight,
  seconds: 26,
  set: _distanceLeakSet,
  from: const Shot(4.0, -.6, -.55, .16, 4.8, y: 1.7),
  to: const Shot(0, -.3, 0, .1, 8.6, y: 2),
  lines: const [
    FilmLine(2.2, 'b', 'Hello? Is this the boat repair?'),
    FilmLine(8.2, 'a', 'No. There is no boat for miles.'),
    FilmLine(14.2, 'b', 'Oh. Wrong number. Sorry.'),
    FilmLine(20, 'a', 'Wait. What is wrong with the boat?'),
  ],
  act: (t, a, b, who) {
    final (me, mine) = _distanceCall(
      _distanceGo(
        a,
        const Offset(-6.4, .5),
        _pi / 2,
        [(3.0, 8.0, const Offset(-2.3, .5), .3)],
        t,
        talk: who == 'a',
      ),
      -1,
    );
    final (you, yours) = _distanceCall(
      _distanceGo(
        b,
        const Offset(4.4, .3),
        .5,
        [(9.5, 12.5, const Offset(2.3, .5), -.3)],
        t,
        talk: who == 'b',
        turn: t < 9 ? .7 * _pulse(4, 8.4, t) : .9 * _pulse(18, 25, t),
        seed: 2,
      ),
      1,
    );
    return _cut(
      actors: [me, you],
      bodies: [mine, yours, _distanceLeak(5.2, -.7, t)],
    );
  },
);

final FilmShot _distanceLong = _taleShot(
  light: _distanceDuskLight,
  seconds: 24,
  set: _distanceLampSet,
  from: const Shot(-6.2, -.2, .7, .08, 5, y: 1.9),
  to: const Shot(4.4, -1.6, -.35, .14, 11.5, y: 2.6),
  lines: const [
    FilmLine(1.2, 'b', 'It leaks. Are you really asking?'),
    FilmLine(7, 'a', 'I am out walking. I have time.'),
    FilmLine(13, '', 'The call should have lasted one minute.'),
    FilmLine(18.6, '', 'It lasted until dark.'),
  ],
  shade: (t) => .25 * _ease(12, 22, t),
  act: (t, a, b, who) {
    final m = _distanceStroll(
      t,
      b,
      const Offset(-7.2, .6),
      const Offset(5.4, .6),
      .4,
      22.5,
      who == 'b',
    );
    return _cut(
      actors: [
        ...m.actors,
        _distanceFisher(-2.6, -5.4, t),
        _walks(
          _passer(2),
          const Offset(9.4, -1.4),
          const Offset(-9, -1.4),
          2,
          23,
          t,
        ),
      ],
      bodies: [
        ...m.bodies,
        _distanceRod(-2.6, -5.4),
        _distanceDisc(9, 9, 1.7, 0xFFF3D0),
        _distanceSail(t, -10.4, -4, .4, .9),
      ],
    );
  },
);

final FilmShot _distanceHills = _taleShot(
  light: _distanceCountryLight,
  seconds: 25,
  set: _distanceBridgeSet,
  from: const Shot(-6.6, -.2, .75, .1, 6.4, y: 1.9),
  to: const Shot(4.4, -1.4, -.35, .2, 12, y: 2.2),
  lines: const [
    FilmLine(1.2, '', 'After that: every evening at seven.'),
    FilmLine(7, 'a', 'Green hills, and one old bridge.'),
    FilmLine(13, 'b', 'Is the bridge safe?'),
    FilmLine(18.6, 'a', 'It has stood longer than my excuses.'),
  ],
  act: (t, a, b, who) => _distanceStroll(
    t,
    a,
    const Offset(-7.8, .6),
    const Offset(5.0, .6),
    .5,
    23,
    who == 'a',
  ),
);

final FilmShot _distanceQuay = _taleShot(
  light: _distanceHarbourLight,
  seconds: 25,
  set: _distanceQuaySet,
  from: const Shot(6.8, -.4, -.65, .1, 7.4, y: 2),
  to: const Shot(-4.6, -1.8, .4, .0, 8.4, y: 3.1),
  lines: const [
    FilmLine(1.2, 'b', 'I pass the harbor. Then the bakery.'),
    FilmLine(7, 'b', 'They are taking in the last bread.'),
    FilmLine(13, 'a', 'And then?'),
    FilmLine(18.6, 'b', 'The clock tower. Listen. Seven.'),
  ],
  act: (t, a, b, who) {
    final m = _distanceStroll(
      t,
      b,
      const Offset(8.4, .8),
      const Offset(-3.2, .8),
      .5,
      18,
      who == 'b',
      then: -2.6,
    );
    final (baker, bread) = _inHands(
      _distanceBaker(1.4, -2.3, .5, t),
      'distance_tray',
      drop: .12,
    );
    return _cut(
      actors: [...m.actors, baker, ..._distanceFolk(t, fish: 4.4, kids: -2.4)],
      bodies: [
        ...m.bodies,
        bread,
        _distanceRod(4.4, -5.4),
        _distanceBell(-5.4, -4.4, _distanceToll(t, 17.6, 24.5)),
      ],
    );
  },
);

final FilmShot _distanceMeals = _taleShot(
  light: _distanceSplitLight,
  seconds: 24,
  set: _distanceMealSet,
  from: const Shot(0, -1.2, 0, .26, 11.6, y: 1.8),
  to: const Shot(0, -.2, 0, .08, 7.0, y: 1.9),
  lines: const [
    FilmLine(1.2, 'b', 'Your favorite meal. Go.'),
    FilmLine(6.6, 'a', 'Soup, the day after it is made.'),
    FilmLine(12.4, 'b', 'Warm bread. With too much butter.'),
    FilmLine(18.4, 'a', 'There is no such thing.'),
  ],
  act: (t, a, b, who) {
    final (me, mine) = _distanceCall(
      _sits(a, -1.9, -.9, -.35, t, y: .58, talk: who == 'a', turn: .3),
      1,
    );
    final (you, yours) = _distanceCall(
      _distanceGo(
        b,
        const Offset(6.6, .7),
        -_pi / 2,
        [(3, 7.4, const Offset(2.1, .7), .55)],
        t,
        talk: who == 'b',
        turn: .4,
        seed: 2,
      ),
      -1,
    );
    final give = _ease(10.8, 12.2, t);
    // From the baker's hands into the free one.
    final (happy, loaf) = _inHands(
      you,
      'distance_loaf',
      side: 1,
      take: give,
      from: const On('distance_loaf', 3.75, -.75, y: 1.42),
      drop: .06,
      k: 1.2,
    );
    return _cut(
      actors: [
        me,
        happy,
        _stands(
          const AvatarConfig(
            skin: 3,
            hair: 4,
            hairColor: 5,
            shirt: 21,
            pants: 9,
          ),
          4.3,
          -1.1,
          -.75,
          t,
          seed: 5,
          reach: .85 * (1 - _ease(12, 13.4, t)),
          wrap: .3 * (1 - give),
          nod: .1,
        ),
      ],
      bodies: [
        mine,
        yours,
        loaf,
        _distanceFire(-3.5, -.3, t, .55),
        _distanceSteam(-3.5, 1.5, -.3, t),
      ],
    );
  },
);

/// A kite over the child who has it.
Body _distanceKite(V3 hand, double t) {
  final polys = <Poly>[];
  final at =
      hand + V3(1.5 + .3 * math.sin(t * .9), 3.3 + .3 * math.sin(t * 1.4), -.6);
  for (var i = 0; i < 9; i++) {
    final p = hand + (at - hand) * (i / 9);
    addBox(
      polys,
      p - const V3(.015, .015, .015),
      p + const V3(.015, .2, .015),
      const Color(0xFFFFF9EC),
    );
  }
  for (final (w, y) in const [(.16, .62), (.42, .4), (.6, .16), (.36, -.1)]) {
    addBox(
      polys,
      at + V3(-w, y - .12, -.03),
      at + V3(0, y + .12, .03),
      const Color(0xFFE5484D),
    );
    addBox(
      polys,
      at + V3(0, y - .12, -.03),
      at + V3(w, y + .12, .03),
      const Color(0xFFFFC857),
    );
  }
  for (var i = 1; i < 4; i++) {
    final dx = .18 * math.sin(t * 4 + i);
    addBox(
      polys,
      at + V3(dx - .1, -.2 - i * .28, -.02),
      at + V3(dx + .1, -.08 - i * .28, .02),
      const Color(0xFF3F6FD8),
    );
  }
  return Body(polys);
}

final FilmShot _distanceChildhood = _taleShot(
  light: _distanceGoldLight,
  seconds: 24,
  set: _distanceFieldSet,
  from: const Shot(4.2, -.4, -.8, .1, 6, y: 1.9),
  to: const Shot(-2.8, -2.6, .15, .1, 11, y: 2.9),
  lines: const [
    FilmLine(1.2, 'a', 'When I was small, the hills were the end.'),
    FilmLine(7, 'b', 'The end of what?'),
    FilmLine(12.4, 'a', 'Of everything. I never went to look.'),
    FilmLine(18.4, 'b', 'You should, some day.'),
  ],
  act: (t, a, b, who) {
    final m = _distanceStroll(
      t,
      a,
      const Offset(5.4, .6),
      const Offset(-1.4, .6),
      .5,
      14,
      who == 'a',
      then: _pi + .5,
    );
    // Who {a} was: running to the fence at the end of the world.
    final small = _distanceGo(a, const Offset(3.6, -2.4), -1.4, [
      (.6, 6.5, const Offset(-4.4, -3.4), null),
      (7.4, 9.4, const Offset(-4.2, -4.8), _pi),
    ], t).copyWith(size: _childSize);
    return _cut(
      actors: [...m.actors, small],
      bodies: [...m.bodies, _distanceKite(small.pos + const V3(.3, .8, 0), t)],
    );
  },
);

final FilmShot _distanceFears = _taleShot(
  light: _distanceRoseLight,
  seconds: 24,
  set: _distancePierSet,
  from: const Shot(0, -8.0, .7, .1, 5.6, y: 2),
  to: const Shot(0, -2.4, -.3, .2, 11.5, y: 2.2),
  lines: const [
    FilmLine(1.2, 'b', 'What are you afraid of?'),
    FilmLine(6.8, 'a', 'Getting somewhere and not being wanted.'),
    FilmLine(13, 'b', 'Mine is that nobody ever tries.'),
    FilmLine(18.6, '', 'For a while they only walked.'),
  ],
  act: (t, a, b, who) {
    final (you, phone) = _distanceCall(
      _walks(
        b,
        const Offset(.3, -8.6),
        const Offset(0, 1.6),
        1,
        23.4,
        t,
        talk: who == 'b',
      ),
      1,
    );
    return _cut(
      actors: [you],
      bodies: [
        phone,
        _distanceDisc(-5, 3.6, 3.0, 0xFFE9A8),
        _distanceSail(t, -11.2, 3, .5, .9),
        _distanceGull(const V3(-1.5, 1.24, -3.0), .6, t),
        _distanceGull(
          V3(3.6 - t * .3, 3.6 + .3 * math.sin(t), -5.5),
          -1.4,
          t,
          up: true,
        ),
      ],
    );
  },
);

final FilmShot _distanceDreams = _taleShot(
  light: _distanceDuskLand,
  seconds: 24,
  set: _distanceDoorSet,
  from: const Shot(.4, -1.8, -.35, .14, 10, y: 2.2),
  to: const Shot(-.2, -.9, .95, .07, 4.4, y: 2),
  lines: const [
    FilmLine(1.2, 'b', 'Your turn. A dream.'),
    FilmLine(6.4, 'a', 'To knock on a door and not shake.'),
    FilmLine(12.4, 'b', 'That is a very small dream.'),
    FilmLine(18.2, 'a', 'Not for me.'),
  ],
  act: (t, a, b, who) {
    final up = _ease(8, 9.4, t) * (1 - _ease(14.6, 16.4, t));
    final (me, phone) = _distanceCall(
      t < 6.4
          ? _distanceGo(
              a,
              const Offset(-4.4, 1.4),
              1.4,
              [(1, 5.9, const Offset(-.2, -.4), _pi)],
              t,
              talk: who == 'a',
            )
          : _stands(
              a,
              -.2,
              -.4,
              turnToward(_pi, 1.2, _ease(16.4, 17.7, t)),
              t,
              talk: who == 'a',
              reach: up * (1.05 + .05 * math.sin(t * 23)),
              left: 0,
              nod: .16 * _ease(15, 17, t),
            ),
      -1,
    );
    return _cut(actors: [me], bodies: [phone]);
  },
);

final FilmShot _distanceMeet = _taleShot(
  light: _distanceHarbourLight,
  seconds: 26,
  set: _distanceClockSet,
  from: const Shot(2.8, -2.6, -.5, .02, 8.6, y: 3.5),
  to: const Shot(.4, .2, .3, .07, 4.6, y: 2),
  lines: const [
    FilmLine(1.4, 'b', 'If we ever meet, what would you do first?'),
    FilmLine(8.4, 'a', 'I\u2019d probably pretend I wasn\u2019t nervous.'),
    FilmLine(15.4, '', 'They laughed until the bell was done.'),
    FilmLine(21, 'b', 'I would know. You would talk too fast.'),
  ],
  act: (t, a, b, who) {
    final m = _distanceGo(
      b,
      const Offset(4.8, .4),
      -_pi / 2,
      [(1, 6.4, const Offset(.6, .6), -.05)],
      t,
      talk: who == 'b',
      seed: 2,
    );
    final (you, phone) = _distanceCall(
      m.copyWith(
        jump: m.jump + .08 * _pulse(14.5, 15.5, t) + .08 * _pulse(16, 17, t),
        nod: m.nod + .08 * _pulse(14, 18, t),
      ),
      1,
    );
    return _cut(
      actors: [
        you,
        _distanceBaker(-6.2, -2.4, .7, t, _pulse(4, 9, t)),
        ..._distanceFolk(t, fish: .4, kids: -1.4),
      ],
      bodies: [
        phone,
        _distanceRod(.4, -5.4),
        _distanceBell(
          2.8,
          -4.2,
          _distanceToll(t, .2, 5) + _distanceToll(t, 14, 21),
        ),
      ],
    );
  },
);

final FilmShot _distanceName = _taleShot(
  light: _distanceSplitNight,
  seconds: 26,
  set: _distanceStarsSet,
  from: const Shot(.8, -1.0, -.28, .04, 11, y: 3.0),
  to: const Shot(-2.6, -.5, .12, .08, 4.0, y: 2.1),
  lines: const [
    FilmLine(1.2, 'b', 'Do you want to know where I am?'),
    FilmLine(7, 'b', 'It is called Larkport. Down by the sea.'),
    FilmLine(13.4, 'b', 'Then come and see it one day.'),
    FilmLine(20, 'a', 'One day.'),
  ],
  act: (t, a, b, who) {
    final (me, mine) = _distanceCall(
      _sits(
        a,
        -2.4,
        -.5,
        .2,
        t,
        y: .84,
        reach: .2,
        talk: who == 'a',
        nod: -.14 * _ease(15, 17, t),
        turn: .3 * _pulse(2, 13, t),
      ),
      -1,
    );
    final (you, yours) = _distanceCall(
      _sits(b, 2.4, -.5, -.2, t, reach: .2, talk: who == 'b', seed: 2),
      1,
    );
    return _cut(
      actors: [me, you],
      bodies: [
        mine,
        yours,
        _distanceDisc(0, 10.4, 1.9, 0xFFF3D0),
        _distanceSail(t, -10, 2, .3),
      ],
    );
  },
);

final FilmShot _distanceBoots = _taleShot(
  light: _distanceStormLight,
  seconds: 24,
  set: _distanceMudSet,
  rain: true,
  from: const Shot(-4.8, .6, -.55, .1, 3.8, y: .8),
  to: const Shot(3.0, .2, .45, .14, 7.6, y: 1.9),
  lines: const [
    FilmLine(1.2, '', 'Some evenings {a} walked a long way.'),
    FilmLine(7, 'b', 'You sound out of breath.'),
    FilmLine(12.6, 'a', 'New path. Very muddy.'),
    FilmLine(18.4, 'b', 'Then turn back, silly.'),
  ],
  act: (t, a, b, who) {
    final (me, phone) = _distanceCall(
      _distanceGo(
        a,
        const Offset(-7.0, .7),
        _pi / 2,
        [(.3, 17.4, const Offset(3.0, .7), .35)],
        t,
        talk: who == 'a',
        // Down at the boots, and back at the way already gone.
        nod: .3 * _pulse(18, 20.4, t),
        turn: -.8 * _pulse(20, 24, t),
      ),
      -1,
    );
    return _cut(
      actors: [me],
      bodies: [phone, _distanceMud(me, .45), _distanceSplash(me, t)],
    );
  },
);

final FilmShot _distanceSalt = _taleShot(
  light: _distancePaleLight,
  seconds: 26,
  set: _distanceDuneSet,
  from: const Shot(-4.0, -.8, -.45, .14, 10.6, y: 2.4),
  to: const Shot(.6, 0, .4, .06, 4.8, y: 1.9),
  lines: const [
    FilmLine(1.4, '', 'Then something began to change.'),
    FilmLine(7, 'a', 'The air smells of salt tonight.'),
    FilmLine(13.4, 'b', 'Salt? You live in the hills.'),
    FilmLine(19.8, 'a', 'Did I say salt? I meant soup.'),
  ],
  act: (t, a, b, who) {
    final (me, phone) = _distanceCall(
      _distanceGo(
        a,
        const Offset(-7.6, .6),
        _pi / 2,
        [(.4, 6.4, const Offset(-.3, .6), .35)],
        t,
        talk: who == 'a',
        // Up into the wind, and then round to whoever lands there.
        nod: -.2 * _pulse(6.6, 11, t),
        turn: .6 * _pulse(12, 25, t),
      ),
      -1,
    );
    final k = _ease(9.5, 12.6, t);
    return _cut(
      actors: [me],
      bodies: [
        phone,
        _distanceMud(me, .55),
        _distanceGull(
          V3(
            7.0 + (1.7 - 7.0) * k,
            4.6 + (.96 - 4.6) * k + .08 * _pulse(20.4, 21, t),
            -3.4 + (-.7 + 3.4) * k,
          ),
          turnToward(-1.2, -.9, k),
          t,
          up: k < 1 || (t > 20.2 && t < 21.4),
        ),
      ],
    );
  },
);

final FilmShot _distanceBread = _taleShot(
  light: _distanceGoldLight,
  seconds: 25,
  set: _distanceLaneSet,
  from: const Shot(-6.8, -.6, .75, .09, 6.2, y: 2),
  to: const Shot(4.4, -1.6, -.4, .16, 11, y: 2.4),
  lines: const [
    FilmLine(1.2, 'a', 'I just passed a little bakery.'),
    FilmLine(7, 'b', 'You never told me you had a bakery.'),
    FilmLine(13.2, 'a', 'It is... new to me.'),
    FilmLine(18.6, '', '{b} could almost smell it.'),
  ],
  act: (t, a, b, who) {
    final m = _distanceStroll(
      t,
      a,
      const Offset(-8.0, .8),
      const Offset(4.8, .8),
      .4,
      23,
      who == 'a',
    );
    return _cut(
      actors: [
        ...m.actors,
        _stands(
          _passer(5),
          3.0,
          -2.5,
          .3,
          t,
          reach: .9 * _pulse(12, 19, t),
          left: 0,
          seed: 4,
        ),
        _walks(
          _passer(8),
          const Offset(11, -1.0),
          const Offset(-10, -1.0),
          1,
          24,
          t,
        ),
        _distancePace(
          _kid(4),
          const Offset(-4.6, -3.2),
          const Offset(-1.0, -2.9),
          3,
          t,
          size: _childSize,
        ),
      ],
      bodies: [
        ...m.bodies,
        _distanceMud(m.actors.first, .6),
        _smoke(t, -5.8, 4.7, -4.2, 0xF6EFE4),
        _smoke(t + 1.4, -.2, 4.7, -4.6, 0xF6EFE4),
        _smoke(t + .7, 5.8, 3.8, -4.4, 0xF6EFE4),
      ],
    );
  },
);

final FilmShot _distanceFarBell = _taleShot(
  light: _distanceSplitLight,
  seconds: 26,
  set: const [
    On('distance_split', 0, 2.0),
    On('distance_oak', -5.4, -4.0),
    On('distance_rock', -4.2, -1.6),
    On('distance_tower', 2.4, -5.2),
    On('distance_crates', 5.6, -2.8),
    On('lamppost', 6.8, -3.6),
  ],
  from: const Shot(2.6, -4.6, -.35, .02, 5.4, y: 4.4),
  to: const Shot(0, -.6, 0, .09, 9.4, y: 2.2),
  lines: const [
    FilmLine(2, 'a', 'Listen. There is a bell, far away.'),
    FilmLine(8.4, 'b', 'It is seven here too. Mine is ringing.'),
    FilmLine(15, 'a', 'What a funny thing.'),
    FilmLine(20.4, 'b', 'Yes. Very funny.'),
  ],
  act: (t, a, b, who) {
    final (me, mine) = _distanceCall(
      _distanceGo(
        a,
        const Offset(-6.2, .4),
        _pi / 2,
        [(4, 9.4, const Offset(-2.3, .5), .3)],
        t,
        talk: who == 'a',
      ),
      -1,
    );
    final (you, yours) = _distanceCall(
      _distanceGo(
        b,
        const Offset(4.0, -.6),
        -2.4,
        [(11, 13.6, const Offset(2.3, .5), -.3)],
        t,
        talk: who == 'b',
        nod: -.16 * (1 - _ease(9, 11, t)),
        seed: 2,
      ),
      1,
    );
    return _cut(
      actors: [me, you],
      bodies: [
        mine,
        yours,
        _distanceMud(me, .65),
        _distanceBell(2.4, -5.2, _distanceToll(t, .2, 16)),
      ],
    );
  },
);

final FilmShot _distanceWhere = _taleShot(
  light: _distanceDuskLand,
  seconds: 25,
  set: _distancePostSet,
  from: const Shot(-1.8, -.6, -.6, .12, 9.4, y: 2),
  to: const Shot(1.9, -.4, .4, .07, 4.4, y: 2.1),
  lines: const [
    FilmLine(1.2, 'b', '{a}. Where are you walking?'),
    FilmLine(7, 'a', 'Tell me about your day instead.'),
    FilmLine(13.2, 'b', 'You are changing the subject.'),
    FilmLine(19, 'a', 'I am. Goodnight.'),
  ],
  shade: (t) => .4 * _ease(20, 24.4, t),
  act: (t, a, b, who) {
    // One look at the sign, and then right in front of it.
    final (me, phone) = _distanceCall(
      _distanceGo(
        a,
        const Offset(-4.8, .6),
        _pi / 2,
        [
          (.4, 5.4, const Offset(.2, .6), 2.0),
          (9.0, 11.0, const Offset(1.9, -.2), .3),
        ],
        t,
        talk: who == 'a',
        turn: t < 9 ? 0 : -.5 * _pulse(13, 18, t),
        nod: .14 * _ease(20, 22, t),
      ),
      -1,
      low: _ease(21.4, 23, t),
    );
    return _cut(actors: [me], bodies: [phone, _distanceMud(me, .7)]);
  },
);

final FilmShot _distanceAlone = _taleShot(
  light: _distanceGreyLight,
  seconds: 23,
  set: _distanceClockSet,
  rain: true,
  from: const Shot(.4, -1.4, .55, .4, 13.5, y: 1.4),
  to: const Shot(0, .4, -.25, .05, 4.8, y: 2),
  lines: const [
    FilmLine(1.2, '', 'The next evening at seven, no answer.'),
    FilmLine(7.2, 'b', '{a}? It is me.'),
    FilmLine(12.6, '', 'It rang, and rang, and stopped.'),
    FilmLine(17.6, '', 'The bell rang for one.'),
  ],
  act: (t, a, b, who) {
    final (you, phone) = _distanceCall(
      _stands(
        b,
        0,
        .6,
        0,
        t,
        talk: who == 'b',
        nod: .2 * _ease(13, 15, t),
        seed: 2,
      ),
      1,
      low: _ease(15, 16.6, t),
    );
    final by = [
      _distanceUnder(
        _walks(
          _passer(1),
          const Offset(-9, -1.1),
          const Offset(9, -1.1),
          0,
          17,
          t,
        ),
      ),
      _distanceUnder(
        _walks(
          _passer(4),
          const Offset(9, -2.6),
          const Offset(-9, -2.6),
          1,
          20,
          t,
        ),
      ),
    ];
    return _cut(
      actors: [you, for (final (p, _) in by) p],
      bodies: [
        phone,
        for (final (_, o) in by) o,
        _distanceBell(2.8, -4.2, _distanceToll(t, 16, 22)),
      ],
    );
  },
);

final FilmShot _distanceStill = _taleShot(
  light: _distanceGreyLight,
  seconds: 22,
  set: _distanceStillSet,
  from: const Shot(-4.6, -.6, -.6, .1, 5.6, y: 1.9),
  to: const Shot(3.2, -2.4, .4, .2, 13, y: 2),
  lines: const [
    FilmLine(1.2, '', 'Still {b} walked, past the harbor.'),
    FilmLine(7, 'b', 'They made the seeded bread today.'),
    FilmLine(12.4, 'b', 'You would have liked it.'),
    FilmLine(17.2, '', 'Nobody heard.'),
  ],
  act: (t, a, b, who) {
    final m = _distanceStroll(
      t,
      b,
      const Offset(-6.4, .8),
      const Offset(3.4, .8),
      .5,
      19,
      who == 'b',
      then: _pi - .3,
    );
    return _cut(
      actors: [
        ...m.actors,
        _distanceBaker(-1.8, -2.4, .2, t, _pulse(5.5, 11, t)),
      ],
      bodies: [
        ...m.bodies,
        _distanceGull(const V3(1.6, .95, -3.6), .4, t),
        _distanceGull(const V3(4.0, .5, -3.4), -.6, t + 2),
      ],
    );
  },
);

final FilmShot _distanceNight = _taleShot(
  light: _distanceNightLight,
  seconds: 24,
  set: _distanceNightSet,
  gloom: .3,
  from: const Shot(.4, -1.6, -.6, .2, 12.5, y: 2.4),
  to: const Shot(0, .2, .3, .1, 4.3, y: 1.5),
  lines: const [
    FilmLine(1.4, '', 'Far off, {a} watched a phone light up.'),
    FilmLine(7.4, 'a', 'If I hear that voice, I will say it all.'),
    FilmLine(13.8, 'a', 'Not yet. Only a little farther.'),
    FilmLine(19.4, '', 'The boots had not been dry for days.'),
  ],
  act: (t, a, b, who) {
    final (me, phone) = _inHands(
      _sits(a, 0, -.6, 0, t, talk: who == 'a', nod: .25),
      'distance_phone',
      drop: .15,
      k: 1.15,
    );
    return _cut(
      actors: [me],
      bodies: [
        phone,
        if (t < 13)
          _distanceRing(
            (me.palm(left: true) + me.palm(left: false)) * .5 + _distanceRung,
            t,
          ),
        _distanceMud(me, .8),
        _distanceFire(-2.0, .4, t),
        _distanceDisc(7, 11, 1.6, 0xE9EEFF),
      ],
    );
  },
);

final FilmShot _distanceFourth = _taleShot(
  light: _distanceEbbLight,
  seconds: 22,
  set: _distanceEbbSet,
  from: const Shot(.6, -2.6, -.65, .16, 11.6, y: 2.2),
  to: const Shot(0, -1.0, .3, .07, 4.6, y: 1.8),
  lines: const [
    FilmLine(1.2, '', 'The fourth evening.'),
    FilmLine(6.4, 'b', 'If I said something wrong, tell me.'),
    FilmLine(12, 'b', 'I only want to know you are all right.'),
    FilmLine(17.4, '', 'The tide went out.'),
  ],
  shade: (t) => .3 * _ease(15, 21, t),
  act: (t, a, b, who) {
    final (you, phone) = _distanceCall(
      _sits(b, 0, -1.0, 0, t, talk: who == 'b', nod: .2, seed: 2),
      1,
      low: _ease(17, 18.6, t),
    );
    return _cut(
      actors: [you],
      bodies: [
        phone,
        for (final (i, x) in const [-1.8, 1.2, 3.0].indexed)
          _distanceGull(
            V3(x + .5 * math.sin(t * .3 + i * 2), 0, -6.6 - i * .5),
            math.sin(t * .3 + i),
            t,
          ),
      ],
    );
  },
);

/// The phone on the table by the window, and in a hand from [at] on.
const _distanceStand = On('distance_phone', 1.7, -.7, y: .62, k: 1.15);

final FilmShot _distanceClose = _taleShot(
  light: _distanceRoomLight,
  seconds: 24,
  set: _distanceRoomSet,
  rain: true,
  gloom: .25,
  from: const Shot(1.7, -.6, -.55, .14, 3.8, y: 1.2),
  to: const Shot(-.6, -1.4, .3, .1, 7.4, y: 1.9),
  lines: const [
    FilmLine(1.4, '', 'Then one evening, the phone rang.'),
    FilmLine(7, 'b', '{a}?'),
    FilmLine(11.6, 'a', 'I think I\u2019m finally close.'),
    FilmLine(17.6, 'b', 'Close to what? {a}?'),
  ],
  act: (t, a, b, who) {
    final you = _distanceGo(
      b,
      const Offset(-2.2, -1.9),
      _pi,
      [
        (2.4, 5.0, const Offset(.7, -.5), .9),
        (15.0, 17.6, const Offset(-1.9, -1.8), 2.8),
      ],
      t,
      talk: who == 'b',
      turn: t < 15 ? 0 : -.9 * _pulse(18, 23.8, t),
      seed: 2,
    );
    final (hers, phone) = _inHands(
      you,
      'distance_phone',
      side: -1,
      take: _ease(5.4, 6.4, t),
      from: _distanceStand,
      up: .42,
      out: -.3,
      drop: .2,
      k: 1.15,
    );
    return _cut(
      actors: [hers],
      bodies: [
        phone,
        if (t > .8 && t < 5.4) _distanceRing(const V3(1.7, 1.0, -.6), t),
      ],
    );
  },
);

final FilmShot _distanceSea = _taleShot(
  light: _distanceSeaLight,
  seconds: 24,
  set: _distanceSeaSet,
  from: const Shot(-.2, 1.2, .75, .1, 4.8, y: 1.9),
  to: const Shot(.4, -5.4, -.12, .17, 12.5, y: 2.6),
  lines: const [
    FilmLine(1.2, '', 'The last hill was hardly a hill.'),
    FilmLine(7.2, 'a', 'There. All that blue.'),
    FilmLine(12.8, 'a', 'And a tower, very small.'),
    FilmLine(18.4, '', '{a} began to walk faster.'),
  ],
  act: (t, a, b, who) {
    final me = _distanceGo(
      a,
      const Offset(-.8, 3.6),
      _pi,
      [
        (.3, 6.6, const Offset(0, -1.8), _pi - .15),
        (17.8, 23.4, const Offset(.3, -9.4), null),
      ],
      t,
      talk: who == 'a',
    );
    final point = _pulse(12.6, 17.4, t), joy = _pulse(7, 11.6, t);
    return _cut(
      actors: [
        t > 7 && t < 17.4
            ? me.copyWith(
                arms: .9 * joy,
                jump: me.jump + .1 * joy * math.sin(t * 6).abs(),
                reach: me.reach + 1.35 * math.min(1, point * 1.6),
                leftArm: 0,
              )
            : me,
      ],
      bodies: [
        _distanceSign(2.5, -1.9),
        _distanceMud(me, .9),
        _distanceDisc(-9, 4.4, 3.2, 0xFFE9A8),
      ],
    );
  },
);

/// How {a} stands to {b}, and how {b} stands before turning round.
const _distanceToB = .95, _distanceAway = .4;

/// Where {a} waits until it is time.
const _distanceCorner = Offset(-6.0, -1.6);

/// [p] with a coffee in each hand.
(Actor, List<Body>) _distanceCups(Actor p) {
  final (left, one) = _inHands(p, 'distance_cup', side: -1, drop: .17, k: 1.2);
  final (both, two) = _inHands(
    left,
    'distance_cup',
    side: 1,
    drop: .17,
    k: 1.2,
  );
  return (both, [one, two]);
}

/// Where the two meet: [b] by the tower, and [a] behind with a coffee in each
/// hand.
Moment _distanceFound(
  double t,
  AvatarConfig a,
  AvatarConfig b,
  String who, {
  Actor? me,
  double turned = 1,
  double nod = 0,
  bool phone = false,
}) {
  const at = Offset(.9, .5), there = Offset(-1.0, 0);
  final (both, cups) = _distanceCups(
    me ?? _stands(a, there.dx, there.dy, _distanceToB, t, talk: who == 'a'),
  );
  var you = _stands(
    b,
    at.dx,
    at.dy,
    turnToward(_distanceAway, -_distanceToB, turned),
    t,
    talk: who == 'b',
    nod: nod,
    seed: 2,
  );
  Body? call;
  if (phone) (you, call) = _distanceCall(you, 1);
  return _cut(
    actors: [
      both,
      you,
      _distanceFisher(5.6, -5.4, t),
      _distanceBaker(-3.4, -2.6, .7, t),
    ],
    bodies: [...cups, ?call, _distanceMud(both, 1), _distanceRod(5.6, -5.4)],
  );
}

final FilmShot _distanceSeven = _taleShot(
  light: _distanceHarbourLight,
  seconds: 26,
  set: _distanceClockSet,
  from: const Shot(3.0, -2.8, -.42, .0, 8.8, y: 3.8),
  to: const Shot(-.6, -.6, .42, .08, 7.6, y: 2),
  lines: const [
    FilmLine(1.4, '', 'Seven in the evening.'),
    FilmLine(7.4, 'a', 'Tell me what you see.'),
    FilmLine(13.4, 'b', 'The harbor. The bakery.'),
    FilmLine(19.4, 'b', 'The clock tower.'),
  ],
  act: (t, a, b, who) {
    final (you, phone) = _distanceCall(
      _distanceGo(
        b,
        const Offset(5.6, 1.2),
        -_pi / 2,
        [(.4, 5.4, const Offset(.9, .5), _distanceAway)],
        t,
        talk: who == 'b',
        turn: .6 * _pulse(13, 23, t),
        seed: 2,
      ),
      1,
    );
    // Somebody comes round the corner of the bakery, with two cups.
    final (me, cups) = _distanceCups(
      _distanceGo(a, const Offset(-8.2, -5.4), .6, [
        (15.5, 21, _distanceCorner, 1.2),
      ], t),
    );
    return _cut(
      actors: [
        you,
        if (t > 15) me,
        _distanceFisher(5.6, -5.4, t),
        _distanceBaker(-3.4, -2.6, .7, t),
      ],
      bodies: [
        phone,
        _distanceRod(5.6, -5.4),
        if (t > 15) ...cups,
        _distanceBell(2.8, -4.2, _distanceToll(t, .5, 7)),
        if (t > 5.4 && t < 7.4)
          _distanceRing(you.palm(left: false) + _distanceRung, t),
      ],
    );
  },
);

final FilmShot _distanceBehind = _taleShot(
  light: _distanceHarbourLight,
  seconds: 24,
  set: _distanceClockSet,
  from: const Shot(.4, .2, .3, .05, 4.4, y: 2.1),
  to: const Shot(-.2, .2, -.3, .3, 6.2, y: 1.2),
  lines: const [
    FilmLine(6, 'a', 'Look behind you.'),
    FilmLine(12, '', '{b} turned.'),
    FilmLine(17.6, '', 'Two coffees, and very muddy boots.'),
  ],
  act: (t, a, b, who) {
    final walk = _walks(
      a,
      _distanceCorner,
      const Offset(-1.0, 0),
      .5,
      8,
      t,
      then: _distanceToB,
      talk: who == 'a',
    );
    return _distanceFound(
      t,
      a,
      b,
      who,
      me: walk,
      turned: _ease(9.5, 11.5, t),
      nod: .3 * _pulse(16.5, 21.5, t),
      phone: t < 9,
    );
  },
);

final FilmShot _distanceLate = _taleShot(
  light: _distanceHarbourLight,
  seconds: 26,
  set: _distanceClockSet,
  from: const Shot(0, .2, .75, .1, 9.4, y: 2.3),
  to: const Shot(0, .3, -.15, .05, 4.1, y: 2),
  lines: const [
    FilmLine(2, '', 'For a moment neither of them spoke.'),
    FilmLine(9, 'b', 'You\u2019re late.'),
    FilmLine(15, 'a', 'I know. But I didn\u2019t miss our walk.'),
  ],
  act: (t, a, b, who) => _distanceFound(t, a, b, who),
);

final FilmShot _distanceWhy = _taleShot(
  light: _distanceHarbourLight,
  seconds: 26,
  set: _distanceBenchSet,
  from: const Shot(.4, -1.4, -.75, .12, 10, y: 2.2),
  to: const Shot(0, -.9, .3, .06, 4.2, y: 1.9),
  lines: const [
    FilmLine(1.2, 'a', 'I meant to come in the spring.'),
    FilmLine(7, 'a', 'Then in June. I was always too scared.'),
    FilmLine(13.6, 'b', 'So what changed?'),
    FilmLine(19, 'a', 'I only had to go one walk farther.'),
  ],
  act: (t, a, b, who) {
    final (me, mine) = _inHands(
      _sits(
        a,
        -.72,
        -1.0,
        .1,
        t,
        talk: who == 'a',
        nod: .16 * _pulse(6, 13, t),
        turn: .5 * _ease(13.4, 14.4, t),
      ),
      'distance_cup',
      side: -1,
      drop: .17,
      k: 1.2,
    );
    final (you, yours) = _inHands(
      _sits(
        b,
        .72,
        -1.0,
        -.1,
        t,
        talk: who == 'b',
        turn: -.5 * _ease(2, 3, t),
        seed: 2,
      ),
      'distance_cup',
      side: 1,
      drop: .17,
      k: 1.2,
    );
    return _cut(
      actors: [me, you, ..._distanceFolk(t, fish: -3.4, kids: 1.6)],
      bodies: [mine, yours, _distanceMud(me, 1), _distanceRod(-3.4, -5.4)],
    );
  },
);

/// The way {a} came, drawn on the map as far as [k].
Body _distanceWay(double k) {
  final polys = <Poly>[];
  const way = [
    Offset(-1.05, .35),
    Offset(-.72, .1),
    Offset(-.4, .22),
    Offset(-.1, -.06),
    Offset(.22, .12),
    Offset(.5, -.1),
    Offset(.74, -.02),
  ];
  const n = 30;
  for (var i = 0; i <= n * k; i++) {
    final f = i / n * (way.length - 1), j = math.min(f.floor(), way.length - 2);
    final p = Offset.lerp(way[j], way[j + 1], f - j)!;
    addBox(
      polys,
      V3(p.dx * 1.2 - .028, 1.012, .2 + p.dy * 1.2 - .028),
      V3(p.dx * 1.2 + .028, 1.035, .2 + p.dy * 1.2 + .028),
      const Color(0xFFE5484D),
      finish: Finish.glow,
    );
  }
  return Body(polys);
}

final FilmShot _distanceRoute = _taleShot(
  light: _distanceHarbourLight,
  seconds: 26,
  set: _distanceMapSet,
  from: const Shot(0, .3, 0, .95, 3.0, y: .95),
  to: const Shot(0, -.6, .45, .1, 6.2, y: 1.9),
  lines: const [
    FilmLine(1.2, 'b', 'The bridge. The salt. The bakery.'),
    FilmLine(7.2, 'a', 'All real. It was the way here.'),
    FilmLine(13.4, 'b', 'You could have told me.'),
    FilmLine(19.2, 'a', 'Then I would have had to arrive.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        -.95,
        -1.3,
        .2,
        t,
        talk: who == 'a',
        reach: .75 * _pulse(6, 13, t),
        left: 0,
        nod: .28 * (1 - _ease(12.6, 13.6, t)),
        turn: .6 * _ease(13, 14, t),
      ),
      _stands(
        b,
        .95,
        -1.3,
        -.2,
        t,
        talk: who == 'b',
        reach: .75 * _pulse(.4, 6.6, t),
        right: 0,
        nod: .28 * (1 - _ease(12, 13, t)),
        turn: -.6 * _ease(12.4, 13.4, t),
        seed: 2,
      ),
      _distanceFisher(5.6, -5.4, t),
      _distancePace(
        _kid(0),
        const Offset(-3.4, -3.2),
        const Offset(2.6, -3.2),
        4,
        t,
        size: _childSize,
      ),
    ],
    bodies: [_distanceWay(_ease(1, 11, t)), _distanceRod(5.6, -5.4)],
  ),
);

final FilmShot _distanceLeave = _taleShot(
  light: _distanceHarbourLight,
  seconds: 25,
  set: _distanceLeaveSet,
  from: const Shot(0, -.5, -.3, .5, 4.6, y: 1.2),
  to: const Shot(0, .2, .35, .08, 8, y: 2),
  lines: const [
    FilmLine(2, 'b', 'We will not need these.'),
    FilmLine(8, 'a', 'Not this evening.'),
    FilmLine(15, '', 'They left their phones on the bench.'),
  ],
  act: (t, a, b, who) {
    final take = 1 - _ease(9.4, 11.4, t);
    if (t > 13) {
      // Then to each other.
      return _cut(
        actors: [
          _distanceGo(a, const Offset(-1.75, .4), .3, [
            (13.4, 15.6, const Offset(-.8, 1.5), _pi / 2),
          ], t),
          _distanceGo(
            b,
            const Offset(1.75, .4),
            -.3,
            [(13.4, 15.6, const Offset(.8, 1.5), -_pi / 2)],
            t,
            seed: 2,
          ),
        ],
        bodies: [
          _prop(const On('distance_lying', -.35, -.6, y: .73, k: 1.1)),
          _prop(const On('distance_lying', .35, -.6, y: .73, k: 1.1)),
        ],
      );
    }
    final (me, mine) = _inHands(
      _stands(a, -1.75, .4, .3, t, talk: who == 'a', nod: .1),
      'distance_lying',
      take: take,
      from: const On('distance_lying', -.35, -.6, y: .73, k: 1.1),
      k: 1.1,
      side: -1,
    );
    final (you, yours) = _inHands(
      _stands(b, 1.75, .4, -.3, t, talk: who == 'b', nod: .1, seed: 2),
      'distance_lying',
      take: take,
      from: const On('distance_lying', .35, -.6, y: .73, k: 1.1),
      k: 1.1,
      side: 1,
    );
    return _cut(actors: [me, you], bodies: [mine, yours]);
  },
);

final FilmShot _distanceTogether = _taleShot(
  light: _distanceRoseLand,
  seconds: 26,
  set: _distanceTownSet,
  from: const Shot(0, -2.8, -.45, .06, 4.8, y: 2),
  to: const Shot(0, -1.4, .2, .22, 13.4, y: 2.4),
  lines: const [
    FilmLine(1.4, '', 'One harbor. One road. One walk.'),
    FilmLine(7.6, 'b', 'Tell me what you see.'),
    FilmLine(13.6, 'a', 'You.'),
    FilmLine(19, '', 'No line down the middle at all.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-.98, -3.6),
        const Offset(-.98, 2.6),
        .6,
        24,
        t,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(.98, -3.6),
        const Offset(.98, 2.6),
        .6,
        24,
        t,
        talk: who == 'b',
      ),
      _distanceBaker(-3.6, -2.4, 1.0, t, _pulse(8, 20, t)),
      _distanceFisher(3.0, -5.6, t),
      _distancePace(
        _kid(0),
        const Offset(3.0, -1.6),
        const Offset(6.6, .4),
        3,
        t,
        size: _childSize,
      ),
      _walks(
        _passer(2),
        const Offset(-8.4, .6),
        const Offset(-3.4, 1.6),
        8,
        24,
        t,
      ),
    ],
    bodies: [
      _distanceDisc(3, 5.0, 3.0, 0xFFE9A8),
      _distanceRod(3.0, -5.6),
      _distanceBell(4.6, -4.6, _distanceToll(t, 12, 25)),
    ],
  ),
);

final FilmShot _distancePhones = _taleShot(
  light: _distanceRoseLand,
  seconds: 22,
  set: _distancePhonesSet,
  from: const Shot(1.4, -1.8, -.5, .16, 10.5, y: 1.6),
  to: const Shot(0, -.5, .1, .5, 3.5, y: .85),
  lines: const [
    FilmLine(2, '', 'On the bench, two phones.'),
    FilmLine(8.4, '', 'The call was still connected.'),
    FilmLine(15, '', 'Nobody hung up.'),
  ],
  shade: (t) => .3 * _ease(14, 21, t),
  act: (t, a, b, who) {
    final dot = <Poly>[];
    final k = .045 + .015 * math.sin(t * 3);
    for (final x in [-.35, .35]) {
      addBox(
        dot,
        V3(x - k, .835, -.6 - k),
        V3(x + k, .855, -.6 + k),
        const Color(0xFF38C172),
        finish: Finish.glow,
      );
    }
    return _cut(
      actors: [
        // On along the quay, without looking back.
        _walks(a, const Offset(2.2, -2.2), const Offset(13, -2.2), .2, 20, t),
        _walks(b, const Offset(2.2, -3.8), const Offset(13, -3.8), .2, 20, t),
      ],
      bodies: [
        _prop(const On('distance_lying', -.35, -.6, y: .73, k: 1.1)),
        _prop(const On('distance_lying', .35, -.6, y: .73, k: 1.1)),
        Body(dot),
        _distanceDisc(-8, 4.4, 3.0, 0xFFE9A8),
      ],
    );
  },
);

final _distanceFilm = Film(
  'distance',
  'The Distance Between Us',
  'Romance',
  'A wrong number, and then a walk together on the phone every evening at '
      'seven, one in the hills and one by the sea.',
  const Color(0xFF5A78B0),
  [
    _distanceOpen,
    _distanceWrong,
    _distanceLong,
    _distanceHills,
    _distanceQuay,
    _distanceMeals,
    _distanceChildhood,
    _distanceFears,
    _distanceDreams,
    _distanceMeet,
    _distanceName,
    _distanceBoots,
    _distanceSalt,
    _distanceBread,
    _distanceFarBell,
    _distanceWhere,
    _distanceAlone,
    _distanceStill,
    _distanceNight,
    _distanceFourth,
    _distanceClose,
    _distanceSea,
    _distanceSeven,
    _distanceBehind,
    _distanceLate,
    _distanceWhy,
    _distanceRoute,
    _distanceLeave,
    _distanceTogether,
    _distancePhones,
    _credits('The Distance Between Us', const [
      'The bell of Larkport: itself',
      'No phone was answered after seven',
    ]),
  ],
  parts: [
    (_distanceOpen, 'Two Places'),
    (_distanceWrong, 'Wrong Number'),
    (_distanceHills, 'Every Evening at Seven'),
    (_distanceMeals, 'Everything'),
    (_distanceMeet, 'If We Ever Meet'),
    (_distanceBoots, 'Muddy Paths'),
    (_distanceSalt, 'The Smell of Salt'),
    (_distanceWhere, 'Where Are You?'),
    (_distanceAlone, 'Evenings Alone'),
    (_distanceClose, 'Finally Close'),
    (_distanceSeven, 'Look Behind You'),
    (_distanceWhy, 'The Way Here'),
    (_distanceLeave, 'One Walk'),
  ],
);

const _distanceFaces = <String>[
  'calm calm calm',
  'think doubt sad/calm calm/glad',
  'doubt/glad glad glad happy',
  'glad calm doubt sly',
  'glad calm think glad',
  'glad love happy laugh',
  'dream think soft glad',
  'think worry/soft sad soft',
  'glad shy/soft sly soft',
  'shy shy/glad laugh sly/glad',
  'glad glad hope/love shy/worry',
  'tired doubt sly laugh',
  'calm dream/think doubt worry/doubt',
  'glad doubt shy think',
  'soft/hope doubt worry/think think',
  'doubt worry doubt/worry sad',
  'worry worry sad sad',
  'sad soft sad cry',
  'worry worry hope tired',
  'sad worry cry sad',
  'calm shock hope/shock worry/shock',
  'tired shock/moved moved hope',
  'calm calm hope moved',
  'hope shock moved',
  'moved moved/sly love',
  'worry/soft sad/soft brave/hope hope/moved',
  'think soft/glad soft/sly shy/love',
  'soft love soft',
  'happy happy love happy',
  'calm soft moved',
  'happy',
];

// --- the places ---------------------------------------------------------------------------

/// How high the hills still are behind each of the walks.
final _distancePlaces = <FilmShot, _Place>{
  _distanceOpen: _distanceBothSides('day'),
  _distanceWrong: _distanceBothSides('day'),
  _distanceMeals: _distanceBothSides('day'),
  _distanceName: _distanceBothSides('night', night: true),
  _distanceFarBell: _distanceBothSides('low', high: 2.4),
  _distanceHills: _distanceCountry('bridge', 7, river: true),
  _distanceChildhood: _distanceCountry('field', 6, meadow: true),
  _distanceBoots: _distanceCountry('mud', 5, puddles: 9),
  _distanceDreams: _distanceCountry('door', 4.4, glow: true),
  _distanceSalt: _distanceCountry('dunes', 2.2, puddles: 2, sand: true),
  _distanceBread: _distanceCountry('lane', 3.2, puddles: 3, meadow: true),
  _distanceWhere: _distanceCountry('post', 1.8, puddles: 4, glow: true),
  _distanceNight: _distanceCountry('night', 1.4, glow: true),
  _distanceSea: _distanceCoast(),
  _distanceFears: _distancePierPlace(),
  _distanceFourth: _distanceHarbour('ebb', ebb: true),
  _distanceAlone: _distanceHarbour('rain', wet: true),
  _distanceStill: _distanceHarbour('grey', wet: true),
  _distanceClose: _distanceRoom(),
};

_Place? _distancePlace(FilmShot s) {
  if (!s.set.any((o) => o.id.startsWith('distance_'))) return null;
  return _distancePlaces[s] ?? _distanceHarbour('evening');
}

/// The road through the hills, [high] as they are by now.
_Place _distanceCountry(
  String key,
  double high, {
  bool river = false,
  bool meadow = false,
  bool sand = false,
  bool glow = false,
  int puddles = 0,
}) => _Place(
  'distancecountry$key',
  patches: [
    if (river) ...[
      (-3.3, -60, 3.3, 60, 0x4C8DB8),
      for (var i = 0; i < 12; i++)
        (
          -2.8 + 4.4 * _rnd(i, 5.1),
          -20.0 + i * 2.2,
          -1.9 + 4.4 * _rnd(i, 5.1),
          -19.88 + i * 2.2,
          0xA9D8EC,
        ),
    ],
    (-60, -.5, 60, 1.9, sand ? 0xD9C28E : 0xC2A679),
    (-60, -.5, 60, -.38, sand ? 0xC4AB76 : 0x9A8159),
    (-60, 1.9, 60, 2.02, sand ? 0xC4AB76 : 0x9A8159),
    if (river) (-3.3, -.8, 3.3, 2.1, 0xA8A095),
    if (river)
      for (var i = 0; i < 7; i++)
        (-3.3 + i * .95, -.8, -3.22 + i * .95, 2.1, 0x8E877C),
    // Puddles, more of them the farther they are from home.
    for (var i = 0; i < puddles; i++)
      (
        -7.4 + i * 14.0 / puddles + .6 * _rnd(i, 2.7),
        .1 + 1.0 * _rnd(i, 6.1),
        -6.0 + i * 14.0 / puddles + .9 * _rnd(i, 2.7),
        .55 + 1.0 * _rnd(i, 6.1),
        0x7D8FA8,
      ),
    if (sand)
      for (var i = 0; i < 8; i++)
        (
          -14.0 + i * 3.7,
          -8.0 + 3 * _rnd(i, 4.4),
          -11.4 + i * 3.7,
          -6.6 + 3 * _rnd(i, 4.4),
          0xDCC58E,
        ),
    for (var i = 0; i < 30; i++)
      if (i * .93 - 14 > 4 || i * .93 - 14 < -4 || !river)
        (
          -14.0 + i * .93,
          -2.6 - 3.4 * _rnd(i, 3.1),
          -13.82 + i * .93,
          -2.44 - 3.4 * _rnd(i, 3.1),
          const [0xFFF3A0, 0xFFFFFF, 0xF2A0B8][i % 3],
        ),
  ],
  things: [
    for (final x in const [-14.4, -10.4, 10.4, 14.4])
      if (!sand) On('fence', x, -2.4),
    if (!sand) ...const [
      On('pine', -11.6, -5.0, k: 1.2),
      On('pine', 11.8, -4.6),
      On('distance_oak', 13.6, -6.4),
      On('distance_oak', -14.2, -5.6),
      On('bush', 7.4, -1.9),
      On('bush', -7.6, -1.9),
    ],
    if (meadow) ...const [
      On('wildflowers', -5.0, -2.2, k: 1.5),
      On('wildflowers', 2.6, -3.0, k: 1.5),
      On('wildflowers', 8.8, 2.8, k: 1.4),
    ],
    if (sand) ...const [
      On('reeds', 8.2, -1.8, k: 1.4),
      On('reeds', -9.0, -2.0, k: 1.2),
      On('distance_dune', 11.6, -5.6),
    ],
    const On('tufts', -1.0, -2.4),
    const On('tufts', 4.4, -3.0),
    const On('tufts', 1.6, 2.6),
    const On('tufts', -5.4, 2.7),
  ],
  far: (s) => [
    ..._hills(s, sand ? 0x8A9A66 : 0x5F8F5C, at: 21, high: high),
    if (!sand)
      ..._wood(
        s,
        const [0x4E8A4C, 0x5D9B57, 0x3F7F5C],
        at: 14,
        count: 22,
        pointed: high > 3,
        haze: .22,
      ),
  ],
  moves: (t, s) => [
    if (!s.dark) ..._clouds(t, c: _blend(0xFFFFFF, s.low, .35)),
    if (!s.dark && !s.rain)
      ..._birds(t, n: sand ? 6 : 3, c: sand ? 0xFFFFFF : 0x4A5568, high: 6),
    if (glow) ..._fireflies(t, n: 14, wide: 7),
  ],
);

/// The last of the land, and all that blue.
_Place _distanceCoast() => _Place(
  'distancecoast',
  patches: [
    (-60, -60, 60, -14.0, 0x3F8FC0),
    (-60, -14.0, 60, -12.4, 0xE6D09A),
    for (var i = 0; i < 16; i++)
      (
        -22.0 + i * 3.0,
        -17.0 - 9 * _rnd(i, 4.2),
        -20.2 + i * 3.0,
        -16.8 - 9 * _rnd(i, 4.2),
        0xBFE4F2,
      ),
    (-1.5, -13, 1.7, 60, 0xCDB283),
    (-1.5, -13, -1.38, 60, 0xAD9468),
    (1.58, -13, 1.7, 60, 0xAD9468),
    for (var i = 0; i < 22; i++)
      (
        (i.isEven ? 1 : -1) * (2.4 + 6 * _rnd(i, 3.1)),
        2.0 - i * .6,
        (i.isEven ? 1 : -1) * (2.4 + 6 * _rnd(i, 3.1)) + .18,
        2.16 - i * .6,
        i % 3 == 0 ? 0xF2A0B8 : 0xFFF3A0,
      ),
  ],
  things: const [
    On('tufts', -2.4, .6),
    On('tufts', 2.6, 1.2),
    On('distance_rock', -4.6, -1.6),
    On('wildflowers', 4.0, -4.4, k: 1.5),
    On('wildflowers', -4.2, -8.0, k: 1.5),
    On('pine', -8.0, -1.0),
    On('fence', 5.8, -.6),
  ],
  far: (s) => [
    ..._islands(s, const [(-30, 8, 2.0), (18, 12, 1.6)], .35),
    // The town by the water, small and near at last.
    ..._afar(
      const [
        On('distance_tower', 8.0, -26, y: 1.0),
        On('distance_bakery', 12.4, -26, y: 1.0, k: .8),
        On('cottage', 16.4, -26.4, y: 1.0),
        On('cottage', 4.0, -26.6, y: .8, k: .8),
        On('lighthouse', 21.5, -28, y: .8, k: .62),
      ],
      s,
      .22,
    ),
    ..._hills(s, 0x7F9F6C, at: 34, high: .5),
  ],
  moves: (t, s) => [
    ..._clouds(t, c: _blend(0xFFFFFF, s.low, .3)),
    ..._birds(t, c: 0xFFFFFF, n: 7, high: 5),
  ],
);

/// The harbour of Larkport: the quay, the water and what rides on it. At [ebb]
/// there is only sand where it was.
_Place _distanceHarbour(String key, {bool wet = false, bool ebb = false}) =>
    _Place(
      'distanceharbour$key',
      patches: [
        (
          -60,
          -60,
          60,
          -6.6,
          ebb
              ? 0xB9A27A
              : wet
              ? 0x55708A
              : 0x3F8FC0,
        ),
        if (ebb) ...[
          (-60, -60, 60, -17, 0x55708A),
          for (var i = 0; i < 12; i++)
            (
              -15.0 + i * 2.7,
              -12.4 + 4 * _rnd(i, 4.2),
              -13.4 + i * 2.7,
              -12.0 + 4 * _rnd(i, 4.2),
              0x7F93A4,
            ),
        ],
        (-60, -6.6, 60, -6.0, 0x877D74),
        for (var i = 0; i < 24; i++)
          (-24.0 + i * 2.1, -6.0, -23.93 + i * 2.1, 6, 0x9C8C7A),
        (-60, -1.7, 60, -1.62, 0x9C8C7A),
        (-60, 2.6, 60, 2.68, 0x9C8C7A),
        if (!ebb)
          for (var i = 0; i < 14; i++)
            (
              -17.0 + i * 2.6,
              -9.0 - 7 * _rnd(i, 4.2),
              -15.8 + i * 2.6,
              -8.85 - 7 * _rnd(i, 4.2),
              wet ? 0x7F98AC : 0xBFE4F2,
            ),
        if (wet)
          for (var i = 0; i < 6; i++)
            (
              -7.4 + i * 2.8,
              -1.0 + 3 * _rnd(i, 7.7),
              -6.0 + i * 2.8,
              -.6 + 3 * _rnd(i, 7.7),
              0x8A9AC0,
            ),
      ],
      things: [
        const On('fhouse1', -13.2, -4.4),
        const On('fhouse2', 14.0, -4.6),
        const On('lamppost', -7.8, -2.4),
        const On('lamppost', 7.8, -2.4),
        if (!ebb) ...const [
          On('rowboat', 5.0, -8.0, r: .3),
          On('buoy', -6.0, -10.0),
          On('buoy', 9.6, -11.0),
        ],
        const On('flowertub', -8.8, -1.6),
        const On('trash', 8.8, -1.8),
        const On('bike', 6.6, -3.2, r: -.2),
        const On('ropecoil', -2.6, -5.2),
        const On('ropecoil', 2.4, -5.3),
        const On('barrel', -9.6, -3.0),
        const On('barrel', 9.6, -3.4),
      ],
      far: (s) => [
        ..._islands(s, const [(-32, 9, 2.4), (6, 6, 1.4), (34, 11, 3.0)], .35),
        ..._afar(const [On('lighthouse', 20, -30, y: .6, k: .7)], s, .3),
        // The town goes on at both ends of the quay.
        for (final q in _town(s, at: 16, tall: 6.4, haze: .2))
          if (q.pts[0].abs() > 17 && q.pts[2] > -9) q,
      ],
      moves: (t, s) => [
        ..._clouds(
          t,
          c: _blend(0xFFFFFF, s.low, s.dark ? .7 : .3),
          n: s.dark ? 3 : 6,
        ),
        if (!s.rain && !s.dark) ..._birds(t, c: 0xFFFFFF, n: 5, high: 6),
      ],
    );

/// Out on the planks, with water all round.
_Place _distancePierPlace() => _Place(
  'distancepier',
  patches: [
    for (var i = 0; i < 40; i++)
      (
        -24.0 + 48 * _rnd(i, 3.9),
        -30.0 + i * .9,
        -22.8 + 48 * _rnd(i, 3.9),
        -29.86 + i * .9,
        i % 3 == 0 ? 0xFFCFA0 : 0x9CC8E0,
      ),
    // The sun on the water.
    for (var i = 0; i < 12; i++)
      (
        -3.6 - i * .05 - .9 * _rnd(i, 2.2),
        -32.0 + i * 2.0,
        -1.4 - i * .02 + .9 * _rnd(i, 7.2),
        -31.5 + i * 2.0,
        0xFFDFA0,
      ),
    (-1.5, -12.4, 1.5, 12, 0xA87A50),
    for (var i = 0; i < 40; i++)
      (-1.5, -12.4 + i * .6, 1.5, -12.36 + i * .6, 0x7A5638),
  ],
  things: const [
    On('searocks', 7.0, -4.0),
    On('searocks', -7.6, -6.4),
    On('rowboat', 3.4, -5.0, r: 1.3),
  ],
  far: (s) => [
    ..._islands(s, const [(-34, 9, 2.4), (16, 7, 1.6), (34, 11, 3.0)], .35),
    ..._afar(const [On('lighthouse', 13, -29, y: .6, k: .8)], s, .25),
  ],
  moves: (t, s) => [
    ..._clouds(t, c: _blend(0xFFFFFF, s.low, .45)),
    ..._birds(t, c: 0xFFFFFF, n: 6, high: 5.4),
  ],
);

_Place _distanceRoom() => _Place(
  'distanceroom',
  walls: const _Walls(
    8.6,
    -3.6,
    5.4,
    0x5A6E8C,
    0x44546E,
    0x3A4660,
    0x8CA2BE,
    stripe: 0x627796,
    stripes: 1.3,
  ),
  patches: [
    ..._boards(8.6, -3.6, 0x8A6648, 0x7F5D41, 0x5E4430),
    ..._carpet(1.0, .3, 3.0, 1.7, 0x8C3F4E, 0xE8C9A0),
  ],
  things: const [
    On('painting', -5.4, -3.38),
    On('photos', 3.6, -3.38),
    On('coats', 8.3, .4, r: -_pi / 2),
    On('floorplant', -7.8, .8),
    On('wallshelf', -8.4, 1.8, r: _pi / 2),
    On('anchor', 8.4, -1.8, r: -_pi / 2),
    On('stool', 6.4, .6),
    On('bookstack', 5.4, -.6, r: .4),
    On('slippers', -3.9, -.6),
    On('pendant', 1.7, -.4, y: 1.2),
  ],
);

/// Both at once: the hills and the road on the left, the harbour on the right.
_Place _distanceBothSides(String key, {bool night = false, double high = 5}) =>
    _Place(
      'distancesplit$key',
      patches: [
        (-60, -.4, 0, 1.8, 0xC2A679),
        for (var i = 0; i < 12; i++)
          (
            -9.0 + i * .7,
            -2.6 - 3 * _rnd(i, 3.1),
            -8.85 + i * .7,
            -2.46 - 3 * _rnd(i, 3.1),
            i.isEven ? 0xFFF3A0 : 0xFFFFFF,
          ),
        (0, -6.4, 60, 60, 0xB7A691),
        for (var i = 0; i < 9; i++)
          (.4 + i * 2.1, -6.4, .47 + i * 2.1, 3.4, 0x9C8C7A),
        (0, -7.0, 60, -6.4, 0x877D74),
        (0, -60, 60, -7.0, 0x3F8FC0),
        for (var i = 0; i < 8; i++)
          (
            1.0 + i * 2.4,
            -9.0 - 6 * _rnd(i, 4.2),
            2.0 + i * 2.4,
            -8.86 - 6 * _rnd(i, 4.2),
            0xBFE4F2,
          ),
      ],
      things: const [
        On('fence', -6.8, -2.4),
        On('fence', -10.8, -2.4),
        On('pine', -8.6, -4.2),
        On('pine', -11.4, -4.8, k: 1.2),
        On('bush', -2.4, -3.0),
        On('lamppost', 3.6, -2.6),
        On('distance_boat', 6.0, -8.8),
        On('distance_crates', 7.2, -2.4),
        On('fhouse1', 13.0, -4.4),
      ],
      far: (s) => [
        for (final q in _hills(s, 0x5F8F5C, at: 21, high: high))
          if (q.pts[0] < -2) q,
        for (final q in _wood(
          s,
          const [0x4E8A4C, 0x5D9B57],
          at: 14,
          count: 24,
          pointed: true,
          haze: .22,
        ))
          if (q.pts[0] < -3.4) q,
        for (final q in _islands(s, const [(14, 6, 1.6), (34, 9, 2.6)], .35))
          if (q.pts[0] > 1) q,
      ],
      moves: (t, s) => [
        if (!night) ..._clouds(t, c: _blend(0xFFFFFF, s.low, .35)),
        if (night) ..._fireflies(t, n: 8, wide: 4),
      ],
    );

final double _distancePoster = _distanceFilm.startOf(_distanceLate) + 16;
