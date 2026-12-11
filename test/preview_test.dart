import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/theme/app_colors.dart';
import 'package:huss/core/widgets/blocky_character.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:material_ui/material_ui.dart' hide Colors;
import 'package:material_ui/material_ui.dart' as m show Colors;

/// These render PNGs for design review. Run with SHOTS=1.
final _skip = Platform.environment['SHOTS'] == null;

Future<void> _fonts() async {
  for (final f in {
    'Jakarta': 'assets/fonts/PlusJakartaSans.ttf',
    'Bricolage': 'assets/fonts/Bricolage.ttf',
  }.entries) {
    final l = FontLoader(f.key)
      ..addFont(
        Future.value(
          ByteData.view(
            Uint8List.fromList(File(f.value).readAsBytesSync()).buffer,
          ),
        ),
      );
    await l.load();
  }
}

void main() {
  testWidgets('character sheet', skip: _skip, (tester) async {
    await _fonts();
    tester.view.physicalSize = const Size(1200, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const cfgs = [
      AvatarConfig(),
      AvatarConfig(
        body: 1,
        hair: 5,
        hairColor: 3,
        skin: 1,
        top: 5,
        shirt: 10,
        shoes: 3,
        face: 5,
        accessory: 7,
      ),
      AvatarConfig(
        body: 0,
        hair: 8,
        hairColor: 6,
        skin: 4,
        top: 1,
        shirt: 2,
        bottom: 3,
        pants: 3,
        face: 2,
        accessory: 2,
        shoes: 1,
      ),
      AvatarConfig(
        body: 2,
        hair: 7,
        hairColor: 1,
        skin: 6,
        top: 3,
        shirt: 8,
        bottom: 1,
        face: 3,
        accessory: 3,
      ),
      AvatarConfig(
        body: 1,
        hair: 2,
        hairColor: 7,
        skin: 2,
        top: 2,
        shirt: 4,
        bottom: 2,
        pants: 1,
        face: 1,
        accessory: 4,
      ),
      AvatarConfig(
        body: 0,
        hair: 1,
        hairColor: 0,
        skin: 3,
        top: 4,
        shirt: 5,
        bottom: 1,
        face: 4,
        accessory: 1,
        shoes: 2,
      ),
    ];
    for (final dark in [true, false]) {
      AppPalette.current = AppPalette.of(dark: dark, accentIndex: 0);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ColoredBox(
            color: AppColors.background,
            child: RepaintBoundary(
              key: ValueKey(dark),
              child: Column(
                children: [
                  Row(
                    children: [
                      for (final c in cfgs)
                        Expanded(
                          child: Center(
                            child: IdleBlockyCharacter(
                              height: 300,
                              config: c,
                              animate: false,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      for (final c in cfgs)
                        Expanded(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: AvatarBadge(config: c, size: 80),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      for (final y in [-0.9, 0.0, 1.6, 3.14])
                        Expanded(
                          child: Center(
                            child: CustomPaint(
                              size: const Size(150, 240),
                              painter: BlockyCharacterPainter(
                                config: cfgs[1],
                                yaw: y,
                                arms: y == 0 ? 1 : 0,
                                mouth: y == 0 ? 1 : 0,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await expectLater(
        find.byKey(ValueKey(dark)),
        matchesGoldenFile('goldens/characters_${dark ? 'dark' : 'light'}.png'),
      );
    }
  });
}
