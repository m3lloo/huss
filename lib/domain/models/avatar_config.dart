import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Which parts and colours make up a user's blocky HUSS character.
///
/// Stored on the public profile as a small map of integers, so it is safe to
/// show to connections and cheap to validate in Firestore rules. Fields added
/// later (body, face, top, bottom, shoes) are optional in stored documents and
/// default to 0, so older profiles keep working.
@immutable
class AvatarConfig {
  const AvatarConfig({
    this.skin = 0,
    this.hair = 0,
    this.hairColor = 0,
    this.shirt = 0,
    this.pants = 0,
    this.accessory = 0,
    this.body = 0,
    this.face = 0,
    this.top = 0,
    this.bottom = 0,
    this.shoes = 0,
  });

  final int skin;
  final int hair;
  final int hairColor;

  /// Colour of the top.
  final int shirt;

  /// Colour of the bottom.
  final int pants;
  final int accessory;

  /// 0 masculine, 1 feminine, 2 neutral. Changes the build, not the options.
  final int body;
  final int face;

  /// Style of the top: tee, hoodie, jacket, striped, tank, dress.
  final int top;

  /// Style of the bottom: jeans, shorts, skirt, joggers.
  final int bottom;
  final int shoes;

  static const defaults = AvatarConfig();

  // Palettes and option names. The *Count values are mirrored in
  // firestore.rules, so change them in both places.
  static const skinTones = [
    Color(0xFFFFDCB5),
    Color(0xFFF6C79A),
    Color(0xFFE6A978),
    Color(0xFFC98B5E),
    Color(0xFFA56B44),
    Color(0xFF7A4B30),
    Color(0xFF5A3524),
    Color(0xFFFFD84D), // classic yellow
    Color(0xFFFFE6DA), // porcelain
    Color(0xFFB8E8C8), // mint
  ];
  static const hairColors = [
    Color(0xFF1B1F1C),
    Color(0xFF4A2E1B),
    Color(0xFF8A5A2B),
    Color(0xFFE2B857),
    Color(0xFFC2432F),
    Color(0xFFCFCFCF),
    Color(0xFF3F6FD8),
    Color(0xFFE05CA8),
    Color(0xFF7A4FE0),
    Color(0xFF2FB58A),
    Color(0xFFFFB3D1), // pastel pink
    Color(0xFF8FE3C4), // mint
    Color(0xFFFF8A3D), // orange
    Color(0xFF22305E), // navy
  ];
  static const shirtColors = [
    Color(0xFFC7FF63),
    Color(0xFF4FD08C),
    Color(0xFF4FA8F7),
    Color(0xFFFF8A65),
    Color(0xFFB56CE0),
    Color(0xFFFFC94D),
    Color(0xFFF2F2EE),
    Color(0xFF8CA0AA),
    Color(0xFFE5484D),
    Color(0xFF263040),
    Color(0xFFFF7EB6),
    Color(0xFF14746F),
    Color(0xFFFFB3C7), // blush
    Color(0xFFA8E6CF), // mint
    Color(0xFFCDB4F6), // lavender
    Color(0xFF1B1F24), // black
  ];
  static const pantsColors = [
    Color(0xFF232B33),
    Color(0xFF34507F),
    Color(0xFF5A4630),
    Color(0xFF6B6F73),
    Color(0xFF1D5E4B),
    Color(0xFF7A2F3F),
    Color(0xFFD8D2C2),
    Color(0xFF3A3F8F),
    Color(0xFFF4C7D3),
    Color(0xFF8A93A6),
    Color(0xFFB5651D),
    Color(0xFF2E6F5E),
  ];
  static const hairStyleNames = [
    'Short',
    'Flat top',
    'Long',
    'Bald',
    'Bob',
    'Ponytail',
    'Bun',
    'Afro',
    'Mohawk',
    'Side sweep',
    'Pigtails',
    'Spiky',
    'Twin buns',
    'Braid',
    'Curly',
    'Pompadour',
  ];
  static const accessoryNames = [
    'None',
    'Cap',
    'Shades',
    'Headphones',
    'Crown',
    'Glasses',
    'Beanie',
    'Ribbon',
    'Cat ears',
    'Flower',
    'Headband',
    'Bunny ears',
    'Halo',
    'Horns',
    'Top hat',
    'Party hat',
    'Tiara',
    'Heart shades',
    'Moustache',
    'Scarf',
    'Backpack',
    'Wings',
    'Star clip',
  ];
  static const bodyNames = ['Boy', 'Girl', 'Neutral'];
  static const faceNames = [
    'Happy',
    'Grin',
    'Cool',
    'Wink',
    'Wow',
    'Sweet',
    'Sleepy',
    'Sparkle',
    'Kitty',
    'Hearts',
    'Grumpy',
  ];
  static const topNames = [
    'Tee',
    'Hoodie',
    'Jacket',
    'Stripes',
    'Tank',
    'Dress',
    'Overalls',
    'Crop',
    'Sweater',
    'Sailor',
    'Puffer',
  ];
  static const bottomNames = [
    'Jeans',
    'Shorts',
    'Skirt',
    'Joggers',
    'Cargo',
    'Leggings',
    'Tiered',
    'Bermuda',
  ];
  static const shoeNames = [
    'Sneakers',
    'Boots',
    'Slides',
    'Hi-tops',
    'Heels',
    'Clogs',
    'Skates',
  ];

