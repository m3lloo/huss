// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/solid.dart';
import '../../../domain/models/avatar_config.dart';
import '../room/room3d.dart' show furnitureFor;
import 'level.dart';
import 'rides.dart' show FairRides;

// Every place in the world. Positions in a room are from its middle, or along
// the wall a piece stands against; exits are in the place's own coordinates.

const _pi = math.pi;

// The people who work there.
const chef = AvatarConfig(
  skin: 0,
  hair: 3,
  shirt: 6,
  pants: 13,
  top: 31,
  bottom: 8,
  body: 0,
  extras: 1 << 10,
);
const sushiHelper = AvatarConfig(
  skin: 8,
  hair: 18,
  hairColor: 0,
  shirt: 18,
  pants: 13,
  top: 31,
  bottom: 8,
  body: 1,
);
const ticketLady = AvatarConfig(
  skin: 3,
  hair: 6,
  hairColor: 4,
  shirt: 8,
  pants: 13,
  top: 13,
  body: 1,
  face: 5,
);
const grocer = AvatarConfig(
  skin: 5,
  hair: 0,
  shirt: 27,
  pants: 2,
  top: 6,
  bottom: 0,
  body: 0,
);
const tailor = AvatarConfig(
  skin: 1,
  hair: 4,
  hairColor: 7,
  shirt: 12,
  pants: 14,
  top: 18,
  bottom: 8,
  body: 1,
  extras: 1 << 5,
);
const barista = AvatarConfig(
  skin: 4,
  hair: 14,
  hairColor: 1,
  shirt: 23,
  pants: 2,
  top: 6,
  body: 2,
  extras: 1 << 39,
);
const showman = AvatarConfig(
  skin: 2,
  hair: 15,
  hairColor: 2,
  shirt: 26,
  pants: 0,
  top: 13,
  bottom: 8,
  extras: 1 << 14 | 1 << 18,
);
const vendor = AvatarConfig(
  skin: 6,
  hair: 7,
  shirt: 5,
  pants: 6,
  top: 25,
  bottom: 1,
  extras: 1 << 1,
);

const cometGuard = AvatarConfig(
  skin: 4,
  hair: 2,
  shirt: 12,
  pants: 0,
  top: 6,
  bottom: 0,
  extras: 1 << 3,
);
const slideGirl = AvatarConfig(
  skin: 2,
  hair: 5,
  hairColor: 3,
  shirt: 4,
  pants: 6,
  top: 2,
  body: 1,
  extras: 1 << 3,
);
const churroMan = AvatarConfig(
  skin: 5,
  hair: 9,
  hairColor: 1,
  shirt: 9,
  pants: 13,
  top: 6,
  bottom: 0,
);
const juiceLady = AvatarConfig(
  skin: 2,
  hair: 5,
  hairColor: 3,
  shirt: 16,
  pants: 2,
  top: 13,
  body: 1,
  face: 5,
);
const grillMan = AvatarConfig(
  skin: 7,
  hair: 1,
  shirt: 1,
  pants: 0,
  top: 6,
  bottom: 0,
  body: 2,
);
const snackMan = AvatarConfig(
  skin: 1,
  hair: 3,
  hairColor: 5,
  shirt: 20,
  pants: 6,
  top: 25,
);
const popcornLady = AvatarConfig(
  skin: 3,
  hair: 4,
  hairColor: 0,
  shirt: 5,
  pants: 13,
  top: 13,
  body: 1,
  face: 3,
);
const strikerMan = AvatarConfig(
  skin: 6,
  hair: 0,
  shirt: 22,
  pants: 0,
  top: 13,
  bottom: 8,
  body: 2,
  extras: 1 << 14,
);
const duckLady = AvatarConfig(
  skin: 8,
  hair: 18,
  hairColor: 0,
  shirt: 11,
  pants: 2,
  top: 25,
  body: 1,
);
const fairGuide = AvatarConfig(
  skin: 2,
  hair: 6,
  hairColor: 6,
  shirt: 26,
  pants: 13,
  top: 13,
  body: 1,
  face: 5,
);

// Out for the evening, like the two of us.
const visitorA = AvatarConfig(
  skin: 1,
  hair: 5,
  hairColor: 2,
  shirt: 14,
  pants: 6,
  top: 25,
  body: 1,
);
const visitorB = AvatarConfig(
  skin: 5,
  hair: 2,
  shirt: 3,
  pants: 2,
  top: 6,
  bottom: 1,
);
const visitorC = AvatarConfig(
  skin: 7,
  hair: 4,
  hairColor: 1,
  shirt: 18,
  pants: 13,
  body: 1,
  face: 3,
);
const visitorD = AvatarConfig(
  skin: 3,
  hair: 8,
  hairColor: 4,
  shirt: 7,
  pants: 0,
  bottom: 1,
);

// --- the house ---------------------------------------------------------------

const _homeGround = Level(
  id: 'home',
  name: 'Our home',
  icon: Icons.home_rounded,
  bounds: Rect.fromLTRB(-18, -12, 18, 12),
  start: Offset(3.2, -3.6),
  north: Edge(WallKind.solid, [
    Gap.window(-15.9, 2.2),
    Gap.window(-5),
    Gap.window(1.6),
    Gap.window(7.4),
  ]),
  south: Edge(WallKind.solid, [
    Gap.window(-14.5),
    Gap.window(-10.5),
    Gap.door(3.5, 2.6),
    Gap.window(15),
  ]),
  west: Edge(WallKind.solid, [Gap.window(-5), Gap.window(10)]),
  east: Edge(WallKind.solid, [Gap.window(-4.4, 2.2), Gap.window(9.8, 3)]),
  exits: [
    Exit(
      Offset(3.5, 11.2),
      'town',
      Offset(-16, -7.4),
      'Go outside',
      icon: Icons.door_front_door_rounded,
    ),
    Exit(
      Offset(13.1, -.65),
      'home2',
      Offset(11.6, .4),
      'Upstairs',
      facing: -_pi / 2,
      icon: Icons.stairs_rounded,
    ),
  ],
  plan: Cut.z(
    -2,
    Cut.x(
      -9,
      Room(
        'kitchen',
        'Kitchen',
        Ground.checker,
        paper: 0xDDEBE4,
        panel: 0xF7FBF8,
        yours: true,
        puts: [
          Put.n('counter', -2.8),
          Put.n('sinkunit', -.1),
          Put.n('stove', 1.85),
          Put.n('bigfridge', 3.5),
          Put('island', -.2, -.2),
          Put('stool', -1.3, 1.1, 2),
          Put('stool', -.2, 1.1, 2),
          Put('stool', .9, 1.1, 2),
          Put.w('cabinet', 2.4),
          Put.n('valance', -2.4),
          Put.e('hangpots', -1.6),
          Put.s('wallclock', 2.9),
          Put('floorplant', -3.9, 4.3),
        ],
      ),
      Cut.x(
        -1,
        Room(
          'dining',
          'Dining room',
          Ground.wood,
          paper: 0xF4DCC8,
          yours: true,
          puts: [
            Put('carpet', 0, -.6),
            Put('longtable', 0, -.6),
            Put('chair', -1.2, -2.1),
            Put('chair', 0, -2.1),
            Put('chair', 1.2, -2.1),
            Put('chair', -1.2, .9, 2),
            Put('chair', 0, .9, 2),
            Put('chair', 1.2, .9, 2),
            Put.w('painting', -.3),
            Put('pottree', 3.1, -4.1),
            Put.n('curtainrose', 0),
            Put.e('plates', -1.4),
            Put.n('sconce', -2.5),
            Put.n('sconce', 2.5),
            Put.s('photos', -2.6),
            Put.w('wallclock', -2.2),
          ],
        ),
        Cut.x(
          10,
          Room(
            'living',
            'Living room',
            Ground.wood,
            yours: true,
            puts: [
              Put('carpet', 0, .2),
              Put.e('painting', .5),
              Put.n('curtainrose', -2.9),
              Put.n('curtainrose', 2.9),
              Put.n('heartframe', 0),
              Put.w('wallshelf', -1.4),
              Put.e('wallclock', -2.4),
              Put.s('photos', -3.6),
              Put.s('wallshelf', 3.7),
              Put('floorplant', -4.9, -4.3),
              Put('cornerlamp', 4.9, -4.3),
            ],
          ),
          Room(
            'computer',
            'Computer room',
            Ground.darkWood,
            paper: 0xC9C6EE,
            panel: 0xE9E6FA,
            yours: true,
            puts: [
              Put.n('pcdesk', -1.85),
              Put.n('pcdesk', 1.95),
              Put('gamechair', -1.85, -2.9, 2),
              Put('gamechair', 1.95, -2.9, 2),
              Put.e('server', -1.2),
              Put.w('arcade2', -.9),
              Put.w('arcade2', .4),
              Put('beanbag', 2.3, 2.6, 3),
              Put.n('posterstar', 0),
              Put.s('neonheart', 1.6),
              Put.w('wallclock', -2.6),
            ],
          ),
          gaps: [Gap.door(-4.2)],
        ),
        gaps: [Gap.door(-4.6)],
      ),
      gaps: [Gap.door(-4.6)],
    ),
    Cut.z(
      2.5,
      Room(
        'hall',
        'Hallway',
        Ground.wood,
        paper: 0xF1E3EC,
        puts: [
          Put('runner', -10, 0),
          Put('runner', 0, 0),
          Put('stairsup', 14.1, -.9, 3),
          Put.w('painting', 0),
          Put.n('flowertable', -9.2),
          Put.n('heartframe', -9.2),
          Put.n('sconce', -11.2),
          Put.n('sconce', -7.2),
          Put.n('photos', -.2),
          Put.n('sconce', 1.8),
          Put.n('wallclock', -2.3),
          Put.s('photos', -8),
          Put.s('sconce', -6),
          Put.s('sconce', -10),
          Put.s('wallshelf', 0),
        ],
      ),
      Cut.x(
        -7,
        Room(
          'bedroom',
          'Bedroom',
          Ground.carpet,
          paper: 0xE3DAF5,
          panel: 0xF6F1FC,
          yours: true,
          puts: [
            Put.w('bigbed', .3),
            Put.w('nightstand', -2.5),
            Put.w('nightstand', 3.1),
            Put('carpet', 1.4, .4),
            Put.e('dresser', -.4),
            Put.e('wardrobe', 2.4),
            Put.n('painting', 3.4),
            Put.s('curtainviolet', -2),
            Put.s('curtainviolet', 2),
            Put.w('fairy', .3),
            Put.n('heartframe', -3.2),
            Put('plushpile', 4.7, 4.1),
            Put('floorplant', 4.9, -4.1),
          ],
        ),
        Cut.x(
          0,
          Room(
            'bathroom',
            'Bathroom',
            Ground.tile,
            paper: 0xD3EDF2,
            panel: 0xF4FBFC,
            puts: [
              Put.w('toilet', -2.7),
              Put.w('bathtub', .2),
              Put.w('basket', 2.8),
              Put.e('vanity', -1.6),
              Put.e('shower', 2.4),
              Put.n('towels', 2.2),
              Put.s('wallshelf', 0),
              Put('bathmat', -.6, .3),
              Put.n('hangplants', -2.3),
            ],
          ),
          Cut.x(
            7,
            Room(
              'foyer',
              'Entrance',
              Ground.marble,
              puts: [
                Put('runner', 0, 0, 1),
                Put.w('shoerack', 1.0),
                Put.w('coats', -1.6),
                Put.e('painting', .6),
                Put('pottree', 2.5, -3.6),
                Put('pottree', -2.5, 3.5),
                Put('doormat', 0, 3.6),
                Put('umbrellas', 2.9, 3.9),
                Put.s('sconce', -2),
                Put.s('sconce', 2),
                Put.e('wallclock', -1.6),
              ],
            ),
            Cut.x(
              12,
              Room(
                'laundry',
                'Laundry',
                Ground.tile,
                paper: 0xD8E8D8,
                panel: 0xF5FAF5,
                puts: [
                  Put.w('washer', -1.8),
                  Put.w('washer', -.4),
                  Put.w('basket', 1.0),
                  Put.e('counter', .8),
                  Put.s('wallshelf', 0),
                  Put.w('hangplants', 3),
                  Put('floorplant', -1.9, 4.2),
                ],
              ),
              Room(
                'garden',
                'Garden room',
                Ground.tile,
                paper: 0xDDEFD2,
                panel: 0xF6FBF1,
                yours: true,
                puts: [
                  Put.e('planter', -.8),
                  Put('hammock', -.2, 2.2),
                  Put('pottree', 2.0, 3.8),
                  Put('monstera', -2.2, 3.9),
                  Put('flowers', -2.3, -.4),
                  Put.w('hangplants', -1.4),
                  Put.s('curtainmint', 0),
                  Put('floorplant', -2.3, 1),
                ],
              ),
            ),
          ),
        ),
      ),
      gaps: [
        Gap.door(-12.5),
        Gap.door(-3.5),
        Gap.door(3.5, 3),
        Gap.door(9.5),
        Gap.door(15),
      ],
    ),
    gaps: [Gap.door(-13.5), Gap.door(-5), Gap.door(4.5, 3.4), Gap.door(11.6)],
  ),
);

