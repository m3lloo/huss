// Contact sheets of every move and views of the home. Run with SHOTS=1.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/room/room_choreo.dart';

final _skip = Platform.environment['SHOTS'] == null;

const _a = AvatarConfig(
  top: 11,
  hair: 16,
  bottom: 8,
  shoes: 7,
  hairColor: 0,
  shirt: 16,
  extras: 1 << 23,
);
const _b = AvatarConfig(
  top: 8,
  hair: 2,
  bottom: 9,
  shoes: 8,
  shirt: 4,
  extras: 1 << 27,
  body: 1,
);

Future<void> _save(String name, ui.Picture p, double w, double h) async {
  final img = await p.toImage(w.round(), h.round());
  final d = await img.toByteData(format: ui.ImageByteFormat.png);
  File('${Platform.environment['SHOT_DIR']}/$name.png')
      .writeAsBytesSync(d!.buffer.asUint8List());
}

void main() {
  test('every move, five moments each', skip: _skip, () async {
    const cell = ui.Size(380, 270);
    const sofa = PlacedItem(id: 'sofa', x: 0.5, y: 0.2);
    final model = furnitureFor('sofa');
    Seat seat(double x) {
      final p = pointOn(sofa, model, x, .12);
      return Seat(p.x, p.z, .72, placeOf(sofa, model).angle);
    }

    for (final (part, moves) in [
      (1, Interaction.values.sublist(0, 7)),
      (2, Interaction.values.sublist(7)),
    ]) {
      final rec = ui.PictureRecorder();
      final canvas = ui.Canvas(rec);
      for (final (row, k) in moves.indexed) {
        for (var i = 0; i < 5; i++) {
          final t = k.seconds * const [.12, .36, .5, .64, .9][i];
          final p = posesFor(
            k,
            t,
            meFrom: const ui.Offset(-1.6, 1.2),
            partnerFrom: const ui.Offset(1.6, 1.4),
            meLeft: true,
            seats: k == Interaction.cuddle
                ? (me: seat(-.66), partner: seat(.66))
                : null,
          );
          canvas.save();
          canvas.translate(i * cell.width, row * cell.height);
          canvas.clipRect(ui.Offset.zero & cell);
          RoomPainter(
            camera: RoomCamera(
              yaw: .35,
              pitch: .28,
              dist: 6.4,
              target: V3(0, 1.2, k == Interaction.cuddle ? -1.6 : 1.2),
            ),
            items: k == Interaction.cuddle
                ? [SceneItem(sofa, model)]
                : const [],
            actors: [actorOf(p.me, _a), actorOf(p.partner, _b)],
            accent: const ui.Color(0xFFC7FF63),
            dark: false,
            particles: particlesFor(k, t),
          ).paint(canvas, cell);
          canvas.restore();
        }
      }
      await _save(
        'moves$part',
        rec.endRecording(),
        cell.width * 5,
        cell.height * moves.length,
      );
    }
  });

  test('the home from every side', skip: _skip, () async {
    const cell = ui.Size(960, 440);
    const placed = [
      PlacedItem(id: 'sofa', x: .3, y: .1),
      PlacedItem(id: 'rug', x: .5, y: .55),
      PlacedItem(id: 'lamp', x: .06, y: .08),
      PlacedItem(id: 'plant', x: .94, y: .06),
      PlacedItem(id: 'window', x: .72, y: 0),
      PlacedItem(id: 'books', x: .03, y: .5, r: 1),
      PlacedItem(id: 'tv', x: .75, y: .95, r: 2),
      PlacedItem(id: 'cat', x: .8, y: .7),
    ];
    final rec = ui.PictureRecorder();
    final canvas = ui.Canvas(rec);
    var i = 0;
    for (final (yaw, dark, some) in [
      (.5, false, true),
      (.5, true, true),
      (.0, false, true),
      (-.33, false, true),
      (2.4, false, true),
      (4.2, true, false),
    ]) {
      canvas.save();
      canvas.translate(i % 2 * cell.width, i ~/ 2 * cell.height);
      canvas.clipRect(ui.Offset.zero & cell);
      RoomPainter(
        camera: RoomCamera(yaw: yaw),
        items: [
          if (some)
            for (final p in placed) SceneItem(p, furnitureFor(p.id)),
        ],
        actors: const [
          Actor(config: _a, pos: V3(-.9, 0, 1), facing: .5),
          Actor(config: _b, pos: V3(1, 0, .8), facing: -.4, asleep: true),
        ],
        selectedId: i == 2 ? 'cat' : null,
        grid: i == 2,
        accent: const ui.Color(0xFFC7FF63),
        dark: dark,
        time: 3,
      ).paint(canvas, cell);
      canvas.restore();
      i++;
    }
    await _save('home', rec.endRecording(), cell.width * 2, cell.height * 3);
  });
}
