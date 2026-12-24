// Every photo pose and a whole strip, as pictures. Run with
// SHOTS=1 SHOT_DIR=... flutter test test/photobooth_shot_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/features/together/world/photobooth.dart';

const _a = AvatarConfig(skin: 2, hairColor: 1, shirt: 2, accessory: 3);
const _b = AvatarConfig(skin: 1, hair: 5, hairColor: 6, shirt: 10, body: 1);

void main() {
  testWidgets('every pose', (tester) async {
    final out = Platform.environment['SHOT_DIR']!;
    await tester.runAsync(() async {
      final rec = ui.PictureRecorder();
      final c = ui.Canvas(rec);
      for (final (i, p) in photoPoses.indexed) {
        c
          ..save()
          ..translate((i % 4) * 400.0, (i ~/ 4) * 300.0);
        paintPhoto(
          c,
          const ui.Size(396, 296),
          p,
          backdrops[i % backdrops.length],
          _a,
          _b,
        );
        c.restore();
      }
      final img = await rec.endRecording().toImage(1600, 900);
      final d = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$out/poses.png').writeAsBytesSync(d!.buffer.asUint8List());
      File('$out/strip.png').writeAsBytesSync(
        await stripPng(
          poses: photoPoses.take(4).toList(),
          back: backdrops.first,
          a: _a,
          b: _b,
          names: 'Mello & Bobby',
          day: '23 December 2026',
        ),
      );
    });
  }, skip: Platform.environment['SHOTS'] == null);
}