const _homeUp = Level(
  id: 'home2',
  name: 'Upstairs',
  icon: Icons.stairs_rounded,
  bounds: Rect.fromLTRB(-18, -12, 18, 12),
  start: Offset(11.6, .4),
  north: Edge(WallKind.solid, [
    Gap.window(-3),
    Gap.window(3.2),
    Gap.window(6.8),
  ]),
  south: Edge(WallKind.solid, [
    Gap.window(-14),
    Gap.window(0),
    Gap.window(4.5),
    Gap.open(12.5, 11),
  ]),
  west: Edge(WallKind.solid, [Gap.window(9.6), Gap.window(-3.6, 2)]),
  east: Edge(WallKind.solid, [Gap.window(-4), Gap.open(7.25, 9.5)]),
  exits: [
    Exit(
      Offset(13.4, -.55),
      'home',
      Offset(11.6, .6),
      'Downstairs',
      facing: -_pi / 2,
      icon: Icons.stairs_rounded,
    ),
  ],
  plan: Cut.z(
    -2,
    Cut.x(
      -7,
      Room(
        'library',
        'Library',
        Ground.darkWood,
        paper: 0xD9C7A8,
        panel: 0x9A7350,
        yours: true,
        puts: [
          Put.n('tallbooks', -4.0),
          Put.n('tallbooks', -1.35),
          Put.n('tallbooks', 1.35),
          Put.n('tallbooks', 4.0),
          Put('carpet', 0, .4),
          Put('readchair', -1.7, .2),
          Put('readchair', 1.7, .2),
          Put('roundtable', 0, .6),
          Put.w('tallbooks', -.6),
          Put.e('heartframe', -1.6),
          Put.e('wallclock', 1.2),
          Put('globe', 4.4, 3.7),
          Put('cornerlamp', -4.8, 4.2),
          Put('floorplant', 4.7, -2.4),
        ],
      ),
      Cut.x(
        1,
        Room(
          'music',
          'Music studio',
          Ground.wood,
          paper: 0xF3D3DC,
          yours: true,
          puts: [
            Put('grandpiano', -1.7, -2.2),
            Put('bench', -1.7, -.6, 2),
            Put('drums', 2.0, -3.2),
            Put('mic', 1.7, .4),
            Put('rug', 1.7, .6),
            Put.w('frames', 2.4),
            Put.n('curtainrose', 0),
            Put.e('records', .4),
            Put('floorplant', -3.3, 4.2),
            Put('cornerlamp', 3.3, 4.2),
          ],
        ),
        Cut.x(
          9,
          Room(
            'art',
            'Art studio',
            Ground.wood,
            paper: 0xF7EBC8,
            yours: true,
            puts: [
              Put('easel', -2.0, -2.8),
              Put('easel', 1.6, -2.8),
              Put('paints', -.2, -.6),
              Put.w('frames', 1.8),
              Put.e('shelf', -2.6),
              Put.s('photos', 2.6),
              Put.s('wallshelf', -2.6),
              Put('floorplant', 3.3, -4.3),
              Put('flowertub', 2.9, 3.7),
            ],
          ),
          Room(
            'lounge',
            'Game lounge',
            Ground.darkWood,
            paper: 0xBFD3F2,
            panel: 0xE3ECFA,
            yours: true,
            puts: [
              Put.n('bigscreen', 0),
              Put('sofa', 0, -1.5, 2),
              Put('pooltable', .3, 1.9),
              Put.w('arcade2', 2.6),
              Put.e('arcade2', -3.0),
              Put.s('neonheart', 2),
              Put.w('dartboard', -1.4),
              Put('floorplant', -3.9, -4.3),
            ],
          ),
          gaps: [Gap.door(-6.4)],
        ),
      ),
    ),
    Cut.z(
      2.5,
      Room(
        'landing',
        'Landing',
        Ground.wood,
        paper: 0xF1E3EC,
        puts: [
          Put('runner', -10, 0),
          Put('runner', 0, 0),
          Put('stairsdown', 14.4, -.8, 3),
          Put.w('painting', 0),
          Put.n('photos', -8),
          Put.n('sconce', -6),
          Put.n('sconce', -10),
          Put.n('wallclock', 1),
          Put.n('heartframe', 8),
          Put.s('flowertable', -9),
          Put.s('sconce', -7),
          Put.s('photos', -1.2),
          Put.s('wallshelf', 7.6),
        ],
      ),
      Cut.x(
        -8,
        Room(
          'guest',
          'Guest room',
          Ground.carpet,
          paper: 0xCFE9DE,
          panel: 0xF2FBF7,
          yours: true,
          puts: [
            Put.w('guestbed', .3),
            Put.w('nightstand', -1.8),
            Put.e('dresser', -.2),
            Put('carpet', .8, .6),
            Put.n('painting', 3),
            Put.s('curtainmint', -1),
            Put.e('heartframe', 2.6),
            Put('floorplant', 4.3, 4.1),
          ],
        ),
        Cut.x(
          -2,
          Room(
            'bath2',
            'Upstairs bath',
            Ground.tile,
            paper: 0xF6D9E4,
            panel: 0xFDF5F8,
            puts: [
              Put.w('toilet', -2.4),
              Put.w('shower', 1.0),
              Put.e('vanity', -.2),
              Put.e('basket', 2.0),
              Put.s('wallshelf', 0),
              Put('bathmat', .2, .4),
            ],
          ),
          Cut.x(
            7,
            Room(
              'gym',
              'Gym',
              Ground.darkWood,
              paper: 0xC8E3EE,
              yours: true,
              puts: [
                Put('treadmill', -3.0, .2),
                Put('treadmill', -1.3, .2),
                Put.e('weights', 1.0),
                Put('yogamat', 1.6, 2.6),
                Put('gymball', 3.4, 3.6),
                Put('yogamat', .1, 2.6),
                Put.s('curtainblue', -2.5),
                Put.s('curtainblue', 2),
                Put.w('medals', 2),
                Put('watercooler', -3.9, 3.9),
                Put.n('wallclock', 2.6),
              ],
            ),
            Room(
              'terrace',
              'Roof terrace',
              Ground.deck,
              paper: 0xE7C9AE,
              yours: true,
              puts: [
                Put('hottub', 2.9, 1.7),
                Put('sunbed', -4.2, .6),
                Put('sunbed', -1.9, .6),
                Put.n('grill', -3.8),
                Put('telescope', -.2, 3.4),
                Put('pottree', 4.6, -3.4),
                Put('pottree', -4.7, 3.7),
                Put.w('fairy', 0),
                Put.n('bunting', 3.6),
                Put('flowertub', 1.6, 4.1),
                Put('flowertub', -2.2, 4.1),
                Put('tulips', -3.2, -2.4),
              ],
            ),
          ),
        ),
      ),
      gaps: [Gap.door(-13), Gap.door(-5), Gap.door(2.5), Gap.door(12.5, 2.6)],
    ),
    gaps: [Gap.door(-12.5), Gap.door(-3), Gap.door(5), Gap.door(11.2)],
  ),
);

