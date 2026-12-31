part of 'films.dart';

// --- The Lighthouse at the End of the World -----------------------------------
//
// A quiet mystery in a fishing harbour. No ghost: the lamp is kept by the people
// who live there, for one girl who waited. The clue hangs in the bakery from the
// first picture on: a list of the nights, with a name beside each.

// --- the skies -----------------------------------------------------------------

const _lightDay = _Light(0x7FB0D8, 0xD9E6EE, 0x9C9488, 0x928A7E);
const _lightDusk = _Light(0x4A4A7A, 0xF0A779, 0x8A7F78, 0x827771, stars: .1);
const _lightNight = _Light(
  0x0B1030,
  0x26345E,
  0x565A6C,
  0x505466,
  dark: true,
  stars: .5,
);
const _lightStars = _Light(
  0x03061C,
  0x162248,
  0x474B60,
  0x42465A,
  dark: true,
  stars: 1,
);
const _lightStorm = _Light(0x151A2A, 0x47506A, 0x565A66, 0x50545F, dark: true);
const _lightBake = _Light(
  0x9C7B62,
  0xE8D3BF,
  0xB98A5E,
  0xA87A50,
  wall: 'light_bakewall',
);
const _lightInn = _Light(
  0x3A2A40,
  0x5A4458,
  0x8A6246,
  0x80593F,
  wall: 'light_innwall',
  dark: true,
);
const _lightStairs = _Light(
  0x6E7A86,
  0xB9C2C8,
  0x8D8A84,
  0x85827C,
  wall: 'light_stonewall',
);
const _lightWatch = _Light(
  0x0B1030,
  0x26345E,
  0x55535A,
  0x4F4D54,
  wall: 'light_stonewall',
  dark: true,
);
// Up at the lamp there is only glass, and behind it the evening.
const _lightTop = _Light(0x3A3F78, 0xF29A6C, 0x3F7396, 0x3F7396, stars: .15);
const _lightTopNight = _Light(
  0x070B26,
  0x2A3A6C,
  0x24406C,
  0x24406C,
  dark: true,
  stars: .9,
);
const _lightHome = _Light(
  0x9C8A72,
  0xEAD9BF,
  0xA87A50,
  0x9A6A43,
  wall: 'light_homewall',
);
const _lightHomeEve = _Light(
  0x8A6A6A,
  0xE0A888,
  0x9A6A48,
  0x8C5C3C,
  wall: 'light_homewall',
);

// --- the people ----------------------------------------------------------------

const _lightBaker = AvatarConfig(
  skin: 3,
  hair: 2,
  hairColor: 5,
  shirt: 21,
  pants: 9,
  body: 2,
);
const _lightFisher = AvatarConfig(
  skin: 4,
  hair: 9,
  hairColor: 3,
  shirt: 14,
  pants: 3,
);
const _lightTeacher = AvatarConfig(
  skin: 0,
  hair: 12,
  hairColor: 2,
  shirt: 7,
  pants: 16,
  body: 1,
);
const _lightMayor = AvatarConfig(
  skin: 5,
  hair: 3,
  hairColor: 5,
  shirt: 19,
  pants: 16,
  body: 2,
  top: 2,
);
const _lightNora = AvatarConfig(
  skin: 2,
  hair: 16,
  hairColor: 3,
  shirt: 4,
  pants: 3,
  body: 1,
);
const _lightFather = AvatarConfig(
  skin: 2,
  hair: 1,
  hairColor: 3,
  shirt: 17,
  pants: 9,
  body: 2,
);

/// Nora, twenty years ago.
final _lightGirl = _lightNora.copyWith(shirt: 10);

// --- the props -------------------------------------------------------------------

/// A big window on the sea, with the lighthouse in it.
List<Box> _lightView(int sky, int low, int sea, int land, {bool lit = false}) =>
    [
      _b(0, 0, 4.6, .1, 1.2, 2.8, 0xF2EBDD),
      _b(0, .06, 4.3, .02, 1.35, 2.5, sky),
      _b(0, .08, 4.3, .02, 1.35, 1.35, low),
      _b(0, .1, 4.3, .02, 1.35, .95, sea),
      for (final (x, y, w) in const [
        (-1.5, 1.6, .7),
        (-.4, 1.9, .5),
        (1.4, 1.55, .8),
        (.4, 1.45, .4),
      ])
        _b(x, .12, w, .02, y, .04, low),
      // The island and its tower.
      _b(.95, .12, 1.7, .02, 2.2, .2, land),
      _b(1.2, .13, .9, .02, 2.36, .16, land),
      for (var i = 0; i < 4; i++)
        _b(
          .9,
          .14,
          .34 - i * .03,
          .02,
          2.4 + i * .2,
          .2,
          i.isEven ? 0xF4F1EA : 0x3F6F9C,
        ),
      _b(.9, .15, .2, .02, 3.2, .18, lit ? 0xFFF3B0 : 0x5A6A80, lit),
      _b(.9, .15, .3, .02, 3.38, .08, 0x3F6F9C),
      for (final x in [-.75, .75]) _b(x, .18, .08, .04, 1.35, 2.5, 0xF2EBDD),
      _b(0, .18, 4.3, .04, 2.0, .08, 0xF2EBDD),
      _b(0, .24, 4.8, .3, 1.08, .12, 0xE4D8C2),
    ];

