part of 'films.dart';

// --- The House That Remembers ------------------------------------------------------
//
// A quiet horror: the waiting is worse than what is waited for. No blood and no
// jumps. The clue is there from the start: the two in the old photograph wear
// the clothes of the first scene.

// --- light and rooms ----------------------------------------------------------------

const _houseDusk = _Light(
  0x2A2450,
  0xE0805E,
  0x4C6A4E,
  0x466248,
  dark: true,
  stars: .12,
);
const _houseDay = _Light(
  0x9C7B62,
  0xE8D3BF,
  0x8A5E3E,
  0x7E5436,
  wall: 'house_livingwall',
);
const _houseNight = _Light(
  0x10142A,
  0x2A2E4A,
  0x6A4A3A,
  0x604234,
  wall: 'house_livingnightwall',
  dark: true,
);
const _houseHall = _Light(
  0x9C7B62,
  0xE8D3BF,
  0x8A5E3E,
  0x7E5436,
  wall: 'house_hallwall',
);
const _houseHallNight = _Light(
  0x10142A,
  0x2A2E4A,
  0x6A4A3A,
  0x604234,
  wall: 'house_hallnightwall',
  dark: true,
);
const _houseKitchen = _Light(
  0xB9A27C,
  0xF2E2C0,
  0x9AA08C,
  0x8E9480,
  wall: 'house_kitchenwall',
);
const _houseStudy = _Light(
  0x2A1A20,
  0x4A2E34,
  0x7A5238,
  0x6E4930,
  wall: 'house_studywall',
  dark: true,
);
const _houseBed = _Light(
  0x10142A,
  0x2A2E4A,
  0x5A4A5E,
  0x524354,
  wall: 'house_bedwall',
  dark: true,
);
const _houseGallery = _Light(
  0x1E1424,
  0x3E2A44,
  0x6A4A3A,
  0x604234,
  wall: 'house_gallerywall',
  dark: true,
);
const _houseCellar = _Light(
  0x14161C,
  0x2A2C34,
  0x5E5A58,
  0x565250,
  wall: 'house_cellarwall',
  dark: true,
);
const _houseAttic = _Light(
  0x0E1228,
  0x262C4A,
  0x565468,
  0x4E4C60,
  wall: 'house_atticwall',
  dark: true,
);

/// How high the landing of the hall is, and where the stairs begin and end.
const _houseUp = 3.0, _houseFoot = -5.6, _houseTop = -1.2, _houseStep = -2.75;

_Walls _houseWalls(
  int wall,
  int dado, {
  required int stripe,
  double high = 5.4,
  int ceiling = 0x4A3E38,
}) => _Walls(8.6, -3.6, high, wall, dado, ceiling, 0x3A2A22, stripe: stripe);

_Place? _housePlace(FilmShot s) {
  for (final o in s.set) {
    final place = switch (o.id) {
      'house_manor' => _houseGardenPlace,
      'house_livingwall' => _houseDayPlace,
      'house_livingnightwall' => _houseNightPlace,
      'house_hallwall' => _houseHallPlace,
      'house_hallnightwall' => _houseHallNightPlace,
      'house_kitchenwall' => _houseKitchenPlace,
      'house_studywall' => _houseStudyPlace,
      'house_bedwall' => _houseBedPlace,
      'house_gallerywall' => _houseGalleryPlace,
      'house_cellarwall' => _houseCellarPlace,
      'house_atticwall' => _houseAtticPlace,
      _ => null,
    };
    if (place != null) return place;
  }
  return null;
}

final _houseGardenPlace = _Place(
  'houseGarden',
  things: [
    const On('house_deadtree', -7.6, -3.4),
    const On('house_deadtree', 8.6, -4.4, k: 1.2, r: 2),
    const On('house_deadtree', 5.6, 2.6, k: .7, r: 1),
    const On('pine', -11.0, -5.6, k: 1.3),
    const On('pine', 12.6, -5.8, k: 1.3),
    const On('pine', -14.5, -3.0, k: 1.2),
    const On('swing', -6.4, .2, r: .5),
    const On('birdbath', 4.2, -1.6),
    const On('hedge', -4.6, -2.6),
    const On('hedge', 4.8, -2.9),
    const On('mushrooms', -3.4, 1.8),
    const On('wildflowers', 3.2, .8),
    const On('reeds', -8.2, 2.4),
    const On('reeds', 7.4, -.6),
    for (final x in [-14.0, -10.0, 9.4, 13.4]) On('ironfence', x, -7.2),
    const On('lamppost', 2.8, 2.2),
  ],
  patches: const [
    (-.9, -4.0, .9, 9, 0x9A8A78),
    (-.5, -2.0, .2, -1.4, 0x857664),
    (-.2, .2, .6, .8, 0x857664),
    (-.6, 2.4, .1, 3.0, 0x857664),
    (-9, -3.6, -3.2, -2.0, 0x3E5842),
    (3.4, 1.0, 9, 3.4, 0x3E5842),
  ],
  glows: const [(0, -2.0, 2.4, 0xFFC97A, .4), (2.8, 2.2, 2.4, 0xFFD890, .36)],
  far: (s) => [
    ..._hills(s, 0x3E4A5E, high: 6),
    ..._wood(s, const [0x2E4648, 0x38524E, 0x2A3E44], at: 15),
  ],
  moves: (t, s) => _birds(t, c: 0x1E1A2A, n: 6, high: 9),
);

/// Along the sides of the living room, the same by day and by night.
const _houseLivingSides = [
  On('house_drape', -6.3, -3.3),
  On('house_drape', 6.3, -3.3),
  On('house_chandelier', 0, -.6),
  On('floorplant', -8.0, -2.9),
  On('globe', 8.0, -2.9),
  On('piano', -8.0, .6, r: _pi / 2),
  On('house_portrait', -8.44, .6, y: 2.4, r: _pi / 2),
  On('house_portrait', -8.44, 3.0, y: 1.8, r: _pi / 2),
  On('cabinet', -8.1, 3.4, r: _pi / 2),
  On('tallbooks', 8.0, .4, r: -_pi / 2),
  On('house_portrait', 8.44, -1.6, y: 2.0, r: -_pi / 2),
  On('house_sheeted', 7.4, 2.8, r: -1.2),
  On('house_portrait', 8.44, 3.0, y: 2.0, r: -_pi / 2),
  On('house_candles', -3.0, -3.38, y: 1.9),
  On('house_candles', 3.0, -3.38, y: 1.9),
];

const _houseCarpet = [
  (-3.6, -1.5, 3.6, 2.3, 0xB98A4E),
  (-3.4, -1.3, 3.4, 2.1, 0x7A2E3A),
  (-2.9, -.9, 2.9, 1.7, 0x8E3E46),
  (-1.6, -.1, 1.6, .9, 0xB98A4E),
  (-1.4, .1, 1.4, .7, 0x5E2430),
];

final _houseDayPlace = _Place(
  'houseDay',
  walls: _houseWalls(0x3F6E66, 0x5A3E2B, stripe: 0x497B72, ceiling: 0x8A8070),
  things: _houseLivingSides,
  patches: [
    ..._boards(8.6, -3.6, 0x8A5E3E, 0x7E5436, 0x553826),
    ..._houseCarpet,
  ],
  glows: const [
    (0, -2.2, 2.8, 0xFFA050, .4),
    (-5.6, -1.4, 2.4, 0xFFE8B8, .34),
    (5.6, -1.4, 2.4, 0xFFE8B8, .34),
  ],
);

final _houseNightPlace = _Place(
  'houseNight',
  walls: _houseWalls(0x2A4A50, 0x3E2C2A, stripe: 0x30545A),
  things: _houseLivingSides,
  patches: [
    ..._boards(8.6, -3.6, 0x5E4234, 0x543B2E, 0x33241E),
    (-3.6, -1.5, 3.6, 2.3, 0x8A6A44),
    (-3.4, -1.3, 3.4, 2.1, 0x54222E),
    (-2.9, -.9, 2.9, 1.7, 0x642E38),
  ],
  glows: const [
    (0, -1.6, 3.6, 0xFF9A50, .5),
    (-3, -2.8, 2.0, 0xFFC070, .4),
    (3, -2.8, 2.0, 0xFFC070, .4),
  ],
);

const _houseHallSides = [
  On('house_clock', 2.6, -3.2),
  On('coats', 7.0, -3.34, y: .4),
  On('house_candles', 4.6, -3.38, y: 1.9),
  On('house_candles', -7.2, -3.38, y: 1.9),
  On('house_drape', -7.4, -3.3),
  On('house_chandelier', -1.0, .4, y: 1.6),
  On('umbrellas', 8.0, -2.6),
  On('floorplant', -8.0, -2.8),
  On('mirror', 8.4, .2, r: -_pi / 2),
  On('nightstand', 8.0, .2, r: -_pi / 2),
  On('house_portrait', -8.44, .4, y: 2.2, r: _pi / 2),
  On('house_portrait', -8.44, 2.6, y: 2.2, r: _pi / 2),
  On('cabinet', -8.1, 1.6, r: _pi / 2),
  On('house_portrait', 8.44, 2.6, y: 2.2, r: -_pi / 2),
];

const _houseRunner = [
  (-7.4, -1.7, 5.6, 1.7, 0xC49A54),
  (-7.2, -1.5, 5.4, 1.5, 0x37505E),
  (-6.8, -1.1, 5.0, 1.1, 0x44606E),
];

final _houseHallPlace = _Place(
  'houseHall',
  walls: _houseWalls(
    0xB0683E,
    0x5A3626,
    stripe: 0xBC7448,
    high: 7.4,
    ceiling: 0x8A7060,
  ),
  things: _houseHallSides,
  patches: [
    ..._boards(8.6, -3.6, 0x8A5E3E, 0x7E5436, 0x553826),
    ..._houseRunner,
  ],
  glows: const [(5.4, -.6, 2.6, 0xFFE8B8, .34), (-3, .4, 3, 0xFFE8B8, .24)],
);

final _houseHallNightPlace = _Place(
  'houseHallNight',
  walls: _houseWalls(0x5E3A42, 0x33222A, stripe: 0x68424A, high: 7.4),
  things: _houseHallSides,
  patches: [
    ..._boards(8.6, -3.6, 0x5E4234, 0x543B2E, 0x33241E),
    ..._houseRunner,
  ],
  glows: const [(4.6, -2.6, 2.4, 0xFFC070, .44), (-6, -2, 2.4, 0xFFC070, .4)],
);

final _houseKitchenPlace = _Place(
  'houseKitchen',
  walls: _houseWalls(0xD9AE5E, 0x6E8C80, stripe: 0xE0B86C, ceiling: 0xA89878),
  things: const [
    On('window', -4.4, -3.38, k: 1.2),
    On('curtainsun', -4.4, -3.28, k: 1.2),
    On('stove', 6.2, -2.8),
    On('counter', 4.3, -2.9),
    On('sinkunit', -6.8, -2.9),
    On('cabinet', -2.0, -3.1),
    On('hangpots', 6.2, -3.36, y: 1.6),
    On('plates', 1.2, -3.36, y: .7),
    On('cabinet', -8.1, .8, r: _pi / 2),
    On('house_portrait', -8.44, 3.0, y: 2, r: _pi / 2),
    On('barrel', 8.0, -.6),
    On('basket', 7.8, .8),
    On('shelf', 8.4, 2.4, r: -_pi / 2),
    On('table_shelf', 8.4, .2, y: .8, r: -_pi / 2),
    On('table_lamp', 0, -.6, y: -.4),
    On('floorplant', -8.0, -1.4),
  ],
  patches: _tiles(8.6, -3.6, 1.0, 0xE6DCC0, 0x7A9A8C),
  glows: const [(0, -.2, 3.0, 0xFFE8A8, .4)],
);

final _houseStudyPlace = _Place(
  'houseStudy',
  walls: _houseWalls(0x6E2F38, 0x4A2C22, stripe: 0x783842),
  things: const [
    On('tallbooks', -6.4, -2.9),
    On('tallbooks', -4.0, -2.9),
    On('tallbooks', 4.0, -2.9),
    On('tallbooks', 6.4, -2.9),
    On('nightwindow', 0, -3.38, k: 1.1),
    On('curtainviolet', 0, -3.28, k: 1.1),
    On('globe', 7.9, -.8),
    On('armchair', 6.4, .8, r: -1.0),
    On('cornerlamp', 7.8, 2.2),
    On('house_portrait', -8.44, .4, y: 2.0, r: _pi / 2),
    On('cabinet', -8.1, 1.4, r: _pi / 2),
    On('house_portrait', 8.44, .4, y: 2.0, r: -_pi / 2),
    On('bookstack', -5.4, -.4, r: .4),
    On('bookstack', 5.0, -1.4, r: -.3),
    On('grandpiano', -6.8, 3.0, r: .8),
    On('house_chandelier', 0, .4),
  ],
  patches: [
    ..._boards(8.6, -3.6, 0x6A4530, 0x5F3D2A, 0x3E281C),
    ..._carpet(0, .4, 3.8, 1.9, 0x2F4A46, 0xC49A54),
  ],
  glows: const [(0, -.2, 3.4, 0xFFD070, .6)],
);