// --- the town ----------------------------------------------------------------

const _wide = WallKind.none;

const _town = Level(
  id: 'town',
  name: 'Main Street',
  icon: Icons.location_city_rounded,
  bounds: Rect.fromLTRB(-42, -14, 42, 18),
  start: Offset(-16, -7.4),
  north: Edge(_wide),
  south: Edge(_wide),
  west: Edge(_wide),
  east: Edge(_wide),
  outdoors: true,
  distance: 14,
  pitch: .34,
  motion: Traffic.new,
  exits: [
    Exit(
      Offset(-16, -8.9),
      'home',
      Offset(3.5, 9.4),
      'Our home',
      facing: _pi,
      icon: Icons.home_rounded,
    ),
    Exit(
      Offset(-28, -8.9),
      'cafe',
      Offset(0, 4.7),
      'Sunny Cafe',
      facing: _pi,
      icon: Icons.local_cafe_rounded,
    ),
    Exit(
      Offset(-2, -8.9),
      'hiromitsu',
      Offset(-4, 6.4),
      'Hiromitsu',
      facing: _pi,
      icon: Icons.ramen_dining_rounded,
    ),
    Exit(
      Offset(14, -8.5),
      'mall',
      Offset(0, 10.2),
      'HUSS Mall',
      facing: _pi,
      icon: Icons.local_mall_rounded,
    ),
    Exit(
      Offset(40.6, -8),
      'beach',
      Offset(-26.5, 8),
      'The beach',
      facing: _pi / 2,
      icon: Icons.beach_access_rounded,
    ),
    Exit(
      Offset(-34, 12.6),
      'fair',
      Offset(0, 9),
      'Starlight Fair',
      facing: _pi,
      icon: Icons.attractions_rounded,
    ),
  ],
  plan: Cut.z(
    -6,
    Cut.x(
      -9,
      Cut.x(
        -22.4,
        Room(
          'row1',
          'Main Street',
          Ground.paving,
          puts: [
            Put('fhouse2', -5.6, -.9),
            Put('fcafe', 4.2, -.9),
            Put('lamppost', -1.2, 3.2),
            Put('bush', -5.6, 1.0),
            Put('chalkboard', 1.6, 2.4),
            Put('flowertub', 2.4, 1.0),
            Put('flowertub', 6.0, 1.0),
            Put('bike', 7.6, 2.6),
            Put('mailbox', -7.8, 2.2),
            Put('hydrant', -4, 3.2),
          ],
        ),
        Room(
          'row2',
          'Main Street',
          Ground.paving,
          puts: [
            Put('fhome', -.3, -.9),
            Put('bush', -4.6, 1.2),
            Put('bush', 4.0, 1.2),
            Put('lamppost', 5.2, 3.2),
            Put('mailbox', 2.2, 2.4),
            Put('flowertub', -2.2, 1.6),
            Put('flowertub', 1.6, 1.6),
            Put('bike', -4.9, 2.8),
            Put('birdbath', -2.9, 3),
          ],
        ),
        kind: _wide,
      ),
      Cut.x(
        3.9,
        Room(
          'row3',
          'Main Street',
          Ground.paving,
          puts: [
            Put('fhiro', .5, -.9),
            Put('stonelamp', -2.6, .9),
            Put('stonelamp', 3.6, .9),
            Put('cherry', 5.0, 2.6),
            Put('flowertub', -4.6, 1.2),
            Put('bonsai', -1.6, 1.4),
            Put('bonsai', 2.6, 1.4),
            Put('trash', -5.4, 3.2),
          ],
        ),
        Cut.x(
          24.3,
          Room(
            'row4',
            'Main Street',
            Ground.paving,
            puts: [
              Put('fmall', -.1, -.9),
              Put('lamppost', -5.6, 3.2),
              Put('lamppost', 5.6, 3.2),
              Put('parkbench', -8.2, 2.9),
              Put('parkbench', 8.2, 2.9),
              Put('flowertub', -3, 2.4),
              Put('flowertub', 3, 2.4),
              Put('balloons', -7.6, 1.2),
              Put('giftstack', 7.6, 1.2),
              Put('trash', 10.0, 3.2),
            ],
          ),
          Room(
            'row5',
            'Main Street',
            Ground.paving,
            puts: [
              Put('fhouse1', -4.2, -.9),
              Put('oak', 1.6, -1.6),
              Put('signpost', 5.4, 2.6),
              Put('palm', 7.4, -2.4),
              Put('bush', -4.2, 1.0),
              Put('mailbox', -6.6, 2.4),
              Put('flowertub', -2.2, 1.2),
              Put('tulips', 1.4, .6),
              Put('trash', -1, 3.2),
            ],
          ),
          kind: _wide,
        ),
        kind: _wide,
      ),
      kind: _wide,
    ),
    Cut.z(
      0,
      Room('road', 'Main Street', Ground.asphalt),
      Cut.z(
        2.4,
        Room(
          'walk',
          'Main Street',
          Ground.paving,
          puts: [
            Put('lamppost', -30, .4),
            Put('lamppost', -10, .4),
            Put('lamppost', 10, .4),
            Put('lamppost', 30, .4),
            Put('flowertub', -20, .6),
            Put('flowertub', 0, .6),
            Put('flowertub', 20, .6),
            Put('hydrant', -5, .7),
            Put('trash', 15, .6),
            Put('trash', -25, .6),
          ],
        ),
        Cut.x(
          -14,
          Room(
            'fairpath',
            'The park',
            Ground.grass,
            puts: [
              Put('arch', -6, 4.6),
              Put('hedge', -11, 4.6),
              Put('hedge', -1.2, 4.6),
              Put('oak', -11.5, -3.6),
              Put('cherry', 3.4, -4),
              Put('balloons', -9.6, 2.6),
              Put('parkbench', 6.4, -1.6),
              Put('pine', 10.6, 5.4),
              Put('bush', 9.4, -5),
              Put('tulips', -3.2, 1.6, 1),
              Put('tulips', -8.4, 5.9),
              Put('tulips', -3.6, 5.9),
              Put('stringlights', 4.6, 1.8),
              Put('wildflowers', 1, -1),
              Put('wildflowers', 9, 1.6),
              Put('mushrooms', -12, -1.2),
              Put('wildflowers', -8, -4),
              Put('birdbath', 1.6, 5.4),
            ],
          ),
          Cut.x(
            14,
            Room(
              'park',
              'The park',
              Ground.grass,
              puts: [
                Put('pond', 0, .8),
                Put('swings', -9.4, 1.4),
                Put('slide', -5.6, -4.4),
                Put('parkbench', -2.2, -3.0, 0),
                Put('parkbench', 2.2, -3.0, 0),
                Put('cherry', -12, -5),
                Put('cherry', 6.4, 5),
                Put('oak', 11.6, 3.4),
                Put('icecart', 8, -3.6),
                Put('hedge', -10, 6.6),
                Put('hedge', 2, 6.6),
                Put('bush', 11.8, -5),
                Put('ducks', .4, .9),
                Put('tulips', -4.4, .8, 1),
                Put('tulips', 4.6, .8, 1),
                Put('lovesign', -4.6, 5.6),
                Put('stringlights', 9, -.2),
                Put('wildflowers', 8.8, 2),
                Put('wildflowers', -9, -3),
                Put('mushrooms', 12.4, 5.6),
                Put('wildflowers', 4.8, 3.6),
                Put('birdbath', -5.6, -1),
              ],
              people: [Extra(8, -4.9, 0, vendor, id: 'ice')],
            ),
            Room(
              'meadow',
              'The park',
              Ground.grass,
              puts: [
                Put('oak', -8, 3),
                Put('cherry', 0, 4.4),
                Put('pine', 9.6, 4.8),
                Put('pine', 11.6, 1.6),
                Put('picnic', -2.4, -1.8),
                Put('parkbench', 5, -4.6),
                Put('bush', -10.5, -5),
                Put('hedge', 5, 6.6),
                Put('gazebo', 5, .8),
                Put('tulips', 9.4, -2),
                Put('tulips', 5, 4.2),
                Put('stringlights', -4, 5.6),
                Put('wildflowers', -5.6, 0),
                Put('wildflowers', .6, 1.4),
                Put('wildflowers', 11, -4.4),
                Put('mushrooms', -10.4, 4.6),
                Put('birdbath', -5.6, -4),
                Put('churrostall', -8.4, -.6),
              ],
              people: [Extra(-8.4, -1.8, 0, churroMan, id: 'churros')],
            ),
            kind: _wide,
          ),
          kind: _wide,
        ),
        kind: _wide,
      ),
      kind: _wide,
    ),
    kind: _wide,
  ),
);