final _lightProps = <String, List<Box>>{
  // Walls.
  'light_bakewall': [
    _b(0, 0, 22, .3, 0, 6, 0xD9A870),
    _b(0, .2, 22, .1, 0, 1.1, 0x8A5A3C),
  ],
  'light_innwall': [
    _b(0, 0, 22, .3, 0, 5.6, 0x6A5270),
    _b(0, .2, 22, .1, 0, 1.1, 0x54402F),
  ],
  'light_stonewall': [
    _b(0, 0, 22, .3, 0, 6, 0x9FB0BC),
    for (var row = 0; row < 5; row++)
      for (var i = 0; i < 7; i++)
        _b(
          -8.4 + i * 2.7 + (row.isEven ? 0 : 1.3),
          .16,
          2.0,
          .04,
          1.4 + row * .95,
          .5,
          (i + row) % 3 == 0 ? 0x8FA2B0 : 0xADBCC6,
        ),
  ],
  'light_homewall': [
    _b(0, 0, 22, .3, 0, 5.6, 0x8FB8B4),
    _b(0, .2, 22, .1, 0, 1.1, 0xF2EBDD),
  ],

  // The harbour.
  'light_bakery': [
    _b(0, 0, 4.4, 1.8, 0, 3.6, 0xE8C9A0),
    _b(0, 0, 4.8, 2.2, 3.6, .4, 0x9A4A3C),
    _b(0, .2, 3.4, 1.8, 4.0, .5, 0xA8584A),
    // The sign, the awning and the door.
    _b(0, .94, 3.2, .08, 2.9, .5, 0x6B4A33),
    for (var i = 0; i < 6; i++)
      _b(
        -1.75 + i * .7,
        1.15,
        .7,
        .5,
        2.55,
        .14,
        i.isEven ? 0xE5484D : 0xFFF9EC,
      ),
    _b(1.4, .92, .9, .06, 0, 2.2, 0x7A4F2E),
    // The window with loaves, and the board with the nights.
    _b(.2, .92, 1.2, .05, 1.0, 1.2, 0xFFE2A0, true),
    for (final x in [-.1, .2, .5]) _b(x, .98, .24, .08, 1.05, .18, 0xC0833F),
    _b(-1.3, .94, 1.4, .06, .7, 1.9, 0x2E3A36),
    for (var i = 0; i < 4; i++)
      _b(-.95, .99, .46, .02, 2.2 - i * .42, .14, 0xFFF9EC),
  ],
  'light_house1': [
    _b(0, 0, 3.6, 2.0, 0, 3.2, 0x7F9FB4),
    _b(0, 0, 4.0, 2.4, 3.2, .4, 0x4F4A5C),
    _b(0, 0, 2.8, 2.0, 3.6, .5, 0x5C576A),
    _b(-.9, 1.03, .8, .06, 0, 1.9, 0x5A3E2B),
    _b(.7, 1.03, .9, .06, 1.1, .9, 0xFFD890, true),
  ],
  'light_house2': [
    _b(0, 0, 3.2, 2.0, 0, 4.0, 0xB8705F),
    _b(0, 0, 3.6, 2.4, 4.0, .4, 0x3F4658),
    _b(.7, 1.03, .8, .06, 0, 1.9, 0x3E2A22),
    _b(-.7, 1.03, .8, .06, 1.1, .9, 0xFFD890, true),
    _b(-.7, 1.03, .8, .06, 2.6, .9, 0x2C3252),
    _b(.7, 1.03, .8, .06, 2.6, .9, 0x2C3252),
  ],
  // The same two with every lamp out.
  'light_darkhouse1': [
    _b(0, 0, 3.6, 2.0, 0, 3.2, 0x46586A),
    _b(0, 0, 4.0, 2.4, 3.2, .4, 0x2E2B38),
    _b(0, 0, 2.8, 2.0, 3.6, .5, 0x36323F),
    _b(-.9, 1.03, .8, .06, 0, 1.9, 0x2E2016),
    _b(.7, 1.03, .9, .06, 1.1, .9, 0x141830),
  ],
  'light_darkhouse2': [
    _b(0, 0, 3.2, 2.0, 0, 4.0, 0x66403A),
    _b(0, 0, 3.6, 2.4, 4.0, .4, 0x232834),
    _b(.7, 1.03, .8, .06, 0, 1.9, 0x221814),
    _b(-.7, 1.03, .8, .06, 1.1, .9, 0x141830),
    _b(-.7, 1.03, .8, .06, 2.6, .9, 0x141830),
    _b(.7, 1.03, .8, .06, 2.6, .9, 0x141830),
  ],
  'light_bench': [
    _b(0, 0, 2.0, .7, .6, .14, 0x9A6A43),
    _b(0, .34, 2.0, .1, .9, .5, 0x9A6A43),
    for (final x in [-.85, .85]) _b(x, 0, .14, .6, 0, .6, 0x3A3F4A),
  ],
  'light_bollard': [
    _b(0, 0, .34, .34, 0, .6, 0x2E313C),
    _b(0, 0, .46, .46, .6, .14, 0x3A3F4A),
  ],
  'light_stall': [
    _b(0, 0, 2.0, .8, .8, .12, 0x9A6A43),
    for (final x in [-.85, .85]) _b(x, 0, .14, .7, 0, .8, 0x7A4F2E),
    for (var i = 0; i < 4; i++)
      _b(-.65 + i * .42, 0, .3, .5, .92, .12, 0x9FB8C8),
  ],
  'light_nets': [
    for (final x in [-1.2, 1.2]) _b(x, 0, .12, .12, 0, 2.0, 0x6B4A33),
    for (var i = 0; i < 4; i++) _b(0, 0, 2.4, .04, .6 + i * .4, .04, 0x4F8F83),
    for (var i = 0; i < 7; i++)
      _b(-.9 + i * .3, 0, .04, .04, .6, 1.24, 0x4F8F83),
    _b(.5, .06, .24, .1, 1.5, .24, 0xE8763C),
  ],
  'light_pier': [
    for (var i = 0; i < 6; i++)
      for (final s in [-1.0, 1.0]) ...[
        _b(s * 3.1, 1.6 - i * 2.6, .3, .3, -.4, 1.5, 0x5A4030),
        _b(s * 3.1, 1.6 - i * 2.6, .36, .36, 1.1, .1, 0x7A5A3C),
      ],
    for (final s in [-1.0, 1.0]) _b(s * 3.1, -4.9, .07, 13, .8, .07, 0xC9A97A),
  ],
  // Nets in a heap, with floats.
  'light_netpile': [
    _b(0, 0, 1.5, 1.0, 0, .3, 0x4F8F83),
    _b(.1, -.05, 1.0, .7, .3, .24, 0x5DA193),
    for (final (x, z) in [(-.5, .3), (.2, .4), (.6, -.1), (-.1, -.2)])
      _b(x, z, .22, .2, .3 + (x > .3 ? .1 : .16), .18, 0xE8763C),
  ],
  'light_fishbox': [
    _b(0, 0, 1.3, .9, 0, .5, 0x3F7FA8),
    _b(0, 0, 1.1, .7, .46, .08, 0xDDEAF0),
    for (var i = 0; i < 4; i++) ...[
      _b(-.36 + i * .24, 0, .14, .5, .54, .1, 0x9FB8C8),
      _b(-.36 + i * .24, .28, .2, .08, .54, .08, 0x86A2B4),
    ],
  ],
  // Where the mayor works.
  'light_hall': [
    _b(0, 0, 9.0, 3.0, 0, 4.6, 0xE3D3B4),
    _b(0, .1, 9.6, 3.4, 4.6, .4, 0xB8A27C),
    _b(0, 0, 5.4, 3.0, 5.0, .8, 0xC96A50),
    _b(0, 0, 2.2, 2.0, 5.8, 1.9, 0xE3D3B4),
    _b(0, 0, 2.6, 2.4, 7.7, .4, 0xC96A50),
    _b(0, 1.02, 1.3, .06, 6.1, 1.3, 0xFFF9EC),
    _b(0, 1.07, .1, .04, 6.7, .5, 0x2E313C),
    _b(.18, 1.07, .36, .04, 6.7, .1, 0x2E313C),
    for (final x in [-3.9, -1.5, 1.5, 3.9])
      _b(x, 1.62, .4, .3, .3, 4.0, 0xFFF6E4),
    _b(0, 1.54, 1.6, .1, .3, 2.7, 0x6B4A33),
    _b(0, 1.6, .08, .06, .3, 2.7, 0x4A3222),
    for (final x in [-2.7, 2.7]) ...[
      _b(x, 1.54, 1.2, .08, 1.2, 1.7, 0x5A3E2B),
      _b(x, 1.6, 1.0, .04, 1.3, 1.5, 0x9FCBE6),
      _b(x, 1.64, 1.4, .3, .9, .26, 0x9A6A43),
      _b(x, 1.7, 1.2, .3, 1.14, .16, 0xE5688C),
    ],
    _b(0, 2.1, 4.4, 1.0, 0, .3, 0xC9BDA4),
  ],
  // Low, along the promenade, with a lifebuoy.
  'light_parapet': [
    _b(0, 0, 30, .5, 0, .7, 0xC9C0B0),
    _b(0, 0, 30, .66, .7, .12, 0xE4DCCB),
    for (final x in [-6.0, 1.4]) ...[
      _b(x, .3, .9, .1, .02, .9, 0xE5484D),
      _b(x, .36, .4, .06, .26, .4, 0xC9C0B0),
    ],
  ],
  // The edge of the quay as the sea sees it.
  'light_quayedge': [
    _b(0, 0, 40, .5, -.5, .62, 0xA9A294),
    for (var i = 0; i < 9; i++)
      _b(-10 + i * 2.5, .28, 1.9, .06, -.4, .34, 0x8D8779),
  ],

  // Their room at the inn.
  'light_nightview': _lightView(
    0x101A44,
    0x2C3E72,
    0x14264A,
    0x24384A,
    lit: true,
  ),
  'light_table': [
    _b(0, 0, 2.6, 1.3, .84, .12, 0x9A6A43),
    _b(0, 0, 2.4, 1.1, .96, .02, 0xB98A5E),
    for (final x in [-1.1, 1.1])
      for (final z in [-.45, .45]) _b(x, z, .16, .16, 0, .84, 0x6B4A33),
  ],
  // A map of the coast, and a cross on the island.
  'light_chart': [
    _b(0, 0, 1.3, .8, 0, .02, 0xF4E6C2),
    _b(-.2, 0, .8, .7, .02, .01, 0x8FC4DE),
    _b(-.5, .1, .3, .5, .03, .01, 0x8AAF80),
    _b(.1, -.12, .24, .2, .03, .01, 0x8AAF80),
    _b(.1, -.12, .22, .05, .04, .01, 0xE5484D),
    _b(.1, -.12, .05, .2, .04, .01, 0xE5484D),
  ],
  'light_mugs': [
    for (final (x, z, c) in [
      (-.9, .3, 0x3F6F9C),
      (-.5, -.3, 0xE8763C),
      (.6, .32, 0xE5484D),
      (.95, -.2, 0x4F8F83),
    ]) ...[
      _b(x, z, .24, .24, 0, .28, c),
      _b(x, z, .17, .17, .28, .01, 0x8A5A34),
    ],
  ],
  'light_stool': [
    _b(0, 0, .8, .8, .62, .12, 0x9A6A43),
    for (final x in [-.28, .28])
      for (final z in [-.28, .28]) _b(x, z, .1, .1, 0, .62, 0x6B4A33),
  ],

  // The lighthouse.
  'light_tower': [
    _b(0, 0, 4.0, 4.0, 0, .5, 0x8E8B88),
    for (var i = 0; i < 5; i++)
      _b(
        0,
        0,
        3.0 - i * .24,
        3.0 - i * .24,
        .5 + i * 1.3,
        1.3,
        i.isEven ? 0xF4F1EA : 0x3F6F9C,
      ),
    _b(0, 0, 2.6, 2.6, 7.0, .2, 0x3A3F4A),
    for (final x in [-.8, .8])
      for (final z in [-.8, .8]) _b(x, z, .12, .12, 7.2, 1.3, 0x3A3F4A),
    _b(0, 0, 2.2, 2.2, 8.5, .3, 0x3F6F9C),
    _b(0, 0, 1.2, 1.2, 8.8, .5, 0x3F6F9C),
    _b(0, 1.52, 1.1, .1, 0, 2.3, 0x6B4A33),
    _b(.3, 1.6, .12, .06, 1.1, .12, 0xE8C45A),
  ],
  'light_rock': [
    _b(0, 0, 2.6, 1.6, 0, .7, 0x7C7F88),
    _b(-.8, .3, 1.2, 1.2, .2, .8, 0x6B6E77),
    _b(1.0, -.2, 1.3, 1.0, .1, 1.0, 0x868A93),
  ],
  'light_basket': [
    _b(0, 0, .9, .6, 0, .3, 0x9A6A43),
    for (final x in [-.24, .04, .3])
      _b(x, 0, .24, .5, .3, .2, x == .04 ? 0xD9A05A : 0xC0833F),
    _b(0, 0, .96, .66, .26, .06, 0x7A4F2E),
  ],

  // Inside it.
  'light_stairs': [
    for (var i = 0; i < 9; i++) ...[
      _b(
        1.6 - i * .42,
        0,
        .42,
        1.1,
        0,
        .3 + i * .32,
        i.isEven ? 0xC9B08A : 0xB99E76,
      ),
      // Wet boots went up here.
      _b(
        1.6 - i * .42,
        i.isEven ? .24 : -.1,
        .2,
        .34,
        .3 + i * .32,
        .02,
        0x2F5A78,
      ),
    ],
    for (var i = 0; i < 5; i++)
      _b(1.5 - i * .84, -.5, .08, .08, .3 + i * .64, 1.2, 0x3F6F9C),
    // On through a dark door to the lamp.
    _b(-2.6, 0, 1.0, 1.1, 0, 2.9, 0xC9B08A),
    _b(-2.6, -.44, 1.2, .08, 2.9, 2.5, 0x3F6F9C),
    _b(-2.6, -.38, 1.0, .06, 2.9, 2.3, 0x10141F),
  ],
  'light_prints': [
    for (var i = 0; i < 8; i++) ...[
      _b(i * -.62, i.isEven ? .28 : -.18, .5, .28, 0, .02, 0x2F5A78),
      _b(i * -.62 + .34, i.isEven ? .28 : -.18, .14, .2, 0, .02, 0x2F5A78),
    ],
  ],
  // The nights and the names.
  'light_board': [
    _b(0, 0, 3.0, .1, 1.1, 2.6, 0x23302C),
    _b(0, -.02, 3.24, .1, 1.0, .12, 0x9A6A43),
    _b(0, -.02, 3.24, .1, 3.7, .12, 0x9A6A43),
    for (final x in [-1.56, 1.56]) _b(x, -.02, .12, .1, 1.0, 2.8, 0x9A6A43),
    _b(1.0, .12, .3, .1, 1.12, .08, 0xFFF9EC),
  ],
  'light_doorway': [
    _b(-1.0, 0, .24, .34, 0, 3.5, 0x3F6F9C),
    _b(1.0, 0, .24, .34, 0, 3.5, 0x3F6F9C),
    _b(0, 0, 2.24, .34, 3.5, .24, 0x3F6F9C),
    _b(0, -.1, 1.8, .06, 0, 3.5, 0x101B40),
    _b(0, -.07, 1.8, .06, 0, 1.2, 0x0B1730),
    for (final (x, y) in [
      (-.5, 3.0),
      (.3, 2.7),
      (.6, 3.2),
      (-.2, 2.2),
      (.5, 1.9),
      (-.6, 1.7),
    ])
      _b(x, -.05, .05, .04, y, .05, 0xFFFFFF, true),
  ],
  'light_stack': [
    _b(0, 0, 1.2, 1.1, 0, 1.0, 0x8A6038),
    _b(-.06, 0, 1.0, .9, 1.0, .9, 0x9A6E44),
    for (final (y, w) in [(.12, 1.1), (.74, 1.1), (1.1, .9), (1.66, .9)])
      _b(0, y < 1 ? .56 : .47, w, .04, y, .14, 0x5E4430),
  ],
  // Oilskins on pegs, and boots under them.
  'light_oilskins': [
    _b(0, 0, 2.6, .12, 2.7, .14, 0x6B4A33),
    for (final (i, x) in [-.85, 0.0, .85].indexed) ...[
      _b(x, .14, .6, .2, 1.3, 1.4, i == 1 ? 0xE8763C : 0xF2C230),
      _b(x, .22, .5, .16, 2.3, .4, i == 1 ? 0xD9692F : 0xE0B020),
      _b(x - .13, .3, .2, .4, 0, .5, 0x2E4A66),
      _b(x + .13, .3, .2, .4, 0, .5, 0x2E4A66),
    ],
  ],
  // Lamps and cans of oil on a shelf.
  'light_lampshelf': [
    for (final y in [1.5, 2.7]) ...[
      _b(0, 0, 3.0, .5, y, .1, 0x7A4F2E),
      for (var i = 0; i < 4; i++) ...[
        _b(
          -1.1 + i * .72,
          0,
          .36,
          .3,
          y + .1,
          .42,
          const [0xB8453C, 0x3F6F9C, 0xE8C45A, 0x4F8F83][(i + (y > 2 ? 1 : 0)) %
              4],
        ),
        _b(-1.1 + i * .72, 0, .14, .14, y + .52, .14, 0x3A3F4A),
      ],
    ],
    for (final x in [-1.4, 1.4]) _b(x, 0, .1, .5, 0, 3.4, 0x6A4530),
  ],
  'light_stove': [
    _b(0, 0, 1.4, 1.0, .3, 1.3, 0x2E313C),
    for (final x in [-.5, .5]) _b(x, 0, .16, .7, 0, .3, 0x23262E),
    _b(0, .52, .8, .06, .6, .6, 0x1A1C22),
    _b(0, .56, .6, .02, .66, .4, 0xFF8A3C, true),
    _b(0, 0, 1.6, 1.1, 1.6, .1, 0x3A3F4A),
    _b(.4, -.2, .4, .4, 1.7, 4.0, 0x23262E),
    _b(-.3, 0, .5, .4, 1.7, .36, 0xE5484D),
    _b(-.3, 0, .2, .2, 2.06, .08, 0x23262E),
  ],
  // The window is small, and there is only sea in it.
  'light_porthole': [
    _b(0, 0, 1.4, .1, 1.7, 1.9, 0x3F6F9C),
    _b(0, .06, 1.1, .02, 1.85, 1.6, 0xA9D3EA),
    _b(0, .08, 1.1, .02, 1.85, .7, 0x3F86B4),
    _b(0, .1, .08, .03, 1.85, 1.6, 0x3F6F9C),
    _b(0, .14, 1.6, .3, 1.6, .1, 0xC9B08A),
  ],
  'light_nighthole': [
    _b(0, 0, 1.4, .1, 1.7, 1.9, 0x3F6F9C),
    _b(0, .06, 1.1, .02, 1.85, 1.6, 0x1B2C60),
    _b(0, .08, 1.1, .02, 1.85, .7, 0x122244),
    _b(.24, .1, .2, .02, 3.0, .2, 0xFFF6D8, true),
    _b(-.3, .1, .05, .02, 3.1, .05, 0xFFFFFF, true),
    _b(0, .1, .08, .03, 1.85, 1.6, 0x3F6F9C),
    _b(0, .14, 1.6, .3, 1.6, .1, 0xC9B08A),
  ],
  // Glass all round: a low wall, thin posts, and the roof over it.
  'light_gallery': [
    _b(0, 0, 15.2, .4, 0, 1.0, 0xE4DED0),
    _b(0, 0, 15.4, .5, 1.0, .12, 0x3F6F9C),
    for (var i = 0; i < 8; i++)
      _b(-7.35 + i * 2.1, 0, .12, .12, 1.12, 4.1, 0x2E4A66),
    for (final s in [-1.0, 1.0]) ...[
      _b(s * 7.4, 5, .4, 10, 0, 1.0, 0xD8D0C0),
      _b(s * 7.4, 5, .5, 10, 1.0, .12, 0x3F6F9C),
      for (final z in [2.4, 4.8, 7.2, 9.6])
        _b(s * 7.4, z, .12, .12, 1.12, 4.1, 0x2E4A66),
    ],
    _b(0, 5, 15.6, 10.6, 5.2, .3, 0x35608A),
    _b(0, 0, 15.6, .5, 4.9, .3, 0x3F6F9C),
  ],
  'light_lamp': [
    _b(0, 0, 1.8, 1.8, 0, .5, 0x3A3F4A),
    _b(0, 0, .8, .8, .5, .5, 0xC9973A),
    _b(0, 0, 1.0, 1.0, 1.0, 1.3, 0xFFF3B0, true),
    for (var i = 0; i < 5; i++)
      _b(
        0,
        0,
        1.36 - (i - 2).abs() * .1,
        1.36 - (i - 2).abs() * .1,
        1.04 + i * .28,
        .08,
        0xCFE8F2,
      ),
    for (final x in [-.62, .62])
      for (final z in [-.62, .62]) _b(x, z, .08, .08, .5, 1.9, 0xC9973A),
    _b(0, 0, 1.5, 1.5, 2.36, .2, 0x3A3F4A),
    _b(0, 0, .5, .5, 2.56, .3, 0xE8C45A),
  ],

  // The bakery.
  'light_sacks': [
    _b(0, 0, .9, .7, 0, .8, 0xD9C6A0),
    _b(.7, .1, .7, .6, 0, .6, 0xC9B48C),
    _b(0, 0, .4, .4, .8, .16, 0xC9B48C),
  ],
  'light_counter': [
    _b(0, 0, 3.0, .7, 0, 1.0, 0x9A4A3C),
    _b(0, .36, 2.6, .04, .16, .7, 0xB85C4A),
    _b(0, 0, 3.2, .84, 1.0, .12, 0xF2E4CC),
    for (final x in [-1.2, 1.1]) ...[
      _b(x, .1, .6, .4, 1.12, .08, 0x7A4F2E),
      _b(x - .12, .1, .24, .34, 1.2, .22, 0xC0833F),
      _b(x + .14, .1, .2, .34, 1.2, .18, 0xD9A05A),
    ],
  ],
  'light_shelf': [
    for (final y in [1.8, 2.8]) ...[
      _b(0, 0, 3.0, .5, y, .1, 0x7A4F2E),
      for (var i = 0; i < 5; i++)
        _b(
          -1.2 + i * .6,
          0,
          .42,
          .3,
          y + .1,
          .26,
          i.isEven ? 0xC0833F : 0xE0AC62,
        ),
    ],
  ],
  'light_oven': [
    _b(0, 0, 2.4, 1.2, 0, 2.6, 0xB0604C),
    for (var i = 0; i < 4; i++)
      _b(0, .61, 2.2, .02, .3 + i * .6, .06, 0x8A4A3C),
    _b(0, .62, 1.3, .06, .6, 1.0, 0x2A1E1A),
    _b(0, .66, 1.0, .02, .66, .6, 0xFF8A3C, true),
    _b(0, .68, .5, .02, .66, .34, 0xFFD36A, true),
    _b(0, 0, .8, .8, 2.6, 3.2, 0x8A4A3C),
  ],

  // Nora's home.
  'light_dayview': _lightView(0x8FC6EA, 0xCFE6F2, 0x3F86B4, 0x7FA277),
  'light_eveview': _lightView(0x5A5490, 0xF2A27A, 0x4A6E98, 0x5E7A6E),
  // The boat of the man who did not come home, in a frame.
  'light_photo': [
    _b(0, 0, 2.2, .08, 1.7, 1.6, 0x5A3E2B),
    _b(0, .05, 1.96, .02, 1.82, 1.36, 0xBFD6E2),
    _b(0, .07, 1.96, .02, 1.82, .42, 0x3F6F9C),
    _b(-.1, .09, 1.1, .02, 2.12, .28, 0xB8453C),
    _b(-.1, .09, .07, .02, 2.4, .6, 0x3E2A22),
    _b(.16, .09, .42, .02, 2.52, .4, 0xFFF9EC),
    // He, and somebody small.
    _b(-.42, .1, .16, .02, 2.4, .26, 0x2E313C),
    _b(-.42, .1, .13, .02, 2.66, .14, 0xE6A978),
    _b(-.22, .1, .1, .02, 2.4, .14, 0xE5688C),
    _b(-.22, .1, .1, .02, 2.54, .1, 0xE6A978),
  ],
  // Room for two on it.
  'light_settee': [
    _b(0, 0, 4.0, 1.2, .1, .6, 0x3F6F9C),
    _b(0, -.5, 4.0, .3, .7, 1.0, 0x35608A),
    for (final x in [-1.0, 1.0]) _b(x, .06, 1.86, 1.0, .66, .08, 0x5A8AB4),
    for (final x in [-2.0, 2.0]) _b(x, 0, .3, 1.2, .1, 1.0, 0x35608A),
    _b(-1.5, -.26, .6, .2, .78, .56, 0xF2C230),
  ],
  // A fishing boat, its lamp at the masthead.
  'light_boat': [
    _b(0, 0, 3.4, 1.4, 0, .6, 0xB8453C),
    _b(1.9, 0, .6, 1.0, .1, .6, 0xB8453C),
    _b(0, 0, 3.8, 1.6, .6, .18, 0xF6EFE4),
    _b(-.7, 0, 1.1, 1.0, .78, .9, 0x2E4A66),
    _b(-.7, .52, .7, .04, 1.1, .4, 0xFFE2A0, true),
    _b(-.7, 0, 1.3, 1.2, 1.68, .1, 0xF6EFE4),
    _b(.7, 0, .14, .14, .78, 2.2, 0x3E2A22),
    _b(.7, 0, .5, .5, 2.9, .5, 0xFFF3B0, true),
  ],
};