final _houseBedPlace = _Place(
  'houseBed',
  walls: _houseWalls(0x4A3F66, 0x33304A, stripe: 0x524670),
  things: const [
    On('house_drape', -4.4, -3.3),
    On('house_portrait', 0, -3.4, y: 3.4),
    On('house_candles', -2.6, -3.38, y: 2.6),
    On('house_candles', 2.5, -3.38, y: 2.6),
    On('dresser', -7.6, -2.8),
    On('mirror', -8.4, .6, r: _pi / 2),
    On('house_sheeted', -6.6, 1.4, r: .9),
    On('cornerlamp', 7.9, -2.8),
    On('wardrobe', 7.9, .4, r: -_pi / 2),
    On('house_portrait', 8.44, 2.6, y: 2, r: -_pi / 2),
    On('basket', 6.4, -2.7),
    On('slippers', 2.7, .6, r: .3),
    On('house_chandelier', 0, 1.0),
  ],
  patches: [
    ..._boards(8.6, -3.6, 0x5E4A50, 0x544248, 0x382C34),
    ..._carpet(0, .6, 3.4, 1.7, 0x3E4A7E, 0xA88AC0),
  ],
  glows: const [
    (-4.4, -1.6, 2.6, 0x9AB0FF, .4),
    (2.4, -1.8, 2.0, 0xFFC070, .4),
  ],
);

final _houseGalleryPlace = _Place(
  'houseGallery',
  walls: _houseWalls(0x5E3A5E, 0x3A2A3E, stripe: 0x684468),
  things: const [
    On('house_portrait', -8.44, -.8, y: 2.0, r: _pi / 2),
    On('house_portrait', -8.44, 1.4, y: 2.0, r: _pi / 2),
    On('house_portrait', 8.44, -.8, y: 2.0, r: -_pi / 2),
    On('house_portrait', 8.44, 1.4, y: 2.0, r: -_pi / 2),
    On('house_candles', -6.4, -3.38, y: 1.9),
    On('house_candles', 6.4, -3.38, y: 1.9),
    On('floorplant', -7.8, -2.8),
    On('floorplant', 7.8, -2.8),
    On('house_chandelier', 0, .2),
    On('house_sheeted', -6.8, .6, r: .9),
    On('house_sheeted', 6.9, .8, r: -.9),
  ],
  patches: [
    ..._boards(8.6, -3.6, 0x5E4234, 0x543B2E, 0x33241E),
    ..._carpet(0, -.2, 7.4, 1.5, 0x7A2E3A, 0xC49A54),
  ],
  glows: const [(-3, -2.2, 3.0, 0xFFC070, .5), (3, -2.2, 3.0, 0xFFC070, .5)],
);

final _houseCellarPlace = _Place(
  'houseCellar',
  walls: _houseWalls(0x565B66, 0x3E424C, stripe: 0x50555F, ceiling: 0x2A2C34),
  things: const [
    On('barrel', -7.4, -2.6),
    On('barrel', -6.2, -2.8),
    On('barrel', -6.8, -1.2),
    On('house_jars', -3.6, -3.2),
    On('crate', 7.4, -2.4, r: .3),
    On('crate', 7.6, -.6, r: -.2),
    On('boxes', 6.8, 1.8),
    On('house_jars', 8.3, .6, r: -_pi / 2),
    On('house_sheeted', -7.4, 1.6, r: 1.0),
    On('table_broom', -8.0, .2),
    On('house_bulb', 0, 0),
    On('house_bulb', 5.0, -1.4),
    On('bike', -7.8, 3.4, r: 1.2),
  ],
  patches: _tiles(8.6, -3.6, 1.2, 0x5E5A58, 0x524E4E),
  glows: const [(0, 0, 3.6, 0xFFD890, .6), (5, -1.6, 2.4, 0xFFD890, .4)],
);

final _houseAtticPlace = _Place(
  'houseAttic',
  walls: _houseWalls(0x3E4668, 0x2C3048, stripe: 0x444C70),
  things: const [
    On('house_drape', 4.6, -3.3),
    On('house_portrait', -4.0, -3.4, y: 2.2),
    On('house_sheeted', -6.4, -1.8, r: .6),
    On('house_sheeted', 6.8, -1.0, r: -.6),
    On('mirror', -8.4, 1.0, r: _pi / 2),
    On('house_cot', -3.6, -1.6),
    On('house_portrait', 8.44, 1.0, y: 2.0, r: -_pi / 2),
    On('chair', 3.0, -2.6, r: -.5),
    On('teddy', 3.0, -2.6, y: 1.0, k: .6, r: -.5),
    On('boxes', 7.2, 2.4),
    On('house_bulb', 0, -1.0),
  ],
  patches: [
    ..._boards(8.6, -3.6, 0x4E4C60, 0x464456, 0x2C2A3A),
    (3.4, -2.6, 5.8, 1.6, 0x6E7CA8),
    (4.5, -2.6, 4.7, 1.6, 0x4E4C60),
    (3.4, -.6, 5.8, -.4, 0x4E4C60),
  ],
  glows: const [(4.6, -.6, 3.0, 0xA8BCFF, .5), (0, .4, 2.2, 0xA8BCFF, .3)],
);

// --- the props ------------------------------------------------------------------------

List<Box> _housePaper(int wall, int dado, double high) => [
  _b(0, 0, 24, .3, 0, high, wall),
  _b(0, .2, 24, .1, 0, 1.1, dado),
  _b(0, .24, 24, .08, 1.1, .1, 0xB98A4E),
  _b(0, .2, 24, .12, high - .3, .3, dado),
];

