import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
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
    this.props = 0,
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

  /// What is worn for a photo only (see [PhotoProp]), as a bitmask. Never on a
  /// profile: it lives in the strips of the photobooth.
  final int props;

  bool has(PhotoProp p) => (props & (1 << p.index)) != 0;

  /// Dressed up for a photo in the props of [mask]. They take the place of
  /// what is worn there every day.
  AvatarConfig dressedUp(int mask) {
    var own = accessories;
    for (final p in PhotoProp.values) {
      if (mask & (1 << p.index) == 0) continue;
      for (final slot in p.place.instead) {
        own &= ~_bits(accessorySlots[slot]);
      }
    }
    return copyWith(accessories: own, props: mask);
  }

  /// Accessories that sit in the same place, so only one of each can be worn:
  /// the top of the head, the eyes, the lip, the neck and the back.
  static const accessorySlots = <List<int>>[
    [
      1,
      3,
      4,
      6,
      7,
      8,
      9,
      10,
      11,
      12,
      13,
      14,
      15,
      16,
      22,
      25,
      27,
      29,
      30,
      36,
      39,
      40,
    ],
    [2, 5, 17, 37],
    [18],
    [19, 23, 24, 28],
    [20, 21, 34],
    [26],
    [31],
    [32],
    [33, 38],
    [35],
  ];

  static const _allAccessoryBits = (1 << 41) - 2;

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
    Color(0xFFF1E6C9), // platinum
    Color(0xFFD9895B), // strawberry
    Color(0xFF6D1F2E), // burgundy
    Color(0xFFC9A6F0), // lilac
    Color(0xFF7FC8F8), // sky
    Color(0xFF6B5546), // ash brown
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
    Color(0xFFE8C45A), // gold
    Color(0xFFC9CED6), // silver
    Color(0xFFE7A98F), // rose gold
    Color(0xFF2DB3A6), // teal
    Color(0xFF1C2559), // midnight
    Color(0xFFA7D8F5), // sky
    Color(0xFFFF3E8E), // hot pink
    Color(0xFF2E5E3E), // forest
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
    Color(0xFF6C93C7), // light denim
    Color(0xFF111418), // black
    Color(0xFFF5F5F2), // white
    Color(0xFFD4B060), // gold
    Color(0xFFB9BFC8), // silver
    Color(0xFF5B2E5F), // plum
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
    'Bangs',
    'Wavy long',
    'Pixie',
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
    'Cowboy hat',
    'Bracelets',
    'Heart earrings',
    'Heart necklace',
    'Guitar',
    'Face gems',
    'Butterfly clip',
    'Cat-eye glasses',
    'Pearl necklace',
    'Beret',
    'Big bow',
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
    'Red lip',
    'Starry',
    'Bashful',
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
    'Cozy cardigan',
    'Sparkle bodysuit',
    'Era jacket',
    'Bracelet tee',
    'Fringe vest',
    'Sequin gown',
    'Flannel',
    'Polo',
    'Ruffle blouse',
    'Turtleneck',
    'Track jacket',
    'Heart sweater',
    'Kimono',
    'Happi coat',
    'Half heart, left',
    'Half heart, right',
    'Pajamas',
    'Player one',
    'Player two',
    'Bear onesie',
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
    'Glitter skirt',
    'Fringe shorts',
    'Flare jeans',
    'Tutu',
    'Wide-leg',
    'Biker shorts',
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
    'Cowboy boots',
    'Sparkle boots',
    'Platforms',
    'Mary janes',
    'Rain boots',
    'Bunny slippers',
    'Combat boots',
    'Ballet flats',
  ];

  /// Pieces inspired by pop-star tour looks, shown together on the Eras tab.
  static const eraTops = [18, 19, 20, 21, 22, 23];
  static const eraBottoms = [11, 12];
  static const eraShoes = [10, 11];
  static const eraExtras = [30, 31, 33, 34, 35, 36, 37];

  /// Whole outfits to try in one tap. They keep the body, skin, face and hair
  /// and change the clothes and extras.
  static final erasLooks = <EraLook>[
    EraLook('Sparkle gold', (c) => c._dressed(19, 20, 5, 15, 11, [31, 33])),
    EraLook('Cozy cardigan', (c) => c._dressed(18, 19, 0, 12, 13, [29, 38])),
    EraLook('Cowgirl', (c) => c._dressed(22, 16, 12, 12, 10, [30, 31])),
    EraLook('Autumn red', (c) => c._dressed(8, 8, 0, 13, 1, [19, 25])),
    EraLook('Ball gown', (c) => c._dressed(23, 4, 0, 0, 4, [16, 32])),
    EraLook(
      'Midnight glitter',
      (c) => c._dressed(20, 24, 11, 16, 11, [22, 35]),
    ),
    EraLook('Pastel pop', (c) => c._dressed(19, 12, 11, 8, 12, [17, 33, 31])),
    EraLook('Rock star', (c) => c._dressed(20, 15, 16, 13, 16, [34, 37])),
  ];

  /// Outfits for two. Each half keeps its wearer's body, skin, face and hair.
  static final matchLooks = <MatchLook>[
    MatchLook(
      'Half hearts',
      (c) => c._dressed(32, 10, 0, 12, 0, []),
      (c) => c._dressed(33, 2, 0, 12, 0, []),
    ),
    MatchLook(
      'Player one and two',
      (c) => c._dressed(35, 9, 3, 0, 3, [3]),
      (c) => c._dressed(36, 8, 3, 0, 3, [3]),
    ),
    MatchLook(
      'Hiromitsu evening',
      (c) => c._dressed(30, 24, 8, 13, 5, []),
      (c) => c._dressed(30, 18, 8, 13, 5, [9]),
    ),
    MatchLook(
      'Summer festival',
      (c) => c._dressed(31, 8, 1, 14, 2, [10]),
      (c) => c._dressed(31, 11, 1, 14, 2, [10]),
    ),
    MatchLook(
      'Sleepover',
      (c) => c._dressed(34, 25, 3, 12, 15, []),
      (c) => c._dressed(34, 12, 3, 8, 15, [7]),
    ),
    MatchLook(
      'Bear hug',
      (c) => c._dressed(37, 16, 3, 10, 15, []),
      (c) => c._dressed(37, 19, 3, 6, 15, []),
    ),
    MatchLook(
      'Sunday knits',
      (c) => c._dressed(29, 19, 8, 2, 1, [6]),
      (c) => c._dressed(29, 18, 8, 2, 1, [6]),
    ),
    MatchLook(
      'School days',
      (c) => c._dressed(13, 24, 8, 3, 7, [20]),
      (c) => c._dressed(13, 24, 9, 3, 13, [20]),
    ),
    MatchLook(
      'Varsity',
      (c) => c._dressed(17, 24, 0, 1, 3, [1]),
      (c) => c._dressed(17, 18, 0, 1, 3, [1]),
    ),
    MatchLook(
      'Rainy day',
      (c) => c._dressed(10, 5, 0, 1, 14, [6]),
      (c) => c._dressed(10, 23, 0, 1, 14, [6]),
    ),
    MatchLook(
      'Beach day',
      (c) => c._dressed(3, 2, 1, 14, 2, [2]),
      (c) => c._dressed(3, 10, 1, 14, 2, [17]),
    ),
    MatchLook(
      'Wild west',
      (c) => c._dressed(24, 8, 0, 1, 10, [30]),
      (c) => c._dressed(22, 16, 12, 12, 10, [30]),
    ),
    MatchLook(
      'Black tie',
      (c) => c._dressed(12, 15, 10, 13, 7, []),
      (c) => c._dressed(23, 15, 0, 13, 4, [38]),
    ),
    MatchLook('Just married', (c) => c.asGroom(), (c) => c.asBride()),
  ];

  /// Only the clothes, for telling whether two people match.
  List<int> get _outfit => [top, shirt, bottom, pants, shoes];

  /// The look [a] and [b] are both wearing, each their own half.
  static MatchLook? matchOf(AvatarConfig a, AvatarConfig b) {
    for (final m in matchLooks) {
      bool wears(AvatarConfig c, AvatarConfig Function(AvatarConfig) half) =>
          listEquals(c._outfit, half(c)._outfit);
      if ((wears(a, m.first) && wears(b, m.second)) ||
          (wears(a, m.second) && wears(b, m.first))) {
        return m;
      }
    }
    return null;
  }

  AvatarConfig _dressed(
    int top,
    int shirt,
    int bottom,
    int pants,
    int shoes,
    List<int> extras,
  ) => copyWith(
    top: top,
    shirt: shirt,
    bottom: bottom,
    pants: pants,
    shoes: shoes,
    accessories: extras.fold<int>(0, (m, i) => m | (1 << i)),
  );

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
    int? props,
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
      props: props ?? this.props,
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
    if (props != 0) 'props': props,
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
      props: pick('props', 1 << PhotoProp.values.length),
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
      other.shoes == shoes &&
      other.props == props;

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
    props,
  );
}