// --- what moves ---------------------------------------------------------------

/// The lamp of the far lighthouse and its two beams going round.
Body _lightBeam(double x, double y, double z, double t) {
  final polys = <Poly>[];
  addBox(
    polys,
    V3(x - .6, y - .5, z - .6),
    V3(x + .6, y + .5, z + .6),
    const Color(0xFFFFF3B0),
    finish: Finish.glow,
  );
  for (final turn in [0.0, _pi]) {
    final c = math.cos(t * .8 + turn), s = math.sin(t * .8 + turn);
    for (var i = 0; i < 7; i++) {
      final w = .1 + .07 * i;
      addBox(
        polys,
        V3(.7 + i * 1.6, -w, -w),
        V3(2.3 + i * 1.6, w, w),
        Color.lerp(const Color(0xFFFFF3B0), const Color(0xFF8C95B8), i / 8)!,
        finish: Finish.glow,
        place: (p) => V3(x + p.x * c + p.z * s, y + p.y, z - p.x * s + p.z * c),
      );
    }
  }
  return Body(polys);
}

/// Where the far lighthouse has its lamp.
Body _lightFar(double t) => _lightBeam(10, 7.0, -30, t);

/// Who has which night, as it hangs in the bakery and in the tower.
const _lightNames = ['MON TOM', 'TUE SAM', 'FRI AMY', 'SUN TONY'];

/// [rows] in chalk, from [x] to the right and from [y] down.
Body _lightChalk(List<String> rows, double x, double y, double z, double dot) {
  final polys = <Poly>[];
  for (final (r, row) in rows.indexed) {
    var left = x;
    for (final c in row.split('')) {
      final letter = _dots[c]!;
      for (final (down, line) in letter.indexed) {
        final y0 = y - (r * 7 + down) * dot;
        for (var n = 0; n < line.length; n++) {
          if (line[n] != '1' || n > 0 && line[n - 1] == '1') continue;
          var m = n;
          while (m < line.length && line[m] == '1') {
            m++;
          }
          final q = Poly.from(
            [
              V3(left + n * dot, y0, z),
              V3(left + m * dot, y0, z),
              V3(left + m * dot, y0 + dot, z),
              V3(left + n * dot, y0 + dot, z),
            ],
            V3(left, y0, z - 1),
            const Color(0xFFFFF9EC),
            Finish.flat,
          );
          if (q != null) polys.add(q);
        }
      }
      left += (letter.first.length + 1) * dot;
    }
  }
  return Body(polys);
}

/// The names on the board that stands at [x].
Body _lightNights(double x) =>
    _lightChalk(_lightNames, x - 1.26, 3.3, -3.27, .075);

/// The nights on the board outside the bakery.
Body _lightOutside(double x, double z) => _lightChalk(
  const ['MON', 'TUE', 'FRI', 'SUN'],
  x - 1.92,
  2.4,
  z + 1.02,
  .06,
);

/// The big switch on the wall at [x], its lever up at [on] 1 and down at 0, with
/// the fishing hook beside it.
Body _lightSwitch(double x, double on) {
  final polys = <Poly>[];
  void box(
    double dx,
    double y,
    double z,
    double w,
    double h,
    int c, [
    bool glow = false,
  ]) => addBox(
    polys,
    V3(x + (dx - w / 2) * 1.5, 1.05 + y * 1.5, -3.4 + z),
    V3(x + (dx + w / 2) * 1.5, 1.05 + (y + h) * 1.5, -3.32 + z),
    Color(0xFF000000 | c),
    finish: glow ? Finish.glow : Finish.flat,
  );
  box(0, 0, 0, 1.0, 1.4, 0x3A4456);
  box(0, .06, .02, .88, 1.28, 0x8794A6);
  box(0, .2, .06, .16, .9, 0x23262E);
  box(0, .24 + .62 * on, .14, .52, .2, 0xE5484D);
  box(.3, 1.14, .08, .13, .13, on > .5 ? 0x7CF07C : 0x2E313C, on > .5);
  box(-.3, 1.14, .08, .13, .13, on > .5 ? 0x2E313C : 0xB3262E);
  // The pipe up to the lamp, and the hook on its nail.
  box(0, 1.4, 0, .14, 2.2, 0x5A6478);
  box(.86, 1.0, 0, .1, .1, 0x3E2A22);
  box(.86, .3, .04, .09, .76, 0xF4F1EA);
  box(.72, .24, .04, .36, .09, 0xF4F1EA);
  box(.58, .24, .04, .09, .34, 0xF4F1EA);
  box(.65, .5, .04, .1, .08, 0xF4F1EA);
  return Body(polys);
}

/// The beam as their window shows it, with the window at ([x], [z]).
Body _lightPane(double x, double z, double t) {
  final polys = <Poly>[];
  for (final s in [-1.0, 1.0]) {
    final far = s * math.cos(t * .8);
    final w = far > 0 ? 1.15 * far : 2.9 * far;
    if (w.abs() < .1) continue;
    final q = Poly.from(
      [
        V3(x + .9, 3.27, z),
        V3(x + .9 + w, 3.27 - .1 * w.abs(), z),
        V3(x + .9 + w, 3.31 + .1 * w.abs(), z),
        V3(x + .9, 3.31, z),
      ],
      V3(x + .9, 3.3, z - 1),
      const Color(0xFFE8E2B4),
      Finish.glow,
    );
    if (q != null) polys.add(q);
  }
  return Body(polys);
}

/// The light of a boat on the water, [near] from 0 to 1.
Body _lightShimmer(double t, double near) {
  final polys = <Poly>[];
  for (var i = 0; i < 9; i++) {
    final z = 11 - 7.6 * near + i * .55;
    final x = 2.6 + .5 * math.sin(t * 1.3 + i * 1.9),
        w = .3 + .5 * _rnd(i, 3.7);
    addBox(
      polys,
      V3(x - w, .01, z),
      V3(x + w, .03, z + .16),
      const Color(0xFFFFE2A0),
      finish: Finish.glow,
    );
  }
  return Body(polys);
}

Body _lightLoaf(V3 at) {
  final polys = <Poly>[];
  void box(double x0, double x1, double y0, double y1, double d, int c) =>
      addBox(
        polys,
        V3(at.x + x0, at.y + y0, at.z - d),
        V3(at.x + x1, at.y + y1, at.z + d),
        Color(0xFF000000 | c),
      );
  box(-.34, .34, -.1, .12, .17, 0xC0833F);
  box(-.26, .26, .12, .18, .12, 0xD9A05A);
  for (final x in [-.18, .0, .18]) {
    box(x - .03, x + .03, .1, .2, .13, 0xF2D6A0);
  }
  return Body(polys);
}

/// A flask, [tip] over to the front.
Body _lightFlask(V3 at, double tip) {
  final polys = <Poly>[];
  final c = math.cos(tip), s = math.sin(tip);
  void box(double w, double y0, double y1, int col) => addBox(
    polys,
    V3(-w, y0, -w),
    V3(w, y1, w),
    Color(0xFF000000 | col),
    place: (p) =>
        V3(at.x + p.x, at.y + p.y * c - p.z * s, at.z + p.y * s + p.z * c),
  );
  box(.15, -.3, .24, 0xE5484D);
  box(.16, -.12, -.04, 0xF4F1EA);
  box(.09, .24, .34, 0xC9CED6);
  return Body(polys);
}

// --- the sets -----------------------------------------------------------------

const _lightQuay = [
  On('light_bakery', -6.0, -3.2),
  On('light_bench', 5.6, -2.8),
];

const _lightDarkQuay = [
  On('light_darkhouse2', -6.4, -3.2),
  On('light_bollard', 5.0, -4.0),
];

const _lightPromise = [
  On('light_nets', -5.6, -2.8),
  On('light_bollard', 3.0, -3.9),
];

const _lightShop = [
  On('light_counter', 1.6, -1.3),
  On('light_board', -3.1, -3.35),
  On('window', 1.4, -3.4),
];

const _lightDoorSide = [
  On('light_doorway', 2.4, -3.4),
  On('light_stack', -.5, -1.4),
];

const _lightTableSide = [
  On('light_table', 0, -1.0),
  On('light_mugs', 0, -1.0, y: .98),
  On('light_stool', -2.5, .4),
  On('light_stool', -2.5, -1.4),
];

const _lightSwitchSide = [On('light_oilskins', -5.0, -3.35)];

const _lightGlass = [
  On('light_gallery', 0, -3.6),
  On('light_lamp', 0, -1.3, k: 1.25),
];

// --- the shots -----------------------------------------------------------------

/// Lines spread evenly over a shot.
List<FilmLine> _lightSay(double seconds, List<(String, String)> said) => [
  for (final (i, (who, text)) in said.indexed)
    FilmLine(1.4 + i * (seconds - 2.8) / said.length, who, text),
];

FilmShot _lightShot(
  _Light light,
  double seconds,
  Shot from,
  Shot to,
  List<On> set,
  List<(String, String)> said,
  Moment Function(double t, AvatarConfig a, AvatarConfig b, String who) act, {
  bool rain = false,
  double gloom = 0,
  double Function(double t)? shade,
  double Function(double t)? flash,
  String title = '',
  String kicker = '',
}) => _taleShot(
  light: light,
  seconds: seconds,
  from: from,
  to: to,
  set: set,
  lines: _lightSay(seconds, said),
  rain: rain,
  gloom: gloom,
  shade: shade,
  flash: flash,
  title: title,
  kicker: kicker,
  act: act,
);

/// Somebody standing who talks when it is their turn.
Actor _lightOne(
  AvatarConfig c,
  String name,
  String who,
  double x,
  double z,
  double face,
  double t,
) => _stands(c, x, z, face, t, talk: who == name, seed: x);

/// Somebody from the harbour who has a word with nobody in particular.
Actor _lightFolk(int who, double x, double z, double face, double t) => _stands(
  _passer(who),
  x,
  z,
  face,
  t,
  seed: who * 1.7,
  turn: .5 * math.sin(t * .4 + who),
  reach: .5 * _ease(.3, .9, math.sin(t * .8 + who)),
  left: 0,
  nod: .08 * math.sin(t * 1.1 + who),
);

/// Nora on the bench at ([x], [z]), looking along [face].
Actor _lightSitting(double t, String who, double x, double z, double face) =>
    _sits(_lightNora, x, z, face, t, talk: who == 'Nora', seed: 5);

// The Harbour.

final FilmShot _lightArrive = _lightShot(
  _lightDusk,
  27,
  const Shot(-3, -3, .5, .17, 20, y: 4),
  const Shot(2.8, -1.4, -.25, .08, 9, y: 2),
  _lightQuay,
  const [
    ('', '{a} and {b} came to a small fishing harbour.'),
    ('', 'They had heard about an empty lighthouse.'),
    ('', 'Its lamp still comes on every night.'),
    ('', 'At the end of the quay, somebody sat watching the sea.'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-9, .9),
        const Offset(.2, .8),
        1,
        15,
        t,
        then: 2.1,
      ),
      _walks(
        b,
        const Offset(-9.7, -.6),
        const Offset(-1.2, .1),
        1,
        15,
        t,
        then: 2.1,
      ),
      _lightSitting(t, who, 5.6, -2.8, _pi - .5),
      _walks(_kid(1), const Offset(11, 2.6), const Offset(-13, 2.9), 3, 13, t),
      _walks(_kid(2), const Offset(13, 3.4), const Offset(-13, 3.8), 3, 14, t),
      ..._whisperers(-3.6, -1.8, t, who: 2),
    ],
    bodies: [_lightOutside(-6, -3.2)],
  ),
  title: 'The Lighthouse at the End of the World',
  kicker: 'A mystery',
);

