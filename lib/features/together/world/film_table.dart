part of 'films.dart';

// --- Table Number Seven ------------------------------------------------------------
//
// Two old people, one small restaurant, every Friday. The memories are written
// on the backs of old bills, which the waiters keep. The clues are there before
// the twist: the same ring on both, and writing when the other looks away.

// --- the two, grown old ---------------------------------------------------------------

/// One of the two with grey hair and glasses. Skin, hair style and the number
/// of the hair colour stay, so they are still known for who they are; only the
/// colour that is painted is grey. The mark in [props] is no photo prop: it
/// only keeps the drawing of the old one apart from the young one.
class _TableOld extends AvatarConfig {
  _TableOld(
    AvatarConfig c, {
    required super.top,
    required super.shirt,
    required super.pants,
  }) : super(
         skin: c.skin,
         hair: c.hair,
         hairColor: c.hairColor,
         extras: 1 << 5,
         body: c.body,
         face: c.face,
         bottom: 8,
         shoes: c.shoes,
         props: c.props | (1 << 50),
       );

  @override
  Color get hairColorValue => const Color(0xFFD6D6D6);
}

AvatarConfig _tableOldA(AvatarConfig a) =>
    _TableOld(a, top: 2, shirt: 17, pants: 16);
AvatarConfig _tableOldB(AvatarConfig b) =>
    _TableOld(b, top: 13, shirt: 21, pants: 9);

// --- the others -----------------------------------------------------------------------

const _tableWaiter = AvatarConfig(
  skin: 3,
  hair: 1,
  hairColor: 0,
  shirt: 6,
  pants: 0,
  top: 13,
);
const _tableSam = AvatarConfig(
  skin: 0,
  hair: 3,
  hairColor: 2,
  shirt: 6,
  pants: 3,
  body: 2,
);
const _tableNurse = AvatarConfig(
  skin: 5,
  hair: 12,
  hairColor: 0,
  shirt: 10,
  pants: 9,
  body: 1,
);

const _tableCook = AvatarConfig(
  skin: 4,
  hair: 3,
  hairColor: 0,
  shirt: 6,
  pants: 16,
  top: 13,
);

// --- light and places -----------------------------------------------------------------
//
// The restaurant is seen from two sides: toward its windows, and from the
// windows toward the bar and the door. Then {a} sits on the right.

const _tableDusk = _Light(
  0x2B3164,
  0xE9A27C,
  0x6E6470,
  0x665C68,
  dark: true,
  stars: .15,
);
const _tableNight = _Light(
  0x0E1430,
  0x4A4478,
  0x6E6470,
  0x665C68,
  dark: true,
  stars: .5,
);
const _tableGrey = _Light(0x6F7C96, 0xC2C6D2, 0x7E7C86, 0x76747E);
const _tableRoom = _Light(
  0x3A1E22,
  0x7A4038,
  0x8A5A3C,
  0x80523A,
  wall: 'table_wall',
);
const _tableBar = _Light(
  0x3A1E22,
  0x7A4038,
  0x8A5A3C,
  0x80523A,
  wall: 'table_barwall',
);
const _tableLate = _Light(
  0x141022,
  0x2E2038,
  0x8A5A3C,
  0x80523A,
  wall: 'table_nightwall',
  dark: true,
);
const _tableLateBar = _Light(
  0x141022,
  0x2E2038,
  0x8A5A3C,
  0x80523A,
  wall: 'table_barnightwall',
  dark: true,
);
const _tableHome = _Light(
  0x141022,
  0x2E2038,
  0x8A6A4C,
  0x80623E,
  wall: 'table_homewall',
  dark: true,
);
const _tableHall = _Light(
  0xF6E2C0,
  0xFFF0D8,
  0xC9A27A,
  0xBF9870,
  wall: 'table_hallwall',
);
const _tableBall = _Light(
  0x2A1E4A,
  0x5A3A6E,
  0xA9805E,
  0x9F7656,
  wall: 'table_ballwall',
  dark: true,
);
const _tableKitchen = _Light(
  0xBFD4CF,
  0xE4EFEA,
  0x9AA6A8,
  0x8E9A9C,
  wall: 'table_kitchenwall',
);
const _tableDream = _Light(0x8FC6E8, 0xFFE2B0, 0x6FAE68, 0x67A460);
const _tableRiver = _Light(0x62B8F0, 0xE8F6FF, 0x7CBB62, 0x74B35C);

_Walls _tableWalls(int wall, int dado, [int? stripe]) =>
    _Walls(8.8, -3.6, 7.5, wall, dado, 0x3A2622, 0x3E2418, stripe: stripe);

_Place? _tablePlace(FilmShot s) {
  bool has(String id) => s.set.any((o) => o.id == id);
  if (has('table_front')) return _tableStreetPlace;
  if (has('table_corner')) return _tableLostPlace;
  if (has('table_bank')) return _tableRiverPlace;
  if (has('table_littlehouse')) return _tableDreamPlace;
  if (has('table_hallwall')) return _tableHallPlace;
  if (has('table_ballwall')) return _tableBallPlace;
  if (has('table_homewall')) return _tableHomePlace;
  if (has('table_kitchenwall')) return _tableKitchenPlace;
  if (has('table_nightwall')) return _tableLatePlace;
  if (has('table_barnightwall')) return _tableLateBarPlace;
  if (has('table_barwall')) return _tableBarPlace;
  if (has('table_wall')) return _tableRoomPlace;
  return null;
}

final _tableStreetPlace = _Place(
  'tableStreet',
  things: const [
    On('table_streetlamp', -5.2, -2.4),
    On('table_streetlamp', 6.4, -2.4),
    On('table_streetlamp', -11.0, -2.4),
    On('table_streetlamp', 12.0, -2.4),
    On('table_tub', -4.3, -3.6),
    On('table_tub', .9, -3.6),
    On('table_tub', 4.4, -3.6),
    On('chalkboard', 1.5, -2.6, r: .3),
    On('fcafe', -10.4, -7.0),
    On('fhouse2', 10.0, -7.0),
    On('fhouse1', 16.6, -7.2),
    On('fhouse1', -17.0, -7.2),
    On('oak', -7.4, -3.2, k: .9),
    On('oak', 8.2, -3.2, k: .9),
    On('parkbench', -8.8, -3.0),
    On('mailbox', 5.4, -3.4),
    On('hydrant', -6.2, -1.4),
    On('bike', 7.0, -3.9),
    On('stringlights', -1.4, -2.7, k: 1.5),
    On('trash', -4.6, -1.8),
  ],
  patches: const [
    (-24, -4.6, 24, 2.2, 0x9A8E94),
    (-24, 2.2, 24, 2.45, 0xC9BFB6),
    (-24, 2.45, 24, 11, 0x4C4654),
    (-20, 6.6, -17, 6.8, 0xD8D2C8),
    (-14, 6.6, -11, 6.8, 0xD8D2C8),
    (-8, 6.6, -5, 6.8, 0xD8D2C8),
    (-2, 6.6, 1, 6.8, 0xD8D2C8),
    (4, 6.6, 7, 6.8, 0xD8D2C8),
    (10, 6.6, 13, 6.8, 0xD8D2C8),
  ],
  glows: const [
    (-1.4, -3.2, 3.4, 0xFFC97A, .5),
    (2.6, -3.0, 1.8, 0xFFC97A, .4),
    (-5.2, -2.2, 2.6, 0xFFD890, .34),
    (6.4, -2.2, 2.6, 0xFFD890, .34),
    (-11, -2.2, 2.6, 0xFFD890, .34),
  ],
  far: (s) => _town(s, at: 18, tall: 9, lit: s.dark ? .6 : 0),
);

/// Every corner of this town looks like the one before.
final _tableLostPlace = _Place(
  'tableLost',
  things: const [
    On('fhouse2', -11.0, -6.4),
    On('fhouse1', 10.6, -6.4),
    On('oak', -8.0, -2.6),
    On('oak', 7.8, -2.6),
    On('table_streetlamp', -4.2, -2.2),
    On('table_streetlamp', 4.2, -2.2),
    On('hedge', -6.4, -3.4),
    On('hedge', 6.6, -3.4),
    On('mailbox', 2.8, -3.0),
    On('trash', -2.9, -3.0),
    On('parkbench', 8.6, -.6, r: -1.2),
  ],
  patches: const [
    (-24, -4.0, 24, 2.6, 0x9A8E94),
    (-24, 2.6, 24, 2.85, 0xC9BFB6),
    (-24, 2.85, 24, 11, 0x4C4654),
    (-3.2, 1.0, -.8, 1.8, 0x8AA0BC),
    (2.2, -.8, 4.6, 0, 0x8AA0BC),
    (-6.8, -1.6, -5.0, -.9, 0x8AA0BC),
  ],
  glows: const [
    (0, .2, 2.8, 0xFFD890, .5),
    (-4.2, -2.0, 2.6, 0xFFD890, .4),
    (4.2, -2.0, 2.6, 0xFFD890, .4),
  ],
  far: (s) => _town(s, at: 16, tall: 10, lit: .35),
);

const _tableWindowSide = [
  On('nightwindow', -4.2, -3.38, k: 1.25),
  On('nightwindow', 4.2, -3.38, k: 1.25),
  On('sconce', -2.3, -3.36, y: .5),
  On('sconce', 2.3, -3.36, y: .5),
  On('sconce', -6.4, -3.36, y: .5),
  On('sconce', 6.4, -3.36, y: .5),
  On('painting', 7.6, -3.36, k: .8, y: .6),
  On('painting', -7.6, -3.36, k: .8, y: .6),
  On('floorplant', -8.0, -2.7),
  On('floorplant', 8.0, -2.7),
  On('floorplant', 2.5, -3.0, k: .8),
  On('floorplant', -2.5, -3.0, k: .8),
  On('table_lamp', 0, .2),
  On('table_lamp', -5.0, -1.5),
  On('table_lamp', 5.0, -1.5),
  // Along the sides.
  On('piano', -8.1, 1.0, r: _pi / 2),
  On('painting', -8.6, 1.0, y: .8, r: _pi / 2),
  On('plates', -8.6, 3.2, y: .3, r: _pi / 2),
  On('cabinet', -8.3, 3.4, r: _pi / 2),
  On('sconce', -8.6, -.8, y: .5, r: _pi / 2),
  On('records', 8.6, 1.0, y: .2, r: -_pi / 2),
  On('cabinet', 8.3, 1.2, r: -_pi / 2),
  On('sconce', 8.6, -.8, y: .5, r: -_pi / 2),
  On('coats', 8.6, 3.4, y: .3, r: -_pi / 2),
];

final _tableRoomPlace = _Place(
  'tableRoom',
  walls: _tableWalls(0x9C3F3A, 0x5A2E24, 0xAA4B42),
  things: _tableWindowSide,
  patches: [
    ..._tiles(8.8, -3.6, 1.1, 0xD2A97E, 0x935F3E),
    ..._carpet(0, .4, 2.7, 1.8, 0x7A2A38, 0xE8C47A),
  ],
  glows: const [
    (0, .5, 3.2, 0xFFD890, .5),
    (-5, -1.2, 2.4, 0xFFD890, .4),
    (5, -1.2, 2.4, 0xFFD890, .4),
  ],
);

final _tableLatePlace = _Place(
  'tableLate',
  walls: _tableWalls(0x7A3A44, 0x4A2A2C, 0x86434C),
  things: [
    for (final o in _tableWindowSide)
      if (o.id != 'table_lamp' || o.x == 0) o,
  ],
  patches: [
    ..._tiles(8.8, -3.6, 1.1, 0xC09A74, 0x86583C),
    ..._carpet(0, .4, 2.7, 1.8, 0x7A2A38, 0xE8C47A),
  ],
  glows: const [(0, .5, 3.6, 0xFFD890, .6)],
);

const _tableBarSide = [
  On('menuboard', -2.6, -3.36, y: .7),
  On('sconce', -6.5, -3.36, y: .8),
  On('sconce', -3.95, -3.36, y: .8),
  On('coats', -7.6, -3.36, y: .4),
  On('floorplant', -3.8, -2.9),
  On('floorplant', 8.0, -2.8),
  On('painting', 7.6, -3.36, k: .8, y: .8),
  On('table_barlamp', .6, -1.9),
  On('table_barlamp', 2.4, -1.9),
  On('table_barlamp', 4.2, -1.9),
  On('stool', 2.0, -.95),
  On('stool', 3.4, -.95),
  On('stool', 4.8, -.95),
  On('table_lamp', 0, .9),
  On('umbrellas', -6.6, -2.8),
  // Along the sides.
  On('painting', -8.6, .6, y: .8, r: _pi / 2),
  On('boothseat', -8.1, .8, r: _pi / 2),
  On('sconce', -8.6, -1.4, y: .5, r: _pi / 2),
  On('photos', -8.6, 3.4, y: .8, r: _pi / 2),
  On('floorplant', -8.1, 2.8),
  On('photos', 8.6, .8, y: .8, r: -_pi / 2),
  On('boothseat', 8.1, .8, r: -_pi / 2),
  On('sconce', 8.6, -1.4, y: .5, r: -_pi / 2),
  On('cabinet', 8.3, 3.4, r: -_pi / 2),
];

final _tableBarPlace = _Place(
  'tableBar',
  walls: _tableWalls(0x2F6A62, 0x5A2E24, 0x3A786E),
  things: _tableBarSide,
  patches: [
    ..._tiles(8.8, -3.6, 1.1, 0xD2A97E, 0x935F3E),
    ..._carpet(0, .8, 2.7, 1.8, 0x7A2A38, 0xE8C47A),
  ],
  glows: const [
    (0, .9, 3.2, 0xFFD890, .5),
    (2.4, -1.2, 3.4, 0xFFC97A, .5),
    (-5.2, -2.6, 2.2, 0xFFD890, .4),
  ],
);

final _tableLateBarPlace = _Place(
  'tableLateBar',
  walls: _tableWalls(0x2A5458, 0x4A2A2C, 0x336064),
  things: _tableBarSide,
  patches: [
    ..._tiles(8.8, -3.6, 1.1, 0xC09A74, 0x86583C),
    ..._carpet(0, .8, 2.7, 1.8, 0x7A2A38, 0xE8C47A),
  ],
  glows: const [(0, .9, 3.2, 0xFFD890, .5), (2.0, -1.2, 3.6, 0xFFC97A, .6)],
);

/// Where the bills are read again at night, in a small flat.
final _tableHomePlace = _Place(
  'tableHome',
  walls: const _Walls(
    6.8,
    -3.6,
    5.6,
    0x5C6E92,
    0x44506E,
    0x3A4560,
    0x2E2A34,
    stripe: 0x647699,
  ),
  things: const [
    On('nightwindow', 3.3, -3.38),
    On('curtainsun', 3.3, -3.28),
    On('tallbooks', -5.6, -2.9),
    On('cornerlamp', 1.7, -2.8),
    On('guestbed', 5.1, -1.2),
    On('fridge', -6.0, .6, r: _pi / 2),
    On('wallclock', 5.4, -3.36, y: .4),
    On('coats', -6.6, 2.6, y: .2, r: _pi / 2),
    On('floorplant', 6.0, 1.6),
    On('table_lamp', 0, 0, y: -.9),
    On('slippers', 3.2, .6, r: .4),
    On('photos', 6.6, .6, y: .4, r: -_pi / 2),
    On('painting', -6.6, .6, y: 1.4, r: _pi / 2),
    On('bookstack', -3.9, -2.4, r: .3),
  ],
  patches: [
    ..._boards(6.8, -3.6, 0x9A744E, 0x8E6A46, 0x6A4A30),
    ..._carpet(0, .6, 3.0, 1.7, 0x3F5A8A, 0xD8C08A),
  ],
  glows: const [(0, .6, 3.2, 0xFFD890, .6), (1.7, -2.4, 2.4, 0xFFE2A8, .4)],
);

