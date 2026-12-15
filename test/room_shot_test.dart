import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/room_catalog.dart';

final _skip = Platform.environment['SHOTS'] == null;

void main() {
  testWidgets('room shots', (tester) async {
    final out = Platform.environment['SHOT_DIR']!;
    tester.view.physicalSize = const ui.Size(1600, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final items = [
      for (var i = 0; i < roomItems.length; i++)
        SceneItem(
          PlacedItem(
            id: roomItems[i].id,
            x: [
              0.5,
              0.12,
              0.85,
              0.5,
              0.3,
              0.1,
              0.2,
              0.5,
              0.6,
              0.86,
              0.9,
              0.7,
              0.2,
              0.7,
              0.9,
              0.12,
            ][i % 16],
            y: [
              0.55,
              0.3,
              0.12,
              0.5,
              0.12,
              0.55,
              0.8,
              0.12,
              0.88,
              0.45,
              0.2,
              0.12,
              0.35,
              0.85,
              0.85,
              0.9,
            ][i % 16],
          ),
          furnitureFor(roomItems[i].id),
        ),
    ];
    for (final yaw in [0.55, -0.7, 2.3]) {
      final key = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            key: key,
            child: CustomPaint(
              size: const ui.Size(1600, 720),
              painter: RoomPainter(
                camera: RoomCamera(yaw: yaw),
                items: items,
                actors: const [
                  Actor(
                    config: AvatarConfig.defaults,
                    pos: V3(-1.2, 0, 1),
                    facing: 1.57,
                  ),
                  Actor(
                    config: AvatarConfig.defaults,
                    pos: V3(1.2, 0, 1),
                    facing: -1.57,
                    arms: .4,
                  ),
                ],
                accent: const Color(0xFFFF8FC8),
                dark: true,
                particles: const [Particle('heart', V3(0, 2.5, 1), .3)],
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await b.toImage();
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$out/room_$yaw.png').writeAsBytesSync(data!.buffer.asUint8List());
      });
    }
  }, skip: _skip);
}