const _hiromitsu = Level(
  id: 'hiromitsu',
  name: 'Hiromitsu',
  icon: Icons.ramen_dining_rounded,
  bounds: Rect.fromLTRB(-13, -10, 13, 9),
  start: Offset(-4, 6.4),
  beyond: 0x7F9C78,
  south: Edge(WallKind.solid, [Gap.door(-4, 2.6), Gap.window(9)]),
  west: Edge(WallKind.solid, [Gap.window(1), Gap.window(5)]),
  east: Edge(WallKind.solid, [Gap.open(4.5, 9)]),
  exits: [
    Exit(
      Offset(-4, 8.2),
      'town',
      Offset(-2, -7.2),
      'Back to the street',
      icon: Icons.door_front_door_rounded,
    ),
  ],
  plan: Cut.x(
    5,
    Cut.z(
      -1.2,
      Room(
        'sushi',
        'Sushi counter',
        Ground.darkWood,
        paper: 0xE8D9B8,
        panel: 0x6B4129,
        puts: [
          Put('sushibar', 0, .2),
          Put('stool', -3, 2.1, 2),
          Put('stool', -1.5, 2.1, 2),
          Put('stool', 0, 2.1, 2),
          Put('stool', 1.5, 2.1, 2),
          Put('stool', 3, 2.1, 2),
          Put('lantern', -4.4, 1.2),
          Put('lantern', -1.5, 1.2),
          Put('lantern', 1.5, 1.2),
          Put('lantern', 4.4, 1.2),
          Put.n('tokonoma', -6.8),
          Put.n('noren', 0),
          Put.n('bamboo', 6.6),
          Put.n('fans', -3.8),
          Put.n('fans', 3.8),
          Put('bonsai', 8, 3.4),
        ],
        people: [
          Extra(-1.2, -1.3, 0, chef, id: 'chef'),
          Extra(2.4, -1.3, 0, sushiHelper, id: 'yuki'),
        ],
      ),
      Room(
        'tatami',
        'Tatami floor',
        Ground.tatami,
        paper: 0xE8D9B8,
        panel: 0x6B4129,
        puts: [
          Put('chabudai', -5.6, -1.2),
          Put('zabuton', -7.4, -1.2, 1),
          Put('zabuton', -3.8, -1.2, 3),
          Put('chabudai', 5.0, -1.2),
          Put('zabuton', 3.2, -1.2, 1),
          Put('zabuton', 6.8, -1.2, 3),
          Put('chabudai', 5.0, 2.8),
          Put('zabuton', 3.2, 2.8, 1),
          Put('zabuton', 6.8, 2.8, 3),
          Put('lantern', -5.6, 1.2),
          Put('lantern', 5.0, .8),
          Put('bamboo', -7.4, 3.9),
          Put('stonelamp', -3.6, 3.9),
          Put.s('fans', 2.2),
          Put('bonsai', -8, 1.4),
          Put.s('sconce', -2),
        ],
      ),
      kind: _wide,
    ),
    Cut.z(
      0,
      Room(
        'private',
        'Private room',
        Ground.tatami,
        paper: 0xF0E4C6,
        panel: 0x6B4129,
        puts: [
          Put.n('tokonoma', 0),
          Put('chabudai', 0, -.6),
          Put('zabuton', -1.8, -.6, 1),
          Put('zabuton', 1.8, -.6, 3),
          Put('lantern', 0, 1.6),
          Put.e('shoji', 0),
          Put.n('fans', -2.6),
          Put('bonsai', 3.2, 3.6),
        ],
      ),
      Room(
        'koi',
        'Koi garden',
        Ground.grass,
        paper: 0xE8D9B8,
        panel: 0x6B4129,
        puts: [
          Put('koipond', .6, .8),
          Put('stonelamp', -2.4, 3),
          Put('bamboo', 2.2, 3.6),
          Put('cherry', 2.8, -2.6),
          Put('wildflowers', -2.6, -3.5),
          Put('mushrooms', 3, .8),
          Put('ducks', .8, .9),
        ],
      ),
      gaps: [Gap.door(9)],
    ),
    gaps: [Gap.door(-3.6), Gap.door(3.4, 2.6)],
  ),
);

const _cafe = Level(
  id: 'cafe',
  name: 'Sunny Cafe',
  icon: Icons.local_cafe_rounded,
  bounds: Rect.fromLTRB(-10, -7, 10, 7.5),
  start: Offset(0, 4.7),
  south: Edge(WallKind.solid, [
    Gap.door(0, 2.6),
    Gap.window(-6, 4),
    Gap.window(6, 4),
  ]),
  west: Edge(WallKind.solid, [Gap.window(2, 3.4)]),
  east: Edge(WallKind.solid, [Gap.window(2, 3.4)]),
  exits: [
    Exit(
      Offset(0, 6.7),
      'town',
      Offset(-28, -7.2),
      'Back to the street',
      icon: Icons.door_front_door_rounded,
    ),
  ],
  plan: Room(
    'cafe',
    'Sunny Cafe',
    Ground.checker,
    paper: 0xF6E3BE,
    panel: 0x7FA396,
    puts: [
      Put('cafebar', -1.5, -3.9),
      Put.n('menuboard', -1.5),
      Put.n('fridge', 3.4),
      Put.w('boothseat', -1.4),
      Put('roundtable', -7.3, -1.7),
      Put.w('boothseat', 2.4),
      Put('roundtable', -7.3, 2.1),
      Put('roundtable', 3.4, 1.6),
      Put('chairmint', 2.0, 1.6, 1),
      Put('chairmint', 4.8, 1.6, 3),
      Put('roundtable', 7.2, -2.4),
      Put('chairmint', 5.8, -2.4, 1),
      Put('chairmint', 8.6, -2.4, 3),
      Put('pottree', 9, 6),
      Put('pottree', -9, 6),
      Put.e('shelf', -4.6),
      Put.s('curtainsun', -6),
      Put.s('curtainsun', 6),
      Put.n('hangplants', -7),
      Put.n('photos', 6.6),
      Put.w('photos', -5),
      Put.e('plates', -1.4),
      Put.w('hangplants', .5),
      Put('floorplant', 9.2, -6.2),
      Put('cornerlamp', -9.2, 4.6),
      Put('doormat', 0, 5.6),
    ],
    people: [Extra(-1.4, -5.1, 0, barista, id: 'barista')],
  ),
);

// --- the mall ----------------------------------------------------------------

