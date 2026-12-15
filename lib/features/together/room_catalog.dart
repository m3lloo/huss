import 'package:material_ui/material_ui.dart';

/// A piece of furniture the couple can buy for their room.
class RoomItem {
  const RoomItem(this.id, this.name, this.icon, this.price, this.color);

  final String id;
  final String name;
  final IconData icon;
  final int price;
  final Color color;
}

const roomItems = <RoomItem>[
  RoomItem('plant', 'Plant', Icons.local_florist_rounded, 0, Color(0xFF4CAF7A)),
  RoomItem('heart', 'Heart', Icons.favorite_rounded, 0, Color(0xFFFF6B8B)),
  RoomItem('lamp', 'Lamp', Icons.light_rounded, 15, Color(0xFFFFC857)),
  RoomItem('rug', 'Rug', Icons.circle_rounded, 12, Color(0xFFB69CFF)),
  RoomItem('window', 'Window', Icons.window_rounded, 18, Color(0xFF6CCBFF)),
  RoomItem('books', 'Books', Icons.menu_book_rounded, 20, Color(0xFFFF8F7A)),
  RoomItem('cat', 'Kitty', Icons.pets_rounded, 25, Color(0xFFFFA74F)),
  RoomItem('sofa', 'Sofa', Icons.weekend_rounded, 30, Color(0xFFFF8FC8)),
  RoomItem('tv', 'TV', Icons.tv_rounded, 35, Color(0xFF8E9AAF)),
  RoomItem('bed', 'Bed', Icons.bed_rounded, 40, Color(0xFF5CE8C0)),
  RoomItem('music', 'Music', Icons.music_note_rounded, 22, Color(0xFFC7FF63)),
  RoomItem('moon', 'Moon', Icons.nightlight_round, 28, Color(0xFFFFE08A)),
  RoomItem('table', 'Dinner', Icons.restaurant_rounded, 26, Color(0xFFE0A06B)),
  RoomItem('teddy', 'Teddy', Icons.smart_toy_rounded, 24, Color(0xFFB77B4C)),
  RoomItem('tree', 'Tree', Icons.park_rounded, 30, Color(0xFF3AA56B)),
  RoomItem('fire', 'Fireplace', Icons.fireplace_rounded, 45, Color(0xFFFF9F1C)),
];

RoomItem? roomItemById(String id) {
  for (final i in roomItems) {
    if (i.id == id) return i;
  }
  return null;
}