final _houseProps = <String, List<Box>>{
  'house_livingwall': _housePaper(0x3F6E66, 0x5A3E2B, 5.4),
  'house_livingnightwall': _housePaper(0x2A4A50, 0x3E2C2A, 5.4),
  'house_hallwall': _housePaper(0xB0683E, 0x5A3626, 7.4),
  'house_hallnightwall': _housePaper(0x5E3A42, 0x33222A, 7.4),
  'house_kitchenwall': _housePaper(0xD9AE5E, 0x6E8C80, 5.4),
  'house_studywall': _housePaper(0x6E2F38, 0x4A2C22, 5.4),
  'house_bedwall': _housePaper(0x4A3F66, 0x33304A, 5.4),
  'house_gallerywall': _housePaper(0x5E3A5E, 0x3A2A3E, 5.4),
  'house_atticwall': _housePaper(0x3E4668, 0x2C3048, 5.4),
  'house_cellarwall': [
    _b(0, 0, 24, .3, 0, 5.4, 0x565B66),
    for (var i = 0; i < 26; i++)
      _b(
        -8.0 + (i % 9) * 2 + (i ~/ 9) * .8,
        .16,
        1.2,
        .04,
        .5 + (i ~/ 9) * 1.5 + (i % 2) * .4,
        .4,
        i % 3 == 0 ? 0x666C78 : 0x4A4F5A,
      ),
  ],
  // The house from outside, tall and crooked, with a tower and a porch.
  'house_manor': [
    _b(0, 0, 10, 3.0, 0, 5.4, 0x6E6278),
    _b(0, 0, 10.6, 3.6, 5.4, .3, 0x3A3044),
    _b(-1.4, 0, 6.4, 3.0, 5.7, .8, 0x4A3E56),
    _b(-1.4, 0, 4.4, 2.6, 6.5, .8, 0x54465F),
    _b(-1.4, 0, 2.2, 2.2, 7.3, .7, 0x4A3E56),
    _b(-4.2, -.4, .7, .7, 5.7, 2.2, 0x5E4650),
    // The tower.
    _b(4.0, .5, 2.8, 2.8, 0, 7.6, 0x7A6C84),
    _b(4.0, .5, 3.4, 3.4, 7.6, .3, 0x3A3044),
    _b(4.0, .5, 2.4, 2.4, 7.9, .9, 0x4A3E56),
    _b(4.0, .5, 1.4, 1.4, 8.8, .9, 0x54465F),
    _b(4.0, .5, .5, .5, 9.7, .8, 0x4A3E56),
    _b(4.0, .5, .06, .06, 10.5, .8, 0x2A2434),
    // The porch and the door.
    _b(0, 2.1, 4.4, 1.6, 0, .24, 0x5A4C50),
    _b(0, 3.1, 2.4, .5, 0, .12, 0x6A5A5C),
    _b(0, 2.1, 4.8, 1.9, 3.2, .26, 0x3A3044),
    for (final x in [-2.0, 2.0]) _b(x, 2.7, .24, .24, .24, 3.0, 0xB9A9B4),
    _b(0, 1.52, 1.7, .1, .24, 2.7, 0x3E2A22),
    _b(0, 1.57, 1.3, .06, .4, 2.4, 0x5A3426),
    _b(.45, 1.64, .12, .08, 1.4, .14, 0xE8C45A),
    _b(1.2, 1.6, .26, .2, 1.9, .44, 0xFFC97A, true),
    // Windows, all dark but two.
    for (final (x, y, lit) in [
      (-3.6, 1.2, false),
      (-3.6, 3.6, false),
      (-1.2, 3.8, false),
      (1.2, 3.8, true),
    ]) ...[
      _b(x, 1.52, 1.3, .08, y - .1, 1.5, 0x3A3044),
      _b(x, 1.56, 1.06, .06, y, 1.3, lit ? 0xFFC97A : 0x1E2240, lit),
      _b(x, 1.6, .06, .04, y, 1.3, 0x3A3044),
      _b(x, 1.6, 1.06, .04, y + .62, .06, 0x3A3044),
    ],
    for (final y in [1.4, 5.2]) ...[
      _b(4.0, 1.92, 1.3, .08, y - .1, 1.6, 0x3A3044),
      _b(4.0, 1.96, 1.06, .06, y, 1.4, 0x1E2240),
      _b(4.0, 2.0, .06, .04, y, 1.4, 0x3A3044),
    ],
  ],
  // The light goes on in the tower, and somebody stands there.
  'house_awake': [
    _b(0, 0, 1.06, .06, 0, 1.4, 0xFFC97A, true),
    _b(0, .05, .06, .04, 0, 1.4, 0x3A3044),
    _b(.22, .06, .34, .03, 0, .62, 0x1A1420),
    _b(.22, .06, .24, .03, .62, .26, 0x1A1420),
  ],
  'house_deadtree': [
    _b(0, 0, .5, .5, 0, 2.6, 0x2E2430),
    _b(.2, 0, .36, .36, 2.6, 1.4, 0x2E2430),
    _b(-.5, 0, 1.2, .22, 2.4, .22, 0x2E2430),
    _b(-1.1, 0, .2, .2, 2.6, 1.1, 0x2E2430),
    _b(.9, 0, 1.3, .2, 3.2, .2, 0x2E2430),
    _b(1.5, 0, .18, .18, 3.4, .9, 0x2E2430),
    _b(.1, 0, .2, .2, 4.0, 1.0, 0x2E2430),
    _b(-1.5, .1, .7, .14, 3.3, .14, 0x2E2430),
  ],
  // The fireplace, and the chimney above where the photograph hangs.
  'house_mantel': [
    _b(0, -.1, 3.0, .5, 1.9, 3.5, 0x6A4634),
    _b(-1.3, .1, .7, .8, 0, 1.7, 0x8E8078),
    _b(1.3, .1, .7, .8, 0, 1.7, 0x8E8078),
    _b(0, .1, 3.3, .8, 1.5, .3, 0x9A8C84),
    _b(0, .16, 3.7, 1.0, 1.8, .14, 0x5A3426),
    _b(0, -.2, 1.9, .2, 0, 1.5, 0x1E1618),
    _b(0, .2, 1.3, .3, .1, .2, 0x4A3024),
    _b(-.3, .16, .3, .24, .3, .5, 0xFF9A3C, true),
    _b(.1, .16, .36, .24, .3, .8, 0xFFB84C, true),
    _b(.42, .16, .24, .2, .3, .4, 0xFF7A34, true),
    for (final x in [-1.5, 1.5]) ...[
      _b(x, .2, .14, .14, 1.94, .34, 0xFFF3DC),
      _b(x, .2, .08, .08, 2.28, .14, 0xFFC04C, true),
    ],
  ],
  // It stopped at seven minutes past three.
  'house_clock': [
    _b(0, 0, 1.1, .6, 0, .5, 0x4A2C22),
    _b(0, 0, .8, .5, .5, 1.5, 0x5E3A2A),
    _b(0, 0, 1.1, .6, 2.0, 1.0, 0x4A2C22),
    _b(0, 0, .8, .5, 3.0, .14, 0x5E3A2A),
    _b(0, .27, .44, .04, .7, 1.1, 0x2A1A16),
    _b(0, .3, .04, .03, 1.1, .7, 0xC49A54),
    _b(0, .31, .2, .04, .9, .22, 0xE8C45A),
    ..._houseDial(2.5, .31, 1),
  ],
  // The one in the kitchen, big and round.
  'house_dial': [
    _b(0, 0, 1.3, .1, .2, .9, 0x4A2C22),
    _b(0, 0, .9, .1, 0, 1.3, 0x4A2C22),
    ..._houseDial(.65, .06, 1.35),
  ],
  'house_drape': [
    _b(0, 0, 1.7, .06, 1.2, 3.0, 0xA9B8D8),
    _b(0, .02, 1.5, .06, 1.3, 2.8, 0x7E92C8, true),
    _b(0, .06, .08, .05, 1.3, 2.8, 0x3A2A22),
    for (final y in [2.2, 3.2]) _b(0, .06, 1.5, .05, y, .08, 0x3A2A22),
    for (final s in [-1.0, 1.0]) ...[
      _b(s * 1.05, .14, .5, .18, .2, 4.2, 0x6A2434),
      _b(s * .86, .18, .16, .14, .3, 4.1, 0x7E3040),
    ],
    _b(0, .16, 2.8, .24, 4.3, .4, 0x7E3040),
  ],
  'house_chandelier': [
    _b(0, 0, .05, .05, 4.7, 1.4, 0xB98A4E),
    _b(0, 0, 1.7, .1, 4.5, .1, 0xB98A4E),
    _b(0, 0, .1, 1.7, 4.5, .1, 0xB98A4E),
    for (final (x, z) in [(-.8, 0.0), (.8, 0.0), (0.0, -.8), (0.0, .8)]) ...[
      _b(x, z, .12, .12, 4.6, .24, 0xFFF3DC),
      _b(x, z, .08, .08, 4.84, .14, 0xFFC04C, true),
    ],
  ],
  'house_candles': [
    _b(0, .06, .3, .1, 0, .5, 0xB98A4E),
    for (final x in [-.16, .16]) ...[
      _b(x, .16, .1, .1, .3, .3, 0xFFF3DC),
      _b(x, .16, .07, .07, .6, .14, 0xFFC04C, true),
    ],
  ],
  // Somebody long gone, in oil.
  'house_portrait': [
    _b(0, 0, 1.1, .08, 0, 1.4, 0xB98A4E),
    _b(0, .04, .9, .04, .1, 1.2, 0x3A3030),
    _b(0, .07, .5, .02, .1, .44, 0x5A4A66),
    _b(0, .08, .26, .02, .54, .32, 0xC9A27A),
    _b(0, .09, .3, .02, .8, .12, 0x2A2020),
  ],
  // A chair under a white sheet.
  'house_sheeted': [
    _b(0, .1, 1.3, 1.3, 0, 1.0, 0xD8D4DC),
    _b(0, -.4, 1.2, .5, 1.0, 1.0, 0xE4E0E8),
    _b(0, .1, 1.4, 1.4, 0, .2, 0xC4C0CC),
    for (final s in [-1.0, 1.0]) _b(s * .56, .1, .26, 1.1, 1.0, .3, 0xDCD8E0),
  ],
  // Up to the landing, and the closed door that is there.
  'house_stairs': [
    for (var i = 0; i < 10; i++)
      _b(
        _houseFoot + .22 + i * .44,
        _houseStep,
        .46,
        1.4,
        0,
        .3 * (i + 1),
        i.isEven ? 0x7A4E34 : 0x6E452E,
      ),
    for (var i = 0; i < 10; i++)
      _b(
        _houseFoot + .22 + i * .44,
        _houseStep,
        .47,
        .7,
        .3 * (i + 1),
        .03,
        0x8E2E3A,
      ),
    _b(1.4, _houseStep, 5.2, 1.4, 2.7, .3, 0x7A4E34),
    _b(1.4, _houseStep, 5.2, .7, 3.0, .03, 0x8E2E3A),
    _b(1.4, -2.0, 5.3, .16, 2.6, .44, 0x5A3626),
    _b(3.9, -2.1, .3, .3, 0, 2.7, 0x5A3626),
    // The rail.
    for (var i = 0; i < 12; i++)
      _b(-1.0 + i * .45, -2.02, .07, .07, 3.0, .8, 0x4A2C22),
    _b(1.4, -2.02, 5.2, .14, 3.8, .12, 0x4A2C22),
    _b(_houseFoot - .1, -2.05, .3, .3, 0, 1.5, 0x4A2C22),
    // The frame of the door.
    for (final x in [.42, 2.38]) _b(x, -3.38, .2, .2, 3.0, 3.3, 0xD8CBB8),
    _b(1.4, -3.38, 2.2, .2, 6.2, .2, 0xD8CBB8),
    _b(1.4, -3.43, 1.8, .06, 3.0, 3.2, 0x05060A),
  ],
  'house_upleaf': [
    _b(.88, 0, 1.76, .12, 0, 3.2, 0x5E6A8E),
    _b(.88, .08, 1.3, .05, .3, 1.0, 0x515C7E),
    _b(.88, .08, 1.3, .05, 1.7, 1.1, 0x515C7E),
    _b(1.6, .1, .14, .14, 1.4, .14, 0xE8C45A),
  ],
  // The light that comes out from under it.
  'house_glow': [_b(0, 0, 1.7, .5, 0, .03, 0x9AD0FF, true)],
  // The front door, with what is outside.
  'house_frontdoor': [
    for (final x in [-1.02, 1.02]) _b(x, 0, .24, .4, 0, 3.6, 0x4A2C22),
    _b(0, 0, 2.3, .4, 3.5, .3, 0x4A2C22),
    _b(0, -.06, 1.8, .04, 0, 3.5, 0x9A7AB8, true),
    _b(0, -.03, 1.8, .03, 0, 2.2, 0xF0A07A, true),
    _b(0, -.01, 1.8, .03, 0, 1.2, 0x5E8A5A, true),
    _b(0, .01, .5, .03, 0, 1.2, 0xC9B08A, true),
    _b(-.55, .01, .1, .03, 1.0, 1.4, 0x2E2430),
    _b(-.55, .02, .6, .03, 1.9, .9, 0x3E6A4E),
    for (final s in [-1.0, 1.0]) ...[
      _b(s * 1.7, 0, .8, .1, 1.2, 2.0, 0x4A2C22),
      _b(s * 1.7, .04, .6, .08, 1.3, 1.8, 0xC78A9A, true),
      _b(s * 1.7, .09, .06, .03, 1.3, 1.8, 0x4A2C22),
    ],
  ],
  'house_dining': [
    _b(0, 0, 3.4, 1.7, .95, .14, 0x7A4E34),
    _b(0, 0, 1.2, 1.74, 1.09, .02, 0xF2E8D4),
    for (final x in [-1.45, 1.45])
      for (final z in [-.65, .65]) _b(x, z, .18, .18, 0, .95, 0x6E452E),
    for (final x in [-1.1, 1.1]) ...[
      _b(x, .3, .56, .5, 1.09, .04, 0xFFFFFF),
      _b(x, .3, .3, .28, 1.13, .1, 0xB0794A),
    ],
  ],
  // Half a cup, big enough to look into.
  'house_cup': [
    _b(0, 0, .74, .66, 0, .05, 0xF2E8D4),
    for (final s in [-1.0, 1.0]) ...[
      _b(s * .21, 0, .05, .46, .05, .44, 0xF6F2EA),
      _b(0, s * .2, .46, .05, .05, .44, 0xF6F2EA),
      _b(s * .24, 0, .02, .47, .3, .08, 0xB3262E),
    ],
    _b(0, .23, .46, .02, .3, .08, 0xB3262E),
    _b(0, 0, .38, .36, .05, .27, 0x5A3220),
    _b(.33, 0, .16, .08, .32, .07, 0xF6F2EA),
    _b(.33, 0, .16, .08, .12, .07, 0xF6F2EA),
    _b(.39, 0, .06, .08, .12, .27, 0xF6F2EA),
  ],
  // A telephone that is lit, turned to whoever looks.
  'house_phone': [
    _b(0, 0, .4, .05, 0, .7, 0x14161E),
    _b(0, .03, .34, .02, .05, .6, 0xBFE0FF, true),
    _b(-.03, .045, .24, .01, .44, .1, 0x4FA8F7),
    _b(-.05, .045, .2, .01, .3, .06, 0x6A7486),
    _b(.02, .045, .24, .01, .2, .06, 0x6A7486),
  ],
  'house_phonelying': [
    _b(0, 0, .4, .7, 0, .05, 0x14161E),
    _b(0, 0, .34, .6, .05, .015, 0xBFE0FF, true),
  ],
  'house_key': [
    _b(0, 0, .1, .06, .1, .62, 0xE8C45A),
    _b(.1, 0, .16, .06, .1, .1, 0xE8C45A),
    _b(.1, 0, .12, .06, .28, .08, 0xE8C45A),
    for (final s in [-1.0, 1.0]) _b(s * .16, 0, .1, .06, .72, .3, 0xE8C45A),
    for (final y in [.68, .98]) _b(0, 0, .42, .06, y, .1, 0xE8C45A),
  ],
  'house_case': [
    _b(0, 0, 1.0, .4, 0, .8, 0x8A4A34),
    for (final x in [-.3, .3]) _b(x, 0, .1, .44, 0, .82, 0x5A2E22),
    _b(0, 0, .34, .08, .82, .14, 0x3A2A22),
  ],
  'house_desk': [
    _b(0, 0, 3.4, 1.4, 1.0, .14, 0x5A3426),
    for (final x in [-1.2, 1.2]) ...[
      _b(x, 0, .9, 1.2, 0, 1.0, 0x4A2C22),
      for (final y in [.14, .56]) ...[
        _b(x, .61, .72, .04, y, .34, 0x6E452E),
        _b(x, .64, .14, .04, y + .14, .06, 0xE8C45A),
      ],
    ],
    _b(1.3, -.2, .3, .3, 1.14, .06, 0xB98A4E),
    _b(1.3, -.2, .06, .06, 1.2, .5, 0xB98A4E),
    _b(1.3, -.1, .7, .4, 1.68, .24, 0x2F8A5E),
    _b(1.3, -.1, .5, .3, 1.62, .07, 0xFFF3C4, true),
  ],
  // A newspaper from long ago: a picture of two, and no names.
  'house_paper': [
    _b(0, 0, .9, .03, 0, 1.1, 0xE0D0A8),
    _b(0, .02, .74, .02, .94, .1, 0x3A2E2A),
    _b(-.2, .02, .36, .02, .46, .4, 0x8A7A62),
    for (final x in [-.28, -.12]) ...[
      _b(x, .035, .1, .01, .48, .16, 0x3A2E2A),
      _b(x, .035, .08, .01, .66, .1, 0xD8C8A0),
    ],
    for (var i = 0; i < 5; i++)
      _b(.2, .02, .3, .02, .5 + i * .08, .03, 0x6A5A4A),
    for (var i = 0; i < 4; i++)
      _b(0, .02, .7 - i % 2 * .1, .02, .08 + i * .08, .03, 0x6A5A4A),
    _b(-.2, .04, .4, .01, .4, .05, 0xB3262E),
  ],
  'house_papers': [
    for (var i = 0; i < 5; i++)
      _b(
        (i % 3 - 1) * .1,
        (i % 2) * .08,
        .8,
        .6,
        i * .025,
        .025,
        i.isEven ? 0xE0D0A8 : 0xCDBB90,
      ),
    _b(-.1, 0, .3, .2, .125, .01, 0x8A7A62),
    for (final z in [-.1, 0.0, .1]) _b(.2, z, .24, .03, .125, .01, 0x6A5A4A),
  ],
  // An old book, open.
  'house_book': [
    _b(0, 0, 1.0, .06, 0, .7, 0x4A2430),
    for (final s in [-1.0, 1.0]) ...[
      _b(s * .24, .04, .46, .06, .04, .62, 0xF1E6C6),
      for (var i = 0; i < 5; i++)
        _b(s * .24, .08, .34, .01, .14 + i * .09, .03, 0x6A5A4A),
    ],
  ],
  // What is on the back of a picture: a board, and dates.
  'house_back': [
    _b(0, 0, 1.3, .06, 0, 1.0, 0x7A5A3E),
    for (final s in [-1.0, 1.0]) _b(s * .6, .04, .1, .04, 0, 1.0, 0x5A3E2B),
    _b(0, .04, 1.3, .04, 0, .1, 0x5A3E2B),
    _b(0, .04, 1.3, .04, .9, .1, 0x5A3E2B),
    _b(0, .05, .84, .02, .28, .46, 0xF1E6C6),
    for (final (x, y, w) in [
      (-.2, .58, .24),
      (.18, .58, .2),
      (-.12, .46, .4),
      (0.0, .35, .6),
    ])
      _b(x, .065, w, .01, y, .05, 0x3A2E2A),
  ],
  'house_jars': [
    for (final y in [.5, 1.6, 2.7]) ...[
      _b(0, 0, 3.0, .6, y, .1, 0x5A4230),
      for (var i = 0; i < 6; i++) ...[
        _b(
          -1.2 + i * .48,
          0,
          .32,
          .32,
          y + .1,
          .46,
          const [0x7FA86A, 0xC77A4A, 0x8A6AA8, 0xC7B04A][(i + y.floor()) % 4],
        ),
        _b(-1.2 + i * .48, 0, .34, .34, y + .56, .08, 0xB9C2CC),
      ],
    ],
    for (final x in [-1.45, 1.45]) _b(x, 0, .1, .6, 0, 3.6, 0x4A3626),
  ],
  'house_bulb': [
    _b(0, 0, .04, .04, 4.2, 1.6, 0x14161E),
    _b(0, 0, .3, .3, 3.9, .3, 0xFFE8B0, true),
  ],
  // The little window of the cellar, too high and with bars.
  'house_grate': [
    _b(0, 0, 1.7, .1, 0, 1.0, 0x3A3E48),
    _b(0, .04, 1.5, .06, .1, .8, 0x8AA0D8, true),
    for (final x in [-.5, 0.0, .5]) _b(x, .1, .1, .06, 0, 1.0, 0x2A2C34),
  ],
  // An iron bed with nothing on it.
  'house_cot': [
    _b(0, 0, 1.7, 3.2, .7, .3, 0xB9B4C4),
    _b(0, 0, 1.8, 3.3, .6, .1, 0x2A2C38),
    for (final z in [-1.6, 1.6])
      for (final x in [-.85, -.42, 0.0, .42, .85])
        _b(x, z, .08, .08, z < 0 ? .5 : 0, z < 0 ? 1.7 : 1.3, 0x2A2C38),
    for (final (z, y) in [(-1.6, 2.1), (1.6, 1.3)])
      _b(0, z, 1.8, .1, y, .1, 0x2A2C38),
    _b(0, -1.1, 1.2, .6, 1.0, .2, 0xD0CCDA),
  ],
  // A hole where a board was.
  'house_niche': [
    _b(0, 0, 1.7, .08, 0, 1.6, 0x33304A),
    _b(0, .03, 1.5, .06, .1, 1.4, 0x0A0812),
  ],
  'house_dust': [_b(0, 0, .1, .1, 0, .16, 0xC9C0D0)],
  // Old glass on feet, taller than who looks into it.
  'house_mirrorglass': [
    _b(0, 0, 2.0, .14, .3, 3.6, 0xB98A4E),
    _b(0, .06, 1.7, .06, .45, 3.3, 0x33406A),
    _b(-.4, .1, .24, .02, .7, 2.8, 0x4A5A8C),
    for (final x in [-.8, .8]) _b(x, 0, .16, .7, 0, .34, 0x8A6434),
  ],
  'house_board': [
    _b(0, 0, .84, .1, 0, 1.6, 0x5E5480),
    for (final y in [.14, 1.36]) _b(0, .06, .08, .04, y, .08, 0xB9C2CC),
  ],
  'house_recorder': [
    _b(0, 0, 1.3, .5, 0, .8, 0x5A4238),
    _b(0, .26, 1.16, .04, .1, .6, 0x3A2A26),
    for (final x in [-.3, .3]) ...[
      _b(x, .29, .38, .03, .26, .38, 0xE8DCC0),
      _b(x, .31, .14, .02, .38, .14, 0x5A4238),
    ],
    _b(0, .3, .5, .02, .14, .06, 0xC49A54),
    _b(.5, .3, .1, .03, .58, .08, 0xFF4A4A, true),
  ],
};