final _tableHallPlace = _Place(
  'tableHall',
  walls: _tableWalls(0xF6C9B8, 0xFFF1E0, 0xFAD6C8),
  things: const [
    On('daywindow', -5.4, -3.38),
    On('curtainrose', -5.4, -3.26, y: .3),
    On('daywindow', 5.4, -3.38),
    On('curtainrose', 5.4, -3.26, y: .3),
    On('grandpiano', -7.2, -.6, r: .7),
    On('longtable', 7.0, -.4, r: _pi / 2),
    On('giftstack', 7.4, 2.2),
    On('flowertub', -8.0, -2.8),
    On('flowertub', 8.0, -2.8),
    On('balloons', 6.8, -2.6),
    On('balloons', -6.8, -2.7),
    On('balloons', 7.9, 2.9),
    On('banner', -8.6, 2.0, r: _pi / 2),
    On('banner', 8.6, 2.0, r: -_pi / 2),
    On('daywindow', -8.6, 1.4, r: _pi / 2),
    On('curtainrose', -8.5, 1.4, y: .3, r: _pi / 2),
    On('daywindow', 8.6, .6, r: -_pi / 2),
    On('curtainrose', 8.5, .6, y: .3, r: -_pi / 2),
  ],
  patches: [
    ..._boards(8.8, -3.6, 0xD9A56C, 0xCF9C64, 0xA97A48),
    ..._carpet(0, .6, 4.4, 2.2, 0xF4C6CF, 0xFFF3E4),
  ],
);

final _tableBallPlace = _Place(
  'tableBall',
  walls: _tableWalls(0x7A4A78, 0x5A3660, 0x865584),
  things: const [
    On('nightwindow', -5.4, -3.38, k: 1.25),
    On('nightwindow', 5.4, -3.38, k: 1.25),
    On('sconce', -3.2, -3.36, y: .5),
    On('sconce', 3.2, -3.36, y: .5),
    On('grandpiano', -7.2, -.6, r: .7),
    On('flowertub', -8.0, -2.8),
    On('flowertub', 8.0, -2.8),
    On('balloons', 7.2, -2.6),
    On('balloons', -6.8, -2.7),
    On('banner', -8.6, 2.0, r: _pi / 2),
    On('banner', 8.6, 2.0, r: -_pi / 2),
    On('sconce', -8.6, .4, y: .5, r: _pi / 2),
    On('sconce', 8.6, .4, y: .5, r: -_pi / 2),
    On('giftstack', 7.6, 1.8),
    On('table_lamp', -3.4, -.4, y: .4),
    On('table_lamp', 3.4, -.4, y: .4),
    On('table_lamp', 0, -.4, y: .4),
  ],
  patches: [
    ..._boards(8.8, -3.6, 0xD9A56C, 0xCF9C64, 0xA97A48),
    ..._carpet(0, .6, 4.4, 2.2, 0xC46A8A, 0xFFE2B0),
  ],
  glows: const [
    (0, .6, 3.8, 0xFFD890, .6),
    (-4, -1, 2.6, 0xFF9AC0, .4),
    (4, -1, 2.6, 0xFF9AC0, .4),
  ],
);

final _tableKitchenPlace = _Place(
  'tableKitchen',
  walls: _tableWalls(0xA9D2C8, 0xF4F7F2, 0xB8DDD3),
  things: const [
    On('window', -6.4, -3.38, k: 1.1),
    On('curtainsun', -6.4, -3.28, k: 1.1),
    On('hangpots', 1.6, -3.36, y: 1.2),
    On('table_shelf', -2.8, -3.3),
    On('wallclock', 6.7, -3.36, y: 1.0),
    On('rack', -8.0, .6, r: _pi / 2),
    On('fridge', -8.1, 2.8, r: _pi / 2),
    On('veg', 8.0, .6, r: -_pi / 2),
    On('table_shelf', 8.5, .6, y: .4, r: -_pi / 2),
    On('table_shelf', -8.5, .8, y: .4, r: _pi / 2),
    On('barrel', 8.0, 2.9),
    On('crate', 7.0, 3.2, r: .3, k: .8),
    On('trash', -7.6, -1.6),
    On('striplight', -3, -.4, y: 1.6),
    On('striplight', 3, -.4, y: 1.6),
  ],
  patches: _tiles(8.8, -3.6, .9, 0xE8ECE6, 0x7FA8A8),
);

final _tableRiverPlace = _Place(
  'tableRiver',
  things: const [
    On('oak', -7.6, -3.6),
    On('oak', 8.2, -4.0),
    On('oak', -11.0, -1.4),
    On('cherry', 11.4, -2.0),
    On('fhouse1', 13.0, -9.0),
    On('fhome', -14.0, -9.0),
    On('reeds', -3.7, 2.6),
    On('reeds', 3.9, -4.2),
    On('reeds', 3.8, 3.4),
    On('reeds', -3.8, -4.6),
    On('wildflowers', -6.2, 2.2),
    On('wildflowers', 6.4, 2.6),
    On('wildflowers', -8.4, .8),
    On('bush', 6.6, -4.8),
    On('rocks', -3.4, 4.4, k: .5),
    On('rocks', 3.2, .8, k: .45),
    On('fence', -9.0, -5.0),
    On('fence', 7.4, -5.4),
    On('picnic', -7.0, 3.4),
    On('bike', -5.8, -3.4, r: .5),
    On('dog', 7.4, 2.2, r: -.8),
  ],
  patches: const [
    (-4.6, -30, 4.6, 12, 0xD9C48C),
    (-3.9, -30, 3.9, 12, 0x3F9FD6),
    (-2.4, -30, -1.6, 12, 0x62B6E4),
    (.6, -30, 1.2, 12, 0x62B6E4),
    (2.6, -30, 3.0, 12, 0x86CBEE),
  ],
  far: (s) => [
    ..._hills(s, 0x7DB87A, high: 5),
    ..._wood(s, const [0x4F9A5A, 0x67AE64, 0x86C07A], at: 15),
  ],
  moves: (t, s) => _clouds(t),
);

final _tableDreamPlace = _Place(
  'tableDream',
  things: const [
    On('table_apple', -4.4, -2.6),
    On('table_apple', 6.6, -3.4, k: .8),
    On('table_tub', 4.6, -1.4),
    On('table_tub', -1.0, -1.6),
    On('pine', -8.5, -4.5),
    On('pine', 9.6, -4.2),
    On('oak', -11.4, -3.0),
    On('fence', -5.6, -4.6),
    On('fence', -8.0, -.8),
    On('fence', 7.6, -.8),
    On('mailbox', 3.4, .4),
    On('wildflowers', -3.0, 1.2),
    On('wildflowers', 4.8, 1.6),
    On('tulips', -6.0, .2),
    On('picnic', -4.4, 2.8, r: .3),
    On('bush', 5.0, -3.6),
    On('birdbath', -2.8, -2.2),
    On('swing', -7.2, 1.2, r: .5),
    On('cat', 3.0, -1.0, r: -.5, k: .7),
  ],
  patches: const [
    (1.2, -2.0, 2.4, 9, 0xE4CFA2),
    (-6.4, -1.2, -2.2, .2, 0x86C27C),
  ],
  far: (s) => [
    ..._hills(s, 0x7FB97C, high: 4.5),
    ..._wood(s, const [0x5EA465, 0x74B56C, 0xA5CB7E], at: 16),
  ],
  moves: (t, s) => _clouds(t),
);

// --- the props ------------------------------------------------------------------------

List<Box> _tableCloth(double w, double d, int skirt) => [
  _b(0, 0, w - .06, d - .06, .1, 1.04, skirt),
  _b(0, 0, w, d, .86, .3, 0xF6EFE4),
  _b(0, 0, w + .04, d + .04, 1.14, .06, 0xFFFFFF),
  for (final s in [-1.0, 1.0]) ...[
    _b(s * w * .3, 0, .1, d + .05, .87, .27, skirt),
    _b(0, s * d * .28, w + .05, .1, .87, .27, skirt),
  ],
];

