import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/widgets/blocky_character.dart';
import 'package:huss/domain/models/avatar_config.dart';

final _skip = Platform.environment['SHOTS'] == null;

void main() {
  testWidgets('accessory combo shot', (tester) async {
    final out = Platform.environment['SHOT_DIR']!;
    tester.view.physicalSize = const ui.Size(1000, 440);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final outfits = <AvatarConfig>[
      const AvatarConfig(
        top: 11,
        hair: 16,
        bottom: 8,
        shoes: 7,
        shirt: 16,
        extras: (1 << 23) | (1 << 26),
      ),
      const AvatarConfig(
        top: 12,
        hair: 17,
        bottom: 8,
        shoes: 7,
        shirt: 17,
        extras: 1 << 25,
      ),
      const AvatarConfig(
        top: 13,
        hair: 2,
        bottom: 9,
        shoes: 8,
        shirt: 18,
        body: 1,
        extras: 1 << 24,
      ),
      const AvatarConfig(
        top: 14,
        hair: 18,
        bottom: 8,
        shoes: 8,
        shirt: 19,
        extras: 1 << 26,
      ),
    ];
    final key = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: key,
          child: ColoredBox(
            color: const Color(0xFF222222),
            child: Row(
              children: [
                for (final c in outfits)
                  Expanded(
                    child: Row(
                      children: [
                        for (final yaw in [-0.4])
                          Expanded(
                            child: CustomPaint(
                              size: const ui.Size(200, 400),
                              painter: BlockyCharacterPainter(
                                config: c,
                                yaw: yaw,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      final r = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await r.toImage();
      final d = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$out/acc.png').writeAsBytesSync(d!.buffer.asUint8List());
    });
  }, skip: _skip);
}