final _mall = Level(
  id: 'mall',
  name: 'HUSS Mall',
  icon: Icons.local_mall_rounded,
  bounds: Rect.fromLTRB(-24, -15, 24, 13),
  start: Offset(0, 10.2),
  beyond: 0xC9CDD6,
  pitch: .52,
  distance: 12.5,
  south: Edge(WallKind.solid, [
    Gap.door(0, 3.4),
    Gap.window(-12, 6),
    Gap.window(12, 6),
  ]),
  exits: [
    Exit(
      Offset(0, 12.2),
      'town',
      Offset(14, -6.9),
      'Leave the mall',
      icon: Icons.door_front_door_rounded,
    ),
    Exit(
      Offset(18.5, 6.8),
      'mall2',
      Offset(16.2, 8),
      'Up to the cinema',
      facing: -_pi / 2,
      icon: Icons.escalator_rounded,
    ),
  ],
  plan: Cut.z(
    -5,
    Cut.x(
      -9,
      Room(
        'grocery',
        'Fresh Grocery',
        Ground.tile,
        paper: 0xD4EBC9,
        panel: 0x6FB07A,
        puts: [
          Put.n('freezer', -5.2),
          Put.n('freezer', -1.8),
          Put('aisle', -3.8, -.8),
          Put('aisle2', .4, -.8),
          Put('aisle2', -3.8, 1.5),
          Put('aisle', .4, 1.5),
          Put.e('veg', -2.2),
          Put('checkout', 5.0, 2.6),
          Put.w('veg', 1.8),
          Put.w('hangplants', -2),
          Put('flowertub', 3.4, -4),
        ],
        people: [Extra(5.0, 1.5, 0, grocer, id: 'grocer')],
      ),
      Cut.x(
        1,
        Room(
          'boutique',
          'Two of a Kind',
          Ground.carpet,
          paper: 0xF7D6E3,
          panel: 0xFFF6FA,
          puts: [
            Put.n('rack', -3.2),
            Put.n('rack', -.4),
            Put('mannequin', 2.0, -3.4),
            Put('mannequin2', 3.4, -3.4),
            Put('shopdesk', 2.6, .4),
            Put.w('mirror', 0),
            Put.w('rack', 2.6, .2),
            Put.e('heartframe', 0),
            Put.e('photos', 2.8),
            Put('floorplant', 4.3, 4.3),
          ],
          people: [Extra(2.6, -.7, 0, tailor, id: 'tailor')],
        ),
        Cut.x(
          12,
          Room(
            'store',
            'Cosy Living',
            Ground.wood,
            paper: 0xF1DDBF,
            puts: [
              Put('sofa', -3.4, -2.8),
              Put('coffee', -3.4, -1.0),
              Put('lamp', -1.4, -3.4),
              Put('bed', 1.4, -2.8),
              Put('wardrobe', 4.6, -4),
              Put('catalog', 0, 1.2),
              Put('armchair', 4.2, 1.6, 3),
              Put.n('curtainrose', -3.4),
              Put.w('photos', 1),
              Put.n('wallclock', .2),
              Put('floorplant', -4.9, 4),
            ],
            people: [Extra(0, .1, 0, vendor, id: 'sofas')],
          ),
          Room(
            'arcade',
            'Neon Arcade',
            Ground.redCarpet,
            paper: 0x7C6FD0,
            panel: 0x3A2F6B,
            puts: [
              Put.n('arcade2', -4.8),
              Put.n('arcade2', -3.4),
              Put.n('arcade2', -2.0),
              Put.n('claw', .2),
              Put.n('claw', 2.2),
              Put.e('dancepad', -1.6),
              Put.n('neon', 4.4),
              Put('pooltable', -2.2, .8),
              Put.s('neonheart', -4.4),
              Put.s('neonheart', 4.4),
              Put.w('posterrobot', 0),
            ],
          ),
        ),
      ),
    ),
    Cut.x(
      -8,
      Room(
        'food',
        'Food court',
        Ground.marble,
        paper: 0xF6E7D2,
        puts: [
          Put.w('foodstall', -3.6),
          Put.w('foodstall', 1.0),
          Put.w('drinkstall', 5.2),
          for (final (x, z) in _tables) ...[
            Put('roundtable', x, z),
            Put('chairred', x - 1.35, z, 1),
            Put('chairred', x + 1.35, z, 3),
          ],
          Put('pottree', 6.4, 7.8),
          Put('pottree', -7, 7.8),
          Put.n('plates', 5),
          Put('floorplant', 7, -8),
        ],
        people: [
          Extra(-7.4, -3.6, _pi / 2, vendor, id: 'snacks'),
          Extra(-7.4, 1.0, _pi / 2, barista, id: 'snacks'),
          Extra(-7.4, 5.2, _pi / 2, juiceLady, id: 'drinks'),
        ],
      ),
      Cut.x(
        8,
        Room(
          'atrium',
          'Atrium',
          Ground.marble,
          puts: [
            Put('fountain', 0, -1.4),
            Put('parkbench', -5.4, -1.4, 1),
            Put('parkbench', 5.4, -1.4, 3),
            Put('pottree', -6.6, 7.6),
            Put('pottree', 6.6, 7.6),
            Put.s('bunting', -5),
            Put.s('bunting', 5),
            Put('flowertub', -3, 2.6),
            Put('flowertub', 3, 2.6),
            Put('giftstack', -4.6, 4.8),
            Put('flowertub', -3, -5.4),
            Put('flowertub', 3, -5.4),
          ],
        ),
        Room(
          'wing',
          'East wing',
          Ground.marble,
          puts: [
            Put('escalator', 2.5, 1.8),
            Put('photobooth', -3.8, -5),
            Put.e('jewels', 5),
            Put.e('plushwall', -5.6),
            Put('pottree', -5.6, 7.8),
            Put('claw', -5.4, 1.4, 1),
          ],
        ),
        kind: _wide,
      ),
      kind: _wide,
    ),
    gaps: [
      Gap.door(-15, 5),
      Gap.door(-4, 4),
      Gap.door(6.5, 4),
      Gap.door(18, 5),
    ],
  ),
);

const _tables = [(-2.2, -4.0), (2.6, -4.0), (-2.2, .4), (2.6, .4), (.2, 4.6)];

const _mallUp = Level(
  id: 'mall2',
  name: 'Mall, 2nd floor',
  icon: Icons.movie_rounded,
  bounds: Rect.fromLTRB(-24, -15, 24, 13),
  start: Offset(16.2, 8),
  beyond: 0xC9CDD6,
  pitch: .52,
  distance: 12.5,
  north: Edge(WallKind.solid, [Gap.door(-19, 3)]),
  south: Edge(WallKind.solid, [
    Gap.window(-14, 6),
    Gap.window(0, 6),
    Gap.window(14, 6),
  ]),
  exits: [
    Exit(
      Offset(18.5, 8),
      'mall',
      Offset(15.8, 8.6),
      'Back down',
      facing: -_pi / 2,
      icon: Icons.escalator_rounded,
    ),
    Exit(
      Offset(-19, -14.1),
      'cinema',
      Offset(0, 8),
      'Into the cinema',
      facing: _pi,
      icon: Icons.theaters_rounded,
    ),
  ],
  plan: Cut.z(
    -3,
    Cut.x(
      0,
      Room(
        'lobby',
        'Cinema',
        Ground.redCarpet,
        paper: 0xC9A15B,
        panel: 0x6B1F2E,
        puts: [
          Put.n('posterstar', -3.4),
          Put.n('postersea', -1.2),
          Put.n('posterrobot', 1.0),
          Put.n('popcorn', 5.6),
          Put('ticketbooth', -.6, 1.2),
          Put('rope', -4.6, -3.4, 1),
          Put('rope', -9.4, -3.4, 1),
          Put.w('sofa', 2.6),
          Put('pottree', 10.8, -4.8),
          Put.s('sconce', -8),
          Put.s('sconce', 8),
          Put.e('posterstar', -3),
          Put('floorplant', 10.9, 4.8),
        ],
        people: [Extra(-.6, -.1, 0, ticketLady, id: 'tickets')],
      ),
      Cut.x(
        12,
        Room(
          'toys',
          'Toy box',
          Ground.carpet,
          paper: 0xFBE7A8,
          panel: 0x7FC8E8,
          puts: [
            Put.n('plushwall', -3.6),
            Put.n('plushwall', 0),
            Put('claw', 4.2, -4.6),
            Put('teddy', 3.8, 1.2),
            Put('balloons', -4.9, 5),
            Put.w('arcade', 0),
            Put('giftstack', .4, 3),
            Put('plushpile', 1.8, .4),
            Put.e('heartframe', 2.6),
          ],
        ),
        Room(
          'readers',
          'Book nook',
          Ground.darkWood,
          paper: 0xDCC9A6,
          panel: 0x7A4F32,
          puts: [
            Put.n('tallbooks', -4),
            Put.n('tallbooks', -1.2),
            Put.n('tallbooks', 1.6),
            Put.e('tallbooks', -.6),
            Put('readchair', -1.6, .8),
            Put('readchair', 1.4, .8),
            Put('coffee', -.1, 1.6),
            Put('globe', 4.4, 3.2),
            Put.w('wallclock', 0),
            Put('cornerlamp', -4.9, 3.6),
          ],
        ),
      ),
      gaps: [Gap.door(-6.5, 3)],
    ),
    Cut.x(
      -6,
      Room(
        'studio',
        'Photo studio',
        Ground.marble,
        paper: 0xF3DDF0,
        puts: [
          Put('photobooth', -7.1, -5.2),
          Put('photobooth', -3.5, -5.2),
          Put('parkbench', -2.2, 2.4),
          Put('pottree', -8, 6.4),
          Put('pottree', 7.6, 6.4),
          Put.w('frames', 0),
          Put.w('fairy', 3.6),
          Put.w('photos', -4),
          Put('giftstack', 5.4, 3.6),
          Put('flowertub', -5.6, 2.4),
        ],
      ),
      Room(
        'gallery',
        'Upper gallery',
        Ground.marble,
        puts: [
          Put('stairsdown', 10.4, 3.2, 3),
          Put('foodstall', -7, -2.6),
          Put('roundtable', -8.6, 2.2),
          Put('chairmint', -9.95, 2.2, 1),
          Put('chairmint', -7.25, 2.2, 3),
          Put('roundtable', -2.4, 2.2),
          Put('chairmint', -3.75, 2.2, 1),
          Put('chairmint', -1.05, 2.2, 3),
          Put('pottree', 13.6, -5.8),
          Put('pottree', 2, 6.6),
          Put('flowertub', 4.6, -4.4),
          Put('flowertub', -5.4, 6.2),
          Put('giftstack', 6, 4),
        ],
        people: [Extra(-7, -3.8, 0, barista, id: 'snacks')],
      ),
      kind: _wide,
    ),
    gaps: [Gap.door(-12, 8), Gap.door(6, 4), Gap.door(18, 4)],
  ),
);

final _cinema = Level(
  id: 'cinema',
  name: 'Cinema hall',
  icon: Icons.theaters_rounded,
  bounds: Rect.fromLTRB(-11, -11, 11, 11),
  start: Offset(0, 8),
  dim: true,
  beyond: 0x120D16,
  pitch: .3,
  distance: 10.5,
  south: Edge(WallKind.solid, [Gap.door(0, 3)]),
  exits: [
    Exit(
      Offset(0, 10.1),
      'mall2',
      Offset(-19, -12),
      'Leave the cinema',
      icon: Icons.door_front_door_rounded,
    ),
  ],
  plan: Room(
    'hall',
    'Cinema hall',
    Ground.redCarpet,
    paper: 0x4A2A3A,
    panel: 0x2E1A26,
    puts: [
      Put.n('cinescreen', 0),
      for (final z in _rows)
        for (final x in _seats) Put('cineseat', x, z, 2),
      for (final z in [-5.0, 0.0, 5.0]) ...[
        Put.w('sconce', z),
        Put.e('sconce', z),
      ],
      Put.s('posterstar', -5),
      Put.s('postersea', 5),
    ],
  ),
);

const _rows = [-1.6, 1.2, 4.0];
const _seats = [
  -7.76, -6.24, -4.72, -3.2, -.76, //
  .76, 3.2, 4.72, 6.24, 7.76,
];

// --- by the sea and under the lights -------------------------------------------

