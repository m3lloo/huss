// Contact sheets of every move. Run with SHOTS=1.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/avatar_config.dart';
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
    Seat seat(double x) => Seat(x, .2, .72, 0);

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
          StagePainter(
            camera: RoomCamera(
              yaw: .35,
              pitch: .28,
              dist: 6.4,
              target: V3(0, 1.2, k == Interaction.cuddle ? .2 : 1.2),
            ),
            actors: [actorOf(p.me, _a), actorOf(p.partner, _b)],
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
}
