import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/widgets/blocky_character.dart';
import 'package:huss/domain/models/avatar_config.dart';

void _paint(AvatarConfig c, {double yaw = -0.4, bool crop = false}) {
  final rec = ui.PictureRecorder();
  BlockyCharacterPainter(
    config: c,
    yaw: yaw,
    crop: crop,
    wide: crop,
  ).paint(Canvas(rec), const Size(120, 170));
  rec.endRecording().dispose();
}

void main() {
  _erasPaint();
  test('every hair style works with every accessory, from every side', () {
    for (var h = 0; h < AvatarConfig.hairStyleCount; h++) {
      for (var a = 0; a < AvatarConfig.accessoryCount; a++) {
        for (final yaw in [-0.4, 1.6, 3.2]) {
          _paint(
            AvatarConfig(hair: h, accessory: a),
            yaw: yaw,
          );
        }
      }
    }
  });

  test('every top, bottom, shoe, face and body style draws', () {
    for (var body = 0; body < AvatarConfig.bodyCount; body++) {
      for (var t = 0; t < AvatarConfig.topCount; t++) {
        for (var b = 0; b < AvatarConfig.bottomCount; b++) {
          _paint(AvatarConfig(body: body, top: t, bottom: b));
        }
      }
      for (var s = 0; s < AvatarConfig.shoeCount; s++) {
        _paint(AvatarConfig(body: body, shoes: s), yaw: 2.0);
      }
      for (var f = 0; f < AvatarConfig.faceCount; f++) {
        _paint(AvatarConfig(body: body, face: f), crop: true);
      }
    }
  });

  test('a scarf, backpack or wings sit with any top', () {
    for (var t = 0; t < AvatarConfig.topCount; t++) {
      for (final a in [19, 20, 21]) {
        _paint(AvatarConfig(top: t, accessory: a, hair: 2));
      }
    }
  });
}

void _erasPaint() {
  test('every Eras look draws from every side, on every body', () {
    for (var body = 0; body < AvatarConfig.bodyCount; body++) {
      for (final look in AvatarConfig.erasLooks) {
        for (final yaw in [-0.4, 1.6, 3.2, 4.7]) {
          _paint(look.apply(AvatarConfig(body: body, hair: 19)), yaw: yaw);
        }
      }
    }
  });

  test('bracelets, necklaces and the guitar sit with any top', () {
    for (var t = 0; t < AvatarConfig.topCount; t++) {
      for (final a in [31, 33, 34, 38]) {
        _paint(AvatarConfig(top: t, accessory: a, hair: 20));
      }
    }
  });
}