final FilmShot _lightFirstNight = _lightShot(
  _lightNight,
  26,
  const Shot(7.4, -22, -.16, .02, 20, y: 5.4),
  const Shot(2.5, -1, .25, .06, 8.6, y: 2.5),
  _lightQuay,
  const [
    ('a', 'There. The lighthouse just came on.'),
    ('b', 'It has been empty for twenty years.'),
    ('', 'The old keeper died long ago.'),
    ('a', 'Then who switched it on?'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        1.3,
        .4,
        2.83,
        t,
        talk: who == 'a',
        turn: .9 * _ease(8, 9, t) * (1 - _ease(17, 18.4, t)),
        reach: 1.3 * _ease(1, 2, t) * (1 - _ease(6, 7, t)),
        left: 0,
      ),
      _stands(
        b,
        -.3,
        .2,
        2.83,
        t,
        talk: who == 'b',
        turn: -.9 * _ease(7, 8, t),
        seed: 2,
      ),
    ],
    bodies: [_lightFar(t), _lightOutside(-6, -3.2)],
  ),
);

// There Is No Light.

/// The baker behind the counter.
Actor _lightSells(double t, String who, double face, {double nod = 0}) =>
    _stands(
      _lightBaker,
      1.6,
      -2.3,
      face,
      t,
      talk: who == 'The baker',
      nod: nod,
    );

final FilmShot _lightBakery = _lightShot(
  _lightBake,
  27,
  const Shot(1.5, -2.2, .24, .07, 5, y: 2),
  const Shot(-.7, -.9, -.25, .15, 9.2, y: 1.8),
  _lightShop,
  const [
    ('b', 'Good morning. Who keeps the lighthouse lit?'),
    ('The baker', 'There is no light.'),
    ('a', 'We saw it last night.'),
    ('The baker', 'I close before sunset. I see nothing.'),
  ],
  (t, a, b, who) {
    final (buys, loaf) = _holdsUp(
      _roams(_passer(3), const [
        (0, Offset(3.3, -.3)),
        (5, Offset(3.3, -.3)),
        (10, Offset(7.6, 2.4)),
        (11, Offset(7.6, 2.4)),
      ], t),
      (at, _) => _lightLoaf(at),
      take: _ease(1.2, 2.4, t),
      from: const V3(2.7, 1.3, -1.2),
    );
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-7, 1.6),
          const Offset(-.9, .6),
          0,
          5,
          t,
          then: 2.45,
          talk: who == 'a',
        ),
        _walks(
          b,
          const Offset(-7.6, .2),
          const Offset(-2.05, -.4),
          0,
          5,
          t,
          then: 2.35,
          talk: who == 'b',
        ),
        _lightSells(t, who, turnToward(.7, -.8, _ease(5, 6, t))),
        buys,
      ],
      bodies: [_lightNights(-3.1), loaf],
    );
  },
);

final FilmShot _lightList = _lightShot(
  _lightBake,
  24,
  const Shot(-.8, -.8, -.5, .14, 8, y: 1.8),
  const Shot(-3.1, -3.3, 0, .02, 4.7, y: 2.35),
  _lightShop,
  const [
    ('a', '{b}, look. Nights of the week, on the wall.'),
    ('b', 'Bread orders, I expect.'),
    ('', 'But not a single loaf was written there.'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-.9, .6),
        const Offset(-.85, -2.2),
        1,
        4,
        t,
        then: -1.2,
        talk: who == 'a',
      ).copyWith(turn: .7 * _ease(9, 10, t) * (1 - _ease(15, 16, t))),
      _walks(
        b,
        const Offset(-2.05, -.4),
        const Offset(-5.35, -2.0),
        3,
        6.5,
        t,
        then: 1.3,
        talk: who == 'b',
      ),
      _lightSells(t, who, -.9, nod: .2 * _ease(10, 12, t)),
    ],
    bodies: [_lightNights(-3.1)],
  ),
);

// One Answer.

final FilmShot _lightAskFisher = _lightShot(
  _lightDay,
  25,
  const Shot(0, -3, -.5, .1, 11, y: 1.8),
  const Shot(.9, -1.6, .55, .05, 5.2, y: 2),
  const [
    On('light_pier', 0, 0),
    On('light_fishbox', 2.2, -3.2),
    On('light_netpile', -1.9, -4.2),
  ],
  const [
    ('b', 'You can see the lighthouse from your boat.'),
    ('The fisher', 'There is no light out there.'),
    ('The fisher', 'I never go near it. Never.'),
    ('a', 'Never is a long time.'),
  ],
  (t, a, b, who) {
    // He puts one more box on the pile, and only then he looks up.
    final (fisher, box) = _inHands(
      _walks(
        _lightFisher,
        const Offset(.6, -8.6),
        const Offset(1.3, -2.0),
        0,
        6,
        t,
        then: -.7,
        talk: who == 'The fisher',
      ),
      'light_fishbox',
      take: 1 - _ease(6.4, 7.4, t),
      from: const On('light_fishbox', 2.2, -3.2, y: .55),
      drop: .5,
    );
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(.4, 5.4),
          const Offset(-.1, -.1),
          0,
          5,
          t,
          then: 2.5,
          talk: who == 'a',
        ),
        _walks(
          b,
          const Offset(-1.1, 5.2),
          const Offset(-1.4, -.7),
          0,
          5,
          t,
          then: 2.2,
          talk: who == 'b',
        ),
        fisher,
      ],
      bodies: [
        box,
        _prop(
          On(
            'rowboat',
            6.2,
            -3.4,
            y: .08 * math.sin(t * 1.3),
            r: 1.2 + .05 * math.sin(t * .7),
          ),
        ),
      ],
    );
  },
);

final FilmShot _lightAskMayor = _lightShot(
  _lightDay,
  25,
  const Shot(0, -4, -.4, 0, 15, y: 4.4),
  const Shot(-.5, -1.7, .5, .06, 5.4, y: 2.1),
  const [On('light_hall', 0, -6.4)],
  const [
    ('The mayor', 'That tower has no electricity. None.'),
    ('a', 'Then how does it shine?'),
    ('The mayor', 'It does not shine. Good day.'),
    ('', 'Three people, and one answer.'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-8, 1.0),
        const Offset(-1.5, -.6),
        0,
        5.5,
        t,
        then: 2.4,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(-9.6, .7),
        const Offset(-2.9, -.2),
        0,
        5.5,
        t,
        then: 2.2,
        talk: who == 'b',
      ),
      _roams(
        _lightMayor,
        const [
          (0, Offset(.2, -3.7)),
          (2.5, Offset(.4, -2.5)),
          (16, Offset(.4, -2.5)),
          (22, Offset(8.6, -2.2)),
        ],
        t,
        then: -.7,
        talk: who == 'The mayor',
      ).copyWith(
        facing: t < 2.5
            ? null
            : t < 16
            ? turnToward(
                turnToward(
                  headingOf(const Offset(.2, -3.7), const Offset(.4, -2.5)),
                  -.8,
                  _ease(2.5, 3.1, t),
                ),
                1.5,
                _ease(15, 16, t),
              )
            : null,
      ),
      ..._whisperers(5.0, -3.4, t, who: 1, look: _ease(12, 14, t)),
      _walks(
        _passer(6),
        const Offset(11, 1.8),
        const Offset(-12, 2.4),
        0,
        16,
        t,
      ),
    ],
  ),
);

final FilmShot _lightAskTeacher = _lightShot(
  _lightDusk,
  24,
  const Shot(-2.6, -.6, -.42, .1, 9.6, y: 1.9),
  const Shot(4.9, -2.3, .5, .05, 4.6, y: 1.7),
  const [On('light_parapet', 0, -4.2), On('light_bench', 5.2, -2.4, r: -1.24)],
  const [
    ('The teacher', 'There is no light, my dears.'),
    ('b', 'Even you? You teach the truth.'),
    ('The teacher', 'Go home before dark.'),
    ('', 'And that one on the bench kept watching the water.'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _stands(a, -.7, .3, -1.7, t, talk: who == 'a'),
      _stands(b, -.85, 1.8, -1.9, t, talk: who == 'b', seed: 2),
      _roams(
        _lightTeacher,
        const [
          (0, Offset(-2.7, -.2)),
          (15, Offset(-2.7, -.2)),
          (22, Offset(-10, -.4)),
          (23, Offset(-10, -.4)),
        ],
        t,
        talk: who == 'The teacher',
      ).copyWith(facing: turnToward(1.5, -_pi / 2, _ease(14, 15, t))),
      // The little ones run on ahead.
      for (final (i, (x, z)) in const [
        (-4.4, -1.4),
        (-4.9, .5),
        (-6.0, -.6),
        (-6.4, 1.3),
      ].indexed)
        () {
          final k = _walks(
            _kid(i),
            Offset(x, z),
            Offset(x - 8, z - .2),
            13.4 + i * .2,
            19,
            t,
          );
          if (t > 13.4) return k;
          return _stands(
            _kid(i),
            x,
            z,
            turnToward(i.isEven ? 1.4 : 2.0, -_pi / 2, _ease(12.4, 13.4, t)),
            t,
            seed: i * 1.4,
            arms: .8 * _ease(.3, .9, math.sin(t * 1.4 + i * 1.8)),
            jump:
                .12 * math.sin(t * 5 + i).abs() * _ease(0, .8, math.sin(t + i)),
          );
        }().copyWith(size: _childSize),
      _lightSitting(t, who, 5.2, -2.4, 1.9),
    ],
  ),
);

final FilmShot _lightPlan = _lightShot(
  _lightInn,
  22,
  const Shot(1.3, -3.3, .12, .02, 4.6, y: 2.6),
  const Shot(.1, -1.0, -.3, .42, 4.9, y: 1.4),
  const [
    On('light_nightview', 1.3, -3.4),
    On('light_table', 0, -1.0),
    On('light_chart', .05, -.95, y: .98, k: 1.2),
    On('light_mugs', 0, -1.0, y: .98),
  ],
  const [
    ('', 'That night the beam went round over the sea.'),
    ('b', 'Tomorrow we go over there.'),
    ('a', 'And we stay until we know.'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-5.4, .8),
        const Offset(-1.85, -1.1),
        1,
        5,
        t,
        then: 1.4,
        talk: who == 'a',
      ).copyWith(nod: .22 * _ease(6, 8, t)),
      // One finger on the island.
      _walks(
        b,
        const Offset(5.6, .9),
        const Offset(1.85, -1.0),
        1,
        5,
        t,
        then: -1.5,
        talk: who == 'b',
      ).copyWith(
        nod: .24 * _ease(6, 8, t),
        reach: .75 * _ease(7, 8, t),
        leftArm: 0,
      ),
    ],
    bodies: [_lightPane(1.3, -3.18, t)],
  ),
);

// Fresh Bread.

final FilmShot _lightDoor = _lightShot(
  _lightDay,
  26,
  const Shot(1.6, -5, .42, -.02, 19, y: 5.2),
  const Shot(3.2, -2.0, -.35, .07, 5.0, y: 1.7),
  const [
    On('light_tower', 2.0, -5.2),
    On('light_rock', -5.6, -3.0),
    On('light_basket', 3.6, -2.6, k: 1.4),
  ],
  const [
    ('', 'The lighthouse stood alone on its rocks.'),
    ('a', 'The door is not even locked.'),
    ('b', 'Look. Fresh bread by the step.'),
    ('a', 'Still soft. Somebody was here today.'),
  ],
  (t, a, b, who) {
    final (smells, loaf) = _holdsUp(
      _walks(
        b,
        const Offset(-9.4, 1.2),
        const Offset(4.7, -2.0),
        2.4,
        12.6,
        t,
        then: -1.7,
        talk: who == 'b',
      ),
      (at, _) => _lightLoaf(at),
      take: _ease(14.6, 16, t),
      from: const V3(3.7, .74, -2.6),
    );
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-6.4, -.2),
          const Offset(1.9, -2.6),
          1,
          7.4,
          t,
          then: turnToward(_pi, 1.4, _ease(13, 14, t)),
          talk: who == 'a',
        ).copyWith(
          reach: 1.0 * _ease(7.6, 8.4, t) * (1 - _ease(12, 13, t)),
          leftArm: 0,
        ),
        smells,
      ],
      bodies: [loaf],
    );
  },
);

final FilmShot _lightPrints = _lightShot(
  _lightStairs,
  27,
  const Shot(1.6, -1.0, .3, .62, 5.4, y: .2),
  const Shot(-3.2, -2.4, .4, .02, 8, y: 2.6),
  const [On('light_stairs', -3.4, -2.6), On('light_prints', 3.4, -1.1)],
  const [
    ('b', 'Wet footprints. Going up the stairs.'),
    ('a', 'They are still wet.'),
    ('b', 'Somebody climbs up here often.'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(7.4, -2.5),
        const Offset(-.4, -2.4),
        0,
        11,
        t,
        then: -1.4,
        talk: who == 'a',
      ).copyWith(
        nod: .3 - .5 * _ease(12, 14, t),
        bend: .35 * _pulse(11.5, 16, t),
      ),
      _walks(
        b,
        const Offset(7.4, .5),
        const Offset(-1.0, .2),
        0,
        11,
        t,
        then: -2.2,
        talk: who == 'b',
      ).copyWith(nod: .3 - .5 * _ease(16, 18, t)),
    ],
  ),
);

final FilmShot _lightHook = _lightShot(
  _lightStairs,
  24,
  const Shot(-.2, -1.2, -.5, .12, 8.8, y: 1.9),
  const Shot(2.8, -3.3, .1, .02, 4.2, y: 2.3),
  _lightSwitchSide,
  const [
    ('a', 'Here is the switch.'),
    ('b', 'And a fishing hook hanging beside it.'),
    ('a', 'No electricity, the mayor said.'),
    ('b', 'Then why is that little lamp green?'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-3.4, .4),
        const Offset(.95, -2.5),
        0,
        3.6,
        t,
        then: 1.5,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(6.8, 1.8),
        const Offset(5.0, -2.5),
        1,
        5.4,
        t,
        then: -1.4,
        talk: who == 'b',
      ).copyWith(
        reach: 1.0 * _ease(8, 9, t) * (1 - _ease(12, 13, t)),
        leftArm: 0,
      ),
    ],
    bodies: [_lightSwitch(2.4, 1)],
  ),
);

// A Name for Every Night.