final _beach = Level(
  id: 'beach',
  name: 'Sunset Beach',
  icon: Icons.beach_access_rounded,
  bounds: Rect.fromLTRB(-30, -16, 30, 22),
  start: Offset(-26.5, 8),
  north: Edge(_wide),
  south: Edge(_wide),
  west: Edge(_wide),
  east: Edge(_wide),
  beyond: 0x55B9E1,
  aprons: const [
    (Rect.fromLTRB(-700, -5, 700, 16), 0xF2DDAE),
    (Rect.fromLTRB(-700, 14, 700, 700), 0x8CC68A),
  ],
  sunset: true,
  outdoors: true,
  distance: 13,
  pitch: .24,
  motion: Waves.new,
  closed: const [
    Rect.fromLTRB(-30, -16, 12, -5.6),
    Rect.fromLTRB(17, -16, 30, -5.6),
  ],
  exits: const [
    Exit(
      Offset(-29, 8),
      'town',
      Offset(36.8, -7.2),
      'Back to town',
      facing: -_pi / 2,
      icon: Icons.signpost_rounded,
    ),
  ],
  plan: Cut.z(
    14,
    Cut.z(
      -5,
      Cut.x(
        12,
        Room(
          'sea',
          'The sea',
          Ground.water,
          puts: [
            Put('boat', 6, -2),
            Put('beachlight', -14.5, -1.6),
            Put('searocks', -3, -3.4),
          ],
        ),
        Cut.x(
          17,
          Room(
            'pier',
            'The pier',
            Ground.deck,
            puts: [
              Put('fishrod', -1.2, -4.2),
              Put('fishrod', 1.2, -4.2),
              Put('lamppost', -2.1, 3.6),
              Put('lamppost', 2.1, 3.6),
            ],
          ),
          Room(
            'bay',
            'The sea',
            Ground.water,
            puts: [Put('searocks', 3, -2.4, 1)],
          ),
          kind: WallKind.rail,
        ),
        kind: WallKind.rail,
      ),
      Cut.x(
        -4,
        Room(
          'dunes',
          'The beach',
          Ground.sand,
          puts: [
            Put('palm', -8.6, 2.4),
            Put('umbrella', 1.6, -3.4),
            Put('sunbed', .4, -3.2, 2),
            Put('sunbed', 3.0, -3.2, 2),
            Put('surfboard', 6.4, -1.4),
            Put('palm', 9.6, 5.6),
            Put('sandcastle', 9.4, -4.6),
            Put('signpost', -10.4, 5.2),
            Put('beachtowels', -3.4, .8),
            Put('beachball', -5.6, 3),
            Put('shells', -8, -3.6),
            Put('shells', 6.2, 2.6),
            Put('rowboat', 2.4, 4.2, 1),
            Put('hammock', -7.6, 6.8),
            Put('cooler', 4.8, -3),
            Put('starfish', -4.6, -5),
            Put('starfish', 6.6, .4),
            Put('tikitorch', -10, 1),
            Put('tikitorch', -.6, 6.8),
          ],
        ),
        Room(
          'shore',
          'The beach',
          Ground.sand,
          puts: [
            Put('bonfire', -7.6, 1.6),
            Put('log', -7.6, -.5),
            Put('log', -10, 1.6, 1),
            Put('log', -5.2, 1.6, 3),
            Put('umbrella', 1.6, -4.4),
            Put('sunbed', .4, -4.2, 2),
            Put('sunbed', 2.9, -4.2, 2),
            Put('icecart', 9.6, 2),
            Put('palm', 14.4, 5),
            Put('palm', -14.6, 7),
            Put('sandcastle', 12.4, -5),
            Put('volleynet', 1.8, 3.2, 1),
            Put('beachball', 4.2, 4.6),
            Put('guardtower', 7.2, -4.4, 2),
            Put('beachtowels', -2.6, -4.6),
            Put('shells', -12, -5.4),
            Put('shells', 14.6, -1.2),
            Put('palm', 13.4, 1.4),
            Put('tikitorch', -10.6, -1.8),
            Put('tikitorch', -4.6, -1.8),
            Put('tikitorch', -10.6, 4.4),
            Put('tikitorch', -4.6, 4.4),
            Put('cooler', 4.6, -4),
            Put('starfish', -7, -7),
            Put('starfish', 10.4, -6.6),
          ],
          people: [Extra(9.6, .8, 0, vendor, id: 'ice')],
        ),
        kind: _wide,
      ),
      kind: _wide,
    ),
    Room(
      'boardwalk',
      'The boardwalk',
      Ground.deck,
      puts: [
        for (final (i, x) in [-13.0, -9.6, -6.2, 6.2, 9.6, 13.0].indexed)
          Put(const ['beachhut1', 'beachhut2', 'beachhut3'][i % 3], x, 2.2, 2),
        Put('parkbench', -2, 1.6, 2),
        Put('parkbench', 2, 1.6, 2),
        Put('telescope', 0, -2.6, 2),
        Put('lamppost', -22, -2.8),
        Put('lamppost', -11, -2.8),
        Put('lamppost', 11, -2.8),
        Put('lamppost', 22, -2.8),
        Put('foodstall', 18.4, 2.2, 2),
        Put('grillstall', 22.6, 2.2, 2),
        Put('swings', -19.4, 1.6, 2),
        Put('palm', -26.4, 2.4),
        Put('palm', 25.4, 2.2),
        Put('stringlights', -16.6, -2.9),
        Put('stringlights', -5.4, -2.9),
        Put('stringlights', 5.4, -2.9),
        Put('stringlights', 16.6, -2.9),
        Put('flowertub', -4.3, 1.8),
        Put('flowertub', 4.3, 1.8),
        Put('bike', -15.8, 2),
        Put('trash', 15.4, 1.9),
      ],
      people: [
        Extra(18.4, 3.4, _pi, snackMan, id: 'snacks'),
        Extra(22.6, 3.4, _pi, grillMan, id: 'griller'),
      ],
    ),
    kind: _wide,
  ),
);