/// The face of a clock with its middle [y] up: seven minutes past three.
List<Box> _houseDial(double y, double z, double k) => [
  _b(0, z, .7 * k, .03, y - .35 * k, .7 * k, 0xFFF6DC),
  for (final (dx, dy) in [(0.0, .28), (0.0, -.28), (.28, 0.0), (-.28, 0.0)])
    _b(dx * k, z + .02, .05 * k, .02, y + (dy - .025) * k, .05 * k, 0x8A5A34),
  // Three.
  _b(.09 * k, z + .03, .2 * k, .02, y - .035 * k, .06 * k, 0x1A1420),
  // And seven minutes.
  for (final (i, (dx, dy)) in const [
    (.03, .03),
    (.08, .08),
    (.13, .13),
    (.18, .18),
  ].indexed)
    _b(
      dx * k,
      z + .035,
      .06 * k,
      .02,
      y + (dy - .02) * k,
      .07 * k,
      i == 3 ? 0xB3262E : 0x1A1420,
    ),
  _b(0, z + .045, .08 * k, .02, y - .04 * k, .08 * k, 0xB3262E),
];

/// A shot of this film. [act] is told who is speaking.
FilmShot _houseShot({
  required double seconds,
  required Shot from,
  required Shot to,
  required Moment Function(double t, AvatarConfig a, AvatarConfig b, String who)
  act,
  List<On> set = const [],
  List<FilmLine> lines = const [],
  List<FilmLine> chat = const [],
  _Light light = _houseDay,
  double gloom = 0,
  double nerves = 0,
  double Function(double t)? shade,
  double Function(double t)? flash,
  String title = '',
  String kicker = '',
}) => _taleShot(
  light: light,
  seconds: seconds,
  from: from,
  to: to,
  lines: lines,
  chat: chat,
  act: act,
  set: set,
  gloom: gloom,
  nerves: nerves,
  shade: shade,
  flash: flash,
  title: title,
  kicker: kicker,
);

// --- what is written and framed -----------------------------------------------------

/// What the old pictures in the house show.
enum _Picture { house, upstairs, crying, empty, many, glass, pale }

/// A framed picture on the wall at ([x], [y]), [k] times its size and turned by
/// [r]. The two in it wear what [a] and [b] wear.
Body _framed(
  double x,
  double y,
  AvatarConfig a,
  AvatarConfig b,
  _Picture what, {
  double z = -3.3,
  double k = 1,
  double r = 0,
}) {
  final polys = <Poly>[];
  final c = math.cos(r), s = math.sin(r);
  V3 put(V3 p) => V3(x + p.x * c + p.z * s, p.y, z - p.x * s + p.z * c);
  void box(
    double dx,
    double dy,
    double w,
    double h,
    Color c, [
    double out = 0,
  ]) => addBox(
    polys,
    V3((dx - w / 2) * k, y + dy * k, out),
    V3((dx + w / 2) * k, y + (dy + h) * k, out + .04),
    c,
    place: put,
    finish: Finish.flat,
  );
  box(0, -.08, 1.86, 1.46, const Color(0xFF5A3E2B));
  box(0, 0, 1.7, 1.3, const Color(0xFFD9C6A0), .02);
  void figure(double dx, AvatarConfig c, {bool sad = false}) {
    box(dx, .12, .22, .34, c.pantsColor, .04);
    box(dx, .46, .3, .38, c.shirtColor, .05);
    box(dx, .84, .24, .24, c.skinColor, .06);
    box(dx, 1.02, .28, .1, c.hairColorValue, .07);
    if (sad) box(dx - .06, .86, .05, .09, const Color(0xFF6FB7E8), .09);
  }

  void house() {
    box(0, .34, 1.0, .6, const Color(0xFF8D7A6A), .03);
    box(0, .94, 1.16, .2, const Color(0xFF5E4A44), .03);
    box(-.28, .62, .18, .2, const Color(0xFF3E3A46), .035);
    box(.28, .62, .18, .2, const Color(0xFF3E3A46), .035);
  }

  switch (what) {
    case _Picture.house:
      house();
      figure(-.36, a);
      figure(.36, b);
    case _Picture.upstairs:
      // A bed, a window, and one of them alone.
      box(.3, .14, .8, .3, const Color(0xFF6D78A8), .03);
      box(-.5, .6, .4, .5, const Color(0xFF2C3252), .03);
      figure(-.2, a);
    case _Picture.crying:
      house();
      figure(.5, b, sad: true);
    case _Picture.empty:
      box(0, .14, 1.2, .34, const Color(0xFF8A5F6C), .03);
      box(0, .48, 1.2, .28, const Color(0xFF9B6C79), .03);
      box(0, .92, .9, .12, const Color(0xFFB3262E), .03);
    case _Picture.many:
      figure(-.3, a);
      figure(.3, b);
    case _Picture.glass:
      box(0, 0, 1.7, 1.3, const Color(0xFF26304E), .025);
      box(-.4, .1, .16, 1.1, const Color(0xFF3A466C), .03);
    case _Picture.pale:
      // Old glass, and two in it who are not in the room.
      box(0, 0, 1.7, 1.3, const Color(0xFF26304E), .025);
      for (final dx in [-.34, .34]) {
        box(dx, .06, .34, .66, const Color(0xFF7E98C4), .04);
        box(dx, .72, .28, .28, const Color(0xFFB4C8EA), .05);
        for (final e in [-.07, .07]) {
          box(dx + e, .82, .05, .07, const Color(0xFF141830), .06);
        }
      }
  }
  return Body(polys);
}

/// The same picture held up in both hands by [p], who looks at us or at it.
(Actor, Body) _houseHeld(
  Actor p,
  AvatarConfig a,
  AvatarConfig b,
  _Picture what, {
  double take = 1,
  double up = 0,
  double k = .62,
}) => _holdsUp(
  p,
  (at, face) => _framed(
    at.x + .06 * math.sin(face),
    at.y - .3,
    a,
    b,
    what,
    z: at.z + .06 * math.cos(face),
    k: k,
    r: face * .6,
  ),
  take: take,
  up: up,
);

/// How high somebody at [x] on the stairs of the hall is.
double _houseHigh(double x) =>
    ((x - _houseFoot) / (_houseTop - _houseFoot)).clamp(0.0, 1.0) * _houseUp;

/// Up the stairs from the foot to [to], between [t0] and [t1].
Actor _houseClimbs(
  AvatarConfig c,
  double from,
  double to,
  double t0,
  double t1,
  double t, {
  double? then,
  bool talk = false,
}) {
  final p = _walks(
    c,
    Offset(from, _houseStep),
    Offset(to, _houseStep),
    t0,
    t1,
    t,
    then: then,
    talk: talk,
  );
  return p.copyWith(pos: V3(p.pos.x, _houseHigh(p.pos.x) + .04, p.pos.z));
}

/// The door at the end of the landing, [open] from 0 to 1, and the light that
/// comes out from under it, as strong as [glow].
List<Body> _houseUpDoor({double open = 0, bool glow = false}) => [
  _prop(On('house_upleaf', .52, -3.3, y: _houseUp, r: -1.4 * open)),
  if (glow) _prop(const On('house_glow', 1.4, -3.0, y: _houseUp + .03)),
];

/// The pictures that go up along the stairs.
List<Body> _houseSteps(AvatarConfig a, AvatarConfig b) => [
  for (final (x, what) in const [
    (-5.2, _Picture.house),
    (-3.8, _Picture.many),
    (-2.2, _Picture.upstairs),
  ])
    _framed(x, _houseHigh(x) + 1.7, a, b, what, k: x == -2.2 ? .85 : .6),
];

// --- the sets -------------------------------------------------------------------------

/// The living room, with the fire and the photograph above it.
const _houseHearth = [
  On('house_mantel', 0, -3.1),
  On('sofa', -5.0, -1.4, r: .8),
  On('armchair', 3.6, -1.7, r: -.7),
  On('house_clock', 4.6, -3.2),
];

/// The other side of the same room, with the tall windows.
const _houseWindows = [
  On('house_drape', -2.6, -3.3),
  On('house_drape', 2.6, -3.3),
  On('dresser', 0, -3.0),
  On('readchair', -5.0, -2.0, r: .6),
  On('house_sheeted', 5.2, -1.9, r: -.5),
];

/// And the wall behind the sofa, which is bare.
const _houseBare = [
  On('sofa', 0, -2.8),
  On('cornerlamp', -2.6, -3.0),
  On('flowertable', 2.8, -2.9),
  On('house_clock', 4.8, -3.2),
  On('house_sheeted', -5.4, -1.8, r: .6),
];

