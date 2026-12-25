import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'room/room3d.dart';
import 'world/level.dart';

enum RoomCategory {
  seats('Seats and beds'),
  tables('Tables and storage'),
  cozy('Cozy and fun'),
  walls('On the walls'),
  plants('Plants'),
  pets('Pets and plushies');

  const RoomCategory(this.label);
  final String label;
}

/// A piece of furniture the couple can buy for their room.
class RoomItem {
  const RoomItem(
    this.id,
    this.name,
    this.icon,
    this.price,
    this.color, [
    this.category = RoomCategory.cozy,
  ]);

  final String id;
  final String name;
  final IconData icon;
  final int price;
  final Color color;
  final RoomCategory category;
}

const roomItems = <RoomItem>[
  RoomItem(
    'plant',
    'Plant',
    Icons.local_florist_rounded,
    0,
    Color(0xFF4CAF7A),
    RoomCategory.plants,
  ),
  RoomItem('heart', 'Heart', Icons.favorite_rounded, 0, Color(0xFFFF6B8B)),
  RoomItem('lamp', 'Lamp', Icons.light_rounded, 15, Color(0xFFFFC857)),
  RoomItem('rug', 'Rug', Icons.circle_rounded, 12, Color(0xFFB69CFF)),
  RoomItem(
    'window',
    'Window',
    Icons.window_rounded,
    18,
    Color(0xFF6CCBFF),
    RoomCategory.walls,
  ),
  RoomItem(
    'books',
    'Bookshelf',
    Icons.menu_book_rounded,
    20,
    Color(0xFFFF8F7A),
    RoomCategory.tables,
  ),
  RoomItem(
    'cat',
    'Kitty',
    Icons.pets_rounded,
    25,
    Color(0xFFFFA74F),
    RoomCategory.pets,
  ),
  RoomItem(
    'sofa',
    'Sofa',
    Icons.weekend_rounded,
    30,
    Color(0xFFFF8FC8),
    RoomCategory.seats,
  ),
  RoomItem(
    'tv',
    'TV',
    Icons.tv_rounded,
    35,
    Color(0xFF8E9AAF),
    RoomCategory.tables,
  ),
  RoomItem(
    'bed',
    'Bed',
    Icons.bed_rounded,
    40,
    Color(0xFF5CE8C0),
    RoomCategory.seats,
  ),
  RoomItem('music', 'Music', Icons.music_note_rounded, 22, Color(0xFFC7FF63)),
  RoomItem(
    'moon',
    'Moon',
    Icons.nightlight_round,
    28,
    Color(0xFFFFE08A),
    RoomCategory.walls,
  ),
  RoomItem(
    'table',
    'Dinner',
    Icons.restaurant_rounded,
    26,
    Color(0xFFE0A06B),
    RoomCategory.tables,
  ),
  RoomItem(
    'teddy',
    'Teddy',
    Icons.smart_toy_rounded,
    24,
    Color(0xFFB77B4C),
    RoomCategory.pets,
  ),
  RoomItem(
    'tree',
    'Tree',
    Icons.park_rounded,
    30,
    Color(0xFF3AA56B),
    RoomCategory.plants,
  ),
  RoomItem('fire', 'Fireplace', Icons.fireplace_rounded, 45, Color(0xFFFF9F1C)),
  RoomItem(
    'beanbag',
    'Bean bag',
    Icons.chair_rounded,
    18,
    Color(0xFFFF9DBF),
    RoomCategory.seats,
  ),
  RoomItem(
    'armchair',
    'Armchair',
    Icons.chair_alt_rounded,
    28,
    Color(0xFF6BC4B0),
    RoomCategory.seats,
  ),
  RoomItem(
    'swing',
    'Swing',
    Icons.attractions_rounded,
    36,
    Color(0xFFFF8FC8),
    RoomCategory.seats,
  ),
  RoomItem(
    'desk',
    'Desk',
    Icons.laptop_mac_rounded,
    38,
    Color(0xFFC79A6B),
    RoomCategory.tables,
  ),
  RoomItem(
    'coffee',
    'Coffee table',
    Icons.local_cafe_rounded,
    18,
    Color(0xFFE0B98A),
    RoomCategory.tables,
  ),
  RoomItem(
    'fridge',
    'Mini fridge',
    Icons.kitchen_rounded,
    32,
    Color(0xFF9FD3EA),
    RoomCategory.tables,
  ),
  RoomItem(
    'wardrobe',
    'Wardrobe',
    Icons.checkroom_rounded,
    34,
    Color(0xFFB69CFF),
    RoomCategory.tables,
  ),
  RoomItem('cake', 'Cake', Icons.cake_rounded, 20, Color(0xFFFFB3CE)),
  RoomItem('piano', 'Piano', Icons.piano_rounded, 55, Color(0xFF8E9AAF)),
  RoomItem(
    'guitar',
    'Guitar',
    Icons.music_video_rounded,
    26,
    Color(0xFFE0A06B),
  ),
  RoomItem('aquarium', 'Aquarium', Icons.water_rounded, 42, Color(0xFF7CC4FF)),
  RoomItem(
    'arcade',
    'Arcade',
    Icons.sports_esports_rounded,
    48,
    Color(0xFF6CFFB5),
  ),
  RoomItem(
    'disco',
    'Disco ball',
    Icons.auto_awesome_rounded,
    34,
    Color(0xFFD9DEE8),
  ),
  RoomItem(
    'telescope',
    'Telescope',
    Icons.explore_rounded,
    30,
    Color(0xFF6CCBFF),
  ),
  RoomItem(
    'balloons',
    'Balloons',
    Icons.celebration_rounded,
    16,
    Color(0xFFFF6B8B),
  ),
  RoomItem(
    'candles',
    'Candles',
    Icons.local_fire_department_rounded,
    14,
    Color(0xFFFFB02E),
  ),
  RoomItem(
    'cushions',
    'Cushions',
    Icons.view_agenda_rounded,
    10,
    Color(0xFFB69CFF),
  ),
  RoomItem(
    'picnic',
    'Picnic',
    Icons.outdoor_grill_rounded,
    20,
    Color(0xFFFF6B8B),
  ),
  RoomItem('cloud', 'Cloud lamp', Icons.cloud_rounded, 22, Color(0xFFD6D2FF)),
  RoomItem(
    'shelf',
    'Shelf',
    Icons.shelves,
    14,
    Color(0xFFC79A6B),
    RoomCategory.walls,
  ),
  RoomItem(
    'fairy',
    'Fairy lights',
    Icons.tungsten_rounded,
    16,
    Color(0xFFFFD36B),
    RoomCategory.walls,
  ),
  RoomItem(
    'frames',
    'Photo wall',
    Icons.photo_library_rounded,
    14,
    Color(0xFF6B4A33),
    RoomCategory.walls,
  ),
  RoomItem(
    'mirror',
    'Mirror',
    Icons.crop_portrait_rounded,
    20,
    Color(0xFFCFE9F5),
    RoomCategory.walls,
  ),
  RoomItem(
    'clock',
    'Clock',
    Icons.schedule_rounded,
    12,
    Color(0xFFFFFFFF),
    RoomCategory.walls,
  ),
  RoomItem(
    'bunting',
    'Bunting',
    Icons.flag_rounded,
    12,
    Color(0xFFFFC857),
    RoomCategory.walls,
  ),
  RoomItem(
    'neon',
    'Neon heart',
    Icons.favorite_border_rounded,
    24,
    Color(0xFFFF5C84),
    RoomCategory.walls,
  ),
  RoomItem(
    'cactus',
    'Cactus',
    Icons.grass_rounded,
    8,
    Color(0xFF4FA36B),
    RoomCategory.plants,
  ),
  RoomItem(
    'flowers',
    'Flowers',
    Icons.spa_rounded,
    10,
    Color(0xFFFF8FC8),
    RoomCategory.plants,
  ),
  RoomItem(
    'monstera',
    'Monstera',
    Icons.eco_rounded,
    14,
    Color(0xFF2F8F5B),
    RoomCategory.plants,
  ),
  RoomItem(
    'dog',
    'Puppy',
    Icons.cruelty_free_rounded,
    30,
    Color(0xFFE0A66B),
    RoomCategory.pets,
  ),
  RoomItem(
    'bunny',
    'Bunny',
    Icons.cruelty_free_rounded,
    28,
    Color(0xFFF3EEF0),
    RoomCategory.pets,
  ),
  RoomItem(
    'unicorn',
    'Unicorn',
    Icons.star_rounded,
    32,
    Color(0xFFFF8FC8),
    RoomCategory.pets,
  ),
  RoomItem(
    'grandpiano',
    'Grand piano',
    Icons.piano_rounded,
    85,
    Color(0xFF2A2E38),
    RoomCategory.cozy,
  ),
  RoomItem(
    'hammock',
    'Hammock',
    Icons.beach_access_rounded,
    40,
    Color(0xFF5CE8C0),
    RoomCategory.seats,
  ),
  RoomItem(
    'chabudai',
    'Tea table',
    Icons.emoji_food_beverage_rounded,
    22,
    Color(0xFFB98A5E),
    RoomCategory.tables,
  ),
  RoomItem(
    'dancepad',
    'Dance machine',
    Icons.directions_run_rounded,
    65,
    Color(0xFFFF5CA8),
    RoomCategory.cozy,
  ),
  RoomItem(
    'giftstack',
    'Presents',
    Icons.redeem_rounded,
    14,
    Color(0xFFFF6B8B),
    RoomCategory.cozy,
  ),
  RoomItem(
    'globe',
    'Globe',
    Icons.public_rounded,
    16,
    Color(0xFF6CCBFF),
    RoomCategory.cozy,
  ),
  RoomItem(
    'newyearlights',
    'The year in lights',
    Icons.celebration_rounded,
    30,
    Color(0xFFFFD76E),
    RoomCategory.cozy,
  ),
  RoomItem(
    'heartframe',
    'Heart picture',
    Icons.favorite_rounded,
    18,
    Color(0xFFFF5C84),
    RoomCategory.walls,
  ),
  RoomItem(
    'neonheart',
    'Neon heart',
    Icons.electric_bolt_rounded,
    34,
    Color(0xFFFF5CA8),
    RoomCategory.walls,
  ),
  RoomItem(
    'records',
    'Records',
    Icons.album_rounded,
    20,
    Color(0xFFB69CFF),
    RoomCategory.walls,
  ),
  RoomItem(
    'bonsai',
    'Bonsai',
    Icons.park_rounded,
    18,
    Color(0xFF2F8F5B),
    RoomCategory.plants,
  ),
];