final _tableProps = <String, List<Box>>{
  'table_wall': [
    _b(0, 0, 26, .3, 0, 9, 0x9C3F3A),
    _b(0, .2, 26, .1, 0, 1.2, 0x5A2E24),
    _b(0, .24, 26, .08, 1.2, .1, 0xC99A5A),
  ],
  'table_nightwall': [
    _b(0, 0, 26, .3, 0, 9, 0x7A3A44),
    _b(0, .2, 26, .1, 0, 1.2, 0x4A2A2C),
    _b(0, .24, 26, .08, 1.2, .1, 0xA88046),
  ],
  'table_barwall': [
    _b(0, 0, 26, .3, 0, 9, 0x2F6A62),
    _b(0, .2, 26, .1, 0, 1.2, 0x5A2E24),
    _b(0, .24, 26, .08, 1.2, .1, 0xC99A5A),
  ],
  'table_barnightwall': [
    _b(0, 0, 26, .3, 0, 9, 0x2A5458),
    _b(0, .2, 26, .1, 0, 1.2, 0x4A2A2C),
    _b(0, .24, 26, .08, 1.2, .1, 0xA88046),
  ],
  'table_homewall': [
    _b(0, 0, 26, .3, 0, 7, 0x5C6E92),
    _b(0, .2, 26, .1, 0, 1.1, 0x44506E),
  ],
  'table_hallwall': [
    _b(0, 0, 26, .3, 0, 9, 0xF6C9B8),
    _b(0, .2, 26, .1, 0, 1.2, 0xFFF1E0),
  ],
  'table_ballwall': [
    _b(0, 0, 26, .3, 0, 9, 0x7A4A78),
    _b(0, .2, 26, .1, 0, 1.2, 0x5A3660),
  ],
  'table_kitchenwall': [
    _b(0, 0, 26, .3, 0, 9, 0xA9D2C8),
    _b(0, .2, 26, .1, 0, 1.8, 0xF4F7F2),
    for (var i = 0; i < 12; i++)
      _b(-8.4 + i * 1.5, .26, .05, .02, 0, 1.8, 0xC9D8D2),
  ],
  // A small table with a cloth down to the floor: that is where the knees are.
  'table_table': _tableCloth(1.5, 1.2, 0xB23A44),
  'table_guesttable': [
    ..._tableCloth(1.4, 1.1, 0x2F6A62),
    _b(0, -.1, .12, .12, 1.2, .26, 0xFFF3C4),
    _b(0, -.1, .06, .06, 1.46, .12, 0xFFB02E, true),
    for (final s in [-1.0, 1.0]) ...[
      _b(s * .42, .12, .4, .36, 1.2, .03, 0xFFFFFF),
      _b(s * .42, .12, .22, .2, 1.23, .1, s < 0 ? 0xD9713C : 0x7FBF3F),
      _b(s * .3, -.24, .14, .14, 1.2, .24, s < 0 ? 0xC73E52 : 0xF2B84B),
    ],
  ],
  // After closing time: two chairs upside down on a table.
  'table_chairsup': [
    ..._tableCloth(1.4, 1.1, 0x2F6A62),
    for (final s in [-1.0, 1.0]) ...[
      _b(s * .36, 0, .58, .6, 1.2, .1, 0x9A6A43),
      _b(s * .66, 0, .08, .6, .5, .74, 0x8A5A34),
      for (final (x, z) in [(-.22, -.24), (.22, -.24), (-.22, .24), (.22, .24)])
        _b(s * .36 + x, z, .08, .08, 1.3, .7, 0x7A4F2E),
    ],
  ],
  'table_cup': [
    _b(0, 0, .42, .4, 0, .04, 0xEDEFF5),
    _b(0, 0, .26, .26, .04, .26, 0xFFFFFF),
    _b(0, 0, .2, .2, .29, .02, 0xB56A2C),
    _b(.17, 0, .08, .06, .1, .14, 0xFFFFFF),
    _b(0, 0, .27, .27, .13, .06, 0x4F78D0),
  ],
  'table_pot': [
    _b(0, 0, .4, .36, 0, .32, 0x4F78D0),
    _b(0, 0, .26, .24, .32, .07, 0x3F62B4),
    _b(0, 0, .09, .09, .39, .08, 0xFFF3C4),
    _b(.28, 0, .18, .09, .16, .09, 0x4F78D0),
    _b(-.27, 0, .07, .07, .07, .22, 0x3F62B4),
  ],
  // The number of the table, big enough to be read across the room.
  'table_seven': [
    _b(0, 0, .3, .2, 0, .05, 0x5A3A24),
    _b(0, 0, .05, .05, .05, .16, 0x5A3A24),
    _b(0, 0, .56, .05, .2, .6, 0xFFF3C4),
    _b(0, .035, .34, .02, .64, .09, 0x8A2030),
    _b(.1, .035, .09, .02, .51, .13, 0x8A2030),
    _b(.03, .035, .09, .02, .39, .13, 0x8A2030),
    _b(-.04, .035, .09, .02, .27, .13, 0x8A2030),
  ],
  // Old bills, a small pile of them.
  'table_bills': [
    _b(.04, .03, .56, .44, 0, .03, 0xE5D6B0),
    _b(-.04, -.01, .56, .44, .03, .03, 0xF1E6C6),
    _b(0, 0, .56, .44, .06, .03, 0xFFF6DC),
    for (final z in [-.14, -.05, .04, .13])
      _b(-.04, z, .38, .028, .09, .006, 0x6A5A4A),
  ],
  // The box the waiters keep them in.
  'table_box': [
    _b(0, 0, .72, .5, 0, .32, 0xB07A4A),
    _b(0, 0, .76, .54, .32, .05, 0x7A4F2E),
    _b(-.15, 0, .26, .36, .37, .12, 0xFFF6DC),
    _b(.17, .02, .24, .34, .37, .08, 0xE5D6B0),
    _b(0, .26, .34, .02, .08, .18, 0xFFF6DC),
    _b(0, .275, .16, .01, .13, .08, 0xB3262E),
  ],
  // The bar, and what stands and hangs behind it.
  'table_bar': [
    _b(0, 0, 6.4, .7, 0, 1.16, 0x6B3A24),
    _b(0, 0, 6.6, .9, 1.16, .12, 0xC98A4E),
    _b(0, .38, 6.4, .05, .16, .1, 0xE8C45A),
    for (var i = 0; i < 7; i++)
      _b(-2.7 + i * .9, .37, .7, .04, .34, .68, 0x7F4A2E),
    _b(2.4, 0, .9, .6, 1.28, .7, 0xB9C2CC),
    _b(2.4, .31, .5, .04, 1.4, .3, 0x3A3F4A),
    _b(2.4, .32, .12, .04, 1.78, .1, 0xFF5C5C, true),
    _b(-2.5, 0, .6, .5, 1.28, .06, 0xFFFFFF),
    _b(-2.5, 0, .44, .36, 1.34, .24, 0x8A4A2B),
    _b(-2.5, 0, .3, .24, 1.58, .08, 0xFFB3CE),
    for (final x in [1.2, 1.5, 1.35])
      _b(x, x == 1.35 ? -.2 : .1, .2, .2, 1.28, .2, 0xFFFFFF),
  ],
  'table_bottles': [
    for (final y in [1.8, 2.9, 4.0]) ...[
      _b(0, 0, 6.4, .4, y, .08, 0x8A5A34),
      _b(0, -.16, 6.2, .04, y + .9, .05, 0xFFE2A8, true),
    ],
    for (var i = 0; i < 15; i++) ...[
      _b(
        -2.95 + i * .42,
        0,
        .2,
        .2,
        2.98,
        .46 + (i % 3) * .1,
        const [0x3E8A55, 0xC7503C, 0xE8B23A, 0x5CB6D9, 0x8A4FC0][i % 5],
      ),
      _b(-2.95 + i * .42, 0, .08, .08, 3.44 + (i % 3) * .1, .16, 0xF1E6C6),
    ],
    for (var i = 0; i < 12; i++)
      _b(
        -2.9 + i * .52,
        0,
        .28,
        .28,
        1.88,
        .3,
        i % 3 == 0 ? 0x4F78D0 : 0xFFFFFF,
      ),
    for (var i = 0; i < 8; i++)
      _b(
        -2.8 + i * .8,
        0,
        .5,
        .3,
        4.08,
        .36,
        const [0xC9A27A, 0x7A4F2E, 0xE5D6B0][i % 3],
      ),
  ],
  'table_barlamp': [
    _b(0, 0, .04, .04, 4.3, 3.2, 0x2A2420),
    _b(0, 0, .5, .5, 4.0, .34, 0xE8B23A),
    _b(0, 0, .28, .28, 3.9, .12, 0xFFF3C4, true),
  ],
  // The way in, with the evening behind its glass.
  'table_door': [
    _b(-1.15, 0, .3, .3, 0, 3.7, 0x8A2030),
    _b(1.15, 0, .3, .3, 0, 3.7, 0x8A2030),
    _b(0, 0, 2.6, .3, 3.5, .3, 0x8A2030),
    _b(0, -.06, 2.0, .06, 0, 3.5, 0x1C2A56),
    for (final (x, y) in [(-.6, 1.1), (-.1, .8), (.4, 1.2), (.7, .9)])
      _b(x, -.02, .16, .02, y, .18, 0xFFD98A, true),
    _b(-.4, -.02, .3, .02, 2.7, .3, 0xFFF3C4, true),
    _b(0, .4, 2.6, 1.0, 0, .04, 0x5A3A2A),
  ],
  'table_doorleaf': [
    _b(.5, 0, 1.0, .1, 0, .9, 0xA82C3C),
    _b(.06, 0, .12, .1, .9, 2.4, 0xA82C3C),
    _b(.94, 0, .12, .1, .9, 2.4, 0xA82C3C),
    _b(.5, 0, 1.0, .1, 3.3, .16, 0xA82C3C),
    _b(.5, 0, .76, .04, .9, 2.4, 0x6E8AC0),
    _b(.86, .08, .08, .12, 1.2, .4, 0xE8C45A),
  ],
  'table_lamp': [
    _b(0, 0, .05, .05, 4.8, 3.0, 0x2A2420),
    _b(0, 0, 1.0, 1.0, 4.4, .4, 0xE0884A),
    _b(0, 0, .56, .56, 4.26, .16, 0xFFF0C0, true),
  ],
  'table_front': [
    _b(0, 0, 9.4, .5, 0, 5.0, 0xB85F48),
    _b(0, .3, 9.4, .14, 0, .5, 0x6E3A30),
    _b(0, 0, 9.8, .8, 5.0, .24, 0x5A2E24),
    for (final x in [-2.6, -.2]) ...[
      _b(x, .27, 2.0, .06, .9, 1.9, 0x3E2418),
      _b(x, .31, 1.8, .04, 1.0, 1.7, 0xFFD98A, true),
      // Somebody is having dinner.
      _b(x - .45, .34, .3, .02, 1.0, .5, 0xB5743C),
      _b(x - .45, .34, .22, .02, 1.5, .24, 0x8A5230),
      _b(x + .45, .34, .3, .02, 1.0, .46, 0xC98A4E),
      _b(x + .45, .34, .22, .02, 1.46, .24, 0x9A5F38),
      _b(x, .35, .08, .03, 1.0, 1.7, 0x3E2418),
      _b(x, .5, 2.1, .4, .6, .28, 0x6B4529),
      for (var i = 0; i < 5; i++)
        _b(
          x - .8 + i * .4,
          .5,
          .26,
          .3,
          .88,
          .22,
          const [0xE5484D, 0x3E8A55, 0xFF8FC8][i % 3],
        ),
    ],
    _b(2.6, .27, 1.5, .06, 0, 2.9, 0x3E2418),
    _b(2.6, .31, 1.2, .04, 0, 2.7, 0xA82C3C),
    _b(2.6, .34, .7, .03, 1.5, .9, 0xFFD98A, true),
    _b(3.05, .37, .1, .06, 1.25, .1, 0xE8C45A),
    for (var i = 0; i < 16; i++)
      _b(
        -4.2 + i * .56,
        .75,
        .56,
        1.1,
        3.15,
        .2,
        i.isEven ? 0xF4F1EA : 0xB8283A,
      ),
    _b(0, .3, 5.0, .08, 3.75, 1.05, 0x24382E),
    for (final s in [-1.0, 1.0])
      _b(s * 4.2, .4, .3, .3, 2.2, .5, 0xFFE2A8, true),
  ],
  'table_streetlamp': [
    _b(0, 0, .5, .5, 0, .14, 0x2A2A30),
    _b(0, 0, .12, .12, .14, 3.2, 0x2A2A30),
    _b(0, 0, .44, .44, 3.34, .5, 0xFFD890, true),
    _b(0, 0, .56, .56, 3.84, .1, 0x2A2A30),
  ],
  // The crossing where every street looks the same.
  'table_corner': [
    for (final (x, c) in [
      (-6.0, 0x7A6E8A),
      (0.0, 0x8A7276),
      (6.0, 0x7A6E8A),
    ]) ...[
      _b(x, 0, 5.4, 2.0, 0, 6.2, c),
      _b(x, 0, 5.7, 2.3, 6.2, .3, 0x3E3A4A),
      _b(x, 1.04, 1.1, .08, 0, 2.6, 0x3E2A34),
      _b(x + .3, 1.1, .1, .06, 1.2, .1, 0xE8C45A),
      _b(x, 1.06, .5, .06, 2.8, .3, 0xE5D6B0),
      for (final dx in [-1.7, 1.7]) ...[
        _b(x + dx, 1.04, 1.1, .06, 1.0, 1.4, 0x2C3252),
        _b(
          x + dx,
          1.04,
          1.1,
          .06,
          3.6,
          1.4,
          dx < 0 && x == 0 ? 0xFFD98A : 0x2C3252,
        ),
      ],
      _b(x, 1.04, 1.1, .06, 3.6, 1.4, 0x2C3252),
    ],
  ],
  // A post with an arrow each way, and nothing written on them.
  'table_sign': [
    _b(0, 0, .14, .14, 0, 3.4, 0x3A3F4A),
    _b(.5, 0, 1.3, .1, 2.9, .36, 0x3F62B4),
    _b(-.5, .04, 1.3, .1, 2.4, .36, 0x3F62B4),
    _b(.5, .06, .9, .02, 3.05, .06, 0xF4F6FF),
    _b(-.5, .1, .9, .02, 2.55, .06, 0xF4F6FF),
  ],
  'table_tub': [
    _b(0, 0, .8, .7, 0, .6, 0x9A6A43),
    _b(0, 0, .74, .64, .6, .34, 0x3E8A55),
    for (final (x, z, c) in [
      (-.22, .14, 0xE5484D),
      (.18, -.06, 0xFF8FC8),
      (.02, .2, 0xFFC857),
      (-.1, -.18, 0xFF8FC8),
    ])
      _b(x, z, .2, .2, .92, .18, c),
  ],
  'table_shelf': [
    for (final y in [1.9, 3.0]) ...[
      _b(0, 0, 2.6, .5, y, .08, 0x9A6A43),
      for (final (i, x) in [-.9, -.3, .3, .9].indexed) ...[
        _b(x, 0, .44, .4, y + .08, .3, i.isEven ? 0xF4F6FF : 0x7FB6E0),
        _b(x, 0, .3, .28, y + .38, .1, 0xFFFFFF),
      ],
    ],
  ],
  // One box for every guest who once left something behind.
  'table_boxes': [
    for (final y in [.1, 1.2, 2.3]) ...[
      _b(0, 0, 2.6, .7, y, .1, 0x7A4F2E),
      for (final (i, x) in [-.8, 0.0, .8].indexed)
        if (!(y == 1.2 && i == 1)) ...[
          _b(
            x,
            0,
            .7,
            .56,
            y + .1,
            .5,
            (i + y.floor()).isEven ? 0xB07A4A : 0x9A6A43,
          ),
          _b(x, .29, .3, .02, y + .24, .16, 0xFFF6DC),
        ],
    ],
    for (final x in [-1.3, 1.3]) _b(x, 0, .1, .74, 0, 3.4, 0x6B4529),
  ],
  'table_plates': [
    for (var i = 0; i < 7; i++)
      _b(
        (i % 3 - 1) * .05,
        0,
        .6,
        .56,
        i * .11,
        .07,
        i.isEven ? 0xFFFFFF : 0x7FB6E0,
      ),
  ],
  'table_plate': [
    _b(0, 0, .6, .6, 0, .06, 0xFFFFFF),
    _b(0, 0, .34, .34, .06, .016, 0x7FB6E0),
  ],
  // The seventh plate: a piece is missing.
  'table_lastplate': [
    _b(0, 0, .8, .07, .1, .6, 0xFFFFFF),
    _b(-.05, 0, .6, .07, 0, .8, 0xFFFFFF),
    _b(0, .04, .46, .02, .18, .44, 0x7FB6E0),
    _b(0, .055, .24, .02, .29, .22, 0xFFFFFF),
  ],
  'table_caketable': [
    _b(0, 0, 1.5, 1.2, 0, 1.0, 0xFFF8EE),
    _b(0, 0, 1.6, 1.3, 1.0, .08, 0xE8C47A),
    for (var i = 0; i < 5; i++)
      _b(-.6 + i * .3, .62, .2, .06, .7, .2, 0xFF8FC8),
  ],
  'table_bunting': [
    _b(0, 0, 10, .03, 4.6, .04, 0x8A6A44),
    for (var i = 0; i < 17; i++)
      _b(
        -4.8 + i * .6,
        .02,
        .34,
        .03,
        4.2 + (i % 2) * .06,
        .4,
        const [0xE5484D, 0xFFC857, 0x5CB6D9, 0xFF8FC8][i % 4],
      ),
    for (final x in [-3.6, 0.0, 3.6])
      _b(x, .03, .5, .34, 3.3, .6, 0xFFD890, true),
  ],
  // The house they wanted: cream walls, a yellow door, a red roof.
  'table_littlehouse': [
    _b(0, 0, 3.4, 2.0, 0, 2.2, 0xFFF1DE),
    _b(0, 0, 3.8, 2.4, 2.2, .4, 0xC2432F),
    _b(0, 0, 2.8, 2.2, 2.6, .4, 0xB03A28),
    _b(0, 0, 1.6, 2.0, 3.0, .4, 0xC2432F),
    _b(1.1, -.3, .36, .36, 3.0, .8, 0x8E4A12),
    _b(0, 1.02, .9, .08, 0, 1.6, 0xFFC93C),
    _b(.26, 1.08, .1, .06, .75, .1, 0x8A5A2B),
    _b(0, 1.3, 1.2, .5, 0, .1, 0xC9B79C),
    for (final x in [-1.1, 1.1]) ...[
      _b(x, 1.02, .76, .06, .8, .8, 0x6B4529),
      _b(x, 1.06, .62, .04, .87, .66, 0x8FD3FF, true),
      _b(x, 1.14, .8, .2, .62, .18, 0x3E8A55),
      _b(x - .2, 1.18, .14, .14, .8, .14, 0xFF8FC8),
      _b(x + .2, 1.18, .14, .14, .8, .14, 0xFFC857),
    ],
  ],
  'table_apple': [
    _b(0, 0, .36, .36, 0, 1.4, 0x6B4529),
    _b(0, 0, 2.1, 1.8, 1.4, 1.2, 0x3E8A55),
    _b(0, 0, 1.5, 1.3, 2.6, .7, 0x4FA36B),
    for (final (x, y) in [
      (-.7, 1.8),
      (.1, 2.2),
      (.7, 1.6),
      (-.2, 1.5),
      (.5, 2.3),
    ])
      _b(x, .92, .26, .12, y, .26, 0xE5484D),
  ],
  // What they had saved.
  'table_jar': [
    _b(0, 0, .52, .5, 0, .06, 0x9FC4D8),
    _b(0, 0, .46, .44, .06, .3, 0xFFC93C, true),
    _b(-.08, .02, .2, .2, .36, .07, 0xFFE27A, true),
    for (final s in [-1.0, 1.0]) _b(s * .25, 0, .04, .48, .06, .56, 0xBFE0EC),
    _b(0, 0, .56, .54, .62, .1, 0xB3262E),
  ],
  // Both banks of the river, and the bridge that never got across.
  'table_bank': [
    _b(-2.9, 0, 5.0, 1.5, .78, .14, 0xB98A5E),
    for (var i = 0; i < 9; i++)
      _b(-5.2 + i * .56, 0, .06, 1.5, .92, .015, 0x7A5638),
    for (final x in [-5.0, -3.2, -1.2])
      for (final z in [-.66, .66]) _b(x, z, .2, .2, -.4, 1.2, 0x7A5638),
    for (final x in [-5.2, -3.6, -2.0])
      for (final z in [-.7, .7]) _b(x, z, .12, .12, .92, .9, 0x8A6240),
    for (final z in [-.7, .7]) _b(-3.6, z, 3.4, .1, 1.7, .12, 0x9A6E48),
    _b(-.4, .3, .7, .3, .74, .12, 0xA87A50),
    _b(-.55, -.4, .5, .3, .78, .12, 0xA87A50),
    // The far end.
    _b(4.3, 0, 2.2, 1.5, .78, .14, 0xB98A5E),
    for (final z in [-.66, .66]) _b(3.5, z, .2, .2, -.4, 1.2, 0x7A5638),
    _b(3.0, -.3, .7, .3, .6, .12, 0xA87A50),
    // Broken planks in the water.
    _b(1.0, .9, 1.3, .24, .0, .08, 0x9A6E48),
    _b(1.7, -.9, .9, .22, .0, .08, 0xA87A50),
  ],
  // The wall over the table at home, full of what must not be lost.
  'table_notes': [
    for (var i = 0; i < 24; i++) ...[
      _b(
        -2.6 + (i % 8) * .74 + .05 * math.sin(i * 2.3),
        0,
        .56,
        .04,
        1.75 + (i ~/ 8) * .92 + .06 * math.sin(i * 1.7),
        .74,
        const [0xFFF6DC, 0xF1E6C6, 0xFFEFC8][i % 3],
      ),
      _b(
        -2.6 + (i % 8) * .74 + .05 * math.sin(i * 2.3),
        .03,
        .36,
        .02,
        2.05 + (i ~/ 8) * .92 + .06 * math.sin(i * 1.7),
        i % 4 == 1 ? .26 : .05,
        const [0x6A5A4A, 0xE5484D, 0x6A5A4A, 0x3E8A55][i % 4],
      ),
      _b(
        -2.6 + (i % 8) * .74 + .05 * math.sin(i * 2.3),
        .03,
        .1,
        .04,
        2.36 + (i ~/ 8) * .92 + .06 * math.sin(i * 1.7),
        .08,
        0xE5484D,
      ),
    ],
  ],
  'table_bouquet': [
    _b(0, 0, .2, .2, 0, .3, 0xFFF6DC),
    _b(0, 0, .34, .3, .22, .2, 0x3E8A55),
    for (final (x, y, c) in [
      (-.16, .4, 0xE5484D),
      (.14, .42, 0xFF8FC8),
      (0.0, .54, 0xFFC857),
      (-.02, .36, 0xFFFFFF),
    ])
      _b(x, .06, .2, .2, y, .18, c),
  ],
  'table_umbrella': [
    _b(0, 0, .06, .06, 0, 2.2, 0x5A3A24),
    _b(0, 0, 2.0, 2.0, 2.0, .12, 0xB3262E),
    _b(0, 0, 1.4, 1.4, 2.12, .12, 0xC7503C),
    _b(0, 0, .7, .7, 2.24, .1, 0xB3262E),
  ],
  'table_broom': [
    _b(0, 0, .08, .08, .3, 2.0, 0xB98A5E),
    _b(0, 0, .6, .16, 0, .34, 0xE8B23A),
  ],
};
// --- what is written on the bills -----------------------------------------------------

/// How big an old bill is held up, so that it can be read.
const _tableBig = 1.3;