/// Where a photo prop goes. Only one fits in each place, and it hides what is
/// worn there every day: [instead] are the [AvatarConfig.accessorySlots].
enum PropPlace {
  head('Hats', [0]),
  eyes('Glasses', [1]),
  face('Faces', [2]),
  neck('Necks', [3, 8]),
  back('Backs', [4]),
  shoulder('Friends', []),
  above('Words', []);

  const PropPlace(this.label, this.instead);
  final String label;
  final List<int> instead;
}

/// Things to dress up in for a photo. A strip remembers them by their place in
/// this list, so new ones go at the end.
enum PhotoProp {
  cake('Birthday cake', PropPlace.head),
  pirate('Pirate hat', PropPlace.head),
  wizard('Wizard hat', PropPlace.head),
  viking('Viking helmet', PropPlace.head),
  chefHat('Chef hat', PropPlace.head),
  santa('Santa hat', PropPlace.head),
  sombrero('Sombrero', PropPlace.head),
  propeller('Propeller cap', PropPlace.head),
  unicorn('Unicorn horn', PropPlace.head),
  frog('Frog hat', PropPlace.head),
  shark('Shark hat', PropPlace.head),
  astronaut('Space helmet', PropPlace.head),
  duck('Rubber duck', PropPlace.head),
  antlers('Antlers', PropPlace.head),
  heartSprings('Bouncy hearts', PropPlace.head),
  starSprings('Bouncy stars', PropPlace.head),
  newYear('New Year crown', PropPlace.head),
  pixelShades('Pixel shades', PropPlace.eyes),
  starShades('Star shades', PropPlace.eyes),
  hugeGlasses('Huge glasses', PropPlace.eyes),
  goggles('Ski goggles', PropPlace.eyes),
  eyePatch('Eye patch', PropPlace.eyes),
  redBlue('3D glasses', PropPlace.eyes),
  clown('Clown nose', PropPlace.face),
  beard('Big beard', PropPlace.face),
  curlyMoustache('Curly moustache', PropPlace.face),
  whiskers('Whiskers', PropPlace.face),
  bubblegum('Bubblegum', PropPlace.face),
  kisses('Kisses', PropPlace.face),
  lei('Flower garland', PropPlace.neck),
  medal('Gold medal', PropPlace.neck),
  chain('Heart chain', PropPlace.neck),
  boa('Feather boa', PropPlace.neck),
  butterfly('Butterfly wings', PropPlace.back),
  cape('Hero cape', PropPlace.back),
  jetpack('Jetpack', PropPlace.back),
  balloons('Balloons', PropPlace.back),
  parrot('Parrot', PropPlace.shoulder),
  kitten('Kitten', PropPlace.shoulder),
  ghost('Little ghost', PropPlace.shoulder),
  love('LOVE', PropPlace.above),
  haha('HA HA', PropPlace.above),
  huss('HUSS', PropPlace.above),
  wow('WOW', PropPlace.above);

  const PhotoProp(this.label, this.place);
  final String label;
  final PropPlace place;

  /// [mask] with this put on, or taken off when it was on. What was in the same
  /// place makes room.
  int toggled(int mask) {
    if (mask & (1 << index) != 0) return mask & ~(1 << index);
    for (final p in values) {
      if (p.place == place) mask &= ~(1 << p.index);
    }
    return mask | (1 << index);
  }
}

/// Two outfits that belong together.
class MatchLook {
  const MatchLook(this.name, this.first, this.second);

  final String name;
  final AvatarConfig Function(AvatarConfig base) first, second;

  AvatarConfig half(int i, AvatarConfig base) =>
      i == 0 ? first(base) : second(base);
}

/// A ready-made outfit on the Eras tab.
class EraLook {
  const EraLook(this.name, this.apply);

  final String name;
  final AvatarConfig Function(AvatarConfig base) apply;
}