/// Where in [area] to put a newly placed piece so it does not stand on another:
/// the spot (as 0..1 fractions of the room) with the most free floor around it.
/// Wall pieces go along a wall, away from its doors, windows and pictures.
({double x, double y}) suggestSpot(Area area, Furniture model) {
  final r = area.rect;
  final candidates = <({double x, double y})>[];
  if (model.wall) {
    for (final (side, at) in [
      (Side.north, (double k) => (x: k, y: 0.0)),
      (Side.west, (double k) => (x: 0.0, y: k)),
      (Side.east, (double k) => (x: 1.0, y: k)),
      (Side.south, (double k) => (x: k, y: 1.0)),
    ]) {
      final line = area.line(side);
      if (line.kind != WallKind.solid) continue;
      for (var i = 1; i < 10; i++) {
        final c = at(i / 10);
        final p = WorldScene.inArea(area, c.x, c.y);
        final u = line.alongX ? p.dx : p.dy;
        if (line.gaps.every(
          (g) => (g.at - u).abs() > g.width / 2 + model.radius * .8,
        )) {
          candidates.add(c);
        }
      }
    }
    if (candidates.isEmpty) candidates.add((x: .5, y: 0));
  } else {
    for (var i = 1; i < 10; i++) {
      for (var j = 1; j < 10; j++) {
        candidates.add((x: i / 10, y: j / 10));
      }
    }
  }
  final others = [
    for (final s in area.all)
      if (s.model.wall == model.wall && !s.model.flat && !model.flat)
        s.footprint(99) ?? Rect.fromLTWH(s.pos.x, s.pos.z, 0, 0),
  ];
  final doors = [
    for (final side in Side.values)
      for (final g in area.line(side).gaps)
        if (!g.window && !g.open)
          area.line(side).alongX
              ? Offset(g.at, area.line(side).at)
              : Offset(area.line(side).at, g.at),
  ];
  var best = candidates.first;
  var bestScore = -double.infinity;
  for (final c in candidates) {
    final p = WorldScene.inArea(area, c.x, c.y);
    var free = double.infinity;
    for (final o in others) {
      final dx = math.max(0, math.max(o.left - p.dx, p.dx - o.right));
      final dy = math.max(0, math.max(o.top - p.dy, p.dy - o.bottom));
      free = math.min(free, math.sqrt(dx * dx + dy * dy) - model.radius);
    }
    if (!model.wall && !model.flat) {
      for (final d in doors) {
        free = math.min(free, (d - p).distance - 1.4 - model.radius);
      }
    }
    final score = math.min(free, 2.0) - (p - r.center).distance * .05;
    if (score > bestScore) {
      bestScore = score;
      best = c;
    }
  }
  return best;
}
