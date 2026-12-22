import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/room_catalog.dart';

void main() {
  test('no block of any piece is buried inside another', () {
    final buried = <String>[];
    for (final item in roomItems) {
      final boxes = furnitureFor(item.id).boxes;
      for (final (i, a) in boxes.indexed) {
        for (final (j, b) in boxes.indexed) {
          if (i == j) continue;
          if (a.x0 >= b.x0 &&
              a.x1 <= b.x1 &&
              a.y0 >= b.y0 &&
              a.y1 <= b.y1 &&
              a.z0 >= b.z0 &&
              a.z1 <= b.z1) {
            buried.add('${item.id}: block $i is inside block $j');
          }
        }
      }
    }
    expect(buried, isEmpty);
  });

  test(
    'furniture sheet',
    skip: Platform.environment['SHOTS'] == null,
    () async {
      const cell = ui.Size(230, 200);
      final rec = ui.PictureRecorder();
      final canvas = ui.Canvas(rec);
      for (final (i, item) in roomItems.indexed) {
        final m = furnitureFor(item.id);
        canvas.save();
        canvas.translate(i % 8 * cell.width, i ~/ 8 * cell.height);
        canvas.clipRect(ui.Offset.zero & cell);
        RoomPainter(
          camera: RoomCamera(
            dist: 3.2 + (m.wall ? 3 : m.radius * 2.2),
            pitch: .35,
            target: V3(0, m.height / 2, m.wall ? -4 : 0),
          ),
          items: [
            SceneItem(PlacedItem(id: item.id, x: .5, y: m.wall ? 0 : .5), m),
          ],
          actors: const [],
          accent: const ui.Color(0xFFC7FF63),
          dark: i.isOdd,
        ).paint(canvas, cell);
        canvas.restore();
      }
      final rows = (roomItems.length / 8).ceil();
      final img = await rec.endRecording().toImage(1840, 200 * rows);
      final d = await img.toByteData(format: ui.ImageByteFormat.png);
      File('${Platform.environment['SHOT_DIR']}/furniture.png')
          .writeAsBytesSync(d!.buffer.asUint8List());
    },
  );
}