  static int get skinCount => skinTones.length;
  static int get hairColorCount => hairColors.length;
  static int get shirtCount => shirtColors.length;
  static int get pantsCount => pantsColors.length;
  static int get hairStyleCount => hairStyleNames.length;
  static int get accessoryCount => accessoryNames.length;
  static int get bodyCount => bodyNames.length;
  static int get faceCount => faceNames.length;
  static int get topCount => topNames.length;
  static int get bottomCount => bottomNames.length;
  static int get shoeCount => shoeNames.length;

  Color get skinColor => skinTones[skin];
  Color get hairColorValue => hairColors[hairColor];
  Color get shirtColor => shirtColors[shirt];
  Color get pantsColor => pantsColors[pants];

  AvatarConfig copyWith({
    int? skin,
    int? hair,
    int? hairColor,
    int? shirt,
    int? pants,
    int? accessory,
    int? body,
    int? face,
    int? top,
    int? bottom,
    int? shoes,
  }) {
    return AvatarConfig(
      skin: skin ?? this.skin,
      hair: hair ?? this.hair,
      hairColor: hairColor ?? this.hairColor,
      shirt: shirt ?? this.shirt,
      pants: pants ?? this.pants,
      accessory: accessory ?? this.accessory,
      body: body ?? this.body,
      face: face ?? this.face,
      top: top ?? this.top,
      bottom: bottom ?? this.bottom,
      shoes: shoes ?? this.shoes,
    );
  }

  /// A random, valid character.
  factory AvatarConfig.random([math.Random? random]) {
    final r = random ?? math.Random();
    return AvatarConfig(
      skin: r.nextInt(skinCount),
      hair: r.nextInt(hairStyleCount),
      hairColor: r.nextInt(hairColorCount),
      shirt: r.nextInt(shirtCount),
      pants: r.nextInt(pantsCount),
      accessory: r.nextInt(accessoryCount),
      body: r.nextInt(bodyCount),
      face: r.nextInt(faceCount),
      top: r.nextInt(topCount),
      bottom: r.nextInt(bottomCount),
      shoes: r.nextInt(shoeCount),
    );
  }

  Map<String, int> toMap() => {
    'skin': skin,
    'hair': hair,
    'hairColor': hairColor,
    'shirt': shirt,
    'pants': pants,
    'accessory': accessory,
    'body': body,
    'face': face,
    'top': top,
    'bottom': bottom,
    'shoes': shoes,
  };

  /// Reads a stored map, clamping anything out of range so a bad document can
  /// never crash the painter.
  factory AvatarConfig.fromMap(Map<String, dynamic>? map) {
    if (map == null) return defaults;
    int pick(String key, int count) {
      final v = map[key];
      return v is int && v >= 0 && v < count ? v : 0;
    }

    return AvatarConfig(
      skin: pick('skin', skinCount),
      hair: pick('hair', hairStyleCount),
      hairColor: pick('hairColor', hairColorCount),
      shirt: pick('shirt', shirtCount),
      pants: pick('pants', pantsCount),
      accessory: pick('accessory', accessoryCount),
      body: pick('body', bodyCount),
      face: pick('face', faceCount),
      top: pick('top', topCount),
      bottom: pick('bottom', bottomCount),
      shoes: pick('shoes', shoeCount),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AvatarConfig &&
      other.skin == skin &&
      other.hair == hair &&
      other.hairColor == hairColor &&
      other.shirt == shirt &&
      other.pants == pants &&
      other.accessory == accessory &&
      other.body == body &&
      other.face == face &&
      other.top == top &&
      other.bottom == bottom &&
      other.shoes == shoes;

  @override
  int get hashCode => Object.hash(
    skin,
    hair,
    hairColor,
    shirt,
    pants,
    accessory,
    body,
    face,
    top,
    bottom,
    shoes,
  );
}