const _houseStairs = [
  On('house_stairs', 0, 0),
  On('house_portrait', 5.6, -3.4, y: 2.0),
];

const _houseTable = [
  On('house_dining', 0, -.6),
  On('house_dial', 2.9, -3.4, y: 2.3),
];

const _houseWriting = [
  On('house_desk', 0, -.6),
  On('house_papers', -.7, -.5, y: 1.14, r: .2),
  On('bookstack', .5, -.8, y: 1.14, k: .7),
];

/// Where the two sleep.
const _houseBedroom = [
  On('bigbed', 0, _bedZ),
  On('nightstand', -2.7, -2.4),
  On('nightstand', 2.7, -2.4),
  On('nightwindow', 5.0, -3.38, k: 1.25),
  On('curtainviolet', 5.0, -3.26, k: 1.25),
];

const _houseHallway = [
  On('house_frontdoor', 0, -3.4),
  On('doormat', 0, -1.6),
  On('nightstand', -3.4, -3.0),
  On('house_case', 3.4, -2.6, r: .2),
  On('house_case', 4.3, -2.2, r: -.3, k: .8),
];

const _houseBelow = [
  On('house_grate', 0, -3.4, y: 3.2),
  On('stairs', 4.8, -2.9, r: 0),
  On('barrel', -1.9, -2.9),
  On('crate', 1.4, -2.9),
];

// --- the film -------------------------------------------------------------------------

final FilmShot _houseArrive = _houseShot(
  seconds: 27,
  light: _houseDusk,
  set: const [On('house_manor', 0, -6.6)],
  title: 'The House That Remembers',
  kicker: 'A scary film. No blood.',
  from: const Shot(.6, -2.2, .5, .1, 17, y: 3.8),
  to: const Shot(.6, -2.6, .05, .02, 10.5, y: 3.2),
  lines: const [
    FilmLine(6.8, '', '{a} and {b} found the house of their dreams.'),
    FilmLine(13, '', 'Big rooms, an old garden, a tiny price.'),
    FilmLine(19.2, '', 'Nobody asked why it was so cheap.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-5.0, 1.7),
        const Offset(.8, 0),
        3,
        13,
        t,
        then: 3.6,
      ),
      _walks(
        b,
        const Offset(-6.6, 2.2),
        const Offset(-1.0, .2),
        3,
        13,
        t,
        then: 2.6,
      ),
      // Whoever sold it does not stay for tea.
      if (t < 9.2)
        _walks(
          _passer(9),
          const Offset(1.4, -2.6),
          const Offset(8.6, -.4),
          0,
          7.4,
          t,
        ),
    ],
    bodies: [_prop(On('blackcar', 8.6 + 14 * _ease(10, 15, t), 1.2))],
  ),
);

final FilmShot _houseDoorstep = _houseShot(
  seconds: 24,
  light: _houseDusk,
  set: const [
    On('house_manor', 0, -6.6),
    On('house_case', -2.4, -.9, r: .2),
    On('house_case', 2.5, -1.1, r: -.3),
  ],
  from: const Shot(-.3, -.9, .4, .04, 4.4, y: 1.9),
  to: const Shot(.9, -2.4, -.15, .04, 10.2, y: 3.4),
  lines: const [
    FilmLine(1.1, 'b', 'It is ours. {a}, it is really ours.'),
    FilmLine(6.8, 'a', 'The seller gave me the key and drove away fast.'),
    FilmLine(13, 'b', 'What a hurry to be in.'),
    FilmLine(17.5, 'a', 'And nobody even counted the money.'),
  ],
  act: (t, a, b, who) {
    final two = _pairUp(a, b, t, who, z: -.8, gap: 2.3);
    final (me, key) = _inHands(two[0], 'house_key', drop: .42, r: -.25, k: .8);
    return _cut(
      actors: [
        me,
        two[1].copyWith(
          jump: .2 * math.sin(t * 6).abs() * _pulse(.4, 3.6, t),
          arms: 1.4 * _pulse(.4, 4, t),
        ),
      ],
      bodies: [
        key,
        // Up there nobody lives.
        if (t > 14.5) _prop(const On('house_awake', 4.0, -4.62, y: 5.2)),
      ],
    );
  },
);

final FilmShot _houseInside = _houseShot(
  seconds: 26,
  set: const [..._houseHearth, On('house_sheeted', -2.4, -2.2, r: .3)],
  from: const Shot(.8, -.8, .6, .2, 11.5, y: 2.1),
  to: const Shot(-.2, -.9, -.15, .12, 6.8, y: 1.8),
  lines: const [
    FilmLine(2.3, 'a', 'They left everything here.'),
    FilmLine(7.9, 'b', 'The chairs, the clock, even their slippers.'),
    FilmLine(14.1, 'a', 'Who leaves a whole home behind?'),
    FilmLine(19.8, 'b', 'Somebody who had to go very quickly.'),
  ],
  act: (t, a, b, who) {
    final (you, slippers) = _inHands(
      _walks(
        b,
        const Offset(-5.2, 1.6),
        const Offset(1.0, -.3),
        0,
        5.4,
        t,
        then: -.4,
        talk: who == 'b',
      ),
      'slippers',
      take: _ease(7.6, 9, t),
      drop: .1,
      r: 0,
      from: const On('slippers', 1.2, .6),
    );
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-7.0, 1.9),
          const Offset(-1.3, .1),
          0,
          5.4,
          t,
          then: .5,
          talk: who == 'a',
        ).copyWith(turn: -.6 * _pulse(6, 13, t)),
        you,
      ],
      bodies: [slippers, _framed(0, 2.5, a, b, _Picture.house, z: -2.9)],
    );
  },
);

final FilmShot _houseCoffee = _houseShot(
  seconds: 26,
  light: _houseKitchen,
  set: const [..._houseTable, On('house_cup', .1, -.2, y: 1.1)],
  from: const Shot(.1, -.5, .4, .6, 2.9, y: 1.55),
  to: const Shot(.4, -1.3, -.25, .15, 7.2, y: 2.0),
  lines: const [
    FilmLine(1.7, 'b', 'Look. A cup of coffee. Only half is gone.'),
    FilmLine(8.5, 'a', 'As if somebody just stood up.'),
    FilmLine(14.1, 'b', 'And the clock stopped. Seven minutes past three.'),
    FilmLine(20.3, 'a', 'We will wind it up tomorrow.'),
  ],
  act: (t, a, b, who) {
    final look = _ease(12.8, 14, t);
    return _cut(
      actors: [
        _stands(
          a,
          -1.0,
          -2.2,
          .3 + .9 * look,
          t,
          talk: who == 'a',
          bend: .2 * (1 - look),
          nod: .2 * (1 - look),
        ),
        _stands(
          b,
          1.1,
          -2.2,
          turnToward(-.3, 2.3, look),
          t,
          talk: who == 'b',
          bend: .24 * (1 - _ease(6, 8, t)),
          nod: .2 * (1 - look) - .15 * look,
          reach: 1.4 * _pulse(13.8, 19.4, t),
          left: 1,
          right: 0,
          seed: 2,
        ),
      ],
    );
  },
);

final FilmShot _housePhoto = _houseShot(
  seconds: 26,
  set: _houseHearth,
  from: const Shot(-1.6, -1.0, -.55, .16, 8.8, y: 2.0),
  to: const Shot(0, -2.9, .05, .02, 3.1, y: 2.95),
  lines: const [
    FilmLine(1.7, 'b', '{a}, come here. There is an old photograph.'),
    FilmLine(9, '', 'Two people stood in front of the house.'),
    FilmLine(15.3, '', 'It was brown with age, and soft at the corners.'),
    FilmLine(20.9, 'b', 'Look at them.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-4.4, 1.2),
        const Offset(-1.7, -1.5),
        3,
        7,
        t,
        then: 2.6,
      ),
      _stands(
        b,
        1.7,
        -1.5,
        -2.6 + .9 * _pulse(1, 6, t),
        t,
        talk: who == 'b',
        seed: 2,
      ),
    ],
    bodies: [_framed(0, 2.3, a, b, _Picture.house, z: -2.9, k: 1.15)],
  ),
);

final FilmShot _houseAlike = _houseShot(
  seconds: 25,
  set: _houseWindows,
  from: const Shot(-.75, .4, .2, .04, 2.5, y: 1.75),
  to: const Shot(0, -.3, -.35, .12, 6.4, y: 1.9),
  lines: const [
    FilmLine(1.1, 'b', 'One has my hair. One stands just like you.'),
    FilmLine(7.9, 'a', 'Old pictures always look like somebody.'),
    FilmLine(13.6, 'b', 'Those are the clothes we are wearing.'),
    FilmLine(19.2, 'a', 'Then they had good taste.'),
  ],
  act: (t, a, b, who) {
    final (me, photo) = _houseHeld(
      _stands(
        a,
        -.85,
        -.2,
        .12,
        t,
        talk: who == 'a',
        nod: .2 - .2 * _ease(18, 19.6, t),
        turn: .5 * _pulse(7, 12, t),
      ),
      a,
      b,
      _Picture.house,
    );
    return _cut(
      actors: [
        me,
        _stands(
          b,
          1.0,
          -.3,
          -.5,
          t,
          talk: who == 'b',
          turn: -.35 * _ease(12, 13.6, t),
          // Down along the own clothes.
          nod: .34 * _pulse(13, 18, t),
          seed: 2,
        ),
      ],
      bodies: [photo],
    );
  },
);

final FilmShot _houseEvening = _houseShot(
  seconds: 25,
  light: _houseHall,
  set: const [
    ..._houseStairs,
    On('boxes', 5.6, -.6),
    On('nightstand', 1.0, -1.2),
    On('house_phonelying', 1.0, -1.1, y: 1.1, k: .9),
    On('house_case', 3.9, .8, r: .4),
  ],
  from: const Shot(1.4, -1.0, .5, .14, 6.4, y: 1.9),
  to: const Shot(-1.8, -1.6, -.1, .18, 10.4, y: 2.8),
  lines: const [
    FilmLine(1.1, '', 'They unpacked until it was dark.'),
    FilmLine(7.3, 'b', 'I left my phone down here. I am too tired to care.'),
    FilmLine(15.3, 'a', 'Come. Our first night in our own house.'),
  ],
  shade: (t) => .4 * _ease(2, 20, t),
  act: (t, a, b, who) {
    final (me, crate) = _inHands(
      t < 11
          ? _walks(
              a,
              const Offset(-3.4, 1.9),
              const Offset(3.4, -.9),
              .4,
              7,
              t,
              // Turned round again before setting off to the stairs.
              then: turnToward(
                1.2,
                headingOf(const Offset(3.4, -.9), const Offset(2.0, -.1)),
                _ease(9.6, 11, t),
              ),
            )
          : _roams(
              a,
              const [
                (11.0, Offset(3.4, -.9)),
                (16.0, Offset(2.0, -.1)),
                (23.6, Offset(-3.8, -.6)),
              ],
              t,
              talk: who == 'a',
            ),
      'crate',
      take: 1 - _ease(8, 9.4, t),
      drop: .5,
      k: .62,
      from: const On('crate', 4.3, -1.3, k: .62),
    );
    return _cut(
      actors: [
        me,
        t < 17.4
            ? _stands(
                b,
                -.3,
                -1.2,
                1.35 - 1.3 * _ease(8.6, 10, t) - 1.5 * _ease(15.6, 17, t),
                t,
                talk: who == 'b',
                roll: .12 * _pulse(9, 14, t),
                seed: 2,
              )
            : _walks(
                b,
                const Offset(-.3, -1.2),
                const Offset(-6.6, -.6),
                17.4,
                23,
                t,
              ),
      ],
      bodies: [crate, ..._houseUpDoor(), ..._houseSteps(a, b)],
    );
  },
);

final FilmShot _houseSleep = _houseShot(
  seconds: 25,
  light: _houseBed,
  set: _houseBedroom,
  gloom: .35,
  from: const Shot(.6, -.6, -.6, .46, 9.0, y: 1.8),
  to: const Shot(0, -1.5, .1, .82, 4.4, y: 1.6),
  flash: (t) => _bolted(t, 5.5),
  lines: const [
    FilmLine(2.3, 'b', 'Do you hear that? The house is breathing.'),
    FilmLine(9, 'a', 'Old wood. It moves at night.'),
    FilmLine(14.7, 'b', 'Goodnight, {a}.'),
    FilmLine(19.2, 'a', 'Goodnight.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _inBed(a, -.8, t, talk: who == 'a', blink: _ease(21, 22, t)),
      _inBed(
        b,
        .8,
        t,
        talk: who == 'b',
        blink: _ease(17.4, 18, t),
        turn: .4 * math.sin(t * 1.3) * _pulse(1, 8, t),
      ),
    ],
    bodies: [_quilt()],
  ),
);