final FilmShot _lightTimetable = _lightShot(
  _lightStairs,
  26,
  const Shot(0, -3.3, -.12, .02, 4.6, y: 2.4),
  const Shot(-.2, -1.5, .5, .12, 9, y: 1.9),
  const [On('light_board', 0, -3.35), On('light_lampshelf', -5.4, -3.2)],
  const [
    ('b', 'A timetable. A name for every night.'),
    ('a', 'Monday, the baker. Tuesday, the fisher.'),
    ('b', 'It is the same list as in the bakery.'),
    ('', 'So that list was never about bread.'),
  ],
  (t, a, b, who) {
    final (reads, lamp) = _inHands(
      _stands(
        b,
        -2.35,
        -2.2,
        turnToward(1.7, 1.2, _ease(12, 14, t)),
        t,
        talk: who == 'b',
        seed: 2,
      ),
      'lantern',
      side: 1,
      drop: .4,
      k: .8,
    );
    return _cut(
      actors: [
        _roams(
          a,
          const [
            (0, Offset(2.4, -2.1)),
            (15, Offset(2.4, -2.1)),
            (18, Offset(3.5, .1)),
            (19, Offset(3.5, .1)),
          ],
          t,
          then: -2.0,
          talk: who == 'a',
        ),
        reads,
      ],
      bodies: [_lightNights(0), lamp],
    );
  },
);

final FilmShot _lightUpTop = _lightShot(
  _lightTop,
  24,
  const Shot(0, -1.3, .55, -.02, 11, y: 3.0),
  const Shot(-1.2, -.7, -.3, .04, 5, y: 2),
  _lightGlass,
  const [
    ('a', 'Look how clean the glass is.'),
    ('b', 'Somebody polishes it every single day.'),
    ('a', 'Who loves an empty lighthouse this much?'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-6.4, 2.4),
        const Offset(-2.3, -.4),
        0,
        5,
        t,
        then: turnToward(1.9, .5, _ease(14, 15.5, t)),
        talk: who == 'a',
      ).copyWith(
        reach: 1.0 * _ease(5.4, 6.4, t) * (1 - _ease(12, 13, t)),
        leftArm: 0,
      ),
      _walks(
        b,
        const Offset(6.4, 1.6),
        const Offset(2.2, .3),
        2,
        7,
        t,
        then: -1.6,
        talk: who == 'b',
      ),
    ],
  ),
);

// Midnight.

/// The two behind the crates, looking at the door.
List<Actor> _lightWaiting(AvatarConfig a, AvatarConfig b, double t, String w) =>
    [
      _stands(
        a,
        -1.9,
        -.7,
        1.6,
        t,
        talk: w == 'a',
        roll: .08 * math.sin(t * .7),
        turn: -.9 * _ease(8, 9, t),
      ),
      _stands(
        b,
        -3.3,
        -1.2,
        1.5,
        t,
        talk: w == 'b',
        seed: 2,
        turn: .8 * _ease(7, 8, t),
      ),
    ];

final FilmShot _lightWait = _lightShot(
  _lightWatch,
  22,
  const Shot(-2.1, -1.4, .6, .04, 4.4, y: 2),
  const Shot(.3, -1.4, -.3, .13, 9.2, y: 1.9),
  _lightDoorSide,
  const [
    ('', 'That night they put out their torch and waited.'),
    ('b', 'If it is a ghost, you talk to it.'),
    ('a', 'Deal.'),
  ],
  (t, a, b, who) => _cut(actors: _lightWaiting(a, b, t, who)),
  gloom: .5,
  shade: (t) => .3 * _ease(3.6, 4, t) * (1 - _ease(6, 9, t)),
);

final FilmShot _lightBakerComes = _lightShot(
  _lightWatch,
  26,
  const Shot(2.4, -3.3, .3, .04, 6.6, y: 2),
  const Shot(1.4, -1.0, -.5, .06, 5.0, y: 2),
  _lightDoorSide,
  const [
    ('', 'At midnight the door creaked open.'),
    ('a', 'The baker.'),
    ('The baker', 'Oh. You two should be in bed.'),
    ('b', 'And you close before sunset.'),
  ],
  (t, a, b, who) {
    final (baker, bread) = _inHands(
      _walks(
        _lightBaker,
        const Offset(2.4, -4.5),
        const Offset(2.6, -1.3),
        2.6,
        7,
        t,
        then: -1.0,
        talk: who == 'The baker',
      ).copyWith(jump: .16 * _pulse(8.0, 8.6, t)),
      'light_basket',
      drop: .3,
      k: 1.1,
    );
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-1.9, -.7),
          const Offset(0, .7),
          7.4,
          9.4,
          t,
          then: 2.2,
          talk: who == 'a',
        ),
        _roams(
          b,
          const [
            (0, Offset(-3.3, -1.2)),
            (9, Offset(-3.3, -1.2)),
            (11, Offset(-2.6, .2)),
            (12.5, Offset(-1.45, .3)),
          ],
          t,
          then: 2.0,
          talk: who == 'b',
        ).copyWith(facing: t < 9 ? turnToward(1.5, .47, _ease(8, 9, t)) : null),
        if (t > 2.6) baker,
      ],
      bodies: [if (t > 4) bread],
    );
  },
  gloom: .35,
);

final FilmShot _lightFisherComes = _lightShot(
  _lightNight,
  23,
  const Shot(-4.8, -.7, .45, .06, 6.4, y: 1.8),
  const Shot(.6, -2, -.3, .02, 13, y: 4.2),
  const [
    On('light_tower', 3.6, -5.6),
    On('rowboat', -7.4, -1.4, r: .3),
    On('light_rock', 7.4, -2.6),
  ],
  const [
    ('', 'The next night, it was somebody else.'),
    ('b', 'The man who never comes near it.'),
    ('The fisher', 'Never. Only on Tuesdays.'),
  ],
  (t, a, b, who) {
    final (fisher, lamp) = _inHands(
      _walks(
        _lightFisher,
        const Offset(-5.2, -.7),
        const Offset(.2, -.5),
        1.5,
        10,
        t,
        then: 1.2,
        talk: who == 'The fisher',
      ),
      'lantern',
      side: -1,
      drop: .4,
      k: .9,
    );
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(5.4, -2.4),
          const Offset(2.6, -.8),
          8,
          11,
          t,
          then: -1.5,
          talk: who == 'a',
        ),
        _walks(
          b,
          const Offset(6.8, -.6),
          const Offset(2.9, .7),
          8,
          11,
          t,
          then: -1.8,
          talk: who == 'b',
        ),
        fisher,
      ],
      bodies: [lamp, _lightBeam(3.6, 7.85, -5.6, t)],
    );
  },
);

final FilmShot _lightTeacherComes = _lightShot(
  _lightWatch,
  23,
  const Shot(.7, -.95, .22, .5, 3.6, y: 1.25),
  const Shot(-.1, -1.2, -.4, .08, 7.4, y: 1.9),
  _lightTableSide,
  const [
    ('', 'Then the teacher, with a flask of tea.'),
    ('a', 'No light, you told us.'),
    ('The teacher', 'I told you to go home, too.'),
  ],
  (t, a, b, who) {
    final pours = _pulse(1, 7.5, t);
    final (teacher, flask) = _holdsUp(
      _stands(
        _lightTeacher,
        2.0,
        -1.0,
        -1.5,
        t,
        talk: who == 'The teacher',
        nod: .16 * pours,
      ),
      (at, _) => _lightFlask(at, 1.3 * pours),
      out: .1,
    );
    return _cut(
      actors: [
        _sits(a, -2.1, -.9, 1.5, t, talk: who == 'a', y: .74),
        _sits(b, -.5, -2.5, .3, t, talk: who == 'b', y: .74, seed: 2),
        teacher,
      ],
      bodies: [
        flask,
        _steam(.6, 1.3, -.68, t),
        _steam(.95, 1.3, -1.2, t + 1),
        _steam(-.9, 1.3, -.7, t + 2),
      ],
    );
  },
  gloom: .25,
);

// Taking Turns.

final FilmShot _lightEveryNight = _lightShot(
  _lightWatch,
  26,
  const Shot(-2.4, -2.6, .3, .04, 5.2, y: 2.1),
  const Shot(-.4, -.9, -.3, .16, 9.4, y: 1.8),
  const [
    On('light_doorway', -2.6, -3.4),
    On('light_oilskins', 1.0, -3.35),
    On('light_lampshelf', 4.6, -3.2),
  ],
  const [
    ('The mayor', 'Very well. We take turns.'),
    ('b', 'The whole town?'),
    ('The mayor', 'Every last one of us.'),
    ('', 'Not one of them was a ghost.'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _stands(a, -5.0, .4, 1.8, t, talk: who == 'a'),
      _stands(
        b,
        -5.6,
        -1.0,
        1.7,
        t,
        talk: who == 'b',
        seed: 2,
        turn: .5 * _pulse(6, 12, t),
      ),
      _walks(
        _lightMayor,
        const Offset(-2.6, -4.5),
        const Offset(-1.7, -.6),
        0,
        3.6,
        t,
        then: -1.4,
        talk: who == 'The mayor',
      ),
      _lightOne(_lightBaker, 'The baker', who, .6, -1.9, -1.0, t),
      _lightOne(_lightFisher, 'The fisher', who, 2.4, -1.4, -1.2, t),
      _lightOne(_lightTeacher, 'The teacher', who, 4.2, -2.0, -1.2, t),
      for (final (i, (who, x, z)) in const [
        (1, 1.2, .7),
        (4, 3.3, .6),
        (8, 5.0, -.4),
      ].indexed)
        _walks(
          _passer(who),
          Offset(7.6, const [1.2, 3.4, 5.6][i]),
          Offset(x, z),
          6.6 + i * 1.8,
          10.6 + i * 1.3,
          t,
          then: -1.5,
        ),
    ],
  ),
  gloom: .2,
);

final FilmShot _lightWhy = _lightShot(
  _lightWatch,
  26,
  const Shot(.2, -1.2, .4, .16, 9, y: 1.8),
  const Shot(1.5, -1.1, -.6, .04, 4, y: 2.1),
  const [
    ..._lightTableSide,
    On('light_stove', -5.4, -2.9),
    On('lantern', -.1, -1.0, y: .98, k: .8),
  ],
  const [
    ('a', 'Why tell us there is no light?'),
    ('The baker', 'So that nobody comes asking.'),
    ('b', 'Who is it for?'),
    ('The baker', 'For a little girl. Sit down and listen.'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _sits(a, -2.1, -.9, 1.5, t, talk: who == 'a'),
      _sits(b, -.5, -2.5, .5, t, talk: who == 'b', seed: 2),
      _walks(
        _lightBaker,
        const Offset(5.6, .6),
        const Offset(1.95, -1.0),
        1.5,
        6,
        t,
        then: -1.3,
        talk: who == 'The baker',
      ),
      _lightOne(_lightFisher, 'The fisher', who, -3.8, -2.4, .9, t),
      _lightOne(_lightTeacher, 'The teacher', who, 2.4, -2.8, -.6, t),
      _lightOne(_lightMayor, 'The mayor', who, 4.4, -2.4, -.8, t),
    ],
  ),
  gloom: .2,
);

// The Storm.

final FilmShot _lightGoodbye = _lightShot(
  _lightDusk,
  26,
  const Shot(0, .3, .32, .02, 4.4, y: 1.6),
  const Shot(1.6, -2.8, -.35, .12, 12.5, y: 2.6),
  _lightPromise,
  const [
    ('', 'Twenty years ago, a man took his boat out.'),
    ('Nora', 'Will you come back tonight?'),
    ('Father', 'Watch for the lighthouse. I will follow it home.'),
    ('', 'His daughter Nora watched him go.'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _roams(
        _lightFather,
        const [
          (0, Offset(-.6, .4)),
          (18, Offset(-.6, .4)),
          (23.5, Offset(1.9, -4.0)),
          (24.5, Offset(1.9, -4.0)),
        ],
        t,
        then: 2.4,
        talk: who == 'Father',
      ).copyWith(
        facing: t < 18
            ? turnToward(
                1.35,
                headingOf(const Offset(-.6, .4), const Offset(1.9, -4)),
                _ease(17, 18, t),
              )
            : null,
        bend: .22 * (1 - _ease(15.5, 16.6, t)),
        nod: .2 * (1 - _ease(15.5, 16.6, t)),
      ),
      _stands(
        _lightGirl,
        .85,
        .5,
        turnToward(-1.35, 2.9, _ease(18.4, 20, t)),
        t,
        talk: who == 'Nora',
        nod: -.2 * (1 - _ease(18, 20, t)),
        arms: .9 * _ease(20.4, 21, t),
        right: .2,
      ).copyWith(size: _childSize),
    ],
    bodies: [
      _prop(
        On(
          'light_boat',
          3.6,
          -6.4,
          y: .06 * math.sin(t * 1.4),
          k: 1.4,
          r: .04 * math.sin(t * .9),
        ),
      ),
    ],
  ),
);

/// Nora, small, with her lantern, at ([x], [z]).
Actor _lightSmall(
  double t,
  String who,
  List<Body> into,
  double x,
  double z,
  double face,
) {
  final (girl, lamp) = _inHands(
    _stands(
      _lightGirl,
      x,
      z,
      face,
      t,
      talk: who == 'Nora',
    ).copyWith(size: _childSize),
    'lantern',
    side: 1,
    drop: .4,
    k: .8,
  );
  into.add(lamp);
  return girl;
}

final FilmShot _lightTheStorm = _lightShot(
  _lightStorm,
  27,
  const Shot(-1, -7, .5, .12, 15, y: 3),
  const Shot(2.0, -9, -.2, .05, 8.6, y: 2.2),
  const [On('searocks', -9.5, -9, k: 1.4)],
  const [
    ('', 'That night the storm came in fast.'),
    ('', 'The waves stood higher than the quay.'),
    ('', 'The boats searched until morning.'),
    ('', 'Her father was never found.'),
  ],
  (t, a, b, who) {
    double up(double s) => .5 * math.sin(t * 1.7 + s);
    return _cut(
      actors: [
        if (t < 13.4)
          _stands(
            _lightFather,
            -.05,
            -6.5,
            .4,
            t,
            y: .95 + up(0),
            reach: .5,
            wrap: .3,
          ),
      ],
      bodies: [
        _sea(t, .85, z0: -26, z1: 3, tone: 0x2C4862),
        if (t < 13.4)
          _prop(
            On(
              'light_boat',
              -.5,
              -6.5,
              y: -.1 + up(0),
              r: .22 * math.sin(t * 1.1),
              k: 1.5,
            ),
          ),
        // The others, looking for him.
        for (final (i, (x, z)) in const [
          (-3.8, -13.0),
          (3.0, -8.0),
          (9.0, -14.0),
        ].indexed)
          if (t > 13.4)
            _prop(
              On(
                'light_boat',
                x + (i.isEven ? .16 : -.2) * (t - 13),
                z,
                y: -.1 + up(i * 2.0),
                r: (i.isEven ? 0 : _pi) + .2 * math.sin(t * 1.1 + i),
                k: 1.2,
              ),
            ),
      ],
    );
  },
  rain: true,
  // One wave too many, and he is not there any more.
  shade: (t) => (_pulse(12.4, 14.4, t) * 1.4).clamp(0, 1),
  flash: (t) => _bolted(t, 6.4) + _bolted(t, 11.6) + .7 * _bolted(t, 19),
);