enum _TablePage { first, house, two, cake, last }

/// An old bill held up, its back toward us, with what is on it. Its foot is at
/// [at].
Body _tableCard(V3 at, _TablePage page, AvatarConfig a, AvatarConfig b) {
  final polys = <Poly>[];
  void box(
    double dx,
    double dy,
    double w,
    double h,
    Color c, [
    double d = .02,
  ]) => addBox(
    polys,
    V3(at.x + (dx - w / 2) * _tableBig, at.y + dy * _tableBig, at.z - d),
    V3(at.x + (dx + w / 2) * _tableBig, at.y + (dy + h) * _tableBig, at.z + d),
    c,
    finish: Finish.flat,
  );
  const ink = Color(0xFF3A2E3A), red = Color(0xFFB3262E);
  box(0, 0, .72, .8, const Color(0xFFFFF6DC));
  box(0, .72, .62, .025, red, .027);
  void words(double y, int rows) {
    for (var i = 0; i < rows; i++) {
      box(-.02 * (i % 2), y - i * .085, .54 - (i % 3) * .07, .028, ink, .027);
    }
  }

  void figure(double dx, AvatarConfig c) {
    box(dx, .24, .13, .14, c.shirtColor, .03);
    box(dx, .38, .12, .12, c.skinColor, .035);
    box(dx, .48, .14, .05, c.hairColorValue, .04);
  }

  switch (page) {
    case _TablePage.first:
      words(.62, 6);
    case _TablePage.house:
      box(0, .28, .36, .22, const Color(0xFFD9A86A), .028);
      box(0, .5, .44, .08, red, .03);
      box(0, .58, .28, .07, red, .03);
      box(0, .28, .09, .15, const Color(0xFFFFC93C), .034);
      words(.16, 2);
    case _TablePage.two:
      box(0, .2, .56, .4, const Color(0xFFBFD9E8), .025);
      figure(-.12, a);
      figure(.12, b);
      words(.12, 1);
    case _TablePage.cake:
      box(0, .26, .34, .12, const Color(0xFFFFB3D1), .028);
      box(.03, .38, .24, .11, const Color(0xFFFF8FC8), .03);
      box(.09, .49, .14, .1, const Color(0xFFFFB3D1), .032);
      words(.16, 2);
    case _TablePage.last:
      words(.62, 2);
      for (final (dx, dy, w) in const [
        (-.07, .34, .12),
        (.07, .34, .12),
        (0.0, .27, .2),
        (0.0, .21, .08),
      ]) {
        box(dx, dy, w, .075, red, .03);
      }
      words(.14, 1);
  }
  return Body(polys);
}

/// A wide gold ring round the hand of [p], shining, with a stone on it.
Body _tableRing(Actor p, {required bool left}) {
  final palm = p.palm(left: left);
  V3 middle(List<V3> q) => q.fold(const V3(0, 0, 0), (n, e) => n + e * (1 / 8));
  final hand =
      [
        for (final q in p.blocks)
          if (q.limb == 'arm') q.at,
      ].reduce(
        (m, e) => (middle(e) - palm).length < (middle(m) - palm).length ? e : m,
      );
  final o = hand[0];
  final ex = hand[4] - o, ey = hand[2] - o, ez = hand[1] - o;
  V3 put(V3 k) => o + ex * k.x + ey * k.y + ez * k.z;
  final polys = <Poly>[];
  addBox(
    polys,
    const V3(-.06, .02, -.06),
    const V3(1.06, .5, 1.06),
    const Color(0xFFFFD34D),
    place: put,
    finish: Finish.glow,
  );
  // The stone is on the side that we see.
  final low = ex.z < 0;
  addBox(
    polys,
    V3(low ? -.2 : 1.06, -.05, .36),
    V3(low ? -.06 : 1.2, .6, .64),
    const Color(0xFFFFF6D0),
    place: put,
    finish: Finish.glow,
  );
  return Body(polys);
}

/// The cake at the wedding, tipped [k] of the way off its table.
Body _tableCake(double x, double z, double k) {
  final polys = <Poly>[];
  final a = -k * 1.9, c = math.cos(a), s = math.sin(a);
  V3 put(V3 p) => V3(
    x + .5 + k * .7 + (p.x - .5) * c - p.y * s,
    1.08 - k * k * .9 + (p.x - .5) * s + p.y * c,
    z + p.z,
  );
  for (final (i, w) in const [.9, .66, .42].indexed) {
    addBox(
      polys,
      V3(-w / 2, i * .34, -w / 2),
      V3(w / 2, i * .34 + .34, w / 2),
      i.isOdd ? const Color(0xFFFFD9E6) : const Color(0xFFFFFFFF),
      place: put,
    );
  }
  addBox(
    polys,
    const V3(-.08, 1.02, -.08),
    const V3(.08, 1.2, .08),
    const Color(0xFFE5484D),
    place: put,
  );
  return Body(polys);
}

// --- at the table ---------------------------------------------------------------------

/// How far each chair is from the middle of the table, and how much those on
/// them turn our way.
const _tableX = 1.28, _tableF = 1.22;

/// Where table seven is, seen toward the windows and seen toward the bar.
const _tableZ = .2, _tableBarZ = .9;

/// How high its top is.
const _tableTop = 1.2;

List<On> _tableSeven(double z, {bool pot = true, bool sign = true}) => [
  On('table_table', 0, z),
  On('chair', -_tableX, z, r: _tableF),
  On('chair', _tableX, z, r: -_tableF),
  if (pot) On('table_pot', .3, z - .3, y: _tableTop),
  if (sign) On('table_seven', -.1, z - .42, y: _tableTop),
];

On _tableCupA(double z) => On('table_cup', -.36, z + .3, y: _tableTop, r: _pi);
On _tableCupB(double z) => On('table_cup', .4, z + .3, y: _tableTop);

/// A table for two others, at ([x], [z]).
List<On> _tableGuestSet(double x, double z) => [
  On('table_guesttable', x, z),
  On('chair', x - 1.2, z, r: 1.25),
  On('chair', x + 1.2, z, r: -1.25),
];

const _tableBigWindow = [
  On('nightwindow', 0, -3.38, k: 1.25),
  On('curtainsun', 0, -3.26, y: .3, k: 1.25),
];

/// The restaurant toward its windows.
final _tableByWindow = [
  ..._tableBigWindow,
  ..._tableSeven(_tableZ),
  ..._tableGuestSet(-5, -1.5),
  ..._tableGuestSet(5, -1.5),
];
final _tableCups = [
  ..._tableByWindow,
  _tableCupA(_tableZ),
  _tableCupB(_tableZ),
];

/// The same after closing time.
final _tableEmpty = [
  ..._tableBigWindow,
  ..._tableSeven(_tableZ),
  const On('table_chairsup', -5, -1.5),
  const On('table_chairsup', 5, -1.5),
];

/// The restaurant toward the bar and the door.
const _tableBarBack = [
  On('table_door', -5.2, -3.3),
  On('table_doorleaf', -6.2, -3.1, r: -1.2),
  On('table_bar', 2.6, -2.0),
  On('table_bottles', 2.6, -3.3),
];
final _tableByDoor = [
  ..._tableBarBack,
  ..._tableSeven(_tableBarZ),
  _tableCupA(_tableBarZ),
  _tableCupB(_tableBarZ),
  ..._tableGuestSet(5.6, 1.0),
];
final _tableAtBar = [
  ..._tableBarBack,
  ..._tableSeven(_tableBarZ),
  _tableCupA(_tableBarZ),
  _tableCupB(_tableBarZ),
  ..._tableGuestSet(-5.3, .9),
  ..._tableGuestSet(5.6, 1.0),
];

/// Two others at the table at ([x], [z]), who talk, eat and look round.
/// With [glad] seconds they turn to table seven and clap.
List<Actor> _tableGuests(
  double t,
  double x,
  double z,
  int who, {
  double glad = 99,
}) => [
  for (final (i, s) in const [-1.0, 1.0].indexed)
    () {
      final c = _passer(who + i * 3);
      final up = _ease(glad + i * .3, glad + i * .3 + .8, t);
      // Toward the middle of the room.
      final away = s * x > 0 ? -s * 1.1 : s * .2;
      return _sits(
        c,
        x + s * 1.2,
        z,
        -s * 1.25,
        t,
        seed: who + i * 2.7,
        reach: .5 + up * (.5 + .16 * math.sin(t * 9 + i)),
        mouth:
            .4 *
            math.sin(t * 6 + i).abs() *
            _ease(.2, .6, math.sin(t * .7 + who + i * _pi)),
        nod: .08 * math.sin(t * 1.1 + i),
        turn: away * up + .3 * math.sin(t * .4 + who) * (1 - up),
      );
    }(),
];

/// Those at both tables by the window.
List<Actor> _tableFull(double t, {double glad = 99}) => [
  ..._tableGuests(t, -5, -1.5, 2, glad: glad),
  ..._tableGuests(t, 5, -1.5, 4, glad: glad),
];

/// And those at both tables on the other side of the room.
List<Actor> _tableFullBar(double t, {double glad = 99, bool left = true}) => [
  if (left) ..._tableGuests(t, -5.3, .9, 1, glad: glad),
  ..._tableGuests(t, 5.6, 1.0, 5, glad: glad),
];

/// On the chair at the left or the right of table seven. [up] is how far they
/// have got up from it.
Actor _tableSeat(
  AvatarConfig c,
  bool left,
  double t, {
  double z = _tableZ,
  bool talk = false,
  double nod = 0,
  double turn = 0,
  double up = 0,
  double mouth = 0,
}) {
  final at = _tableFeet(left, z), k = 1 - up;
  return _stands(
    c,
    at.dx,
    at.dy,
    left ? _tableF : -_tableF,
    t,
    y: .74 * k,
    sit: k,
    knee: k,
    reach: .3 * k,
    wrap: .4 * k,
    talk: talk,
    nod: nod,
    turn: turn,
    mouth: mouth,
    seed: left ? 0 : 2,
  );
}

/// Where the feet are of whoever sits there.
Offset _tableFeet(bool left, [double z = _tableZ]) => Offset(
  (left ? -1 : 1) * (_tableX - .1 * math.sin(_tableF)),
  z + .1 * math.cos(_tableF),
);

/// Both of them, old, across the table. Seen toward the [bar], {a} is the one
/// on the right.
List<Actor> _tableTwo(
  AvatarConfig a,
  AvatarConfig b,
  double t,
  String who, {
  bool bar = false,
  double nodA = 0,
  double nodB = 0,
  double turnA = 0,
  double turnB = 0,
  double laughA = 0,
  double laughB = 0,
}) {
  final z = bar ? _tableBarZ : _tableZ;
  return [
    _tableSeat(
      _tableOldA(a),
      !bar,
      t,
      z: z,
      talk: who == 'a',
      nod: nodA,
      turn: turnA,
      mouth: laughA,
    ),
    _tableSeat(
      _tableOldB(b),
      bar,
      t,
      z: z,
      talk: who == 'b',
      nod: nodB,
      turn: turnB,
      mouth: laughB,
    ),
  ];
}

/// Along [path] to the chair, and then down onto it at [down] seconds.
Actor _tableCome(
  AvatarConfig c,
  List<(double, Offset)> path,
  bool left,
  double down,
  double t, {
  double z = _tableZ,
  bool talk = false,
  double nod = 0,
}) => t < down
    ? _roams(c, path, t, then: left ? _tableF : -_tableF, talk: talk)
    : _tableSeat(
        c,
        left,
        t,
        z: z,
        talk: talk,
        nod: nod,
        up: 1 - _ease(down, down + 1.2, t),
      );

/// [p] on the chair holds a bill up in both hands, turned our way.
(Actor, Body) _tableRead(
  Actor p,
  _TablePage page,
  AvatarConfig a,
  AvatarConfig b, {
  double z = _tableZ,
  double take = 1,
}) {
  final left = p.pos.x < 0;
  final at = V3(left ? -.76 : .76, 1.4, z + .52);
  var who = p.copyWith(
    facing: left ? .7 : -.7,
    nod: p.nod + .1,
    bend: .25 * take,
  );
  who = _tableReach(who, at + const V3(-.3, 0, 0), left: true, take: take);
  who = _tableReach(who, at + const V3(.3, 0, 0), left: false, take: take);
  final mid = (who.palm(left: true) + who.palm(left: false)) * .5;
  return (who, _tableCard(mid + const V3(0, -.14, .08), page, a, b));
}

/// [p] on the edge of the chair and over the table, but with the head up.
Actor _tableLeans(Actor p, double k) => p.copyWith(
  pos: p.pos + V3(p.pos.x < 0 ? .15 * k : -.15 * k, 0, 0),
  bend: .52 * k,
  nod: p.nod - .38 * k,
);

/// The two with a hand each on the other's, [k] of the way there. The rings
/// shine on both.
Moment _tableClasp(
  double t,
  AvatarConfig a,
  AvatarConfig b,
  String who,
  double k, {
  bool bar = false,
  List<Actor> others = const [],
}) {
  final z = bar ? _tableBarZ : _tableZ;
  final two = _tableTwo(a, b, t, who, bar: bar);
  final me = _tableReach(
    _tableLeans(two[0], k),
    V3(bar ? -.27 : .27, 1.45, z + .5),
    left: !bar,
    take: k,
  );
  final you = _tableReach(
    _tableLeans(two[1], k),
    V3(bar ? .27 : -.27, 1.45, z + .5),
    left: bar,
    take: k,
  );
  return _cut(
    actors: [me, you, ...others],
    bodies: [
      if (k > .3) _tableRing(me, left: !bar),
      if (k > .3) _tableRing(you, left: bar),
    ],
  );
}

FilmShot _tableShot({
  required double seconds,
  required Shot from,
  required Shot to,
  required List<FilmLine> lines,
  required Moment Function(double t, AvatarConfig a, AvatarConfig b, String who)
  act,
  required List<On> set,
  _Light light = _tableRoom,
  double gloom = 0,
  bool rain = false,
  double Function(double t)? shade,
  String title = '',
  String kicker = '',
}) => _taleShot(
  light: light,
  seconds: seconds,
  from: from,
  to: to,
  lines: lines,
  act: act,
  set: set,
  gloom: gloom,
  rain: rain,
  shade: shade,
  title: title,
  kicker: kicker,
);

/// [p] with a palm on its way to [w] in the room. Bend [p] first: an arm is
/// short, and the place is worked out for how far they bend at the waist.
Actor _tableReach(Actor p, V3 w, {required bool left, double take = 1}) {
  final c = math.cos(p.facing), s = math.sin(p.facing);
  final dx = w.x - p.pos.x, dz = w.z - p.pos.z;
  // The waist is one metre up.
  final high = w.y - p.pos.y + .775 * p.sit - 1, far = dx * s + dz * c;
  final cb = math.cos(p.bend), sb = math.sin(p.bend);
  final own = V3(
    dx * c - dz * s,
    1 + high * cb + far * sb,
    far * cb - high * sb,
  );
  return p.copyWith(
    handLeft: left ? own : p.handLeft,
    handRight: left ? p.handRight : own,
    grip: take,
    reach: p.reach * (1 - take),
    busy: math.max(p.busy, .9 * take),
  );
}

// --- the film -------------------------------------------------------------------------

/// The sign over the door of the restaurant.
Body _tableSignOver() =>
    _painted(const ['RESTAURANT'], 4.5, -4.2, color: const Color(0xFFFFE2A8));