/// Both in bed, [up] how far {a} has sat up, with the phone from the
/// nightstand in the hand when [phone] is 1. {b} sleeps.
Moment _awake(
  double t,
  AvatarConfig a,
  AvatarConfig b,
  String who,
  double up, {
  double turn = 0,
  double phone = 1,
}) {
  final (me, lit) = _inHands(
    _inBed(
      a,
      -.8,
      t,
      up: up,
      talk: who == 'a',
      blink: up > .1 ? 0 : 1,
      turn: turn,
    ),
    'house_phone',
    take: phone,
    drop: .25,
    up: .1,
    r: .15,
    from: const On('house_phone', -2.6, -2.1, y: 1.14, r: .3),
  );
  return _cut(
    actors: [
      phone > 0 ? me : _inBed(a, -.8, t, up: up, blink: up > .1 ? 0 : 1),
      _inBed(b, .8, t, blink: 1),
    ],
    bodies: [_quilt(), lit],
  );
}

final FilmShot _houseMessage = _houseShot(
  seconds: 27,
  light: _houseBed,
  set: _houseBedroom,
  gloom: .5,
  from: const Shot(-2.3, -1.9, .35, .22, 2.6, y: 1.7),
  to: const Shot(-.5, -1.2, -.2, .24, 5.4, y: 1.9),
  chat: const [
    FilmLine(
      10.2,
      'b',
      'Whatever happens, don\u2019t open the upstairs bedroom.',
    ),
  ],
  lines: const [
    FilmLine(1.1, '', 'At seven minutes past three, a phone woke {a}.'),
    FilmLine(9, '', 'A message from {b}.'),
    FilmLine(19.2, 'a', 'Upstairs?'),
  ],
  act: (t, a, b, who) => _awake(
    t,
    a,
    b,
    who,
    _ease(3, 5, t),
    phone: _ease(5.4, 7, t),
    turn: -.3 * _pulse(5, 7.4, t),
  ),
);

final FilmShot _houseBeside = _houseShot(
  seconds: 25,
  light: _houseBed,
  set: _houseBedroom,
  gloom: .55,
  nerves: .15,
  from: const Shot(-.7, -1.7, .6, .1, 2.9, y: 2.2),
  to: const Shot(.5, -1.2, -.3, .4, 5.0, y: 1.6),
  lines: const [
    FilmLine(2.3, '', '{a} looked to the side.'),
    FilmLine(
      6.8,
      '',
      '{b} was there, fast asleep, both hands under the pillow.',
    ),
    FilmLine(13.6, 'a', 'Your phone is downstairs.'),
    FilmLine(19.2, '', '{a} did not sleep again.'),
  ],
  act: (t, a, b, who) => _awake(t, a, b, who, 1, turn: .8 * _ease(2, 3.4, t)),
);

final FilmShot _houseAsk = _houseShot(
  seconds: 26,
  light: _houseKitchen,
  set: const [
    ..._houseTable,
    On('chair', -2.5, -.6, r: 1.3),
    On('chair', 2.5, -.6, r: -1.3),
    On('teacup', .4, -.4, y: 1.1),
  ],
  from: const Shot(1.2, -.8, .6, .14, 7.8, y: 1.9),
  to: const Shot(-1.2, -.5, -.3, .08, 4.4, y: 1.9),
  lines: const [
    FilmLine(1.1, 'a', 'Did you send me a message last night?'),
    FilmLine(7.3, 'b', 'At three in the morning? I was asleep.'),
    FilmLine(13.6, 'a', 'It has your name. It has your picture.'),
    FilmLine(19.8, 'b', '{a}, I did not send it.'),
  ],
  act: (t, a, b, who) {
    final (me, phone) = _inHands(
      _sits(a, -2.5, -.6, .95, t, talk: who == 'a', seed: 1),
      'house_phone',
      drop: .2,
      up: .1,
      r: -.6,
    );
    // {b} gets up and comes round the table to see for themselves.
    final you = t < 9.5
        ? _stands(
            b,
            2.4,
            -.57,
            turnToward(
              -1.3,
              headingOf(const Offset(2.4, -.57), const Offset(1.9, -2.1)),
              _ease(8.2, 9.5, t),
            ),
            t,
            y: .74 * (1 - _ease(7, 8.2, t)),
            sit: 1 - _ease(7, 8.2, t),
            knee: 1 - _ease(7, 8.2, t),
            talk: who == 'b',
            seed: 2,
          )
        : _roams(
            b,
            const [
              (9.5, Offset(2.4, -.57)),
              (11.0, Offset(1.9, -2.1)),
              (14.4, Offset(-1.2, -2.1)),
            ],
            t,
            then: -.8,
            talk: who == 'b',
          );
    return _cut(actors: [me, you], bodies: [phone]);
  },
);

final FilmShot _houseUpstairs = _houseShot(
  seconds: 26,
  light: _houseHall,
  set: _houseStairs,
  from: const Shot(-2.2, -1.0, -.5, .06, 11, y: 3.2),
  to: const Shot(.9, -2.7, .2, 0, 5.0, y: 4.5),
  lines: const [
    FilmLine(1.7, '', 'Upstairs there was one bedroom. The door was closed.'),
    FilmLine(9, 'b', 'Is that the room?'),
    FilmLine(13.6, 'a', 'It is only a door.'),
    FilmLine(18.6, 'b', 'Then let it stay one.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _houseClimbs(a, -4.4, .1, .6, 8.4, t, then: 2.2, talk: who == 'a'),
      _houseClimbs(b, -6.2, -1.6, .8, 8.8, t, then: 1.3, talk: who == 'b'),
    ],
    bodies: [
      ..._houseUpDoor(glow: t > 16),
      ..._houseSteps(a, b),
    ],
  ),
);

final FilmShot _houseSecond = _houseShot(
  seconds: 26,
  light: _houseBed,
  set: _houseBedroom,
  gloom: .4,
  nerves: .25,
  from: const Shot(3.6, -1.6, .35, .06, 3.4, y: 2.1),
  to: const Shot(1.6, -.8, -.35, .2, 8.0, y: 2.0),
  flash: (t) => _bolted(t, 3.4) + _bolted(t, 20.4),
  chat: const [FilmLine(6.8, 'b', 'You opened it last time.')],
  lines: const [
    FilmLine(1.1, '', 'The next night. Seven minutes past three.'),
    FilmLine(11.9, 'a', 'Last time? We have never been here before.'),
    FilmLine(19.2, '', 'Above them, a floorboard answered.'),
  ],
  act: (t, a, b, who) {
    final (me, phone) = _inHands(
      _stands(
        a,
        3.7,
        -1.9,
        -.15,
        t,
        talk: who == 'a',
        nod: .2 - .55 * _ease(19, 20.2, t),
        turn: -.4 * _pulse(12, 17, t),
      ),
      'house_phone',
      drop: .25,
      up: .06,
      r: .1,
    );
    return _cut(
      actors: [me, _inBed(b, .8, t, blink: 1)],
      bodies: [
        _quilt(),
        phone,
        // Dust from between the boards.
        if (t > 19.4)
          for (var i = 0; i < 5; i++)
            _prop(
              On(
                'house_dust',
                2.2 + i * .5,
                -1.0 + (i % 2) * .7,
                y: math.max(0, 5.0 - (t - 19.4 - i * .3).clamp(0, 9) * 1.5),
              ),
            ),
      ],
    );
  },
);

final FilmShot _houseChair = _houseShot(
  seconds: 25,
  light: _houseHall,
  set: const [..._houseStairs, On('armchair', -3.0, .2, r: 2.9)],
  from: const Shot(-2.6, -.2, -.5, .3, 5.0, y: 1.7),
  to: const Shot(-1.0, -1.2, .3, .16, 9.8, y: 2.6),
  lines: const [
    FilmLine(1.1, '', 'In the morning, small things were wrong.'),
    FilmLine(7.3, 'b', 'The chair was over there. By the clock.'),
    FilmLine(13.6, 'a', 'I did not touch it.'),
    FilmLine(18.1, 'b', 'It is facing the stairs.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(4.6, .8),
        const Offset(.9, .2),
        8,
        12.4,
        t,
        then: -1.3,
        talk: who == 'a',
      ),
      _stands(
        b,
        -.9,
        -.4,
        turnToward(
          turnToward(-1.2, 1.2, _ease(6.4, 7.4, t)),
          -2.4,
          _ease(16.6, 18, t),
        ),
        t,
        talk: who == 'b',
        reach: 1.4 * (_pulse(7.2, 12, t) + _pulse(18, 23, t)),
        left: 0,
        seed: 2,
      ),
    ],
    bodies: [..._houseUpDoor(), ..._houseSteps(a, b)],
  ),
);

final FilmShot _houseChanged = _houseShot(
  seconds: 26,
  light: _houseNight,
  set: _houseHearth,
  nerves: .2,
  from: const Shot(0, -2.9, -.25, .02, 3.0, y: 2.95),
  to: const Shot(0, -1.6, .35, .12, 6.8, y: 2.1),
  lines: const [
    FilmLine(1.1, 'a', 'The photograph. {b}, it changed.'),
    FilmLine(7.9, '', 'Now only {b} stood outside the house.'),
    FilmLine(14.1, '', 'And {b} was crying.'),
    FilmLine(19.2, 'b', 'That is me. When was I crying?'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        -1.7,
        -1.3,
        turnToward(2.7, .9, _ease(16, 17.4, t)),
        t,
        talk: who == 'a',
        reach: 1.3 * _pulse(.4, 6, t),
        right: 0,
      ),
      _walks(
        b,
        const Offset(4.4, .8),
        const Offset(1.7, -1.3),
        1.4,
        6,
        t,
        then: turnToward(-2.7, -.8, _ease(18, 19.4, t)),
        talk: who == 'b',
      ),
    ],
    bodies: [_framed(0, 2.3, a, b, _Picture.crying, z: -2.9, k: 1.15)],
  ),
);

final FilmShot _houseUpPicture = _houseShot(
  seconds: 26,
  light: _houseHallNight,
  set: _houseStairs,
  from: const Shot(-4.0, -1.8, .55, .06, 9.0, y: 2.6),
  to: const Shot(-2.4, -2.9, -.1, .02, 5.0, y: 4.1),
  lines: const [
    FilmLine(1.1, '', 'There were more of them. On every step.'),
    FilmLine(7.9, 'b', 'This one is you. In the room upstairs.'),
    FilmLine(14.7, 'a', 'I have not been in that room.'),
    FilmLine(20.3, 'b', 'Not yet.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _houseClimbs(a, -6.4, -3.6, 1.6, 7, t, then: 1.9, talk: who == 'a'),
      _houseClimbs(b, -4.6, -1.0, .6, 6.4, t, then: -1.9, talk: who == 'b'),
    ],
    bodies: [..._houseUpDoor(glow: true), ..._houseSteps(a, b)],
  ),
);

final FilmShot _houseLast = _houseShot(
  seconds: 27,
  light: _houseNight,
  set: _houseBare,
  nerves: .3,
  gloom: .15,
  from: const Shot(-.5, .5, -.25, .06, 2.8, y: 1.8),
  to: const Shot(0, -1.0, .15, .1, 7.8, y: 2.7),
  lines: const [
    FilmLine(1.1, '', 'The last photograph showed this room, empty.'),
    FilmLine(8.5, '', 'Then they saw the wall behind them.'),
    FilmLine(20.3, '', 'ONE OF YOU MUST REMAIN.'),
  ],
  act: (t, a, b, who) {
    final round = _ease(8.4, 9.8, t);
    final (me, photo) = _houseHeld(
      _stands(a, -1.15, -.1, turnToward(.2, 2.3, round), t, nod: .2),
      a,
      b,
      _Picture.empty,
    );
    return _cut(
      actors: [
        me,
        _stands(
          b,
          1.35,
          -.1,
          turnToward(-.4, -2.3, round),
          t,
          nod: .14 * (1 - round),
          bend: -.1 * round,
          seed: 2,
        ),
      ],
      bodies: [
        photo,
        if (t >= 9)
          _painted(
            const ['ONE OF YOU', 'MUST REMAIN'],
            4.5,
            -3.35,
            dot: .13,
            color: const Color(0xFFD8343C),
            shown: _ease(9, 17, t),
          ),
      ],
    );
  },
);