/// Everything here is given in the fair's own coordinates (see [Put.at]),
/// because the rides that move are too (`rides.dart`).
const _fair = Level(
  id: 'fair',
  name: 'Starlight Fair',
  icon: Icons.attractions_rounded,
  bounds: Rect.fromLTRB(-84, -37, 111, 12),
  start: Offset(0, 9),
  north: Edge(_wide),
  south: Edge(_wide),
  west: Edge(_wide),
  east: Edge(_wide),
  outdoors: true,
  distance: 17,
  pitch: .2,
  motion: FairRides.new,
  exits: [
    Exit(
      Offset(0, 11.2),
      'town',
      Offset(-34, 10.4),
      'Leave the fair',
      facing: _pi,
      icon: Icons.signpost_rounded,
    ),
  ],
  plan: Cut.x(
    62,
    Cut.x(
      -52,
      Room(
        'hill',
        'Starlight Hill',
        Ground.grass,
        puts: [
          Put.at('fireworks', -68, -4),
          Put.at('hillrug', -76.4, -10),
          Put.at('hillrug2', -59.8, -10.8),
          Put.at('hillsign', -57.6, 2.6),
          Put.at('lamppost', -53.6, 8.6),
          Put.at('lamppost', -80, 6),
          Put.at('parkbench', -73.6, 9.6, 2),
          Put.at('pine', -82, -14),
          Put.at('pine', -81, -24),
          Put.at('pine', -54.6, -16),
          Put.at('pine', -55.4, -27),
          Put.at('bush', -78.4, -19),
          Put.at('bush', -55.6, -7),
          Put.at('tulips', -65, 9.4),
          Put.at('wildflowers', -72.4, -15),
          Put.at('wildflowers', -62, -13),
          Put.at('tulips', -79.6, -7),
        ],
        people: [
          // In the middle of the room is (0, 0).
          Extra(-8.97, 2.4, _pi, visitorA, sit: .12, nod: -.2, id: 'visitor'),
          Extra(-7.83, 2.4, _pi, visitorD, sit: .12, nod: -.24, id: 'visitor'),
          Extra(7.63, 1.6, _pi, visitorB, sit: .12, nod: -.22, id: 'visitor'),
          Extra(8.77, 1.6, _pi, visitorC, sit: .12, nod: -.2, id: 'visitor'),
        ],
      ),
      Cut.z(
        -4.5,
        Cut.x(
          -16.5,
          Room(
            'comet',
            'The Comet',
            Ground.grass,
            puts: [Put.at('coaster', -33, -19)],
            people: [
              Extra(-.8, 15.6, 0, cometGuard, id: 'comet'),
              Extra(9.6, 15.6, 2.6, visitorA, id: 'visitor'),
              Extra(10.9, 15.5, -2.5, visitorB, id: 'visitor'),
            ],
          ),
          Cut.z(
            -18,
            Cut.x(
              10.2,
              Room(
                'wheel',
                'Giant wheel',
                Ground.paving,
                puts: [
                  Put.at('wheelbase', -3, -26.5),
                  Put.at('pine', -14.4, -33.6),
                  Put.at('pine', 8, -34),
                  Put.at('pine', -9.6, -35),
                  Put.at('lamppost', -11.4, -20.6),
                  Put.at('lamppost', 5.4, -20.6),
                  Put.at('flowertub', -8, -23.2),
                  Put.at('flowertub', 2, -23.2),
                  Put.at('parkbench', -13.6, -23, 1),
                  Put.at('tulips', -12.6, -30),
                  Put.at('tulips', 6.6, -31),
                ],
              ),
              Cut.x(
                29.8,
                Room(
                  'ship',
                  'Pirate ship',
                  Ground.paving,
                  puts: [
                    Put.at('pirateship', 20, -26.5),
                    Put.at('pine', 12, -34.4),
                    Put.at('pine', 28, -34.6),
                    Put.at('lamppost', 12.4, -20.4),
                    Put.at('flowertub', 27.4, -20.6),
                    Put.at('bush', 20, -34.8),
                  ],
                  people: [Extra(-6, 3.9, -.7, visitorC, id: 'visitor')],
                ),
                Cut.x(
                  43,
                  Room(
                    'tower',
                    'Star Drop',
                    Ground.paving,
                    puts: [
                      Put.at('droptower', 36, -26.5),
                      Put.at('pine', 31.6, -34.6),
                      Put.at('pine', 41, -34.4),
                      Put.at('lamppost', 31.4, -20.4),
                      Put.at('lamppost', 41, -20.4),
                      Put.at('tulips', 40.6, -30),
                    ],
                  ),
                  Room(
                    'chairs',
                    'Flying chairs',
                    Ground.paving,
                    puts: [
                      Put.at('flyingchairs', 52, -26.4),
                      Put.at('pine', 45, -35.2),
                      Put.at('pine', 60.4, -35),
                      Put.at('flowertub', 44.6, -19.6),
                      Put.at('parkbench', 60, -20, 3),
                    ],
                  ),
                  kind: _wide,
                ),
              ),
              kind: _wide,
            ),
            Cut.x(
              13,
              Room(
                'square',
                'Carousel',
                Ground.paving,
                puts: [
                  Put.at('carousel', 5, -11.5),
                  Put.at('fountain', -8.6, -11.4),
                  Put.at('parkbench', -8.6, -16),
                  Put.at('parkbench', -14.4, -11.4, 1),
                  Put.at('lamppost', -14.6, -6.4),
                  Put.at('lamppost', -1.4, -16.6),
                  Put.at('flowertub', -14.4, -16.4),
                  Put.at('flowertub', 11.4, -16.4),
                  Put.at('tulips', -4, -15.8),
                  Put.at('stringlights', -7.4, -5.6),
                ],
                people: [
                  Extra(-3.6, 1.2, -1.3, visitorD, id: 'visitor'),
                  Extra(-1.0, 3.6, .5, visitorB, id: 'visitor'),
                ],
              ),
              Cut.x(
                31,
                Room(
                  'bumpers',
                  'Bumper cars',
                  Ground.paving,
                  puts: [
                    Put.at('bumpercars', 21.5, -11.5),
                    Put.at('trash', 30, -6),
                    Put.at('flowertub', 30, -16.6),
                  ],
                ),
                Cut.x(
                  40.5,
                  Room(
                    'corner',
                    'Quiet corner',
                    Ground.paving,
                    puts: [
                      Put.at('photobooth', 35.6, -15.4),
                      Put.at('parkbench', 32.6, -9.6, 1),
                      Put.at('parkbench', 39, -9.6, 3),
                      Put.at('lamppost', 32.4, -14),
                      Put.at('flowertub', 39.2, -14),
                      Put.at('lovesign', 35.8, -6.6),
                    ],
                  ),
                  Room(
                    'cups',
                    'Teacups',
                    Ground.paving,
                    puts: [
                      Put.at('teacups', 47.5, -11.5),
                      Put.at('pine', 60, -16.4),
                      Put.at('lamppost', 55.4, -6),
                      Put.at('parkbench', 60, -10.4, 3),
                      Put.at('tulips', 56.6, -15.6),
                    ],
                    people: [Extra(4.9, 1.4, -1.6, visitorA, id: 'visitor')],
                  ),
                  kind: _wide,
                ),
                kind: _wide,
              ),
              kind: _wide,
            ),
            kind: _wide,
          ),
          kind: _wide,
        ),
        Cut.x(
          -30,
          Room(
            'grove',
            'Lantern grove',
            Ground.grass,
            puts: [
              Put.at('gazebo', -44.6, 3.6),
              Put.at('pine', -50, -2),
              Put.at('pine', -50, 9.6),
              Put.at('pine', -39.4, 10),
              Put.at('stonelamp', -48.6, -.4),
              Put.at('stonelamp', -40.4, -.4),
              Put.at('parkbench', -35.4, -1.6),
              Put.at('lamppost', -32.4, -2.4),
              Put.at('stringlights', -36, 7),
              Put.at('wildflowers', -48.4, 8),
              Put.at('wildflowers', -33, 9.6),
              Put.at('mushrooms', -51, 4.4),
            ],
          ),
          Cut.x(
            -12,
            Room(
              'games',
              'Games',
              Ground.paving,
              puts: [
                Put.at('highstriker', -27.4, -1.8),
                Put.at('ringtoss', -23.4, -1.7),
                Put.at('duckpond', -18.8, -1.7),
                Put.at('balloonstall', -14.4, -1.8),
                Put.at('claw', -28.6, 5.4, 1),
                Put.at('claw', -28.6, 7.6, 1),
                Put.at('flagline', -21, 4.2),
                Put.at('parkbench', -20.6, 8.4, 2),
                Put.at('giftstack', -16.4, 8.8),
                Put.at('trash', -23.4, 9),
                Put.at('stringlights', -17, 10.4),
                Put.at('bush', -13.6, 10.4),
              ],
              people: [
                Extra(-4.5, -6.0, .3, strikerMan, id: 'striker'),
                Extra(4.4, -5.0, -.3, duckLady, id: 'ducks'),
                Extra(6.6, -5.7, 0, showman, id: 'showman'),
                Extra(-1.6, -1.4, 3.4, visitorC, id: 'visitor'),
              ],
            ),
            Cut.x(
              12,
              Room(
                'gate',
                'Entrance',
                Ground.paving,
                puts: [
                  Put.at('fairgate', 0, 6.2),
                  Put.at('fairboard', -7.4, .4),
                  Put.at('dancepad', 8, -1.6),
                  Put.at('lamppost', -10.6, 6.4),
                  Put.at('lamppost', 10.6, 6.4),
                  Put.at('flowertub', -7.4, 6.6),
                  Put.at('flowertub', 7.4, 6.6),
                  Put.at('balloons', 9.8, 2),
                  Put.at('giftstack', -10.4, 1.6),
                  Put.at('bush', -10.4, 10.4),
                  Put.at('bush', 10.4, 10.4),
                  Put.at('stringlights', 0, -3.4),
                ],
                people: [Extra(-4.9, -3.0, .4, fairGuide, id: 'guide')],
              ),
              Cut.x(
                38,
                Room(
                  'stalls',
                  'Food stalls',
                  Ground.paving,
                  puts: [
                    Put.at('icecart', 14, -1.6),
                    Put.at('candystall', 17.2, -1.6),
                    Put.at('churrostall', 20.9, -1.6),
                    Put.at('drinkstall', 24.5, -1.6),
                    Put.at('grillstall', 28.1, -1.6),
                    Put.at('foodstall', 31.9, -1.6),
                    Put.at('popcorn', 35.8, -1.6),
                    Put.at('picnictable', 17.4, 5),
                    Put.at('picnictable', 24.6, 6.6),
                    Put.at('picnictable', 31.8, 5),
                    Put.at('parkbench', 21, 9.4, 2),
                    Put.at('parkbench', 28.4, 9.4, 2),
                    Put.at('trash', 14, 8.6),
                    Put.at('flagline', 25, 2.6),
                    Put.at('stringlights', 16, 10.6),
                    Put.at('stringlights', 33.6, 10.6),
                  ],
                  people: [
                    Extra(-11, -6.65, 0, vendor, id: 'ice'),
                    Extra(-7.8, -6.55, 0, ticketLady, id: 'candy'),
                    Extra(-4.1, -6.45, 0, churroMan, id: 'churros'),
                    Extra(-.5, -6.45, 0, juiceLady, id: 'drinks'),
                    Extra(3.1, -6.45, 0, grillMan, id: 'griller'),
                    Extra(6.9, -6.55, 0, snackMan, id: 'snacks'),
                    Extra(10.8, -6.55, 0, popcornLady, id: 'popcorn'),
                    Extra(-5.4, 1.4, -2.4, visitorD, id: 'visitor'),
                  ],
                ),
                Room(
                  'meadow',
                  'Picnic meadow',
                  Ground.grass,
                  puts: [
                    Put.at('picnictable', 43.4, 1),
                    Put.at('picnictable', 51.4, 3.4),
                    Put.at('pond', 56.4, 7.4),
                    Put.at('pine', 60.2, -2),
                    Put.at('pine', 60.4, 10.6),
                    Put.at('pine', 40.4, 10.4),
                    Put.at('parkbench', 47.4, 8.8, 2),
                    Put.at('log', 55.6, -.6),
                    Put.at('wildflowers', 45.6, 6),
                    Put.at('wildflowers', 58.4, 2.4),
                    Put.at('lamppost', 40, -2.6),
                    Put.at('tulips', 40.2, 5),
                  ],
                ),
                kind: _wide,
              ),
              kind: _wide,
            ),
            kind: _wide,
          ),
          kind: _wide,
        ),
        kind: _wide,
      ),
      kind: _wide,
    ),
    Room(
      'slide',
      'Rainbow Slide',
      Ground.grass,
      puts: [
        Put.at('bigslide', 86, -17),
        Put.at('lamppost', 66, 5.4),
        Put.at('lamppost', 79, 5.4),
        Put.at('lamppost', 104.6, 5.4),
        Put.at('parkbench', 72, 9.8, 2),
        Put.at('parkbench', 79, 9.8, 2),
        Put.at('flowertub', 75.5, 9.8),
        Put.at('icecart', 100.6, 9.8, 2),
        Put.at('stringlights', 90, 10.8),
        Put.at('pine', 64.4, 10.4),
        Put.at('pine', 108.6, 10.4),
        Put.at('tulips', 69, 5),
        Put.at('wildflowers', 104, 10.2),
      ],
      people: [
        Extra(-1.9, 17.2, .3, slideGirl, id: 'slide'),
        Extra(16.6, 19.4, 3.4, visitorC, id: 'visitor'),
      ],
    ),
    kind: _wide,
  ),
);

