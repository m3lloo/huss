// Turntables and outfit sheets for design review. Run with SHOTS=1.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/widgets/blocky_character.dart';
import 'package:huss/domain/models/avatar_config.dart';

final _skip = Platform.environment['SHOTS'] == null;

Future<void> _sheet(
  String name,
  int cols,
  ui.Size cell,
  List<BlockyCharacterPainter> all,
) async {
  const k =
      3.0; // Drawn large and scaled down, as the phone's GPU smooths edges.
  final rec = ui.PictureRecorder();
  final canvas = ui.Canvas(rec)..scale(k);
  final rows = (all.length / cols).ceil();
  canvas.drawPaint(ui.Paint()..color = const ui.Color(0xFF8FA6B5));
  for (var i = 0; i < all.length; i++) {
    canvas.save();
    canvas.translate(i % cols * cell.width, i ~/ cols * cell.height);
    all[i].paint(canvas, cell);
    canvas.restore();
  }
  final w = cell.width * cols, h = cell.height * rows;
  final big = await rec.endRecording().toImage(
    (w * k).round(),
    (h * k).round(),
  );
  final rec2 = ui.PictureRecorder();
  ui.Canvas(rec2).drawImageRect(
    big,
    ui.Rect.fromLTWH(0, 0, w * k, h * k),
    ui.Rect.fromLTWH(0, 0, w, h),
    ui.Paint()..filterQuality = ui.FilterQuality.medium,
  );
  final img = await rec2.endRecording().toImage(w.round(), h.round());
  final d = await img.toByteData(format: ui.ImageByteFormat.png);
  File('${Platform.environment['SHOT_DIR']}/$name.png')
      .writeAsBytesSync(d!.buffer.asUint8List());
}

void main() {
  test('sheets', skip: _skip, () async {
    const base = AvatarConfig(skin: 2, hairColor: 2, shirt: 2, pants: 1);
    const hats = [1, 6, 14, 15, 25, 30, 39, 3, 10, 27, 29];
    await _sheet('hats', 22, const ui.Size(84, 92), [
      for (final hat in hats)
        for (var h = 0; h < AvatarConfig.hairStyleCount; h++)
          BlockyCharacterPainter(
            config: base.copyWith(hair: h, accessories: 1 << hat),
            crop: true,
            still: true,
          ),
    ]);
    await _sheet('extras', 14, const ui.Size(130, 190), [
      for (var a = 0; a < AvatarConfig.accessoryCount; a++)
        BlockyCharacterPainter(
          config: base.copyWith(
            hair: a.isEven ? 0 : 2,
            accessories: a == 0 ? 0 : 1 << a,
          ),
          still: true,
        ),
    ]);
    await _sheet('clothes', 15, const ui.Size(120, 180), [
      for (var t = 0; t < AvatarConfig.topCount; t++)
        BlockyCharacterPainter(
          config: base.copyWith(
            top: t,
            body: t.isEven ? 1 : 0,
            shirt: 4,
            hair: t % 22,
          ),
          still: true,
        ),
      for (var b = 0; b < AvatarConfig.bottomCount; b++)
        BlockyCharacterPainter(
          config: base.copyWith(bottom: b, body: b.isEven ? 1 : 0, shoes: b),
          still: true,
        ),
      for (var f = 0; f < 13; f++)
        BlockyCharacterPainter(
          config: base.copyWith(face: f + 1),
          crop: true,
          still: true,
        ),
    ]);
    final walk = [
      const AvatarConfig(
        skin: 1,
        hair: 5,
        hairColor: 3,
        top: 5,
        shirt: 10,
        body: 1,
        face: 5,
        accessory: 7,
      ),
      const AvatarConfig(
        top: 11,
        hair: 16,
        bottom: 8,
        shoes: 7,
        shirt: 16,
        extras: 1 << 23,
      ),
    ];
    await _sheet('poses', 9, const ui.Size(170, 240), [
      for (final c in walk)
        for (final (s, r, sit, knee, arms, foot) in [
          (0.9, 0.0, 0.0, 0.0, 0.0, 0.0),
          (-0.9, 0.0, 0.0, 0.0, 0.0, 0.0),
          (0.0, 1.0, 0.0, 0.0, 0.0, 0.0),
          (0.0, 0.2, 1.0, 1.0, 0.0, 0.0),
          (0.0, 0.0, 1.0, 0.0, 0.0, 0.0),
          (0.0, 0.0, 0.0, 0.0, 1.0, 0.0),
          (0.0, 0.0, 0.0, 0.0, 0.5, 0.0),
          (0.0, 0.3, 0.0, 0.0, 0.0, 1.0),
          (0.0, 0.0, 0.0, 0.0, 0.0, 0.0),
        ])
          BlockyCharacterPainter(
            config: c,
            swing: s,
            armsForward: r,
            sit: sit,
            knee: knee,
            arms: arms,
            footPop: foot,
            yaw: -0.8,
            still: true,
          ),
      for (var i = 0; i < 9; i++)
        BlockyCharacterPainter(config: walk[0], yaw: i * .7),
    ]);
  });
}