final FilmShot _tableStreet = _tableShot(
  seconds: 25,
  light: _tableDusk,
  set: const [On('table_front', 0, -4.6)],
  title: 'Table Number Seven',
  kicker: 'A quiet story about remembering',
  from: const Shot(-3.4, -1.2, .55, .12, 12, y: 2.5),
  to: const Shot(1.6, -2.4, .1, .06, 7.6, y: 2.1),
  lines: const [
    FilmLine(6.8, '', 'Every Friday, {a} walks to the same place.'),
    FilmLine(12.5, '', 'The walk takes longer than it used to.'),
    FilmLine(18.5, '', 'In years, {a} has not missed one Friday.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _roams(
        _tableOldA(a),
        const [
          (1.0, Offset(-6.2, .4)),
          (13.5, Offset(.8, .2)),
          (20.0, Offset(2.6, -3.1)),
        ],
        t,
        then: _pi,
      ),
      _walks(
        _passer(3),
        const Offset(8.6, -1.0),
        const Offset(-9.6, -1.4),
        0,
        17,
        t,
      ),
      _walks(
        _passer(6),
        const Offset(-10.4, 1.7),
        const Offset(8.4, 1.6),
        4,
        20,
        t,
      ),
    ],
    bodies: [_tableSignOver()],
  ),
);

final FilmShot _tableEnter = _tableShot(
  seconds: 24,
  light: _tableBar,
  set: _tableByDoor,
  from: const Shot(-3.4, -1.6, -.4, .16, 8.4, y: 1.9),
  to: const Shot(.5, .5, .2, .15, 5.6, y: 1.8),
  lines: const [
    FilmLine(1.2, 'Waiter', 'Good evening. Table seven is ready.'),
    FilmLine(7, 'a', 'Thank you. Two cups of tea, please.'),
    FilmLine(13, 'Waiter', 'Two cups. Of course.'),
    FilmLine(18.5, '', 'Here, nobody has to ask which table.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _tableCome(
        _tableOldA(a),
        [
          (.4, const Offset(-5.0, -2.5)),
          (4.6, const Offset(-2.4, -.9)),
          (8.6, const Offset(.9, -.35)),
          (10.6, _tableFeet(false, _tableBarZ)),
        ],
        false,
        11.6,
        t,
        z: _tableBarZ,
        talk: who == 'a',
      ),
      _stands(
        _tableWaiter,
        -1.5,
        -1.9,
        _ease(4, 9, t) * .9 - .5,
        t,
        talk: who == 'Waiter',
        bend: .3 * _pulse(1, 3.4, t),
        seed: 4,
      ),
      ..._tableFullBar(t, left: false),
    ],
  ),
);

final FilmShot _tableTwoCups = _tableShot(
  seconds: 24,
  set: [
    ..._tableBigWindow,
    ..._tableSeven(_tableZ, pot: false),
    _tableCupA(_tableZ),
    _tableCupB(_tableZ),
    ..._tableGuestSet(-5, -1.5),
    ..._tableGuestSet(5, -1.5),
  ],
  from: const Shot(-.05, .4, .35, .36, 3.3, y: 1.6),
  to: const Shot(-.1, 0, -.3, .16, 6.2, y: 1.7),
  lines: const [
    FilmLine(1.2, '', 'One cup of tea for {a}.'),
    FilmLine(6.5, '', 'One for the empty chair.'),
    FilmLine(11.5, 'Waiter', 'Shall I keep this one warm?'),
    FilmLine(17.5, 'a', 'Please. Somebody may be late.'),
  ],
  act: (t, a, b, who) {
    final (waiter, pot) = _inHands(
      _walks(
        _tableWaiter,
        const Offset(2.9, -2.2),
        const Offset(.5, -1.0),
        1.5,
        5.5,
        t,
        then: 0,
        talk: who == 'Waiter',
      ),
      'table_pot',
      drop: .2,
    );
    return _cut(
      actors: [
        _tableSeat(
          _tableOldA(a),
          true,
          t,
          talk: who == 'a',
          turn: .3 * _pulse(10, 17, t),
          nod: .12 * _pulse(17, 20, t),
        ),
        waiter,
        ..._tableFull(t),
      ],
      bodies: [pot],
    );
  },
);

final FilmShot _tableNewOne = _tableShot(
  seconds: 24,
  light: _tableBar,
  set: _tableAtBar,
  from: const Shot(-.2, -1.9, -.45, .1, 4.0, y: 2.0),
  to: const Shot(.4, -.6, .25, .15, 7.4, y: 1.8),
  lines: const [
    FilmLine(1.2, '', 'Tonight there was somebody new: Sam.'),
    FilmLine(6.5, 'Sam', 'Who is the second cup for?'),
    FilmLine(12, 'Waiter', 'We do not ask.'),
    FilmLine(17, 'Sam', 'Has anybody ever seen who it is?'),
  ],
  act: (t, a, b, who) {
    final (sam, cup) = _inHands(
      _stands(
        _tableSam,
        .4,
        -2.82,
        -.7 + .5 * _ease(15, 17, t),
        t,
        talk: who == 'Sam',
        seed: 5,
      ),
      'table_cup',
      drop: .1,
    );
    return _cut(
      actors: [
        _tableSeat(_tableOldA(a), false, t, z: _tableBarZ, nod: .15),
        sam,
        _stands(
          _tableWaiter,
          -1.4,
          -1.9,
          1.1 - .7 * _ease(11.5, 13, t),
          t,
          talk: who == 'Waiter',
          seed: 4,
        ),
        ..._tableFullBar(t),
      ],
      bodies: [cup],
    );
  },
);

final FilmShot _tableAsk = _tableShot(
  seconds: 26,
  set: [
    ..._tableBigWindow,
    ..._tableSeven(_tableZ, pot: false),
    _tableCupA(_tableZ),
    _tableCupB(_tableZ),
    ..._tableGuestSet(-5, -1.5),
    ..._tableGuestSet(5, -1.5),
  ],
  from: const Shot(.2, -.3, -.45, .22, 7.6, y: 1.8),
  to: const Shot(-.7, 0, .5, .1, 4.0, y: 1.9),
  lines: const [
    FilmLine(2, 'Sam', 'Excuse me. Are you waiting for somebody?'),
    FilmLine(8, 'a', 'Somebody I promised I would never stop meeting.'),
    FilmLine(14.5, 'Sam', 'And will they come tonight?'),
    FilmLine(20, 'a', 'Some weeks more of them comes than others.'),
  ],
  act: (t, a, b, who) {
    final (sam, pot) = _inHands(
      _walks(
        _tableSam,
        const Offset(2.7, -2.3),
        const Offset(.3, -1.0),
        0,
        3.5,
        t,
        then: -.35,
        talk: who == 'Sam',
      ),
      'table_pot',
      drop: .2,
    );
    return _cut(
      actors: [
        _tableSeat(
          _tableOldA(a),
          true,
          t,
          talk: who == 'a',
          turn: .45 * _ease(2.4, 3.6, t) * (1 - _ease(19, 21, t)),
          nod: -.05 + .2 * _ease(20, 22, t),
        ),
        sam,
        ..._tableFull(t),
      ],
      bodies: [pot],
    );
  },
);

/// A yellow pencil in the hand at [hand], long and leaning out past the arm so
/// that it is seen.
Body _tablePencil(V3 hand) {
  final polys = <Poly>[];
  for (var n = 0; n < 6; n++) {
    final at = hand + V3(.02 + n * .045, -.08 + n * .1, .1 + n * .05);
    addBox(
      polys,
      at + const V3(-.045, 0, -.045),
      at + const V3(.045, .11, .045),
      Color(n == 5 ? 0xFFFF8FA3 : 0xFFFFC93C),
      finish: Finish.glow,
    );
  }
  return Body(polys);
}

final FilmShot _tableWrites = _tableShot(
  seconds: 23,
  set: [
    ..._tableByWindow,
    _tableCupB(_tableZ),
    const On('table_bills', -.4, .5, y: _tableTop),
  ],
  from: const Shot(.6, -.4, -.4, .3, 6.4, y: 1.6),
  to: const Shot(-.45, .35, .15, .46, 3.0, y: 1.45),
  lines: const [
    FilmLine(1.2, '', 'When the room looks away, {a} writes.'),
    FilmLine(8, '', 'Not on new paper. On the back of an old bill.'),
    FilmLine(15, 'a', 'There. That one is safe now.'),
  ],
  act: (t, a, b, who) {
    var me = _tableSeat(_tableOldA(a), true, t, talk: who == 'a', nod: .2);
    final move = t < 14 ? .09 * math.sin(t * 5) : 0.0;
    me = _tableReach(
      me.copyWith(bend: .4),
      V3(-.42 + move, 1.4, .62),
      left: true,
    );
    return _cut(
      actors: [
        me,
        _walks(
          _tableWaiter,
          const Offset(1.6, -1.6),
          const Offset(2.7, -2.5),
          1,
          4,
          t,
        ),
        ..._tableFull(t),
      ],
      bodies: [_tablePencil(me.palm(left: true))],
    );
  },
);

/// The kitchen of the restaurant.
const _tableStoves = [
  On('stove', -5.4, -2.8),
  On('counter', -7.3, -2.9),
  On('sinkunit', 4.6, -2.9),
  On('bigfridge', 7.0, -2.8),
];

final FilmShot _tableKeepers = _tableShot(
  seconds: 24,
  light: _tableKitchen,
  set: const [..._tableStoves, On('table_boxes', 0, -3.2)],
  from: const Shot(.6, -2.7, .1, .12, 5.0, y: 1.9),
  to: const Shot(-.9, -.9, -.4, .16, 7.2, y: 1.7),
  lines: const [
    FilmLine(1.2, 'Sam', 'A box full of old bills?'),
    FilmLine(6.5, 'Waiter', 'We keep them for {a}. All of them.'),
    FilmLine(12.5, 'Sam', 'What is written on the back?'),
    FilmLine(18, 'Waiter', 'That is not for us to read.'),
  ],
  act: (t, a, b, who) {
    const from = Offset(0, -2.35), to = Offset(-.8, -.6);
    final way = headingOf(from, to);
    final body = t < 4
        ? _stands(
            _tableWaiter,
            from.dx,
            from.dy,
            turnToward(_pi, way, _ease(2.6, 3.8, t)),
            t,
            seed: 4,
          )
        : _walks(
            _tableWaiter,
            from,
            to,
            4,
            6.4,
            t,
            then: .9,
            talk: who == 'Waiter',
          );
    final (waiter, box) = _inHands(
      body,
      'table_box',
      drop: .2,
      k: 1.2,
      take: _ease(.6, 2, t),
      from: const On('table_box', 0, -3.05, y: 1.3),
    );
    final (cook, pan) = _inHands(
      _stands(_tableCook, -4.9, -1.4, _pi + .4 * math.sin(t * .5), t, seed: 7),
      'table_pot',
      drop: .2,
      out: .06 * math.sin(t * 4),
    );
    return _cut(
      actors: [
        waiter,
        _walks(
          _tableSam,
          const Offset(3.6, -1.7),
          const Offset(1.1, -.5),
          .4,
          4.4,
          t,
          then: -.9,
          talk: who == 'Sam',
        ),
        cook,
      ],
      bodies: [box, pan],
    );
  },
);

/// Somebody who sweeps the floor, a step this way and a step back.
(Actor, Body) _tableSweeps(AvatarConfig c, Offset at, double face, double t) =>
    _inHands(
      _stands(
        c,
        at.dx,
        at.dy,
        face + .25 * math.sin(t * 1.6),
        t,
        bend: .16,
        nod: .15,
        seed: 5,
      ),
      'table_broom',
      drop: 1.32,
      out: .12 * math.sin(t * 1.6),
    );

final FilmShot _tableCold = _tableShot(
  seconds: 22,
  light: _tableLate,
  set: [..._tableEmpty, _tableCupA(_tableZ), _tableCupB(_tableZ)],
  from: const Shot(.35, .4, -.3, .3, 2.8, y: 1.45),
  to: const Shot(.3, -.7, .4, .2, 8.4, y: 1.9),
  shade: (t) => .3 * _ease(15, 22, t),
  lines: const [
    FilmLine(1.2, '', 'That evening, the second cup went cold.'),
    FilmLine(8, '', '{a} waited until the chairs went up.'),
    FilmLine(15, 'a', 'Next Friday, then.'),
  ],
  act: (t, a, b, who) {
    final (sam, broom) = _tableSweeps(
      _tableSam,
      const Offset(3.0, -.4),
      -.5,
      t,
    );
    return _cut(
      actors: [
        _tableSeat(
          _tableOldA(a),
          true,
          t,
          talk: who == 'a',
          nod: .2 * _ease(4, 7, t) * (1 - _ease(12, 14, t)),
          up: _ease(13, 14.4, t),
        ),
        sam,
      ],
      bodies: [broom],
    );
  },
);

final FilmShot _tableBusy = _tableShot(
  seconds: 24,
  set: _tableCups,
  from: const Shot(.6, -1.0, .7, .24, 9.4, y: 1.9),
  to: const Shot(-.5, -.1, -.05, .12, 4.8, y: 1.9),
  lines: const [
    FilmLine(1.2, '', 'The next Friday, the little room was full.'),
    FilmLine(7.5, 'a', 'Excuse me. Is it Friday today?'),
    FilmLine(13, 'Waiter', 'It is Friday. Two cups, as always.'),
    FilmLine(19, '', 'Last month, {a} never had to ask.'),
  ],
  act: (t, a, b, who) {
    final (sam, plates) = _inHands(
      _walks(
        _tableSam,
        const Offset(2.3, -2.5),
        const Offset(2.2, -.5),
        1,
        5,
        t,
        then: 1.6,
      ),
      'table_plates',
      drop: .2,
      k: .8,
    );
    return _cut(
      actors: [
        _tableSeat(
          _tableOldA(a),
          true,
          t,
          talk: who == 'a',
          turn: .5 * _ease(6.6, 8, t) * (1 - _ease(18, 20, t)),
          nod: .2 * _ease(18, 20, t),
        ),
        _walks(
          _tableWaiter,
          const Offset(-2.7, -2.4),
          const Offset(-.2, -1.1),
          4,
          8,
          t,
          then: -.35,
          talk: who == 'Waiter',
        ),
        sam,
        ..._tableFull(t),
      ],
      bodies: [plates],
    );
  },
);

final FilmShot _tableArrive = _tableShot(
  seconds: 26,
  light: _tableBar,
  set: _tableByDoor,
  from: const Shot(-4.6, -2.4, .4, .1, 5.0, y: 1.9),
  to: const Shot(0, .5, -.2, .16, 5.8, y: 1.8),
  lines: const [
    FilmLine(1.2, '', 'A nurse brought somebody in.'),
    FilmLine(6.5, 'Nurse', 'Here you are, {b}. I will wait by the door.'),
    FilmLine(13.5, 'b', 'Excuse me. Is this chair free?'),
    FilmLine(20, 'a', 'I saved it for you.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _tableSeat(
        _tableOldA(a),
        false,
        t,
        z: _tableBarZ,
        talk: who == 'a',
        turn: .2 * (1 - _ease(12, 14, t)),
        nod: -.06 * _ease(3, 5, t),
      ),
      _tableCome(
        _tableOldB(b),
        [
          (.6, const Offset(-4.7, -2.4)),
          (3.4, const Offset(-3.2, -1.4)),
          (7.6, const Offset(-3.2, -1.4)),
          (11.0, const Offset(-1.0, -.3)),
          (12.8, _tableFeet(true, _tableBarZ)),
        ],
        true,
        20.6,
        t,
        z: _tableBarZ,
        talk: who == 'b',
      ),
      _walks(
        _tableNurse,
        const Offset(-5.9, -2.2),
        const Offset(-4.8, -1.5),
        .8,
        3.0,
        t,
        then: 1.1,
        talk: who == 'Nurse',
      ),
      _stands(_tableWaiter, .6, -2.82, -.4, t, seed: 4),
      ..._tableFullBar(t, left: false),
    ],
  ),
);

