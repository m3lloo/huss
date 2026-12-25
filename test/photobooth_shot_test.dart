// Every photo pose and a whole strip, as pictures. Run with
// SHOTS=1 SHOT_DIR=... flutter test test/photobooth_shot_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/world_life.dart';
import 'package:huss/features/together/world/photo_poses.dart';
import 'package:huss/features/together/world/photobooth.dart';
import 'package:huss/features/together/world/strip_designs.dart';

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
          ..translate((i % 6) * 400.0, (i ~/ 6) * 300.0);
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
      final img = await rec.endRecording().toImage(
        2400,
        ((photoPoses.length + 5) ~/ 6) * 300,
      );
      final d = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$out/poses.png').writeAsBytesSync(d!.buffer.asUint8List());
      // Every paper, each with another curtain.
      final sheet = ui.PictureRecorder();
      final all = ui.Canvas(sheet), size = stripSize(4);
      for (final (i, p) in stripPapers.indexed) {
        all
          ..save()
          ..translate((i % 7) * 260.0, (i ~/ 7) * 780.0)
          ..scale(250 / size.width);
        paintStrip(
          all,
          StripCard(
            at: DateTime(2026, 12, 23, 12).millisecondsSinceEpoch,
            poses: [
              for (var k = 0; k < 4; k++)
                photoPoses[(i * 4 + k) % photoPoses.length].name,
            ],
            curtain: backdrops[(i + 5) % backdrops.length].name,
            paper: p.name,
            a: _a,
            b: _b,
            names: 'Mello & Bobby',
          ),
        );
        all.restore();
      }
      final strips = await sheet.endRecording().toImage(1820, 1560);
      final e = await strips.toByteData(format: ui.ImageByteFormat.png);
      File('$out/strips.png').writeAsBytesSync(e!.buffer.asUint8List());
      // Everything to dress up in, on two people.
      final props = ui.PictureRecorder();
      final on = ui.Canvas(props);
      const things = PhotoProp.values;
      for (final (i, p) in things.indexed) {
        final other = things[(i * 7 + 5) % things.length];
        on
          ..save()
          ..translate((i % 8) * 280.0, (i ~/ 8) * 210.0);
        paintPhoto(
          on,
          const ui.Size(277, 207),
          i.isEven ? poseNamed('Ready') : photoPoses[i % photoPoses.length],
          backdrops[i % backdrops.length],
          _a.dressedUp(1 << p.index),
          _b.dressedUp(1 << other.index),
        );
        on.restore();
      }
      final worn = await props.endRecording().toImage(2240, 1260);
      final f = await worn.toByteData(format: ui.ImageByteFormat.png);
      File('$out/props.png').writeAsBytesSync(f!.buffer.asUint8List());
    });
  }, skip: Platform.environment['SHOTS'] == null);
}