/// Every place, in the order the map lists them.
final places = <Level>[
  _homeGround,
  _homeUp,
  _town,
  _cafe,
  _hiromitsu,
  _mall,
  _mallUp,
  _cinema,
  _beach,
  _fair,
];

Level placeById(String id) =>
    places.firstWhere((l) => l.id == id, orElse: () => places.first);

/// Where somebody sleeps, and which side of the bed.
const bedroomLevel = 'home', bedroomRoom = 'bedroom', bedId = 'bigbed';

// --- things that move ------------------------------------------------------------

List<Poly> _turned(String id, double x, double y, double z, double angle) {
  final c = math.cos(angle), s = math.sin(angle);
  return modelFaces(
    furnitureFor(id),
    (p) => V3(x + p.x * c + p.z * s, y + p.y, z - p.x * s + p.z * c),
  );
}

/// Cars on Main Street. They stop for anyone in front of them.
class Traffic extends Mover {
  final _x = <double>[-20, 24, -34, 6];
  final _v = <double>[0, 0, 0, 0];
  static const _lane = [-1.6, -4.4, -1.6, -4.4];
  static const _ids = ['car1', 'car2', 'car3', 'car1'];

  @override
  List<Body> at(double t, double dt, List<Offset> people) {
    final out = <Body>[];
    for (var i = 0; i < _x.length; i++) {
      final way = _lane[i] > -3 ? 1.0 : -1.0;
      bool ahead(double x, double z, double room) =>
          (z - _lane[i]).abs() < 1.7 &&
          (x - _x[i]) * way > -1.5 &&
          (x - _x[i]) * way < room;
      var stop = people.any((p) => ahead(p.dx, p.dy, 5.5));
      for (var j = 0; j < _x.length; j++) {
        if (j != i && ahead(_x[j], _lane[j], 6.5)) {
          stop = stop || (_x[j] - _x[i]) * way > 0;
        }
      }
      _v[i] +=
          ((stop ? 0 : 5) - _v[i]) * (1 - math.exp(-dt * (stop ? 7 : 1.6)));
      if (stop && _v[i] < .15) _v[i] = 0;
      _x[i] += way * _v[i] * dt;
      if (_x[i] > 48) _x[i] = -48;
      if (_x[i] < -48) _x[i] = 48;
      if (people.isEmpty || (people.first.dx - _x[i]).abs() < 24) {
        out.add(Body(_turned(_ids[i], _x[i], 0, _lane[i], way > 0 ? 0 : _pi)));
      }
    }
    return out;
  }
}

/// The sea at the beach: foam rolling up the sand, light on the water, boats
/// going by, gulls, and now and then a dolphin.
class Waves extends Mover {
  static const _pier = (10.0, 17.5);

  @override
  List<Body> at(double t, double dt, List<Offset> people) {
    final near = people.isEmpty ? 0.0 : people.first.dx;
    final sea = <Poly>[];
    void flat(double x0, double x1, double z0, double z1, double y, int c) =>
        addBox(
          sea,
          V3(x0, 0, z0),
          V3(x1, y, z1),
          Color(0xFF000000 | c),
          finish: Finish.flat,
          bottom: false,
        );
    for (var x = -46.0; x < 46; x += 4) {
      if ((x + 2 - near).abs() > 34) continue;
      final a = -4.4 + .7 * math.sin(t * .8 + x * .09);
      // Sand still wet from the last one, the thin edge, and the foam on it.
      flat(x, x + 4, a, -3.3, .012, 0xDCC593);
      if (x + 4 <= _pier.$1 || x >= _pier.$2) {
        flat(x, x + 4, -7.4, a, .016, 0x86D7EA);
      } else {
        flat(x, x + 4, -4.9, a, .016, 0x86D7EA);
      }
      flat(x, x + 4, a - .5, a, .035, 0xF4FBFD);
      if (x + 4 > _pier.$1 && x < _pier.$2) continue;
      for (var row = 0; row < 3; row++) {
        final b = -8.3 - row * 2.6 + 1.1 * math.sin(t * .5 + x * .3 + row * 2);
        flat(x + .6 + row * .4, x + 2.8, b, b + .16, .04, 0xBFE8F6);
      }
    }
    final out = <Body>[if (sea.isNotEmpty) Body(sea)];

    // The sun's path on the water, out past the pier.
    final glints = <Poly>[];
    for (var i = 0; i < 26; i++) {
      final far = 19 + i * 1.7;
      final shine = .5 + .5 * math.sin(t * 1.7 + i * 2.4);
      if (shine < .25) continue;
      final x = far * .31 + 1.6 * math.sin(i * 5.1);
      final w = (.5 + far * .035) * shine;
      addBox(
        glints,
        V3(x - w, 0, -far),
        V3(x + w, .03, -far + .16),
        const Color(0xFFFFE9B0),
        finish: Finish.glow,
        bottom: false,
      );
    }
    out.add(Body(glints));

    // Two sails on the horizon.
    for (final (z, speed, from, c) in const [
      (-27.0, .9, 0.0, 0xE5484D),
      (-40.0, -.6, 40.0, 0x3F8FBF),
    ]) {
      final x = (from + t * speed + 60) % 120 - 60;
      final way = speed.sign, y = .12 * math.sin(t * 1.1 + z);
      final p = <Poly>[];
      void box(
        double x0,
        double x1,
        double y0,
        double y1,
        double w,
        int color,
      ) => addBox(
        p,
        V3(x + math.min(x0 * way, x1 * way), y + y0, z - w),
        V3(x + math.max(x0 * way, x1 * way), y + y1, z + w),
        Color(0xFF000000 | color),
      );
      box(-2.2, 2.4, 0, .8, .8, c);
      box(2.4, 3.1, .3, .9, .4, c);
      box(-.1, .1, .8, 6, .1, 0x7A4F32);
      for (var i = 0; i < 5; i++) {
        box(-1.9 + i * .38, -.15, 1.2 + i * .9, 2.1 + i * .9, .05, 0xFFFFFF);
      }
      box(.2, 1.5, 1.2, 2.6, .05, 0xFFE3D3);
      box(.2, .9, 2.6, 4, .05, 0xFFE3D3);
      out.add(Body(p));
    }

    // Gulls going round over the shallows.
    for (var i = 0; i < 4; i++) {
      final a = t * (.22 + i * .03) + i * 1.7, r = 7.0 + i * 2;
      final c = V3(
        -12 + i * 8 + math.cos(a) * r,
        5.6 + i * .7 + .4 * math.sin(t * .7 + i),
        -10 + math.sin(a) * r * .5,
      );
      final h = math.atan2(-math.sin(a) * r, math.cos(a) * r * .5);
      final ch = math.cos(h), sh = math.sin(h);
      final flap = .28 * math.sin(t * (5 + i * .4) + i);
      V3 at(V3 p) =>
          V3(c.x + p.x * ch + p.z * sh, c.y + p.y, c.z - p.x * sh + p.z * ch);
      final p = <Poly>[];
      void box(V3 a, V3 b, int color) =>
          addBox(p, a, b, Color(0xFF000000 | color), place: at);
      box(const V3(-.09, -.08, -.3), const V3(.09, .08, .28), 0xFFFFFF);
      box(const V3(-.05, -.02, .28), const V3(.05, .04, .42), 0xFFB02E);
      for (final s in [-1.0, 1.0]) {
        final x0 = math.min(s * .09, s * .55), x1 = math.max(s * .09, s * .55);
        box(V3(x0, flap * .5, -.12), V3(x1, flap * .5 + .04, .14), 0xF1F4F8);
        final u0 = math.min(s * .55, s * .95), u1 = math.max(s * .55, s * .95);
        box(V3(u0, flap, -.1), V3(u1, flap + .04, .1), 0x8E97A6);
      }
      out.add(Body(p));
    }

    // A dolphin, for whoever looks out long enough.
    final leap = (t % 19) / 1.9;
    if (leap < 1) {
      final x0 = -6 + 14 * math.sin((t ~/ 19) * 2.1);
      final p = <Poly>[];
      final tilt = 1.0 - 2 * leap;
      final c = math.cos(tilt), s = math.sin(tilt);
      final y = 2.6 * math.sin(leap * _pi) - .5, x = x0 + leap * 4;
      V3 at(V3 q) =>
          V3(x + q.x * c - q.y * s, y + q.x * s + q.y * c, -18 + q.z);
      void box(V3 a, V3 b, int color) =>
          addBox(p, a, b, Color(0xFF000000 | color), place: at);
      box(const V3(-.8, -.26, -.25), const V3(.8, .26, .25), 0x6F8FB0);
      box(const V3(.8, -.16, -.16), const V3(1.3, .1, .16), 0x86A5C4);
      box(const V3(-.2, .26, -.05), const V3(.15, .62, .05), 0x5E7C9C);
      box(const V3(-1.2, -.08, -.4), const V3(-.8, .06, .4), 0x5E7C9C);
      out.add(
        Body([
          // Whatever is under water stays there.
          ...splitLevel(p, 0),
        ]),
      );
    }
    return out;
  }
}