final FilmShot _tableGreet = _tableShot(
  seconds: 25,
  set: _tableCups,
  from: const Shot(.4, .1, -.65, .14, 5.8, y: 1.9),
  to: const Shot(0, .6, .05, .26, 2.6, y: 1.55),
  lines: const [
    FilmLine(1.2, 'a', 'My dear. You look well this evening.'),
    FilmLine(7, 'b', 'Do you greet all people like that?'),
    FilmLine(13, 'a', 'Only the ones I am very glad to see.'),
    FilmLine(19, '', '{a} wears a thin gold ring. So does {b}.'),
  ],
  act: (t, a, b, who) {
    final two = _tableTwo(a, b, t, who);
    final k = _ease(13, 15, t);
    final me = _tableReach(
      _tableLeans(two[0], .7 * k),
      const V3(.08, 1.42, .74),
      left: true,
      take: k,
    );
    final you = _tableReach(
      _tableLeans(two[1], .7 * k),
      const V3(-.06, 1.42, .74),
      left: false,
      take: k,
    );
    return _cut(
      actors: [me, you, ..._tableFull(t)],
      bodies: [
        if (k > .1) _tableRing(me, left: true),
        if (k > .1) _tableRing(you, left: false),
      ],
    );
  },
);

/// Where somebody has just gone into the water, [k] seconds ago.
List<Body> _tableSplash(double x, double z, double k) {
  if (k <= 0) return const [];
  final low = <Poly>[], high = <Poly>[];
  void box(List<Poly> to, V3 at, double w, double h, int c) => addBox(
    to,
    at + V3(-w / 2, 0, -w / 2),
    at + V3(w / 2, h, w / 2),
    Color(0xFF000000 | c),
  );
  // Before the legs: a body on its own, so that it is painted over them.
  final before = <Poly>[];
  for (var i = 0; i < 7; i++) {
    final dx = (i - 3) * .26;
    box(
      before,
      V3(x + dx, 0, z + .62 - .05 * dx.abs()),
      .34,
      .62 + .1 * math.sin(k * 4 + i * 1.9) - .16 * dx.abs(),
      i.isEven ? 0xE6F7FF : 0x9ADAF6,
    );
  }
  for (var i = 0; i < 5; i++) {
    final turn = _pi / 2 + (i + .5) * _pi / 5;
    box(
      low,
      V3(x + math.sin(turn) * .95, 0, z + math.cos(turn) * .8),
      .44,
      .3 + .1 * math.sin(k * 4 + i * 1.9),
      i.isEven ? 0xE6F7FF : 0x9ADAF6,
    );
  }
  for (var i = 0; i < 12; i++) {
    final turn = i * _pi / 6, out = .6 + k * (1.1 + (i % 3) * .3);
    final up = (3.6 + (i % 4) * .7) * k - 4.4 * k * k;
    if (up < 0) continue;
    box(
      high,
      V3(x + math.sin(turn) * out, up, z + math.cos(turn) * out),
      .2,
      .2,
      i.isEven ? 0xFFFFFF : 0x9ADAF6,
    );
  }
  return [Body(low), Body(before), if (high.isNotEmpty) Body(high)];
}

final FilmShot _tableChildhood = _tableShot(
  seconds: 24,
  light: _tableRiver,
  set: const [On('table_bank', 0, -1.0)],
  from: const Shot(-1.6, -1.4, .55, .16, 10, y: 2.0),
  to: const Shot(-.2, -.9, -.1, .12, 5.6, y: 1.5),
  lines: const [
    FilmLine(1.2, '', 'So {a} began at the very beginning.'),
    FilmLine(6.5, 'a', 'I grew up by a river with a broken bridge.'),
    FilmLine(12.5, 'b', 'Did you ever fall in?'),
    FilmLine(17.5, 'a', 'Twice. Once on purpose.'),
  ],
  act: (t, a, b, who) {
    const jump = 17.8, wet = 18.7;
    final k = ((t - jump) / (wet - jump)).clamp(0.0, 1.0);
    final small = a.copyWith(top: 3, bottom: 1);
    var me =
        (t < jump
                ? _walks(
                    small,
                    const Offset(-5.0, -1.0),
                    const Offset(-.8, -1.0),
                    1,
                    10,
                    t,
                    then: .9,
                  )
                : _stands(
                    small,
                    -.8 + 1.7 * k,
                    -1.0,
                    .9,
                    t,
                    arms: k < 1 ? 1.4 * _ease(0, .2, k) : .5,
                    mouth: .6,
                  ).copyWith(swing: k < 1 ? .5 * math.sin(k * 14) : 0))
            .copyWith(size: _childSize);
    me = me.copyWith(
      pos: V3(
        me.pos.x,
        t < jump ? .92 : .92 * (1 - k) + 2.6 * k * (1 - k),
        me.pos.z,
      ),
    );
    return _cut(
      actors: [
        me,
        for (final (i, (x, z)) in const [
          (-5.3, .9),
          (4.9, .7),
          (5.7, -.2),
        ].indexed)
          _stands(
            _kid(i + 2),
            x,
            z,
            x < 0 ? 1.2 : -1.2,
            t,
            arms: 1.6 * _ease(18.4, 19, t) * (.8 + .2 * math.sin(t * 9 + i)),
            jump: .25 * math.sin(t * 7 + i).abs() * _ease(18.4, 19, t),
            seed: i * 2,
          ).copyWith(size: _childSize),
      ],
      bodies: _tableSplash(.9, -1.0, t - wet),
    );
  },
);

final FilmShot _tableJob = _tableShot(
  seconds: 24,
  light: _tableKitchen,
  set: const [
    On('stove', 4.6, -2.8),
    On('counter', 6.6, -2.9),
    On('sinkunit', -4.6, -2.9),
    On('bigfridge', 2.2, -2.8),
    On('cabinet', -.6, -2.9),
  ],
  from: const Shot(-2.2, -.4, .5, .2, 8.6, y: 1.8),
  to: const Shot(1.7, -.2, -.1, .13, 4.8, y: 1.6),
  lines: const [
    FilmLine(1.2, 'a', 'My first job was carrying plates.'),
    FilmLine(7, 'a', 'The cook said: never more than four.'),
    FilmLine(13, 'a', 'I took seven, to look clever.'),
    FilmLine(18.5, 'a', 'I lasted one whole morning.'),
  ],
  act: (t, a, b, who) {
    const fall = 15.0;
    final walker = _roams(
      a,
      const [
        (0.0, Offset(-5.2, -.2)),
        (6.0, Offset(-2.0, .4)),
        (9.0, Offset(-2.0, .4)),
        (fall, Offset(1.2, .5)),
      ],
      t,
      then: .1,
      talk: who == 'a',
    );
    final cook = _stands(
      _tableCook,
      3.6,
      -.9,
      -1.2 + .3 * _ease(fall, fall + 1, t),
      t,
      reach: 1.1 * _pulse(7, 12.4, t),
      left: 0,
      arms: 2.2 * _pulse(fall + .3, 21, t),
      jump: .2 * _pulse(fall + .2, fall + .8, t),
      turn: .3 * math.sin(t * 9) * _pulse(17, 23, t),
      mouth: .7 * _ease(fall + .3, fall + .6, t) * (1 - _ease(20, 21, t)),
      seed: 6,
    );
    final (washer, wet) = _inHands(
      _stands(
        _passer(6),
        -4.6,
        -1.6,
        turnToward(_pi, .9, _ease(fall + .4, fall + 1.2, t)),
        t,
        seed: 3,
      ),
      'table_plate',
      drop: .1,
    );
    if (t < fall) {
      final (me, plates) = _inHands(walker, 'table_plates', drop: .1);
      return _cut(actors: [me, cook, washer], bodies: [plates, wet]);
    }
    final k = t - fall;
    return _cut(
      actors: [
        walker.copyWith(
          arms: 1.5 * _pulse(fall, fall + 3, t),
          nod: .25 * _ease(18, 19, t),
        ),
        cook,
        washer,
      ],
      bodies: [
        wet,
        for (var i = 0; i < 7; i++)
          _prop(
            On(
              'table_plate',
              1.3 + (i - 3) * .34 * math.min(1.0, k * 1.6),
              1.0 + (i % 3) * .3 * math.min(1.0, k * 1.6),
              y: math.max(0.0, 1.5 + i * .08 - (3.4 + i % 3) * k * k * 2),
              r: i * .7,
            ),
          ),
      ],
    );
  },
);

final FilmShot _tableForty = _tableShot(
  seconds: 22,
  light: _tableBar,
  set: _tableAtBar,
  from: const Shot(.9, .9, -.6, .1, 3.2, y: 1.95),
  to: const Shot(-.1, .3, .25, .17, 6.4, y: 1.8),
  lines: const [
    FilmLine(1.2, 'b', 'All seven of them?'),
    FilmLine(6, 'a', 'Six. I saved one. I still have it.'),
    FilmLine(12, 'b', 'You are making this up!'),
    FilmLine(17, '', 'And {b} laughed, and laughed.'),
  ],
  act: (t, a, b, who) {
    final laugh = _ease(11.6, 13, t);
    final two = _tableTwo(
      a,
      b,
      t,
      who,
      bar: true,
      nodB: -.16 * laugh + .1 * laugh * math.sin(t * 8),
      laughB: .5 * laugh * math.sin(t * 9).abs(),
      laughA: .3 * laugh * math.sin(t * 7).abs(),
    );
    final (me, plate) = _inHands(
      two[0],
      'table_lastplate',
      take: _ease(5.4, 7, t),
      drop: .3,
      up: .42,
      out: .08,
      r: 1.45,
      from: const On('table_lastplate', .5, 1.0, y: .3),
    );
    return _cut(
      actors: [
        me,
        two[1],
        _stands(_tableSam, .3, -2.82, .2, t, seed: 5, nod: .05),
        ..._tableFullBar(t, glad: 13),
      ],
      bodies: [plate],
    );
  },
);

/// Those who have come to the wedding, along the back of the hall. They clap,
/// and throw their arms up at [gasp].
List<Actor> _tableWedding(double t, {double gasp = 99, double clap = 0}) => [
  for (final (i, (x, z, who)) in const [
    (-5.7, -1.2, 1),
    (-3.9, -2.0, 4),
    (-2.0, -2.4, 7),
    (-.1, -2.4, 2),
    (3.9, -2.4, 5),
    (5.7, -1.3, 8),
  ].indexed)
    _stands(
      _passer(who),
      x,
      z,
      -.16 * x,
      t,
      reach: 1.1 * clap * (.86 + .14 * math.sin(t * 8 + i * 1.7)),
      wrap: .5 * clap,
      arms: 2.0 * _pulse(gasp + i * .08, gasp + 3, t),
      jump: .2 * _pulse(gasp + i * .08, gasp + .7 + i * .08, t),
      nod: .06 * math.sin(t * 3 + i),
      seed: i * 1.3,
    ),
];

final FilmShot _tableCakeFalls = _tableShot(
  seconds: 24,
  light: _tableHall,
  set: const [On('table_bunting', 0, -3.3), On('table_caketable', 2.0, -.6)],
  from: const Shot(-.6, -.7, -.5, .2, 9.4, y: 2.0),
  to: const Shot(1.8, -.4, .15, .12, 5.4, y: 1.6),
  lines: const [
    FilmLine(1.2, 'a', 'Then there was the wedding dance.'),
    FilmLine(7, 'a', 'I had practised for a month.'),
    FilmLine(12.5, 'a', 'On the third turn, I found the cake.'),
    FilmLine(18.5, 'a', 'Or the cake found the floor.'),
  ],
  act: (t, a, b, who) {
    final dressed = a.copyWith(top: 15, shirt: 15, bottom: 10, pants: 0);
    final dancing = _ease(1.6, 2.6, t) * (1 - _ease(9.4, 10, t));
    final me = t < 10
        ? _stands(
            dressed,
            -2.4,
            .5,
            // Two whole turns, there and back.
            1.4 * math.sin(t * 1.3) * dancing + 1.6 * _ease(9.2, 10, t),
            t,
            talk: who == 'a',
            arms: 1.1 * dancing,
            jump: .16 * math.sin(t * 5).abs() * dancing,
            tilt: .1 * math.sin(t * 2.6) * dancing,
          )
        : _walks(
            dressed,
            const Offset(-2.4, .5),
            const Offset(.6, .1),
            10,
            14,
            t,
            then: .7,
            talk: who == 'a',
          );
    return _cut(
      actors: [
        t < 14 ? me : me.copyWith(arms: 1.6 * _pulse(14, 17.6, t)),
        ..._tableWedding(
          t,
          gasp: 14.4,
          clap: _ease(1, 2, t) * (1 - _ease(13, 14, t)),
        ),
      ],
      bodies: [_tableCake(2.0, -.6, _ease(14, 15.6, t))],
    );
  },
);

final FilmShot _tablePatient = _tableShot(
  seconds: 24,
  set: _tableCups,
  from: const Shot(-.6, .4, .55, .2, 7.8, y: 1.8),
  to: const Shot(.1, .2, -.35, .1, 4.0, y: 1.95),
  lines: const [
    FilmLine(1.2, 'b', 'Who would marry a dancer like that?'),
    FilmLine(7, 'a', 'Somebody very patient.'),
    FilmLine(12.5, 'b', 'Then you were lucky.'),
    FilmLine(17.5, 'a', 'Yes. I was. I am.'),
  ],
  act: (t, a, b, who) {
    // The steps, shown once more next to the table, and a bow.
    final step = _ease(0, .6, t) * (1 - _ease(5.6, 6.4, t));
    final me = t < 9.5
        ? _stands(
            _tableOldA(a),
            -2.3,
            1.5,
            turnToward(
              .9 + 1.0 * math.sin(t * 1.4) * step,
              headingOf(const Offset(-2.3, 1.5), const Offset(-1.0, 1.3)),
              _ease(8.7, 9.5, t),
            ),
            t,
            talk: who == 'a',
            arms: 1.0 * step,
            jump: .1 * math.sin(t * 5).abs() * step,
            bend: .6 * _pulse(6.6, 9.2, t),
          )
        : _tableCome(
            _tableOldA(a),
            [
              (9.5, const Offset(-2.3, 1.5)),
              (11.4, const Offset(-1.0, 1.3)),
              (13.0, _tableFeet(true)),
            ],
            true,
            13.8,
            t,
            talk: who == 'a',
          );
    return _cut(
      actors: [
        me,
        _tableSeat(
          _tableOldB(b),
          false,
          t,
          talk: who == 'b',
          nod: .05 * math.sin(t * 4) * step,
        ),
        ..._tableFull(t, glad: 2),
      ],
    );
  },
);

final FilmShot _tableLittleHouse = _tableShot(
  seconds: 24,
  light: _tableDream,
  set: const [On('table_littlehouse', 1.8, -3.0)],
  from: const Shot(1.2, -1.6, -.5, .14, 11, y: 2.2),
  to: const Shot(.7, .8, .2, .1, 5.0, y: 1.8),
  lines: const [
    FilmLine(1.2, 'a', 'There was a little house we wanted.'),
    FilmLine(7, 'a', 'A yellow door, and one apple tree.'),
    FilmLine(13, 'a', 'We counted our coins every Sunday.'),
    FilmLine(19, '', 'They never did have enough.'),
  ],
  act: (t, a, b, who) {
    // Up to the fence with their backs to us, and then round to each other.
    final round = _ease(11.4, 12.8, t);
    Actor one(AvatarConfig c, double x, double face) => t < 11.4
        ? _walks(c, Offset(x, 3.4), Offset(x, 1.0), .4, 4.4, t)
        : _stands(
            c,
            x,
            1.0,
            turnToward(_pi, face, round),
            t,
            nod: .16 * round + .1 * _ease(19, 20, t),
          );
    final me = one(a, 1.75, -.7);
    final (you, jar) = _inHands(one(b, -.4, .7), 'table_jar', drop: .3, r: 0);
    // One coin after the other goes into the jar.
    final drop = (t - 13.4) / 1.6, coin = drop - drop.floorToDouble();
    return _cut(
      actors: [
        t < 11.4
            ? me.copyWith(
                reach: math.max(me.reach, 1.4 * _pulse(6.6, 10.6, t)),
                leftArm: 0,
              )
            : me.copyWith(reach: .9 * _ease(12.6, 13.4, t), leftArm: 0),
        you,
      ],
      bodies: [
        jar,
        if (t > 13.4 && t < 20 && coin < .7)
          _tableCoin(
            V3(you.pos.x + .42, you.palm(left: true).y + 1.3 - coin * .9, 1.5),
          ),
      ],
    );
  },
);

