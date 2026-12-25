import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/world/level.dart';
import 'package:huss/features/together/world/places.dart';
import 'package:huss/features/together/world/world_painter.dart';

/// A room drawn thing by thing has to look the same as when all its faces are
/// sorted against each other.
const _size = ui.Size(450, 205);

Future<ByteData> _picture(
  WorldScene scene,
  Offset p,
  double yaw,
  List<Body> bodies, [
  String? name,
]) async {
  final rec = ui.PictureRecorder();
  WorldPainter(
    scene: scene,
    camera: RoomCamera(
      yaw: yaw,
      pitch: scene.level.pitch,
      dist: scene.level.distance,
      target: V3(p.dx, 1.3, p.dy),
    ),
    focus: p,
    actors: [
      Actor(config: AvatarConfig.defaults, pos: V3(p.dx, 0, p.dy), facing: .4),
      Actor(
        config: const AvatarConfig(skin: 1, hair: 5, body: 1),
        pos: V3(p.dx + .8, 0, p.dy + .2),
        facing: -1,
      ),
    ],
    bodies: bodies,
    accent: const Color(0xFFFF8FC8),
    dark: false,
  ).paint(ui.Canvas(rec), _size);
  final img = await rec.endRecording().toImage(450, 205);
  if (name != null && Platform.environment['SHOT_DIR'] != null) {
    final d = await img.toByteData(format: ui.ImageByteFormat.png);
    File('${Platform.environment['SHOT_DIR']}/$name.png')
        .writeAsBytesSync(d!.buffer.asUint8List());
  }
  return (await img.toByteData())!;
}

void main() {
  final farther = Area.farther;
  final simply = WorldPainter.simply;
  setUp(() {
    Area.farther = const [];
    WorldPainter.simply = double.infinity;
  });
  tearDown(() {
    Area.farther = farther;
    WorldPainter.simply = simply;
  });

  for (final level in places) {
    testWidgets('${level.id} looks the same drawn thing by thing', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final one = WorldScene(level), all = WorldScene(level);
        for (final a in all.areas) {
          a.takeTogether();
        }
        final spots = [
          for (final a in one.areas)
            if (a.room.ground != Ground.water) a.rect.center,
        ];
        var worst = 0.0, where = '';
        for (final (i, c) in spots.indexed) {
          final p = one.walk.nearest(c, from: level.start);
          final yaw = const [.0, .7, 2.4, -1.5, 3.9][i % 5];
          final bodies =
              level.motion?.call().at(7.0 + i * 5, .016, [p]) ?? const <Body>[];
          final cam = RoomCamera(
            yaw: yaw,
            pitch: level.pitch,
            dist: level.distance,
            target: V3(p.dx, 1.3, p.dy),
          );
          for (final s in [one, all]) {
            for (final l in s.lines) {
              l.aim(cam.eye, p, 1);
            }
            s.clearView(cam.eye, p, 1);
          }
          final a = await _picture(one, p, yaw, bodies);
          final b = await _picture(all, p, yaw, bodies);
          var off = 0;
          for (var k = 0; k < a.lengthInBytes; k += 4) {
            var d = 0;
            for (var j = 0; j < 3; j++) {
              d = math.max(d, (a.getUint8(k + j) - b.getUint8(k + j)).abs());
            }
            if (d > 40) off++;
          }
          final part = off / (a.lengthInBytes / 4);
          if (part > worst) {
            worst = part;
            where = '${one.areaAt(p).room.id} at $yaw';
          }
          if (part > .008) {
            await _picture(one, p, yaw, bodies, 'order_${level.id}_${i}_one');
            await _picture(all, p, yaw, bodies, 'order_${level.id}_${i}_all');
          }
        }
        debugPrint(
          '${level.id}: at most ${(worst * 100).toStringAsFixed(2)}% differs'
          ' ($where)',
        );
        expect(worst, lessThan(.008), reason: '${level.id}: $where');
      });
    });
  }
}