final FilmShot _lightVigil = _lightShot(
  _lightNight,
  26,
  const Shot(-.6, -1.5, -.45, .1, 11, y: 2.4),
  const Shot(.1, .3, .16, .02, 3.6, y: 1.35),
  const [
    On('light_quayedge', 0, 1.5),
    On('light_house2', -5.4, -6.0),
    On('light_house1', 4.6, -6.0),
  ],
  const [
    ('', 'Every night after that, Nora waited at the harbour.'),
    ('Nora', 'He said he would follow the light.'),
    ('', 'Nobody could bear to tell her the truth.'),
    ('', 'So somebody climbed the stairs and lit the lamp.'),
  ],
  (t, a, b, who) {
    final bodies = <Body>[];
    final girl = _lightSmall(t, who, bodies, 0, .3, .1);
    return _cut(
      actors: [
        girl.copyWith(nod: .12 - .24 * _ease(19, 20.5, t)),
        ..._whisperers(-3.8, -3.2, t, who: 2, look: _ease(10, 13, t)),
        _lightFolk(6, 3.6, -3.4, -.5, t),
      ],
      bodies: bodies,
    );
  },
  // The light goes over her, again and again.
  flash: (t) => t < 19.6
      ? 0
      : .34 * math.pow(math.max(0, math.cos((t - 20.4) * 1.6)), 3).toDouble(),
);

// Why It Burns.

final FilmShot _lightTelling = _lightShot(
  _lightTopNight,
  25,
  const Shot(0, -1.4, -.45, .1, 10, y: 2.4),
  const Shot(-4.0, -1.9, .4, .04, 4.4, y: 2.1),
  _lightGlass,
  const [
    ('The baker', 'She saw it shine, and at last she slept.'),
    ('The teacher', 'So the next night we lit it again.'),
    ('b', 'And then every night?'),
    ('The fisher', 'How do you choose the night to stop?'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _stands(a, 2.6, .1, -1.6, t, talk: who == 'a'),
      _stands(b, 2.8, 1.6, -1.8, t, talk: who == 'b', seed: 2),
      _stands(_lightBaker, .4, 1.6, 2.0, t, talk: who == 'The baker', turn: 0),
      _walks(
        _lightTeacher,
        const Offset(5.6, -2.4),
        const Offset(2.4, -2.5),
        3,
        6,
        t,
        then: -.4,
        talk: who == 'The teacher',
      ),
      // At the glass, until it is his turn.
      _stands(
        _lightFisher,
        -4.2,
        -2.1,
        turnToward(_pi + .6, 1.0, _ease(16.4, 18, t)),
        t,
        talk: who == 'The fisher',
        seed: 3,
      ),
    ],
  ),
);

final FilmShot _lightYears = _lightShot(
  _lightNight,
  25,
  const Shot(1.0, -2.8, -.95, .05, 5, y: 1.7),
  const Shot(4.6, -8, .12, .05, 16, y: 4.2),
  const [On('light_bench', 1.0, -2.8, r: .7), On('light_nets', -4.6, -3.0)],
  const [
    ('', 'The years went by, and the girl grew up.'),
    ('', 'The list in the bakery got new names.'),
    ('', 'Nobody wanted to be the one who switched it off.'),
  ],
  (t, a, b, who) {
    final age = t < 8.5
        ? 0
        : t < 16.5
        ? 1
        : 2;
    return _cut(
      actors: [
        _sits(
          [_lightGirl, _lightNora.copyWith(shirt: 8), _lightNora][age],
          1.0,
          -2.8,
          _pi + .7,
          t,
          seed: 5,
          turn: .5 * _pulse(3, 7, t) - .5 * _pulse(10.6, 15, t),
        ).copyWith(size: const [_childSize, .82, 1.0][age]),
        // Always somebody who happens to come by.
        if (age == 0)
          _walks(
            _lightBaker,
            const Offset(9, -.8),
            const Offset(3.5, -2.2),
            0,
            6,
            t,
            then: -1.6,
          ),
        if (age == 1)
          _walks(
            _lightTeacher,
            const Offset(9, -.6),
            const Offset(-3.4, -.4),
            8.6,
            16.4,
            t,
          ),
        if (age == 2)
          _walks(
            _lightFisher,
            const Offset(-6.6, -.4),
            const Offset(-2.2, -.6),
            16.6,
            20,
            t,
            then: 2.6,
          ),
      ],
      bodies: [_lightFar(t)],
    );
  },
  shade: (t) => _pulse(7.7, 9.3, t) + _pulse(15.7, 17.3, t),
);

final FilmShot _lightMorning = _lightShot(
  _lightDay,
  23,
  const Shot(-4.4, -.8, -.5, .05, 5.6, y: 2),
  const Shot(4.4, -1.8, .15, .1, 9, y: 1.8),
  _lightQuay,
  const [
    ('b', 'That little girl is grown now.'),
    ('a', 'The one on the bench, every evening.'),
    ('b', 'We should go and see her.'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-4.3, .2),
        const Offset(4.0, -.4),
        5,
        14,
        t,
        then: 2.4,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(-5.0, -1.2),
        const Offset(2.5, -1.0),
        5,
        14,
        t,
        then: 1.9,
        talk: who == 'b',
      ),
      _lightFolk(7, -9.0, -.6, .8, t),
      _walks(_kid(3), const Offset(14, 1.6), const Offset(-12, 2.2), 6, 18, t),
      _walks(
        _passer(5),
        const Offset(9, -3.6),
        const Offset(16, -1.6),
        0,
        9,
        t,
      ),
    ],
    bodies: [_lightOutside(-6, -3.2)],
  ),
);

// Nora.

final FilmShot _lightVisitNora = _lightShot(
  _lightHome,
  27,
  const Shot(1.6, -1.6, .42, .1, 9, y: 1.8),
  const Shot(-.9, -.6, .6, .04, 4.4, y: 2.1),
  const [
    On('light_settee', 3.0, -1.9),
    On('light_photo', 3.0, -3.35, y: .3),
    On('light_dayview', -3.6, -3.4),
  ],
  const [
    ('Nora', 'You want to talk about the light.'),
    ('a', 'They have kept it on for you.'),
    ('Nora', 'I know.'),
    ('b', 'You know?'),
  ],
  (t, a, b, who) {
    final (nora, cup) = _inHands(
      _walks(
        _lightNora,
        const Offset(-6.4, .8),
        const Offset(-.9, -.6),
        0,
        5,
        t,
        then: 1.5,
        talk: who == 'Nora',
      ),
      'teacup',
      drop: .1,
      k: 1.4,
    );
    return _cut(
      actors: [
        _sits(a, 2.1, -1.85, -.4, t, talk: who == 'a', turn: -.3),
        _sits(b, 3.8, -1.85, -.4, t, talk: who == 'b', turn: -.35, seed: 2),
        nora,
      ],
      bodies: [cup],
    );
  },
);

final FilmShot _lightKnew = _lightShot(
  _lightHomeEve,
  26,
  const Shot(1.4, -2.2, 1.1, .03, 4.4, y: 2.1),
  const Shot(-.4, -1, 0, .1, 8.4, y: 1.8),
  const [On('light_eveview', 2.6, -3.4)],
  const [
    ('Nora', 'I always knew. The baker has wet boots.'),
    ('Nora', 'I never asked. If I asked, it might stop.'),
    ('a', 'Do you still want it on?'),
    ('Nora', 'Come with me tonight.'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _stands(a, -1.7, .3, 2.0, t, talk: who == 'a'),
      _stands(b, -3.1, -.6, 1.8, t, talk: who == 'b', seed: 2),
      _roams(
        _lightNora,
        const [
          (0, Offset(1.2, -2.2)),
          (15.5, Offset(1.2, -2.2)),
          (17.5, Offset(.7, -.6)),
          (18.5, Offset(.7, -.6)),
        ],
        t,
        then: -1.2,
        talk: who == 'Nora',
      ).copyWith(
        facing: t < 15.5 ? turnToward(2.4, -.3, _ease(14, 15.4, t)) : null,
      ),
    ],
  ),
);

final FilmShot _lightWalkThere = _lightShot(
  _lightNight,
  24,
  const Shot(-4.6, .2, -.5, .05, 6, y: 2),
  const Shot(1.4, -4, .25, -.04, 18, y: 5.4),
  const [
    On('light_tower', 3.0, -6.0, k: 1.1),
    On('light_rock', -5.0, -3.4),
    On('light_basket', 5.0, -3.0, k: 1.3),
  ],
  const [
    ('', 'That night Nora went to the lighthouse.'),
    ('', 'It was the first time in twenty years.'),
    ('Nora', 'It is bigger than I remember.'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _walks(
        _lightNora,
        const Offset(-4.8, .1),
        const Offset(2.4, -2.4),
        2,
        14,
        t,
        then: 2.9,
        talk: who == 'Nora',
      ).copyWith(nod: -.3 * _ease(14.4, 15.6, t)),
      _walks(
        a,
        const Offset(-7.0, 1.2),
        const Offset(.1, -.6),
        2,
        14,
        t,
        then: 2.3,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(-7.2, -.4),
        const Offset(-.6, -2.0),
        2,
        14,
        t,
        then: 2.1,
        talk: who == 'b',
      ),
    ],
    bodies: [_lightBeam(3.0, 8.65, -6.0, t)],
  ),
);

// The Last Night.

final FilmShot _lightThanks = _lightShot(
  _lightTopNight,
  26,
  const Shot(0, -1.4, .5, .1, 10.4, y: 2.4),
  const Shot(-2.5, -.2, -.3, .03, 3.9, y: 2.15),
  _lightGlass,
  const [
    ('Nora', 'Twenty years of bread, and boots, and tea.'),
    ('Nora', 'All that, so a child could sleep.'),
    ('b', 'Are you sure?'),
    ('Nora', 'He is not coming. I can say it now.'),
  ],
  (t, a, b, who) => _cut(
    actors: [
      _stands(a, 2.5, .2, -1.6, t, talk: who == 'a'),
      _stands(b, 2.6, 1.7, -1.8, t, talk: who == 'b', seed: 2),
      // Once along the glass, and back to the lamp.
      _roams(
        _lightNora,
        const [
          (0, Offset(-4.6, -2.4)),
          (6.6, Offset(-4.6, -2.4)),
          (9, Offset(-2.5, -.2)),
          (10, Offset(-2.5, -.2)),
        ],
        t,
        then: .5,
        talk: who == 'Nora',
      ).copyWith(
        facing: t < 6.6 ? turnToward(3.6, .76, _ease(5, 6.5, t)) : null,
      ),
    ],
  ),
);

final FilmShot _lightOff = _lightShot(
  _lightWatch,
  25,
  const Shot(2.4, -3.3, .16, .02, 4.0, y: 2.3),
  const Shot(.6, -1.8, -.4, .1, 8, y: 1.9),
  _lightSwitchSide,
  const [
    ('', 'She put her own hand on the switch.'),
    ('Nora', 'Goodnight, Dad.'),
    ('', 'For a moment the whole harbour was dark.'),
  ],
  (t, a, b, who) {
    final on = 1 - _ease(12.4, 13.2, t);
    final hold = _ease(2, 4, t) * (1 - _ease(15, 16.5, t));
    return _cut(
      actors: [
        _stands(a, -1.5, .3, 2.2, t, talk: who == 'a'),
        _stands(b, -2.4, -.9, 2.0, t, talk: who == 'b', seed: 2),
        _stands(
          _lightNora,
          1.35,
          -2.7,
          2.0,
          t,
          talk: who == 'Nora',
          nod: .2 * _ease(13, 15, t),
        ).copyWith(
          handLeft: V3(0, 1.05 + 1.5 * (.34 + .62 * on), .92),
          grip: hold,
          busy: hold,
        ),
      ],
      bodies: [_lightSwitch(2.4, on)],
    );
  },
  shade: (t) => .5 * _ease(13, 14.4, t),
);

// The Stars.

/// The dark harbour, seen from the water.
const _lightDarkTown = [
  On('light_quayedge', 0, 1.5),
  On('light_darkhouse2', -5.4, -6.0),
  On('light_darkhouse1', 4.8, -6.0),
];

/// The three at the edge of the quay, looking out over us.
List<Actor> _lightFacing(
  AvatarConfig a,
  AvatarConfig b,
  double t,
  String who, {
  double up = 0,
}) => [
  _stands(_lightNora, -2.4, .2, .15, t, talk: who == 'Nora', nod: up),
  _stands(a, -.7, .2, 0, t, talk: who == 'a', nod: up),
  _stands(b, .8, .2, -.05, t, talk: who == 'b', nod: up, seed: 2),
];

/// The same three from behind.
List<Actor> _lightLooking(
  AvatarConfig a,
  AvatarConfig b,
  double t,
  String who, {
  double turn = 0,
}) => [
  _stands(_lightNora, 2.4, -2.6, 2.4, t, talk: who == 'Nora', nod: -.06),
  _stands(a, .7, -2.0, 2.5, t, talk: who == 'a', turn: -.6 * turn),
  _stands(b, -.8, -1.9, 2.5, t, talk: who == 'b', turn: -.6 * turn, seed: 2),
];

final FilmShot _lightDark = _lightShot(
  _lightStars,
  26,
  const Shot(-.6, 0, .4, .04, 6, y: 1.9),
  const Shot(-.6, -2, -.1, -.14, 12.5, y: 4.9),
  _lightDarkTown,
  const [
    ('b', 'It is so dark.'),
    ('a', 'Look up.'),
    ('Nora', 'I forgot there were so many stars.'),
  ],
  (t, a, b, who) =>
      _cut(actors: _lightFacing(a, b, t, who, up: -.34 * _ease(10, 11.6, t))),
);

/// The boat that comes in, [k] of the way from far out.
Body _lightComing(double t, double k) => _prop(
  On(
    'light_boat',
    15 - 10 * k,
    -26 + 18 * k,
    y: .1 * math.sin(t * 1.5),
    r: -.5,
    k: 1.6,
  ),
);

