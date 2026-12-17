import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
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
  extras: (1 << 23) | (1 << 26),
);
const _b = AvatarConfig(
  top: 8,
  hair: 2,
  bottom: 9,
  shoes: 8,
  shirt: 4,
  extras: (1 << 24) | (1 << 25),
  body: 1,
);

void main() {
  testWidgets('pose shots', (tester) async {
    final out = Platform.environment['SHOT_DIR']!;
    tester.view.physicalSize = const ui.Size(1000, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const sofa = PlacedItem(id: 'sofa', x: 0.5, y: 0.2);
    final items = [SceneItem(sofa, furnitureFor('sofa'))];
    final shots = <(String, Interaction, double, bool)>[
      ('walk', Interaction.wave, 0.2, false),
      ('hug', Interaction.hug, 3.6, false),
      ('kiss', Interaction.kiss, 3.6, false),
      ('cuddle', Interaction.cuddle, 4.6, true),
      ('dance', Interaction.dance, 3.6, false),
      ('jump', Interaction.jump, 1.2, false),
      ('cheer', Interaction.cheer, 1.0, false),
      ('blowKiss', Interaction.blowKiss, 1.4, false),
      ('headPat', Interaction.headPat, 3.2, false),
      ('spinRound', Interaction.spinRound, 4.0, false),
      ('bow', Interaction.bow, 1.8, false),
    ];
    for (final (name, k, t, seat) in shots) {
      final model = furnitureFor('sofa');
      final spots = seat
          ? (
              me: Seat(
                pointOn(sofa, model, -.5, .12).x,
                pointOn(sofa, model, -.5, .12).z,
                .72,
                placeOf(sofa, model).angle,
              ),
              partner: Seat(
                pointOn(sofa, model, .5, .12).x,
                pointOn(sofa, model, .5, .12).z,
                .72,
                placeOf(sofa, model).angle,
              ),
            )
          : null;
      final p = posesFor(
        k,
        t,
        meFrom: const Offset(-1.6, 1.2),
        partnerFrom: const Offset(1.6, 1.4),
        meLeft: true,
        seats: spots,
      );
      Actor act(Pose q, AvatarConfig c) => Actor(
        config: c,
        pos: V3(q.x, q.y, q.z),
        facing: q.facing,
        arms: q.arms,
        jump: q.jump,
        tilt: q.tilt,
        mouth: q.mouth,
        swing: q.swing,
        reach: q.reach,
        sit: q.sit,
        foot: q.foot,
      );
      final key = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            key: key,
            child: CustomPaint(
              size: const ui.Size(1000, 560),
              painter: RoomPainter(
                camera: RoomCamera(yaw: 0.2, pitch: 0.5, dist: 11),
                items: items,
                actors: [act(p.me, _a), act(p.partner, _b)],
                accent: const Color(0xFFFF8FC8),
                dark: false,
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await boundary.toImage();
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$out/pose_$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  }, skip: _skip);
}