/// A gold coin on its way into the jar.
Body _tableCoin(V3 at) {
  final polys = <Poly>[];
  addBox(
    polys,
    at + const V3(-.09, 0, -.03),
    at + const V3(.09, .18, .03),
    const Color(0xFFFFD34D),
    finish: Finish.glow,
  );
  return Body(polys);
}

final FilmShot _tableYellow = _tableShot(
  seconds: 24,
  set: _tableCups,
  from: const Shot(-.7, .7, .4, .12, 2.9, y: 1.8),
  to: const Shot(.4, .1, -.45, .16, 5.6, y: 1.8),
  lines: const [
    FilmLine(1.2, 'b', 'A yellow door. I like that.'),
    FilmLine(7, 'a', 'I know you do.'),
    FilmLine(12, 'b', 'How would you know what I like?'),
    FilmLine(18, 'a', 'A lucky guess.'),
  ],
  act: (t, a, b, who) {
    final two = _tableTwo(
      a,
      b,
      t,
      who,
      nodB: -.05,
      turnB: .3 * _pulse(12, 20, t),
    );
    final (me, card) = _tableRead(two[0], _TablePage.house, a, b);
    return _cut(actors: [me, two[1], ..._tableFull(t)], bodies: [card]);
  },
);

final FilmShot _tableAgain = _tableShot(
  seconds: 25,
  light: _tableRoom,
  set: [
    ..._tableBigWindow,
    ..._tableSeven(_tableZ),
    _tableCupA(_tableZ),
    _tableCupB(_tableZ),
    ..._tableGuestSet(-5, -1.5),
  ],
  from: const Shot(2.0, -1.4, .55, .18, 8.4, y: 1.8),
  to: const Shot(4.0, -2.2, -.2, .06, 3.8, y: 2.0),
  gloom: .2,
  lines: const [
    FilmLine(1.2, 'b', 'Where did you say you grew up?'),
    FilmLine(7, 'a', 'By a river, with a broken bridge.'),
    FilmLine(13, 'b', 'Did I ask you that already?'),
    FilmLine(19, 'a', 'Ask as often as you like.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      // {b} has got up and looks out, and {a} comes after.
      _walks(
        _tableOldA(a),
        const Offset(1.7, -1.5),
        const Offset(3.2, -2.1),
        3,
        6.4,
        t,
        then: 1.1,
        talk: who == 'a',
      ).copyWith(nod: .05),
      _stands(
        _tableOldB(b),
        4.9,
        -2.2,
        turnToward(_pi + .2, -1.0, _ease(8.6, 10.2, t)),
        t,
        talk: who == 'b',
        nod: .12 * _ease(12, 13.4, t),
        turn: -.3 * _pulse(13, 17, t),
        seed: 2,
      ),
      ..._tableGuests(t, -5, -1.5, 2),
    ],
  ),
);

final FilmShot _tableMet = _tableShot(
  seconds: 24,
  light: _tableBar,
  set: _tableAtBar,
  from: const Shot(.7, .9, -.7, .12, 4.6, y: 1.9),
  to: const Shot(-.6, .9, .55, .06, 2.8, y: 2.0),
  gloom: .2,
  lines: const [
    FilmLine(2, '', 'Then {b} looked at {a} for a long time.'),
    FilmLine(9, 'b', 'Have we met before?'),
    FilmLine(15.5, 'a', 'I was hoping you would ask.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      ..._tableTwo(
        a,
        b,
        t,
        who,
        bar: true,
        nodB: -.08 * _ease(1, 3, t),
        turnB: .16 * math.sin(t * .9) * (1 - _ease(6, 8, t)),
        nodA: .1 * _pulse(14.6, 17, t),
      ),
      _stands(_tableWaiter, .3, -2.82, -.1, t, seed: 4),
      ..._tableFullBar(t),
    ],
  ),
);

final FilmShot _tableGoodbye = _tableShot(
  seconds: 24,
  light: _tableNight,
  set: const [On('table_front', 0, -4.6)],
  from: const Shot(1.3, -1.9, -.4, .1, 5.0, y: 1.9),
  to: const Shot(-.9, -1.4, .35, .14, 9.6, y: 2.3),
  lines: const [
    FilmLine(1.2, 'Nurse', 'Time to go home, {b}.'),
    FilmLine(6.5, 'b', 'Goodbye. You tell good stories.'),
    FilmLine(13, 'a', 'Come on Friday. I have more.'),
    FilmLine(19, 'b', 'Perhaps I will.'),
  ],
  act: (t, a, b, who) {
    const start = Offset(.7, -1.6), end = Offset(-3.4, -.6);
    final way = headingOf(start, end);
    final you = t < 11.5
        ? _stands(
            _tableOldB(b),
            start.dx,
            start.dy,
            turnToward(.95, way, _ease(10.2, 11.4, t)),
            t,
            talk: who == 'b',
            bend: .3 * _pulse(6.4, 9, t),
            seed: 2,
          )
        : _walks(
            _tableOldB(b),
            start,
            end,
            11.5,
            18,
            t,
            then: 1.35,
            talk: who == 'b',
          );
    return _cut(
      actors: [
        _stands(
          _tableOldA(a),
          2.5,
          -2.1,
          -1.0,
          t,
          talk: who == 'a',
          // A hand goes up, and stays up.
          arms: 1.9 * _ease(12.6, 13.6, t) * (.94 + .06 * math.sin(t * 7)),
          left: 0,
        ),
        you,
        _roams(
          _tableNurse,
          const [
            (0.0, Offset(-1.2, -1.2)),
            (11.0, Offset(-1.2, -1.2)),
            (17.4, Offset(-5.0, -.3)),
          ],
          t,
          then: 1.2,
          talk: who == 'Nurse',
        ),
      ],
      bodies: [_tableSignOver()],
    );
  },
);

final FilmShot _tableTruth = _tableShot(
  seconds: 26,
  light: _tableLateBar,
  set: [
    ..._tableBarBack,
    ..._tableSeven(_tableBarZ, pot: false, sign: false),
    _tableCupA(_tableBarZ),
    const On('table_chairsup', -5.3, .9),
    const On('table_chairsup', 5.6, 1.0),
  ],
  from: const Shot(-1.2, -.2, -.35, .24, 8.6, y: 1.8),
  to: const Shot(-.3, -2.0, .42, .1, 4.0, y: 2.0),
  lines: const [
    FilmLine(1.2, 'Sam', 'Who was that, really?'),
    FilmLine(6, 'Waiter', '{b} is the one {a} married.'),
    FilmLine(12, 'Sam', 'Married? But {b} did not know the name.'),
    FilmLine(19, 'Waiter', 'Some Fridays it is all there. Some, nothing.'),
  ],
  act: (t, a, b, who) {
    // The cup that stayed full goes back to the bar.
    final (sam, cup) = _inHands(
      _walks(
        _tableSam,
        const Offset(-2.2, .7),
        const Offset(-1.3, -1.5),
        .6,
        4.8,
        t,
        then: 1.5,
        talk: who == 'Sam',
      ),
      'table_cup',
      drop: .1,
    );
    return _cut(
      actors: [
        sam,
        _stands(
          _tableWaiter,
          .5,
          -2.82,
          -.75 + .6 * _ease(18, 20, t),
          t,
          talk: who == 'Waiter',
          nod: .16 * _ease(20, 22, t),
          seed: 4,
        ),
      ],
      bodies: [cup],
    );
  },
);

final FilmShot _tableGoodDay = _tableShot(
  seconds: 24,
  set: [
    ..._tableBigWindow,
    ..._tableSeven(-.3, pot: false, sign: false),
    const On('cake', 0, -.3, y: _tableTop, k: .8),
    const On('table_bunting', 0, -3.1),
    const On('balloons', -2.4, -1.7),
    const On('balloons', 2.4, -1.7),
    ..._tableGuestSet(-5, -1.5),
    ..._tableGuestSet(5, -1.5),
  ],
  from: const Shot(0, .2, .4, .14, 5.0, y: 2.0),
  to: const Shot(0, .2, -.15, .16, 7.8, y: 1.9),
  lines: const [
    FilmLine(1.2, '', 'On the good Fridays, they celebrate.'),
    FilmLine(7, 'b', '{a}! It is our day. You remembered!'),
    FilmLine(13, 'a', 'I wrote it down, to be sure.'),
    FilmLine(18.5, 'b', 'Forty six years of you.'),
  ],
  act: (t, a, b, who) {
    const pa = Offset(-1.5, 1.1), pb = Offset(1.5, 1.1);
    final (two, air) = t < 16.4
        ? (
            [
              _stands(
                _tableOldA(a),
                pa.dx,
                pa.dy,
                1.0,
                t,
                talk: who == 'a',
                nod: .1 * _pulse(13, 17, t),
              ),
              _stands(
                _tableOldB(b),
                pb.dx,
                pb.dy,
                -1.0,
                t,
                talk: who == 'b',
                arms: 1.8 * _pulse(6.8, 10, t),
                jump: .2 * math.sin(t * 6).abs() * _pulse(6.8, 9.4, t),
                seed: 2,
              ),
            ],
            const <Particle>[],
          )
        : _hug(t - 16.4, _tableOldA(a), _tableOldB(b), pa, pb);
    return _cut(
      actors: [...two, ..._tableFull(t, glad: 1)],
      air: [
        ...air,
        if (t > 6)
          for (var i = 0; i < 5; i++)
            Particle(
              i.isEven ? 'heart' : 'star',
              V3(-1.6 + i * .8, 2.6 + (i % 2) * .3, -.2),
              (t * .3 + i / 5) % 1.0,
            ),
      ],
    );
  },
);

final FilmShot _tableForgot = _tableShot(
  seconds: 24,
  light: _tableBar,
  set: _tableAtBar,
  from: const Shot(.9, 1.0, -.45, .16, 7.2, y: 1.8),
  to: const Shot(.1, .9, .3, .1, 4.0, y: 1.95),
  gloom: .2,
  lines: const [
    FilmLine(1.2, '', 'On the other Fridays, {a} starts again.'),
    FilmLine(7, 'a', 'Hello. My name is {a}. May I sit here?'),
    FilmLine(13.5, 'b', 'If you like. Do I know you?'),
    FilmLine(19, '', 'Never once does {a} say: try to remember.'),
  ],
  act: (t, a, b, who) {
    final come = _tableCome(
      _tableOldA(a),
      [
        (1.4, const Offset(3.5, 3.6)),
        (4.4, const Offset(2.2, 2.1)),
        (14.6, const Offset(2.2, 2.1)),
        (16.0, const Offset(1.05, 1.95)),
        (17.4, _tableFeet(false, _tableBarZ)),
      ],
      false,
      17.8,
      t,
      z: _tableBarZ,
      talk: who == 'a',
    );
    final me = come.copyWith(
      bend: math.max(come.bend, .4 * _pulse(6.6, 9.6, t)),
      facing: t > 4.4 && t < 14.6
          ? turnToward(come.facing, -1.75, _ease(4.4, 5.2, t))
          : null,
    );
    final (held, flowers) = _inHands(me, 'table_bouquet', drop: .2);
    return _cut(
      actors: [
        held,
        _tableSeat(
          _tableOldB(b),
          true,
          t,
          z: _tableBarZ,
          talk: who == 'b',
          turn: -.5 * (1 - _ease(5, 7, t)),
        ),
        _stands(_tableWaiter, .3, -2.82, .3, t, seed: 4),
        ..._tableFullBar(t),
      ],
      bodies: [flowers],
    );
  },
);

final FilmShot _tableDanceTwo = _tableShot(
  seconds: 24,
  light: _tableBall,
  set: const [On('table_bunting', 0, -3.3), On('table_caketable', 4.6, -.6)],
  from: const Shot(.4, -.4, .5, .28, 9.8, y: 2.0),
  to: const Shot(0, .2, -.25, .1, 4.8, y: 1.9),
  lines: const [
    FilmLine(1.2, '', 'And the one who danced with {a} that day?'),
    FilmLine(7.5, '', 'It was {b}, who did not mind about the cake.'),
    FilmLine(14.5, 'b', 'Keep dancing. Do not stop now.'),
  ],
  act: (t, a, b, who) {
    final long = Interaction.dance.seconds - 3;
    final (two, air) = _together(
      Interaction.dance,
      t < 1.5 ? t : 1.5 + (t - 1.5) % long,
      a.copyWith(top: 15, shirt: 15, bottom: 10, pants: 0),
      b.copyWith(top: 16, shirt: 6),
      const Offset(-1.6, .2),
      const Offset(1.6, .2),
    );
    return _cut(
      actors: [
        ...two,
        for (final p in _tableWedding(t, clap: 1))
          if (p.pos.x < 3) p,
      ],
      air: air,
      bodies: [_tableCake(4.6, -.6, 1)],
    );
  },
);

final FilmShot _tableSecond = _tableShot(
  seconds: 25,
  light: _tableNight,
  rain: true,
  set: const [On('table_corner', 0, -5.8), On('table_sign', 1.5, -2.2)],
  from: const Shot(-.4, -1.4, -.5, .16, 11, y: 2.5),
  to: const Shot(.1, .1, .2, .08, 3.8, y: 2.0),
  gloom: .2,
  lines: const [
    FilmLine(1.2, '', 'But there is one thing {a} has told nobody.'),
    FilmLine(7.5, 'a', 'On Monday I could not find our street.'),
    FilmLine(13.5, 'a', 'On Wednesday I lost the word for spoon.'),
    FilmLine(19.5, '', '{a} has started to forget, too.'),
  ],
  act: (t, a, b, who) {
    final me = _roams(
      _tableOldA(a),
      const [
        (.4, Offset(-5.0, -.6)),
        (4.6, Offset(-1.4, -.7)),
        (6.4, Offset(-1.4, -.7)),
        (8.8, Offset(.1, .2)),
      ],
      t,
      then: .2,
      talk: who == 'a',
    );
    return _cut(
      actors: [
        me.copyWith(
          // Which way was it?
          turn:
              .9 * math.sin((t - 4.6) * 2.4) * _pulse(4.4, 6.6, t) +
              .6 * math.sin((t - 9) * 1.5) * _pulse(9, 13.4, t),
          nod: .26 * _ease(17, 19, t),
        ),
      ],
    );
  },
);

final FilmShot _tablePages = _tableShot(
  seconds: 25,
  light: _tableHome,
  set: const [
    On('table_notes', 0, -3.3),
    On('desk', -2.4, -2.6),
    On('table_bills', -2.2, -2.5, y: 1.36),
  ],
  from: const Shot(-.2, -2.0, .45, .1, 6.8, y: 2.3),
  to: const Shot(0, .4, -.15, .06, 2.9, y: 1.9),
  gloom: .1,
  lines: const [
    FilmLine(1.2, '', 'So it all goes on the backs of the bills.'),
    FilmLine(7.5, 'a', 'The house we wanted. The yellow door.'),
    FilmLine(14, 'a', 'Us, when our hair still had colour.'),
    FilmLine(20, 'a', 'One of us will need these.'),
  ],
  act: (t, a, b, who) {
    // Off the wall it comes, and into the light.
    const wall = Offset(.3, -2.2), near = Offset(0, .3);
    final way = headingOf(wall, near);
    final me = t < 3.6
        ? _stands(
            _tableOldA(a),
            wall.dx,
            wall.dy,
            turnToward(_pi, way, _ease(2.2, 3.5, t)),
            t,
          )
        : _walks(
            _tableOldA(a),
            wall,
            near,
            3.6,
            6.4,
            t,
            then: 0,
            talk: who == 'a',
          );
    final (held, card) = _holdsUp(
      me,
      (at, face) => _tableCard(
        at + V3(math.sin(face) * .06, -.4, .07 * math.cos(face)),
        t < 13.5 ? _TablePage.house : _TablePage.two,
        a,
        b,
      ),
      up: .1,
    );
    return _cut(actors: [held.copyWith(nod: .14)], bodies: [if (t > 2.9) card]);
  },
);