final FilmShot _lightFarLight = _lightShot(
  _lightStars,
  27,
  const Shot(1.8, -2.6, -.45, .06, 5.6, y: 2.2),
  const Shot(3.8, -10, -.12, .05, 15, y: 2.7),
  _lightDarkQuay,
  const [
    ('', 'Then, far out on the water, a small light.'),
    ('b', 'Is that a boat?'),
    ('Nora', 'A fishing boat.'),
    ('a', 'At this hour?'),
  ],
  (t, a, b, who) => _cut(
    actors: _lightLooking(a, b, t, who, turn: _ease(16, 18, t)),
    bodies: [if (t > 2) _lightComing(t, -1 + .9 * _ease(2, 27, t))],
  ),
);

final FilmShot _lightCloser = _lightShot(
  _lightStars,
  28,
  const Shot(-.4, 0, -.45, .08, 9, y: 1.9),
  const Shot(-2.0, .2, .2, .02, 3.8, y: 2.1),
  _lightDarkTown,
  const [
    ('', 'The light came slowly closer.'),
    ('', 'Nobody could make out who was aboard.'),
    ('', 'Nora smiled, with tears on her face.'),
    ('a', 'Shall we wait with you?'),
  ],
  (t, a, b, who) => _cut(
    actors: _lightFacing(a, b, t, who),
    bodies: [_lightShimmer(t, _ease(0, 28, t))],
  ),
);

final FilmShot _lightLast = _lightShot(
  _lightStars,
  28,
  const Shot(2.6, -4, .42, .06, 7.6, y: 2),
  const Shot(3, -9, -.12, -.03, 23, y: 5.6),
  _lightDarkQuay,
  const [
    ('', 'Sometimes we keep a light burning,'),
    ('', 'because we are afraid of the darkness.'),
    ('', 'Sometimes we finally turn it off,'),
    ('', 'because we are ready to see the stars.'),
  ],
  (t, a, b, who) => _cut(
    actors: _lightLooking(a, b, t, who),
    bodies: [_lightComing(t, .72 + .28 * _ease(0, 28, t))],
  ),
);

// --- the film ------------------------------------------------------------------

final _lightFilm = Film(
  'light',
  'The Lighthouse at the End of the World',
  'Mystery',
  'An empty lighthouse comes on every night, and a whole harbour says there '
      'is no light. A quiet mystery about who keeps it burning, and why.',
  const Color(0xFF2F4A7A),
  [
    _lightArrive,
    _lightFirstNight,
    _lightBakery,
    _lightList,
    _lightAskFisher,
    _lightAskMayor,
    _lightAskTeacher,
    _lightPlan,
    _lightDoor,
    _lightPrints,
    _lightHook,
    _lightTimetable,
    _lightUpTop,
    _lightWait,
    _lightBakerComes,
    _lightFisherComes,
    _lightTeacherComes,
    _lightEveryNight,
    _lightWhy,
    _lightGoodbye,
    _lightTheStorm,
    _lightVigil,
    _lightTelling,
    _lightYears,
    _lightMorning,
    _lightVisitNora,
    _lightKnew,
    _lightWalkThere,
    _lightThanks,
    _lightOff,
    _lightDark,
    _lightFarLight,
    _lightCloser,
    _lightLast,
    _credits('The Lighthouse at the End of the World', const [
      'The baker, the fisher, the teacher and the mayor',
      'and Nora, who always knew',
    ]),
  ],
  parts: [
    (_lightArrive, 'The Harbour'),
    (_lightBakery, 'There Is No Light'),
    (_lightAskFisher, 'One Answer'),
    (_lightDoor, 'Fresh Bread'),
    (_lightTimetable, 'A Name for Every Night'),
    (_lightWait, 'Midnight'),
    (_lightEveryNight, 'Taking Turns'),
    (_lightGoodbye, 'The Storm'),
    (_lightTelling, 'Why It Burns'),
    (_lightVisitNora, 'Nora'),
    (_lightThanks, 'The Last Night'),
    (_lightDark, 'The Stars'),
  ],
);

// --- the faces -----------------------------------------------------------------

const _lightFaces = <String>[
  'calm think calm think',
  'shock/think think/worry think doubt',
  'glad/calm calm/calm/blank doubt calm/doubt/worry',
  'think calm/doubt think',
  'think calm/calm/blank calm/calm/worry doubt/sly',
  'calm/calm/angry doubt calm/calm/angry think',
  'calm/calm/soft doubt calm/calm/worry think',
  'calm brave hope/brave',
  'calm doubt think think/shock',
  'shock/think think think',
  'think doubt sly think/worry',
  'shock think shock think',
  'dream think think',
  'calm worry/sly sly',
  'worry/scared shock shock/shock/worry sly/doubt',
  'calm doubt/sly calm/calm/sly',
  'calm sly calm/calm/sly',
  'think/calm/calm shock think/think/soft soft',
  'doubt think/think/worry think soft/soft/soft',
  'calm calm/calm/hope calm/calm/soft calm/calm/hope',
  'worry worry sad sad',
  'sad hope/hope/hope sad soft',
  'soft/soft/soft moved/moved/soft think sad/sad/sad',
  'calm calm sad',
  'think think hope',
  'think/think/calm worry/hope/calm calm/calm/soft shock/shock/soft',
  'think/think/soft think/think/sad think/think/soft hope/hope/hope',
  'calm calm calm/calm/dream',
  'soft/soft/moved soft/soft/soft worry moved/moved/brave',
  'soft moved/moved/cry moved',
  'calm dream moved/moved/dream',
  'hope shock shock/shock/hope shock',
  'hope think moved/moved/moved soft',
  'soft soft moved moved',
  'glad',
];

// --- the places ----------------------------------------------------------------

_Place? _lightPlace(FilmShot s) {
  bool has(String id) => s.set.any((o) => o.id == id);
  if (has('light_bakewall')) return _lightShopPlace();
  if (has('light_innwall')) return _lightInnPlace();
  if (has('light_stonewall')) return _lightInsidePlace(s, has);
  if (has('light_homewall')) return _lightHomePlace(has('light_eveview'));
  if (has('light_gallery')) return _lightTopPlace(s);
  if (has('light_tower')) return _lightShorePlace(s);
  if (has('light_quayedge')) return _lightTownPlace(has('light_darkhouse1'));
  if (has('light_pier')) return _lightPierPlace();
  if (has('light_hall')) return _lightHallPlace();
  if (has('light_parapet')) return _lightQuayPlace('walk', s);
  if (has('light_bakery')) return _lightQuayPlace('quay', s);
  if (has('light_darkhouse2')) return _lightQuayPlace('dark', s);
  if (has('light_bench')) return _lightQuayPlace('years', s);
  if (has('light_nets')) return _lightQuayPlace('old', s);
  if (has('searocks') && s.rain) return _lightStormPlace();
  return null;
}

/// Light on the water, and the water.
List<(double, double, double, double, int)> _lightWater(
  bool night,
  double near,
) => [
  (-60, -60, 60, near, night ? 0x14264A : 0x3F86B4),
  for (var i = 0; i < 40; i++)
    (
      -26.0 + 52 * _rnd(i, 2.7),
      near - 1 - 17 * _rnd(i, 3.3),
      -24.6 + 52 * _rnd(i, 2.7),
      near - .88 - 17 * _rnd(i, 3.3),
      night ? 0x2E4470 : 0x8FC4DE,
    ),
];

/// The stones of the quay.
List<(double, double, double, double, int)> _lightCobbles(
  bool night, [
  double from = -3.8,
]) => [
  for (var i = 0; i < 46; i++)
    (
      -13.0 + 26 * _rnd(i, 5.1),
      from + 9 * _rnd(i, 8.7),
      -12.3 + 26 * _rnd(i, 5.1),
      from + .4 + 9 * _rnd(i, 8.7),
      night ? 0x626678 : (i.isEven ? 0xB0A89A : 0x8E867A),
    ),
];

/// The sea behind the quay, the other shore and the lighthouse on it.
_Place _lightQuayPlace(String kind, FilmShot s) {
  final night = s.dark, dark = kind == 'dark';
  return _Place(
    'light$kind${s.top}',
    patches: [
      ..._lightWater(night, -4.6),
      (-60, -4.6, 60, -4.2, night ? 0x6A6E80 : 0xC9C0B0),
      ..._lightCobbles(night),
    ],
    glows: [if (kind == 'quay' && night) (-5.0, -1.6, 3.6, 0xFFD890, .3)],
    things: [
      if (kind == 'quay') ...const [
        On('light_house1', -11.4, -3.0, r: .3),
        On('light_house2', 13.2, -3.0, r: -.3),
        On('lamppost', -3.2, -3.8),
        On('lamppost', 8.4, -3.8),
        On('light_bollard', -1.4, -4.0),
        On('light_bollard', 2.6, -4.0),
        On('light_stall', 1.4, -3.0),
        On('light_nets', 10.0, -3.0, r: -.2),
        On('flowertub', -3.4, -1.9),
        On('bike', -9.0, -1.2, r: .3),
        On('barrel', -2.4, -3.2),
        On('crate', 8.8, -1.4, k: .7),
        On('ropecoil', .2, -3.6),
        On('boat', -2.8, -8.4, r: .2),
        On('rowboat', 3.4, -6.4, r: -.2),
        On('light_rock', 15.0, -8.0),
      ],
      if (kind == 'walk') ...const [
        On('light_house1', -12.4, -2.4, r: .5),
        On('lamppost', -7.2, -3.4),
        On('lamppost', 1.6, -3.4),
        On('lamppost', 9.0, -3.4),
        On('flowertub', -2.0, -3.4),
        On('flowertub', 7.4, -3.2),
        On('parkbench', -5.0, -3.2),
        On('pottree', 11.4, -2.8),
        On('mailbox', -9.0, -2.8),
        On('boat', -4.0, -11.0, r: .3),
        On('boat', 9.6, -13.0, r: -.3),
        On('birdbath', 3.6, 1.6),
      ],
      if (dark) ...const [
        On('light_darkhouse1', -11.4, -3.0, r: .3),
        On('light_bollard', -1.6, -4.0),
        On('light_nets', -3.4, -3.4),
        On('barrel', -8.8, -1.4),
        On('ropecoil', 1.0, -3.6),
        On('light_rock', 12.0, -5.0),
      ],
      if (kind == 'years') ...const [
        On('light_house2', -9.0, -3.0, r: .3),
        On('lamppost', 4.6, -3.6),
        On('light_bollard', 3.0, -4.0),
        On('light_bollard', -1.6, -4.0),
        On('flowertub', -1.8, -3.0),
        On('crate', 6.6, -3.0, k: .8),
        On('barrel', 7.8, -3.2),
        On('light_house1', 13.0, -3.0, r: -.3),
        On('rowboat', -2.4, -6.4, r: .2),
      ],
      if (kind == 'old') ...const [
        On('light_house1', -10.6, -3.0, r: .3),
        On('light_house2', 12.4, -3.0, r: -.3),
        On('lamppost', -2.6, -3.8),
        On('barrel', -7.4, -2.6),
        On('crate', -3.2, -3.0, k: .8),
        On('ropecoil', .4, -3.6),
        On('light_stall', 8.0, -3.0),
        On('light_bollard', -1.4, -4.0),
        On('boat', -4.6, -9.0, r: .2),
      ],
    ],
    far: (s) => [
      ..._islands(s, const [(-34, 10, 3.0), (-14, 6, 1.6), (44, 11, 3.6)], .35),
      ..._afar(
        const [
          On('light_rock', 8.6, -22.4, k: 2.4),
          On('light_rock', 5.6, -21.6, r: .6, k: 1.8),
          On('light_tower', 8, -22, y: .5),
        ],
        s,
        dark ? .1 : .2,
      ),
    ],
    moves: (t, s) => [
      ..._clouds(
        t,
        c: _blend(s.dark ? 0x6A74A0 : 0xFFFFFF, s.top, s.dark ? .7 : .35),
        n: s.stars > .8 ? 0 : 4,
      ),
      if (!s.dark) ..._birds(t, c: 0xFFFFFF, n: 6, high: 6),
    ],
  );
}

/// The harbour front as the boats see it: houses, lamps, and people at home.
_Place _lightTownPlace(bool out) => _Place(
  'lighttown$out',
  patches: [
    (-60, 1.8, 60, 60, 0x14264A),
    for (var i = 0; i < 16; i++)
      (
        -9.0 + 18 * _rnd(i, 2.7),
        2.6 + 7 * _rnd(i, 3.3),
        -8.0 + 18 * _rnd(i, 2.7),
        2.7 + 7 * _rnd(i, 3.3),
        0x2E4470,
      ),
    ..._lightCobbles(true, -7),
  ],
  things: [
    if (out) ...const [
      On('light_darkhouse1', -10.6, -5.6, r: .1),
      On('light_darkhouse2', 10.4, -5.6, r: -.1),
      On('light_nets', -.2, -5.4),
      On('barrel', 1.8, -5.2),
      On('barrel', -8.0, -4.4),
      On('crate', 7.6, -4.6, k: .9),
    ] else ...const [
      On('light_house1', -10.6, -5.6, r: .1),
      On('light_house2', 10.4, -5.6, r: -.1),
      On('lamppost', -7.8, -4.4),
      On('lamppost', 1.4, -4.4),
      On('lamppost', 7.8, -4.4),
      On('light_nets', -.9, -5.4),
      On('flowertub', -3.0, -4.6),
      On('barrel', 2.4, -5.0),
    ],
    const On('light_bollard', -6.0, .8),
    const On('light_bollard', 5.6, .8),
    const On('ropecoil', 6.6, .4),
  ],
  far: (s) => _town(s, at: 13, tall: 7, haze: .5, lit: out ? 0 : .3),
);