final FilmShot _houseRecords = _houseShot(
  seconds: 27,
  light: _houseStudy,
  set: _houseWriting,
  from: const Shot(.4, -.8, -.55, .3, 8.6, y: 1.8),
  to: const Shot(-.4, -.8, .25, .14, 3.9, y: 1.9),
  lines: const [
    FilmLine(1.1, '', 'In a drawer they found letters and old newspapers.'),
    FilmLine(8.5, 'a', 'A young couple lived here. Then they were gone.'),
    FilmLine(15.3, 'b', 'What were their names?'),
    FilmLine(20.3, 'a', 'Somebody scratched them out.'),
  ],
  act: (t, a, b, who) {
    final (me, paper) = _inHands(
      _stands(a, -.7, -1.8, .15, t, talk: who == 'a', nod: .2),
      'house_paper',
      take: _ease(3, 4.6, t),
      drop: .62,
      up: .12,
      r: 0,
      from: const On('house_paper', -1.0, -1.35, y: .2),
    );
    return _cut(
      actors: [
        me,
        _walks(
          b,
          const Offset(4.4, .4),
          const Offset(1.2, -1.9),
          1,
          6,
          t,
          then: -.7,
          talk: who == 'b',
        ),
      ],
      bodies: [paper],
    );
  },
);

final FilmShot _houseRule = _houseShot(
  seconds: 26,
  light: _houseStudy,
  set: const [
    On('sofa', 1.6, -1.9, r: -.2),
    On('fire', -2.0, -2.9),
    On('house_papers', 1.4, .4, r: .4),
    On('house_papers', .2, .9, r: -.3),
    On('coffee', -2.6, .3),
  ],
  gloom: .1,
  from: const Shot(1.4, -.4, .55, .06, 3.2, y: 1.8),
  to: const Shot(-.2, -.8, -.35, .2, 7.4, y: 1.8),
  lines: const [
    FilmLine(1.1, 'b', 'Listen. This was written long ago.'),
    FilmLine(
      6,
      'b',
      '\u201cThe house takes two, and never gives two back.\u201d',
    ),
    FilmLine(14.7, 'a', 'That is only a scary story.'),
    FilmLine(20.3, 'b', 'It frightens me.'),
  ],
  act: (t, a, b, who) {
    final (you, book) = _inHands(
      _sits(b, 1.7, -1.6, -.15, t, talk: who == 'b', nod: .12),
      'house_book',
      take: 1 - _ease(19, 20.2, t),
      drop: .24,
      r: 0,
      from: const On('house_book', 1.7, -.95, y: 1.0),
    );
    return _cut(
      actors: [
        // Up and down before the fire.
        _roams(
          a,
          const [
            (2.0, Offset(-3.4, -.9)),
            (6.0, Offset(-1.2, -.9)),
            (7.6, Offset(-1.2, -.9)),
            (11.0, Offset(-3.2, -.8)),
            (12.4, Offset(-3.2, -.8)),
            (15.4, Offset(-.9, -.6)),
          ],
          t,
          then: .9,
          talk: who == 'a',
        ),
        you,
      ],
      bodies: [book],
    );
  },
);

final FilmShot _houseLeave = _houseShot(
  seconds: 25,
  light: _houseHallNight,
  set: const [..._houseStairs, On('boxes', 5.8, -.8)],
  gloom: .1,
  from: const Shot(-1.8, -1.6, .5, .1, 9.4, y: 2.8),
  to: const Shot(0, .1, -.1, .06, 4.2, y: 1.9),
  lines: const [
    FilmLine(1.1, 'a', 'We are leaving. Now. Both of us.'),
    FilmLine(7.3, 'b', 'What about our things?'),
    FilmLine(12.4, 'a', 'Let the house keep them.'),
    FilmLine(18.1, 'b', 'Do not let go of my hand.'),
  ],
  shade: (t) => .5 * _flicker(t, 6),
  act: (t, a, b, who) {
    // The suitcase stays where it falls.
    final (you, bag) = _inHands(
      _walks(
        b,
        const Offset(4.4, -1.2),
        const Offset(.9, -.2),
        4,
        8,
        t,
        then: -.7,
        talk: who == 'b',
      ),
      'house_case',
      take: 1 - _ease(12.6, 13.4, t),
      drop: .7,
      k: .7,
      r: 0,
      from: const On('house_case', .9, .75, k: .7, r: -.4),
    );
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-6.4, -.6),
          const Offset(-.9, -.2),
          .4,
          6,
          t,
          then: .7,
          talk: who == 'a',
        ),
        you,
      ],
      bodies: [
        bag,
        ..._houseUpDoor(glow: t > 7.5),
        ..._houseSteps(a, b),
      ],
    );
  },
);

/// The two go through the front door, which is opened for them.
Moment _through(double t, AvatarConfig a, AvatarConfig b, String who) => _cut(
  actors: [
    _walks(
      a,
      const Offset(.85, 2.6),
      const Offset(.85, -1.2),
      6,
      13,
      t,
      talk: who == 'a',
    ),
    _walks(
      b,
      const Offset(-.85, 2.6),
      const Offset(-.85, -1.2),
      6,
      13,
      t,
      talk: who == 'b',
    ),
  ],
  bodies: [_door(0, _ease(2.4, 5, t), z: -3.15)],
);

final FilmShot _houseFrontDoor = _houseShot(
  seconds: 25,
  light: _houseHallNight,
  set: _houseHallway,
  from: const Shot(.6, -.8, .55, .16, 9.0, y: 2.2),
  to: const Shot(0, -2.4, -.05, .14, 5.4, y: 2.3),
  lines: const [
    FilmLine(1.1, '', 'The front door opened easily.'),
    FilmLine(6.8, 'b', 'I can see the garden.'),
    FilmLine(13.6, 'a', 'Together. On three.'),
    FilmLine(18.6, '', 'One. Two. Three.'),
  ],
  shade: (t) => _ease(21, 23, t),
  act: _through,
);

final FilmShot _houseSameRoom = _houseShot(
  seconds: 26,
  light: _houseNight,
  set: const [..._houseHearth, On('doormat', 0, 1.4)],
  gloom: .1,
  nerves: .3,
  from: const Shot(0, .8, .3, .04, 3.6, y: 2.0),
  to: const Shot(.4, -1.0, -.35, .2, 10.4, y: 2.2),
  lines: const [
    FilmLine(2.3, '', 'They stepped out into their own living room.'),
    FilmLine(9, 'b', 'No. We went OUT. I felt the wind.'),
    FilmLine(15.8, 'a', 'Then we try the back door.'),
    FilmLine(20.9, '', 'The back door. The windows. The cellar.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _roams(
        a,
        const [
          (0.0, Offset(-.9, .6)),
          (2.0, Offset(-.9, .6)),
          (5.0, Offset(-2.2, -.6)),
          (16.6, Offset(-2.2, -.6)),
          (22.0, Offset(-7.0, 1.4)),
        ],
        t,
        talk: who == 'a',
      ).copyWith(turn: .8 * math.sin(t * 1.4) * _pulse(5, 15, t)),
      _stands(
        b,
        .9,
        .6,
        t < 14
            ? -.3 + 2.6 * _ease(3, 5, t) * (1 - _ease(8, 9.4, t))
            : turnToward(-.3, -1.6, _ease(15, 16, t)),
        t,
        talk: who == 'b',
        arms: .9 * _pulse(9, 13, t),
        seed: 2,
      ),
    ],
    bodies: [_framed(0, 2.3, a, b, _Picture.empty, z: -2.9, k: 1.15)],
  ),
);

final FilmShot _houseEveryExit = _houseShot(
  seconds: 26,
  light: _houseCellar,
  set: _houseBelow,
  gloom: .15,
  from: const Shot(1.4, -1.2, -.5, .2, 9.4, y: 2.2),
  to: const Shot(-.2, -.9, .3, .1, 4.4, y: 1.9),
  lines: const [
    FilmLine(1.1, '', 'Every way out led back inside.'),
    FilmLine(7.3, 'b', 'It knows what we are going to do.'),
    FilmLine(13.6, 'a', 'How could a house know that?'),
    FilmLine(19.2, 'b', 'Maybe it has seen us do it.'),
  ],
  shade: (t) => .6 * _flicker(t, 18),
  act: (t, a, b, who) {
    final (you, lamp) = _inHands(
      _walks(
        b,
        const Offset(4.4, .8),
        const Offset(.9, -.7),
        1,
        6,
        t,
        then: -.6,
        talk: who == 'b',
      ),
      'lantern',
      drop: .3,
      k: 1.4,
    );
    return _cut(
      actors: [
        // Up at the bars, then down again.
        if (t < 9.4)
          _stands(
            a,
            -.9,
            -1.9,
            turnToward(_pi, 0, _ease(8, 9.2, t)),
            t,
            arms: 2.4 * _pulse(.2, 7.4, t) * (.92 + .08 * math.sin(t * 6)),
            jump: .16 * math.sin(t * 3).abs() * _pulse(.2, 7, t),
          )
        else
          _walks(
            a,
            const Offset(-.9, -1.9),
            const Offset(-.9, -.8),
            9.4,
            11,
            t,
            then: .6,
            talk: who == 'a',
          ),
        you,
      ],
      bodies: [lamp],
    );
  },
);

final FilmShot _houseBack = _houseShot(
  seconds: 26,
  light: _houseNight,
  set: const [
    On('house_mantel', 0, -3.1),
    On('cushions', -4.4, -1.8),
    On('house_back', -2.4, .9, r: .5, k: .7),
    On('house_back', 2.6, 1.0, r: -.4, k: .7),
    On('house_back', 2.5, -1.7, r: -.2, k: .9),
    On('house_back', -2.6, -1.7, r: .3, k: .9),
    On('readchair', 5.2, -1.8, r: -.7),
  ],
  from: const Shot(.9, .2, -.4, .12, 3.0, y: 1.5),
  to: const Shot(0, -.6, .3, .26, 7.0, y: 1.6),
  lines: const [
    FilmLine(1.1, 'b', 'There is writing on the back of the pictures.'),
    FilmLine(7.9, 'b', 'Dates. This one is forty years old.'),
    FilmLine(14.7, 'a', 'Then it is not showing what will happen.'),
    FilmLine(20.9, 'b', 'It is showing what already did.'),
  ],
  act: (t, a, b, who) {
    final (you, back) = _inHands(
      _sits(b, .95, -.4, -.35, t, y: .1, talk: who == 'b', nod: .14),
      'house_back',
      drop: .3,
      up: .05,
      r: .2,
      k: .8,
    );
    return _cut(
      actors: [
        _sits(
          a,
          -1.05,
          -.4,
          .5,
          t,
          y: .1,
          talk: who == 'a',
          turn: .3 * _pulse(7, 13, t) - .5 * _pulse(14, 19, t),
          seed: 1,
        ),
        you,
      ],
      bodies: [back],
    );
  },
);

/// Where the pictures behind the wallpaper hang.
const _houseHung = [
  (0.0, 2.2, 1.0),
  (-2.3, 1.8, .85),
  (2.3, 1.9, .85),
  (-2.2, 3.3, .7),
  (2.3, 3.4, .7),
  (0.0, 3.95, .7),
  (-4.3, 2.3, .85),
  (4.3, 2.4, .85),
];

/// The same two, again and again, the first [many] of them.
List<Body> _gallery(AvatarConfig a, AvatarConfig b, int many) => [
  for (final (i, (x, y, k)) in _houseHung.take(many).indexed)
    _framed(
      x,
      y,
      a,
      b,
      i == 0 || i.isOdd ? _Picture.many : _Picture.house,
      k: k,
    ),
];

final FilmShot _houseRemembers = _houseShot(
  seconds: 28,
  light: _houseGallery,
  gloom: .1,
  from: const Shot(0, -3.0, .4, .04, 3.6, y: 2.8),
  to: const Shot(0, -1.8, -.25, .1, 8.6, y: 2.6),
  lines: const [
    FilmLine(1.1, '', 'The house was not telling the future.'),
    FilmLine(7.9, '', 'It was remembering.'),
    FilmLine(14.1, '', 'Behind the wallpaper hung the same two faces.'),
    FilmLine(21.5, '', 'Again, and again, and again.'),
  ],
  act: (t, a, b, who) {
    final many = 1 + ((t - 6) * .5).floor().clamp(0, 7);
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-5.6, .6),
          const Offset(-2.6, -.8),
          7,
          13,
          t,
          then: 2.5,
        ),
        _walks(
          b,
          const Offset(5.6, .6),
          const Offset(2.6, -.8),
          7.4,
          13.4,
          t,
          then: -2.5,
        ),
      ],
      bodies: [
        ..._gallery(a, b, many),
        // The paper comes off where the next ones are.
        for (final (i, (x, y, k)) in _houseHung.indexed)
          if (i > 0 && t < 8 + i * 2.0 + 1.4)
            _housePeel(x, y, k, ((t - 6.6 - i * 2.0) / 1.4).clamp(0.0, 1.0)),
      ],
    );
  },
);