final FilmShot _tablePromise = _tableShot(
  seconds: 24,
  light: _tableLateBar,
  set: [
    ..._tableBarBack,
    ..._tableSeven(_tableBarZ, pot: false),
    const On('table_chairsup', -5.3, .9),
    const On('table_chairsup', 5.6, 1.0),
  ],
  from: const Shot(-1.4, -.4, -.45, .2, 7.8, y: 1.9),
  to: const Shot(-2.2, -.7, .08, .1, 3.9, y: 1.85),
  lines: const [
    FilmLine(1.2, 'a', 'If I forget to ask for these, bring them.'),
    FilmLine(7.5, 'Waiter', 'Every Friday. You have my word.'),
    FilmLine(13.5, 'a', 'Even if I say they are not mine?'),
    FilmLine(19, 'Waiter', 'Then we will read them to you.'),
  ],
  act: (t, a, b, who) {
    const z = -.75;
    final me = _walks(
      _tableOldA(a),
      const Offset(-4.7, -1.6),
      const Offset(-2.9, z),
      0,
      3,
      t,
      then: 1.2,
      talk: who == 'a',
    );
    final other = _walks(
      _tableWaiter,
      const Offset(.4, -1.3),
      const Offset(-1.58, z),
      3.4,
      5.6,
      t,
      then: -1.2,
      talk: who == 'Waiter',
    );
    // From the one pair of hands into the other.
    final give = _ease(8, 9.2, t), take = _ease(6.4, 7.6, t);
    final (mine, box) = _inHands(me, 'table_box', take: 1 - give, drop: .2);
    final (theirs, box2) = _inHands(other, 'table_box', take: take, drop: .2);
    return _cut(actors: [mine, theirs], bodies: [give < .5 ? box : box2]);
  },
);

final FilmShot _tableWalkHome = _tableShot(
  seconds: 22,
  light: _tableGrey,
  rain: true,
  set: const [On('table_front', 0, -4.6)],
  from: const Shot(2.2, -2.2, -.5, .08, 6.4, y: 2.0),
  to: const Shot(-1.8, -1.0, .3, .16, 12.4, y: 2.8),
  shade: (t) => .3 * _ease(14, 22, t),
  lines: const [
    FilmLine(1.2, '', 'Week after week, the box grew fuller.'),
    FilmLine(8, '', 'Then came the hardest Friday of all.'),
  ],
  act: (t, a, b, who) {
    final (me, umbrella) = _inHands(
      _walks(
        _tableOldA(a),
        const Offset(2.6, -2.8),
        const Offset(-5.6, .6),
        3,
        19,
        t,
      ),
      'table_umbrella',
      drop: .1,
      up: .1,
    );
    return _cut(
      actors: [
        me,
        _walks(
          _passer(5),
          const Offset(-9.0, 1.9),
          const Offset(9.0, 2.0),
          0,
          13,
          t,
        ),
      ],
      bodies: [_tableSignOver(), umbrella],
    );
  },
);

/// The pile of bills, where {b} will find it.
On _tablePile(double z) =>
    On('table_bills', .06, z + .36, y: _tableTop, r: -.2);

final FilmShot _tableStranger = _tableShot(
  seconds: 27,
  light: _tableBar,
  set: [..._tableAtBar, _tablePile(_tableBarZ)],
  from: const Shot(-1.2, -.4, -.55, .2, 8.8, y: 1.9),
  to: const Shot(-.3, 1.0, .3, .26, 3.4, y: 1.6),
  lines: const [
    FilmLine(1.2, '', '{b} came in, and did not know {a} at all.'),
    FilmLine(8, 'a', 'Good evening. Let me introduce myself.'),
    FilmLine(15, 'a', 'My name is...'),
    FilmLine(20.5, 'b', 'What are these, on the table?'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _tableSeat(
        _tableOldA(a),
        false,
        t,
        z: _tableBarZ,
        talk: who == 'a',
        nod: .2 * _ease(16.4, 18, t),
      ),
      _tableCome(
        _tableOldB(b),
        [
          (.4, const Offset(-4.3, -2.4)),
          (5.2, const Offset(-1.0, -.4)),
          (6.8, _tableFeet(true, _tableBarZ)),
        ],
        true,
        8,
        t,
        z: _tableBarZ,
        talk: who == 'b',
        nod: .16 * _ease(18.6, 20, t),
      ),
      _stands(_tableNurse, -5.8, -1.2, 1.1, t, seed: 7),
      _stands(_tableWaiter, .3, -2.82, -.2, t, seed: 4),
      ..._tableFullBar(t, left: false),
    ],
  ),
);

final FilmShot _tableFirstPage = _tableShot(
  seconds: 25,
  set: _tableCups,
  from: const Shot(.2, .1, .5, .14, 6.0, y: 1.8),
  to: const Shot(.75, .6, -.1, .06, 2.7, y: 1.85),
  gloom: .2,
  lines: const [
    FilmLine(2.5, 'b', '\u201cIf you are reading this, I am {a}.\u201d'),
    FilmLine(9.5, 'b', '\u201cI will always wait for you.\u201d'),
    FilmLine(16, 'b', '\u201cAt table seven. Every Friday.\u201d'),
  ],
  act: (t, a, b, who) {
    final (you, card) = _tableRead(
      _tableSeat(_tableOldB(b), false, t, talk: who == 'b'),
      _TablePage.first,
      a,
      b,
    );
    return _cut(
      actors: [
        _tableSeat(_tableOldA(a), true, t, nod: .1),
        you,
        ..._tableFull(t),
      ],
      bodies: [card],
    );
  },
);

final FilmShot _tableTurns = _tableShot(
  seconds: 25,
  light: _tableBar,
  set: _tableAtBar,
  from: const Shot(0, .8, -.5, .24, 6.4, y: 1.8),
  to: const Shot(-.7, 1.3, .1, .06, 2.7, y: 1.85),
  gloom: .2,
  lines: const [
    FilmLine(1.2, '', 'Bill after bill. Stories, drawings, notes.'),
    FilmLine(8, 'b', 'A little house with a yellow door.'),
    FilmLine(14, 'b', 'Two young people. A cake on its side.'),
    FilmLine(20.5, 'b', 'That one looks like me.'),
  ],
  act: (t, a, b, who) {
    final (you, card) = _tableRead(
      _tableSeat(_tableOldB(b), true, t, z: _tableBarZ, talk: who == 'b'),
      t < 7
          ? _TablePage.first
          : t < 13.5
          ? _TablePage.house
          : t < 17.5
          ? _TablePage.cake
          : _TablePage.two,
      a,
      b,
      z: _tableBarZ,
    );
    return _cut(
      actors: [
        _tableSeat(_tableOldA(a), false, t, z: _tableBarZ),
        you,
        _stands(_tableWaiter, .3, -2.82, -.2, t, seed: 4),
        _stands(_tableSam, 2.0, -2.82, -.4, t, seed: 5),
        ..._tableFullBar(t),
      ],
      bodies: [card],
    );
  },
);

/// The room when the others have gone home, with one lamp left on.
final _tableAlone = [..._tableEmpty, _tablePile(_tableZ)];

final FilmShot _tableSaturday = _tableShot(
  seconds: 24,
  light: _tableLate,
  set: [..._tableEmpty, _tableCupA(_tableZ), _tableCupB(_tableZ)],
  from: const Shot(.75, .6, -.45, .06, 2.7, y: 1.85),
  to: const Shot(0, .1, .25, .15, 5.8, y: 1.8),
  gloom: .1,
  lines: const [
    FilmLine(2, '', 'At the very end there was one sentence.'),
    FilmLine(8, 'b', '\u201cForget me every Friday, if you must.\u201d'),
    FilmLine(15.5, 'b', '\u201cI will fall in love again on Saturday.\u201d'),
  ],
  act: (t, a, b, who) {
    final (you, card) = _tableRead(
      _tableSeat(_tableOldB(b), false, t, talk: who == 'b'),
      _TablePage.last,
      a,
      b,
    );
    return _cut(
      actors: [_tableSeat(_tableOldA(a), true, t, nod: .1), you],
      bodies: [card],
    );
  },
);

final FilmShot _tableHands = _tableShot(
  seconds: 26,
  light: _tableLate,
  set: [..._tableAlone, _tableCupA(_tableZ), _tableCupB(_tableZ)],
  from: const Shot(.3, .1, -.45, .18, 6.0, y: 1.8),
  to: const Shot(0, .5, .1, .16, 3.3, y: 1.75),
  lines: const [
    FilmLine(2, '', '{b} looked up, with wet eyes.'),
    FilmLine(9, 'b', 'I don\u2019t remember everything.'),
    FilmLine(16, 'a', 'That is all right. We have time.'),
  ],
  act: (t, a, b, who) => _tableClasp(t, a, b, who, _ease(5, 8, t)),
);

final FilmShot _tableSip = _tableShot(
  seconds: 24,
  light: _tableLateBar,
  set: [
    ..._tableBarBack,
    ..._tableSeven(_tableBarZ),
    const On('table_cup', .4, _tableBarZ + .3, y: _tableTop),
    _tablePile(_tableBarZ),
    const On('table_chairsup', -5.3, .9),
    const On('table_chairsup', 5.6, 1.0),
  ],
  from: const Shot(-.7, .9, .6, .1, 3.0, y: 1.95),
  to: const Shot(.1, .4, -.25, .16, 5.8, y: 1.8),
  lines: const [
    FilmLine(2, '', 'Then {b} took a sip of tea.'),
    FilmLine(9, 'b', 'So... have we met before?'),
    FilmLine(16.5, 'a', 'Every Friday.'),
  ],
  act: (t, a, b, who) {
    final two = _tableTwo(
      a,
      b,
      t,
      who,
      bar: true,
      nodB: -.08 * _pulse(3, 7, t),
    );
    // Up to the mouth, and down again.
    final up = _ease(2, 3.8, t) * (1 - _ease(6, 7.8, t));
    const down = V3(-.42, _tableTop, _tableBarZ + .3);
    final rest = down + const V3(0, .14, 0);
    const mouth = V3(-.56, 1.94, _tableBarZ + .3);
    final you = _tableReach(
      two[1].copyWith(bend: .35 * (1 - up)),
      rest + (mouth - rest) * up,
      left: true,
    );
    final at =
        down * (1 - up) +
        (you.palm(left: true) + const V3(.06, -.12, .04)) * up;
    return _cut(
      actors: [
        two[0],
        you,
        _stands(_tableWaiter, .3, -2.82, 0, t, seed: 4),
        _stands(_tableSam, 2.0, -2.82, -.2, t, seed: 5),
      ],
      bodies: [_prop(On('table_cup', at.x, at.z, y: at.y))],
    );
  },
);

final FilmShot _tableAway = _tableShot(
  seconds: 25,
  light: _tableLate,
  set: [
    ..._tableEmpty,
    _tableCupA(_tableZ),
    _tableCupB(_tableZ),
    _tablePile(_tableZ),
  ],
  from: const Shot(0, .6, -.35, .3, 2.6, y: 1.5),
  to: const Shot(0, -.4, .25, .2, 8.8, y: 2.0),
  shade: (t) => _ease(21, 25, t),
  lines: const [
    FilmLine(2, '', 'Two cups of tea.'),
    FilmLine(8, '', 'Two hands, holding each other.'),
    FilmLine(14.5, '', 'Until next Friday. And the one after.'),
  ],
  act: (t, a, b, who) => _tableClasp(
    t,
    a,
    b,
    who,
    1,
    others: [
      _stands(_tableWaiter, 2.9, -1.9, -.9, t, seed: 4),
      _stands(_tableSam, 3.9, -.6, -1.1, t, seed: 5),
    ],
  ),
);

final _tableFilm = Film(
  'table',
  'Table Number Seven',
  'Drama',
  'Every Friday, two cups of tea at the same small table, and somebody who '
      'does not always remember who is waiting.',
  const Color(0xFF8C3F3A),
  [
    _tableStreet,
    _tableEnter,
    _tableTwoCups,
    _tableNewOne,
    _tableAsk,
    _tableWrites,
    _tableKeepers,
    _tableCold,
    _tableBusy,
    _tableArrive,
    _tableGreet,
    _tableChildhood,
    _tableJob,
    _tableForty,
    _tableCakeFalls,
    _tablePatient,
    _tableLittleHouse,
    _tableYellow,
    _tableAgain,
    _tableMet,
    _tableGoodbye,
    _tableTruth,
    _tableGoodDay,
    _tableForgot,
    _tableDanceTwo,
    _tableSecond,
    _tablePages,
    _tablePromise,
    _tableWalkHome,
    _tableStranger,
    _tableFirstPage,
    _tableTurns,
    _tableSaturday,
    _tableHands,
    _tableSip,
    _tableAway,
    _credits('Table Number Seven', const [
      'The bills are still in their box',
      'Tea for two, every Friday',
    ]),
  ],
  parts: [
    (_tableStreet, 'Every Friday'),
    (_tableTwoCups, 'Two Cups'),
    (_tableAsk, 'The Question'),
    (_tableBusy, 'A Full Room'),
    (_tableGreet, 'Old Friends'),
    (_tableJob, 'Seven Plates'),
    (_tableCakeFalls, 'The Wedding Dance'),
    (_tableLittleHouse, 'The Little House'),
    (_tableMet, 'Have We Met?'),
    (_tableTruth, 'What the Waiter Knows'),
    (_tableSecond, 'On the Back of a Bill'),
    (_tableStranger, 'The Hardest Friday'),
    (_tableSaturday, 'Every Saturday'),
  ],
);

final double _tablePoster = _tableFilm.startOf(_tableHands) + 18;

// --- the faces ------------------------------------------------------------------------

const _tableFaces = <String>[
  // Street, inside, two cups.
  'calm//calm soft//calm glad//calm',
  'glad//glad glad//calm soft//glad soft//soft',
  'soft//calm calm//calm hope//soft hope//soft',
  // The new one, the question, the bills.
  'calm//think calm//think calm//calm calm//doubt',
  'glad//shy soft//soft calm//worry sad//soft',
  'think soft glad',
  'calm//shock calm//soft calm//think calm//soft',
  'sad tired hope',
  // A full room, and somebody comes.
  'calm//calm worry//calm calm//soft think//worry',
  'hope/calm/calm hope/blank/soft moved/doubt/soft love/shy/soft',
  'love/doubt glad/doubt love/shy soft/glad',
  'glad/soft soft/glad glad/happy laugh/laugh',
  // Stories.
  'glad think sly shy',
  'glad/laugh sly/laugh laugh/laugh happy/laugh',
  'happy hope shock laugh',
  'glad/sly soft/glad glad/happy love/soft',
  'dream dream soft sad',
  'glad/dream love/glad soft/doubt sly/glad',
  'soft/worry soft/think sad/worry soft/shy',
  'hope/think moved/doubt moved/hope',
  'sad/soft/soft soft/happy/soft hope/glad/soft hope/soft/soft',
  // The truth.
  '//think //sad //shock //sad',
  'happy/happy glad/bliss shy/love love/love',
  'soft/doubt glad/doubt soft/calm sad/shy',
  'happy/happy love/laugh bliss/love',
  // Forgetting too.
  'worry worry sad scared',
  'think dream soft brave',
  'brave//soft soft//soft worry//calm moved//soft',
  'calm sad',
  // The hardest Friday.
  'sad/blank/calm brave/blank/calm sad/doubt/calm hope/think/calm',
  'hope/doubt hope/think moved/moved',
  'soft/dream hope/think hope/soft moved/shock',
  'hope/think moved/moved moved/cry',
  'hope/cry love/cry moved/moved',
  'soft/soft love/hope moved/love',
  'bliss/bliss love/love bliss/bliss',
  // Credits.
  'happy',
];