/// Out on the pier: water left and right, and the harbour over there.
_Place _lightPierPlace() => _Place(
  'lightpier',
  patches: [
    ..._lightWater(false, 14),
    (-3.2, -13, 3.2, 14, 0xA9825A),
    for (var i = 0; i < 34; i++)
      (-3.2, -13 + i * .8, 3.2, -12.94 + i * .8, 0x7F5E40),
  ],
  things: const [
    On('light_fishbox', -2.2, -1.6, r: _pi / 2),
    On('lamppost', -2.7, -7.6),
    On('ropecoil', 2.4, -6.4),
    On('barrel', 2.4, -7.6),
    On('light_nets', -1.9, -6.0, r: .2),
    On('light_boat', -7.2, -5.6, r: .3, k: 1.3),
    On('boat', 9.4, -9.4, r: -.4),
    On('boat', -11.0, -11.6, r: .2),
    On('buoy', 5.4, 1.4),
    On('lantern', -2.6, 1.0),
  ],
  far: (s) => [
    ..._hills(s, 0x8AAF80, at: 34, high: 6),
    ..._town(s, at: 22, tall: 5, haze: .28),
  ],
  moves: (t, s) => [
    ..._clouds(t, n: 5),
    ..._birds(t, c: 0xFFFFFF, n: 8, high: 5),
  ],
);

/// The square before the town hall.
_Place _lightHallPlace() => _Place(
  'lighthall',
  patches: [
    ..._lightCobbles(false, -4),
    (-2.4, -4.2, 2.4, 9, 0xB8AE9E),
    (-60, -4.5, -4.8, -4.2, 0x8FB878),
    (4.8, -4.5, 60, -4.2, 0x8FB878),
  ],
  things: const [
    On('light_house2', -8.0, -6.0),
    On('light_house1', 8.0, -6.0),
    On('light_house1', -12.4, -5.6, r: .2),
    On('light_house2', 12.4, -5.6, r: -.2),
    On('lamppost', -3.4, -3.4),
    On('lamppost', 3.4, -3.4),
    On('pottree', -6.0, -4.2),
    On('pottree', 6.8, -4.2),
    On('flowertub', -4.8, -3.8),
    On('flowertub', 1.9, -3.7),
    On('parkbench', -7.4, -3.0),
    On('mailbox', 7.6, -3.0),
    On('bike', 9.6, -2.6),
  ],
  far: (s) => [
    ..._hills(s, 0x8AAF80, at: 30, high: 6),
    ..._wood(s, const [0x6FA368, 0x7DB074], at: 15),
  ],
  moves: (t, s) => [
    ..._clouds(t, n: 5),
    ..._birds(t, c: 0xFFFFFF, n: 5, high: 8),
  ],
);

_Place _lightStormPlace() => _Place(
  'lightstorm',
  patches: const [(-60, -60, 60, 60, 0x223A52)],
  far: (s) => [
    ..._islands(s, const [(-26, 10, 3.0)], .5),
    // With nobody to light it.
    ..._afar(
      const [On('light_rock', 13, -27, k: 2.4), On('light_tower', 12.6, -27)],
      s,
      .35,
    ),
  ],
  moves: (t, s) => _clouds(t * 5, c: 0x2E3648, n: 11, high: 8),
);

_Place _lightShorePlace(FilmShot s) {
  final night = s.dark;
  return _Place(
    'lightshore${s.top}',
    patches: [
      ..._lightWater(night, -9),
      (-60, -9, -11, 12, night ? 0x14264A : 0x3F86B4),
      (14, -9, 60, 12, night ? 0x14264A : 0x3F86B4),
      // The path to the door.
      (1.2, -3.6, 3.2, .2, night ? 0x77788A : 0xD8CDB4),
      (-60, .2, 3.2, 1.6, night ? 0x77788A : 0xD8CDB4),
      for (final (x, z) in [
        (-7.0, -1.6),
        (-3.0, -3.4),
        (6.0, .4),
        (8.4, -4.0),
        (-9.4, 2.4),
        (-1.4, 3.0),
        (5.0, 3.4),
      ])
        (x, z, x + 1.8, z + .9, night ? 0x3E5248 : 0x7F9A6A),
    ],
    things: const [
      On('light_rock', 7.4, -5.4, k: 1.3),
      On('light_rock', -8.6, -5.0),
      On('light_rock', 10.4, -1.2),
      On('searocks', -3.0, -7.4),
      On('rowboat', -9.6, -2.4, r: .4),
      On('barrel', -.6, -4.0),
      On('barrel', -1.4, -4.4),
      On('ropecoil', 6.0, -3.4),
      On('light_nets', -3.4, -4.6, r: .3),
      On('tufts', -4.0, -1.0),
      On('tufts', 5.4, 1.4),
      On('tufts', 8.0, -2.0),
      On('reeds', -9.0, -.4),
      On('fence', -6.0, 2.2),
    ],
    far: (s) => [
      ..._islands(s, const [(-36, 9, 3.0), (28, 8, 2.2)], .35),
      if (!s.dark) ..._hills(s, 0x9CB8A8, at: 44, high: 4),
    ],
    moves: (t, s) => [
      ..._clouds(
        t,
        c: _blend(s.dark ? 0x6A74A0 : 0xFFFFFF, s.top, s.dark ? .7 : .2),
        n: 5,
      ),
      if (!s.dark) ..._birds(t, c: 0xFFFFFF, n: 8, high: 7),
    ],
  );
}

/// Boards on the floor, [w] wide, with a darker line between them.
List<(double, double, double, double, int)> _lightFloor(double w, int c) => [
  for (var x = -9.0; x < 9; x += w) (x, -3.6, x + .05, 9, c),
];

_Place _lightShopPlace() => _Place(
  'lightshop',
  walls: const _Walls(
    8.4,
    -3.6,
    5.8,
    0xD9A870,
    0x8A5A3C,
    0xF2E4CC,
    0x6B4A33,
    stripe: 0xD29E66,
  ),
  patches: [
    ..._lightFloor(1.1, 0x8A6240),
    (-3.4, .3, 1.2, 3.4, 0xB8705F),
    (-3.1, .6, .9, 3.1, 0xD9907C),
  ],
  things: const [
    On('light_oven', 6.6, -2.8),
    On('light_shelf', 4.4, -3.2),
    On('light_shelf', -6.6, -3.2),
    On('light_sacks', -6.8, -2.4),
    On('pendant', 1.6, -.8),
    On('pendant', -3.2, .2),
    On('curtainsun', 1.4, -3.3),
    On('barrel', 7.4, -.4),
    On('light_sacks', 6.2, .8, r: -.6),
    On('roundtable', -6.2, 1.6),
    On('flowertable', -7.4, .4),
    On('crate', -7.4, -.9, k: .8),
  ],
);

/// Upstairs at the inn, with a lamp over the table.
_Place _lightInnPlace() => _Place(
  'lightinn',
  walls: const _Walls(
    8.0,
    -3.6,
    5.4,
    0x6A5270,
    0x54402F,
    0x5C4860,
    0x3E2C22,
    stripe: 0x735A7A,
  ),
  patches: [
    ..._lightFloor(1.0, 0x6E4C34),
    (-3.4, -2.6, 3.4, 1.4, 0x8E3F4A),
    (-3.0, -2.2, 3.0, 1.0, 0xB0596A),
  ],
  glows: const [(0, -1, 4.4, 0xFFD890, .3)],
  things: const [
    On('pendant', 0, -1.6),
    On('dresser', -3.6, -3.0),
    On('bigbed', -6.2, -1.8),
    On('armchair', 5.6, -2.2, r: -.6),
    On('cornerlamp', 7.0, -3.0),
    On('painting', -3.6, -3.35, y: .6),
    On('tallbooks', 5.4, -3.2),
    On('wardrobe', -7.0, 1.6, r: 1.57),
    On('plant', 6.8, .4),
  ],
);

/// Inside the tower. Every side of it has something else.
_Place _lightInsidePlace(FilmShot s, bool Function(String) has) {
  final night = s.dark;
  final hole = night ? 'light_nighthole' : 'light_porthole';
  final kind = has('light_stairs')
      ? 'stairs'
      : has('light_board')
      ? 'board'
      : has('light_table')
      ? 'table'
      : has('light_doorway')
      ? (has('light_stack') ? 'door' : 'hall')
      : 'switch';
  return _Place(
    'lightinside$kind$night',
    walls: _Walls(
      8.2,
      -3.6,
      5.8,
      night ? 0x8296A8 : 0x9FB0BC,
      0x3F6F9C,
      night ? 0x4A5262 : 0x8A98A4,
      0x3E2A22,
    ),
    patches: [
      ..._lightFloor(1.4, night ? 0x3F3D44 : 0x6E6B66),
      for (var i = 0; i < 6; i++)
        (
          -8.2,
          -2.0 + i * 1.6,
          8.2,
          -1.94 + i * 1.6,
          night ? 0x3F3D44 : 0x6E6B66,
        ),
      if (kind == 'table') ...[
        (-3.4, -2.8, 3.4, 1.4, 0x7A3A34),
        (-3.0, -2.4, 3.0, 1.0, 0x9A5044),
      ],
      if (kind == 'door') (1.4, -3.4, 3.4, 3.6, 0x74809E),
    ],
    glows: [
      if (kind == 'table') (0, -1, 5, 0xFFB868, .4),
      if (kind == 'hall') (1, -1, 6, 0xFFD890, .24),
    ],
    things: [
      ...switch (kind) {
        'stairs' => [
          On(hole, 1.6, -3.35),
          On(hole, 5.0, -3.35),
          const On('light_lampshelf', 7.0, -3.0, r: -.5),
          const On('light_oilskins', 3.3, -3.35),
          const On('barrel', 2.6, -3.0),
        ],
        'board' => [
          On(hole, 3.4, -3.35),
          On(hole, -3.0, -3.35),
          const On('light_oilskins', 5.8, -3.35),
          const On('pendant', 0, .6),
          const On('light_stool', 3.4, -2.6),
          const On('barrel', 6.8, -2.6),
        ],
        'table' => [
          On(hole, .9, -3.35),
          const On('pendant', 0, -1.4),
          const On('seamap', -2.8, -3.35),
          const On('light_oilskins', 4.6, -3.35),
          const On('light_lampshelf', -6.4, -3.1),
          const On('light_stove', 6.8, -2.4, r: -.5),
          const On('shipwheel', 3.0, -3.3, y: 1.4),
        ],
        'door' => [
          On(hole, -3.6, -3.35),
          const On('light_oilskins', 5.4, -3.35),
          const On('barrel', 4.8, -2.6),
          const On('light_lampshelf', -6.4, -3.1),
          const On('lantern', 4.2, -2.9),
        ],
        'hall' => [
          On(hole, -5.4, -3.35),
          const On('pendant', 0, .2),
          const On('barrel', -7.2, -2.8),
        ],
        _ => [
          On(hole, -.4, -3.35),
          const On('light_lampshelf', 6.6, -3.1),
          const On('seamap', -2.2, -3.35),
          const On('barrel', -6.8, -2.6),
          const On('pendant', 0, .8),
          const On('light_stool', -3.0, -2.6),
        ],
      },
      const On('ropecoil', 7.2, -1.2),
      const On('ropecoil', -7.2, -.8),
      const On('anchor', -7.6, 1.0),
      const On('crate', 7.2, 1.0, k: .8),
      const On('light_netpile', -6.8, 2.6),
    ],
  );
}

/// Up at the lamp, over the water.
_Place _lightTopPlace(FilmShot s) => _Place(
  'lighttop${s.top}',
  patches: [
    ..._lightWater(s.dark, -4.4),
    (-7.4, -3.6, 7.4, 12, s.dark ? 0x4A4E62 : 0x8A7468),
    for (var i = 0; i < 9; i++)
      (
        -7.4,
        -3.0 + i * 1.5,
        7.4,
        -2.94 + i * 1.5,
        s.dark ? 0x3C4054 : 0x74605A,
      ),
    (-2.2, -3.4, 2.2, .8, s.dark ? 0x565A70 : 0xA08A78),
  ],
  glows: const [(0, -1.0, 6.4, 0xFFF3B0, .5)],
  things: const [
    On('light_stool', 5.8, -2.6),
    On('lantern', 5.8, -2.6, y: .74, k: .8),
    On('crate', -6.2, -2.6, k: .7),
    On('ropecoil', 4.4, -2.8),
    On('barrel', -6.4, 1.0, k: .8),
    On('light_stool', -6.2, 2.8),
  ],
  far: (s) => [
    ..._islands(s, const [(-30, 10, 3.0), (34, 9, 2.4)], .35),
    ..._town(s, at: 34, tall: 4, haze: .4, lit: .8),
  ],
  moves: (t, s) => [
    ..._clouds(
      t,
      c: _blend(s.dark ? 0x6A74A0 : 0xFFE0D0, s.top, s.dark ? .7 : .2),
      n: 5,
    ),
    if (!s.dark) ..._birds(t, c: 0xFFFFFF, n: 7, high: 4),
  ],
);

_Place _lightHomePlace(bool eve) => _Place(
  'lighthome$eve',
  walls: _Walls(
    8.0,
    -3.6,
    5.4,
    eve ? 0x86A6A8 : 0x8FB8B4,
    0xF2EBDD,
    0xF7F1E4,
    0x9A6A43,
    stripe: eve ? 0x7E9EA2 : 0x86B0AC,
  ),
  patches: [
    ..._lightFloor(1.0, eve ? 0x7A4E34 : 0x8A5E3C),
    if (eve) ...[
      (-3.4, -2.2, 2.6, 1.6, 0xB85C4A),
      (-3.0, -1.8, 2.2, 1.2, 0xE0A87C),
    ] else ...[
      (-2.0, -1.4, 5.4, 2.0, 0x3F6F9C),
      (-1.6, -1.0, 5.0, 1.6, 0xD9C6A0),
    ],
  ],
  glows: [if (eve) (2.4, -2, 3.4, 0xFFB080, .4)],
  things: eve
      ? const [
          On('tallbooks', -1.6, -3.2),
          On('armchair', -5.8, -1.6, r: .7),
          On('cornerlamp', -4.2, -3.0),
          On('light_photo', -4.6, -3.35),
          On('light_stove', 6.4, -2.6, r: -.4),
          On('flowertable', 5.4, -3.0),
          On('plant', 7.2, -.6),
          On('cat', 4.4, -.6),
          On('pendant', 0, .4),
        ]
      : const [
          On('cornerlamp', 5.9, -2.9),
          On('flowertable', -6.4, -2.6),
          On('plant', 7.2, -1.6),
          On('dresser', -.4, -3.1),
          On('wallclock', -.4, -3.35),
          On('hangplants', -6.6, -3.3),
          On('roundtable', -5.8, 1.6),
          On('chair', -7.0, 1.6, r: 1.57),
          On('cat', 5.8, .6),
        ],
);

final double _lightPoster = _lightFilm.startOf(_lightFirstNight) + 18;
