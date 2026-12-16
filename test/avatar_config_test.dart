import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/avatar_config.dart';

void main() {
  multiAccessoryTests();
  _extra();
  _newOptions();
  test('round-trips through a map', () {
    const c = AvatarConfig(
      skin: 3,
      hair: 2,
      hairColor: 4,
      shirt: 5,
      pants: 1,
      accessory: 3,
    );
    expect(AvatarConfig.fromMap(c.toMap()), c);
  });

  test('out-of-range or wrongly typed values fall back to defaults', () {
    final c = AvatarConfig.fromMap({
      'skin': 99,
      'hair': -1,
      'hairColor': 'x',
      'shirt': 2.5,
      'pants': null,
    });
    expect(c, AvatarConfig.defaults);
    expect(AvatarConfig.fromMap(null), AvatarConfig.defaults);
  });

  test('random characters are always valid', () {
    final r = Random(7);
    for (var i = 0; i < 200; i++) {
      final c = AvatarConfig.random(r);
      expect(c.skin, inInclusiveRange(0, AvatarConfig.skinCount - 1));
      expect(c.hair, inInclusiveRange(0, AvatarConfig.hairStyleCount - 1));
      expect(c.shirt, inInclusiveRange(0, AvatarConfig.shirtCount - 1));
      expect(c.accessory, inInclusiveRange(0, AvatarConfig.accessoryCount - 1));
      // Colours resolve without throwing.
      c.skinColor;
      c.hairColorValue;
      c.shirtColor;
      c.pantsColor;
    }
  });

  test('copyWith changes only what it is told to', () {
    const a = AvatarConfig(skin: 1, shirt: 2);
    final b = a.copyWith(hair: 3);
    expect(b.skin, 1);
    expect(b.shirt, 2);
    expect(b.hair, 3);
  });
}

void _extra() {
  test('old profiles without the newer fields still load, with defaults', () {
    final c = AvatarConfig.fromMap({
      'skin': 2,
      'hair': 1,
      'hairColor': 0,
      'shirt': 3,
      'pants': 1,
      'accessory': 0,
    });
    expect(c.body, 0);
    expect(c.top, 0);
    expect(c.shoes, 0);
    expect(c.skin, 2);
  });

  test('body, face, outfit and shoes round-trip and out-of-range values are clamped', () {
    const c = AvatarConfig(
      body: 1,
      face: 5,
      top: 5,
      bottom: 3,
      shoes: 3,
      hair: 9,
      accessory: 7,
    );
    expect(AvatarConfig.fromMap(c.toMap()), c);
    final bad = AvatarConfig.fromMap({
      'body': 9,
      'face': -1,
      'top': 'x',
      'bottom': 99,
      'shoes': 99,
    });
    expect(bad.body, 0);
    expect(bad.face, 0);
    expect(bad.top, 0);
    expect(bad.bottom, 0);
    expect(bad.shoes, 0);
  });
}

void _newOptions() {
  test('every option, including the newest, round-trips', () {
    final c = AvatarConfig(
      skin: AvatarConfig.skinCount - 1,
      hair: AvatarConfig.hairStyleCount - 1,
      hairColor: AvatarConfig.hairColorCount - 1,
      shirt: AvatarConfig.shirtCount - 1,
      pants: AvatarConfig.pantsCount - 1,
      accessory: AvatarConfig.accessoryCount - 1,
      body: AvatarConfig.bodyCount - 1,
      face: AvatarConfig.faceCount - 1,
      top: AvatarConfig.topCount - 1,
      bottom: AvatarConfig.bottomCount - 1,
      shoes: AvatarConfig.shoeCount - 1,
    );
    expect(AvatarConfig.fromMap(c.toMap()), c);
  });
}

void multiAccessoryTests() {
  group('several accessories at once', () {
    test('one per slot, several slots, and it survives a round trip', () {
      var c = AvatarConfig.defaults;
      c = c.withAccessoryToggled(1); // cap
      c = c.withAccessoryToggled(5); // glasses
      c = c.withAccessoryToggled(19); // scarf
      c = c.withAccessoryToggled(20); // backpack
      expect([
        c.wears(1),
        c.wears(5),
        c.wears(19),
        c.wears(20),
      ], everyElement(isTrue));
      c = c.withAccessoryToggled(14); // top hat replaces the cap
      expect(c.wears(14), isTrue);
      expect(c.wears(1), isFalse);
      c = c.withAccessoryToggled(21); // wings replace the backpack
      expect(c.wears(20), isFalse);
      expect(c.wears(5), isTrue, reason: 'glasses are another slot');
      expect(AvatarConfig.fromMap(c.toMap()), c);
      expect(
        c.withAccessoryToggled(14).wears(14),
        isFalse,
        reason: 'toggles off',
      );
      expect(c.withAccessoryToggled(0).accessories, 0);
    });

    test('an old single accessory still loads', () {
      final c = AvatarConfig.fromMap({'accessory': 3});
      expect(c.wears(3), isTrue);
      expect(const AvatarConfig(accessory: 5).wears(5), isTrue);
    });
  });

  group('wedding looks', () {
    test('groom and bride survive the stored form and stay in range', () {
      for (final c in [
        AvatarConfig.random().asGroom(),
        AvatarConfig.random().asBride(),
      ]) {
        expect(c.isWeddingLook, isTrue);
        expect(AvatarConfig.fromMap(c.toMap()), c);
      }
    });

    test('the veil and a bow tie replace what shared their place', () {
      final bride = const AvatarConfig(accessory: 4).asBride();
      expect(bride.wears(27), isTrue);
      expect(bride.wears(4), isFalse);
      final groom = const AvatarConfig(accessory: 19).asGroom();
      expect(groom.wears(28), isTrue);
      expect(groom.wears(19), isFalse);
    });
  });
}