/// A strip of wallpaper over the place ([x], [y]), [k] big, that has rolled
/// down as far as [off].
Body _housePeel(double x, double y, double k, double off) {
  final polys = <Poly>[];
  final top = y + 1.4 * k, low = y - .1 * k;
  final at = top - (top - low) * off;
  if (off < 1) {
    addBox(
      polys,
      V3(x - .95 * k, low, -3.24),
      V3(x + .95 * k, at, -3.2),
      const Color(0xFF6C4A6C),
    );
  }
  if (off > 0) {
    addBox(
      polys,
      V3(x - .95 * k, at - .12, -3.22),
      V3(x + .95 * k, at + .12, -3.0),
      const Color(0xFFD8C6D0),
    );
  }
  return Body(polys);
}

final FilmShot _houseWereUs = _houseShot(
  seconds: 26,
  light: _houseGallery,
  gloom: .1,
  from: const Shot(.2, -.6, -.55, .14, 7.4, y: 2.1),
  to: const Shot(0, -.3, .15, .02, 3.4, y: 2.1),
  lines: const [
    FilmLine(1.1, 'a', 'The couple who disappeared.'),
    FilmLine(6.8, 'b', 'That was us.'),
    FilmLine(11.9, 'a', 'We have lived here before.'),
    FilmLine(17.5, 'b', 'And every time, we forgot.'),
  ],
  act: (t, a, b, who) {
    final round = _ease(4.6, 6.2, t), later = _ease(10, 11.6, t);
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-2.1, -.8),
          const Offset(-.95, -.7),
          0,
          2.4,
          t,
          then: turnToward(2.3, .35, later),
          talk: who == 'a',
        ).copyWith(turn: .3 * _ease(17, 18.4, t)),
        _walks(
          b,
          const Offset(2.1, -.8),
          const Offset(.95, -.7),
          0,
          2.4,
          t,
          then: turnToward(-2.3, -.35, round),
          talk: who == 'b',
        ).copyWith(nod: .16 * _ease(20, 22, t)),
      ],
      bodies: _gallery(a, b, 8),
    );
  },
);

final FilmShot _houseWho = _houseShot(
  seconds: 26,
  light: _houseNight,
  set: _houseWindows,
  gloom: .15,
  from: const Shot(-.4, .2, .5, .06, 3.2, y: 1.9),
  to: const Shot(0, -1.0, -.3, .12, 7.4, y: 2.2),
  flash: (t) => _bolted(t, 7.6) + _bolted(t, 17.4),
  chat: const [
    FilmLine(9, 'b', 'Whatever happens, don\u2019t open the upstairs bedroom.'),
    FilmLine(12.4, 'b', 'You opened it last time.'),
  ],
  lines: const [
    FilmLine(1.1, 'a', 'Then who is sending the messages?'),
    FilmLine(15.8, 'b', 'We are. The ones who did not get out.'),
    FilmLine(21.5, 'b', 'They are trying to save us.'),
  ],
  act: (t, a, b, who) {
    final look = _ease(14.4, 15.8, t);
    final (me, phone) = _inHands(
      _stands(
        a,
        -1.5,
        -.6,
        turnToward(.4, 2.6, look),
        t,
        talk: who == 'a',
        nod: .2 * (1 - look),
      ),
      'house_phone',
      drop: .25,
      up: .06,
      r: .1,
    );
    return _cut(
      actors: [
        me,
        _stands(
          b,
          1.5,
          -.6,
          turnToward(-.7, -2.5, look),
          t,
          talk: who == 'b',
          seed: 2,
        ),
      ],
      bodies: [
        phone,
        // In the old glass there are two as well.
        _framed(0, 2.4, a, b, t > 14 ? _Picture.pale : _Picture.glass, k: 1.2),
      ],
    );
  },
);

final FilmShot _houseWall = _houseShot(
  seconds: 27,
  light: _houseBed,
  set: const [
    On('bigbed', 0, _bedZ),
    On('nightstand', -2.7, -2.4),
    On('house_niche', 3.7, -3.4, y: .5),
    On('nightwindow', 6.3, -3.38),
    On('curtainviolet', 6.3, -3.26),
  ],
  gloom: .35,
  nerves: .2,
  from: const Shot(-.6, -.9, -.5, .24, 9.4, y: 1.8),
  to: const Shot(3.4, -2.5, .2, .1, 3.7, y: 1.6),
  lines: const [
    FilmLine(1.1, '', 'That night the other side of the bed was empty.'),
    FilmLine(7.9, '', 'Something ticked behind the bedroom wall.'),
    FilmLine(14.7, '', '{a} pulled a loose board, and there it was.'),
    FilmLine(20.9, '', 'An old recorder, full of dust.'),
  ],
  act: (t, a, b, who) {
    final off = _ease(14.4, 15.8, t);
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-3.0, 1.6),
          const Offset(2.3, -1.9),
          2,
          9,
          t,
          then: 2.2,
        ).copyWith(
          reach: 1.2 * _pulse(12.6, 17, t),
          bend: .2 * _ease(10, 11.6, t),
          nod: .14 * _ease(17, 18, t),
        ),
      ],
      bodies: [
        _quilt(),
        if (t > 14.6)
          _prop(
            On('house_recorder', 3.7, -3.5 + .6 * _ease(15, 17, t), y: .85),
          ),
        _prop(const On('house_board', 4.1, -3.28, y: .5)),
        _prop(
          On(
            'house_board',
            3.28 - .5 * off,
            -3.28 + .9 * off,
            y: .5 * (1 - off),
            r: .5 * off,
          ),
        ),
      ],
    );
  },
);

final FilmShot _houseTape = _houseShot(
  seconds: 28,
  light: _houseStudy,
  set: const [
    On('house_desk', 0, -.6),
    On('house_recorder', -.3, -.4, y: 1.14, k: 1.1),
  ],
  gloom: .2,
  nerves: .3,
  from: const Shot(-.2, -.3, .5, .14, 2.8, y: 1.75),
  to: const Shot(.2, -.9, -.4, .16, 6.8, y: 2.0),
  flash: (t) => .6 * _bolted(t, 12.6),
  lines: const [
    FilmLine(1.1, '', '{a} pressed play, and knew the voice at once.'),
    FilmLine(7.3, 'The voice', 'If you are listening, we have failed again.'),
    FilmLine(
      13.6,
      'The voice',
      'Don\u2019t trust the photographs or the house.',
    ),
    FilmLine(20.3, 'The voice', 'And don\u2019t let me go upstairs alone.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        -.2,
        -1.9,
        .1,
        t,
        nod: .24 - .3 * _ease(20, 21.4, t),
        bend: .22 * (1 - _ease(8, 10, t)),
        turn: .7 * _pulse(13.6, 18, t),
        reach: .9 * _pulse(-.4, 1.6, t),
        left: 0,
      ),
    ],
  ),
);

final FilmShot _houseCalls = _houseShot(
  seconds: 26,
  light: _houseHallNight,
  set: _houseStairs,
  gloom: .2,
  nerves: .35,
  from: const Shot(-2.6, -.6, .5, .04, 11.4, y: 3.0),
  to: const Shot(.6, -2.6, -.25, -.02, 5.4, y: 4.4),
  lines: const [
    FilmLine(2.3, 'b', '{a}? I am upstairs. Come and see.'),
    FilmLine(9, 'a', '{b}! Do not move. I am coming.'),
    FilmLine(15.8, '', '{a} knew what the voice had said.'),
    FilmLine(20.9, '', '{a} went up alone.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      if (t < 13)
        _roams(
          a,
          const [
            (4.0, Offset(2.4, .8)),
            (10.0, Offset(-6.4, .2)),
            (12.6, Offset(-6.1, _houseStep)),
          ],
          t,
          then: _pi / 2,
          talk: who == 'a',
        )
      else
        _houseClimbs(a, -6.1, .4, 13.2, 23.4, t, then: 2.4),
    ],
    bodies: [
      ..._houseUpDoor(open: .75 * _ease(1, 5, t), glow: true),
      ..._houseSteps(a, b),
    ],
  ),
);

final FilmShot _houseLate = _houseShot(
  seconds: 25,
  light: _houseAttic,
  set: const [
    On('house_mirrorglass', 1.6, -3.3),
    On('house_sheeted', -1.4, -2.8, r: .2),
  ],
  gloom: .25,
  nerves: .2,
  from: const Shot(.6, -1.0, -.5, .18, 9.0, y: 2.0),
  to: const Shot(.3, -.2, .15, .18, 4.6, y: 1.6),
  shade: (t) => t > 16.5
      ? _ease(17.2, 18, t) * (1 - _ease(19.4, 21.4, t))
      : math.max(.9 * _flicker(t, 6), .9 * _flicker(t, 12)),
  lines: const [
    FilmLine(2.3, '', 'The room upstairs was empty.'),
    FilmLine(9, '', 'Right behind {a}, the same voice whispered.'),
    FilmLine(14.7, 'The voice', 'It is already too late.'),
  ],
  act: (t, a, b, who) => _cut(
    // When it is light again nobody is there, and the phone still shines.
    bodies: [
      if (t > 18.4) _prop(const On('house_phonelying', .2, -1.2, k: 1.3)),
    ],
    actors: [
      if (t < 18.4)
        _stands(
          a,
          -.2,
          .2,
          0,
          t,
          turn: .8 * math.sin(t) * _pulse(1.6, 6, t) + .5 * _ease(15, 16.4, t),
        ),
      // With each time the light goes, somebody is nearer: {a} as well.
      if (t > 6.6 && t < 18.4)
        _stands(
          _HouseShade(a),
          t < 12.6 ? 2.6 : 1.1,
          t < 12.6 ? -2.3 : -1.1,
          -.5,
          t,
        ),
    ],
  ),
);

/// Somebody who did not get out: the same, but grey as an old photograph.
class _HouseShade extends AvatarConfig {
  _HouseShade(AvatarConfig c)
    : super(
        skin: 8,
        hair: c.hair,
        hairColor: 5,
        shirt: 7,
        pants: 9,
        body: c.body,
        face: c.face,
        top: c.top,
        bottom: c.bottom,
        shoes: c.shoes,
      );
}

final FilmShot _houseWelcome = _houseShot(
  seconds: 25,
  set: const [
    ..._houseHearth,
    On('lowtable', 0, .2),
    On('house_cup', -.5, .2, y: .62),
    On('house_phone', .5, .2, y: .62, r: -.3, k: 1.25),
  ],
  from: const Shot(0, -2.9, .15, .02, 2.8, y: 3.0),
  to: const Shot(.2, -.7, -.4, .22, 8.2, y: 1.8),
  chat: const [FilmLine(10.2, 'b', 'Welcome home.')],
  lines: const [
    FilmLine(1.1, '', 'In the morning, a new photograph hung on the wall.'),
    FilmLine(15.8, '', '3:07. New message received.'),
  ],
  shade: (t) => t < 1.5 ? 0 : _ease(22.4, 24.8, t),
  act: (t, a, b, who) =>
      _cut(bodies: [_framed(0, 2.3, a, b, _Picture.many, z: -2.9, k: 1.15)]),
);

final _theHouse = Film(
  'house',
  'The House That Remembers',
  'Scary',
  'A cheap old house, a photograph of two strangers who look like you, and a '
      'message at seven past three. Scary, without blood.',
  const Color(0xFF6B4F7A),
  [
    _houseArrive,
    _houseDoorstep,
    _houseInside,
    _houseCoffee,
    _housePhoto,
    _houseAlike,
    _houseEvening,
    _houseSleep,
    _houseMessage,
    _houseBeside,
    _houseAsk,
    _houseUpstairs,
    _houseSecond,
    _houseChair,
    _houseChanged,
    _houseUpPicture,
    _houseLast,
    _houseRecords,
    _houseRule,
    _houseLeave,
    _houseFrontDoor,
    _houseSameRoom,
    _houseEveryExit,
    _houseBack,
    _houseRemembers,
    _houseWereUs,
    _houseWho,
    _houseWall,
    _houseTape,
    _houseCalls,
    _houseLate,
    _houseWelcome,
    _credits('The House That Remembers', const [
      'The house: itself',
      'The clock still says seven past three',
    ]),
  ],
  parts: [
    (_houseArrive, 'A Cheap House'),
    (_houseInside, 'Everything Left Behind'),
    (_housePhoto, 'The Photograph'),
    (_houseSleep, 'Seven Past Three'),
    (_houseAsk, 'I Did Not Send It'),
    (_houseSecond, 'Last Time'),
    (_houseChair, 'Small Wrong Things'),
    (_houseLast, 'One Must Remain'),
    (_houseRecords, 'The Couple Before'),
    (_houseFrontDoor, 'The Way Out'),
    (_houseBack, 'What It Remembers'),
    (_houseWall, 'The Recording'),
    (_houseCalls, 'Upstairs'),
  ],
);
