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
    int accessory = 0,
    int extras = 0,
    this.body = 0,
    this.face = 0,
    this.top = 0,
    this.bottom = 0,
    this.shoes = 0,
  }) : accessories = extras | (accessory > 0 ? 1 << accessory : 0);

  final int skin;
  final int hair;
  final int hairColor;

  /// Colour of the top.
  final int shirt;

  /// Colour of the bottom.
  final int pants;

  /// Every accessory being worn, as a bitmask: bit `i` is accessory `i`.
  /// Several can be worn at once, one per slot (see [accessorySlots]).
  final int accessories;

  /// The first accessory worn, or 0. Older versions of the app only know this.
  int get accessory {
    for (var i = 1; i < accessoryNames.length; i++) {
      if (wears(i)) return i;
    }
    return 0;
  }

  bool wears(int accessory) => (accessories & (1 << accessory)) != 0;

  /// Accessories that sit in the same place, so only one of each can be worn:
  /// the top of the head, the eyes, the lip, the neck and the back.
  static const accessorySlots = <List<int>>[
    [1, 3, 4, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 22, 25, 27, 29],
    [2, 5, 17],
    [18],
    [19, 23, 24, 28],
    [20, 21],
    [26],
  ];

  static const _allAccessoryBits = (1 << 30) - 2;

  /// Puts [accessory] on, or takes it off if it is already on. Taking one on
  /// takes off whatever else was in its slot. 0 takes everything off.
  AvatarConfig withAccessoryToggled(int accessory) {
    if (accessory <= 0) return copyWith(accessories: 0);
    var mask = accessories;
    if (wears(accessory)) {
      mask &= ~(1 << accessory);
    } else {
      for (final slot in accessorySlots) {
        if (slot.contains(accessory)) {
          for (final other in slot) {
            mask &= ~(1 << other);
          }
        }
      }
      mask |= 1 << accessory;
    }
    return copyWith(accessories: mask);
  }

  /// 0 masculine, 1 feminine, 2 neutral. Changes the build, not the options.
  final int body;
  final int face;

  /// Style of the top: tee, hoodie, jacket, striped, tank, dress.
  final int top;

  /// Style of the bottom: jeans, shorts, skirt, joggers.
  final int bottom;
  final int shoes;

  static const defaults = AvatarConfig();

  /// Whether this is one of the two wedding looks (gown or tuxedo).
  bool get isWeddingLook => top == 15 || top == 16;

  /// A ready-made groom: tuxedo, trousers, dress shoes, bow tie.
  AvatarConfig asGroom() => copyWith(
    body: body == 1 ? 0 : body,
    top: 15,
    shirt: 15,
    bottom: 10,
    pants: 0,
    shoes: 7,
    accessories: (accessories & ~_neckBits & ~_headBits) | (1 << 28),
  );

  /// A ready-made bride: gown, bridal heels, veil.
  AvatarConfig asBride() => copyWith(
    body: body == 0 ? 1 : body,
    top: 16,
    shirt: 6,
    bottom: 0,
    shoes: 9,
    accessories: (accessories & ~_neckBits & ~_headBits) | (1 << 27),
  );

  static int _bits(List<int> ids) => ids.fold(0, (m, i) => m | (1 << i));
  static final _neckBits = _bits(const [19, 23, 24, 28]);
  static final _headBits = _bits(accessorySlots.first);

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
    Color(0xFFC9A66B), // camel
    Color(0xFF3B3F45), // charcoal
    Color(0xFF7A1F2B), // burgundy
    Color(0xFFEADFC8), // cream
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
    'Swept back',
    'Side part',
    'Topknot',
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
    'Muffler',
    'Plaid muffler',
    'Fedora',
    'Sword in chest',
    'Wedding veil',
    'Bow tie',
    'Flower crown',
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
    'Overcoat',
    'Suit jacket',
    'Blazer',
    'Armour',
    'Groom tuxedo',
    'Wedding gown',
    'Varsity jacket',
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
    'Slacks',
    'Pleated skirt',
    'Tuxedo trousers',
  ];
  static const shoeNames = [
    'Sneakers',
    'Boots',
    'Slides',
    'Hi-tops',
    'Heels',
    'Clogs',
    'Skates',
    'Dress shoes',
    'Riding boots',
    'Bridal heels',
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
    int? accessories,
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
      extras: accessories ?? this.accessories,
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
      extras: () {
        var mask = 0;
        for (final slot in accessorySlots) {
          if (r.nextInt(3) == 0) mask |= 1 << slot[r.nextInt(slot.length)];
        }
        return mask;
      }(),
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
    'extras': accessories,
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
      extras: () {
        final v = map['extras'];
        return v is int && v >= 0 && v <= _allAccessoryBits
            ? v & _allAccessoryBits
            : 0;
      }(),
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
      other.accessories == accessories &&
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
    accessories,
    body,
    face,
    top,
    bottom,
    shoes,
  );
}
