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
    final placed = <PlacedItem>[];
    for (final i in roomItems) {
      final spot = suggestSpot(placed, furnitureFor(i.id));
      placed.add(PlacedItem(id: i.id, x: spot.x, y: spot.y));
    }
    final items = [for (final p in placed) SceneItem(p, furnitureFor(p.id))];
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
