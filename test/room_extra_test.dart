import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/settings/app_settings.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/features/huss/double_huss.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/room/room_choreo.dart';
import 'package:huss/features/together/room_catalog.dart';
import 'package:huss/features/together/world/level.dart';
import 'package:huss/features/together/world/places.dart';

void main() {
  group('catalog', () {
    test('ids are unique and fit the 60 item limit in the rules', () {
      final ids = roomItems.map((i) => i.id).toList();
      expect(ids.toSet().length, ids.length);
      expect(ids.length, lessThanOrEqualTo(60));
    });

    test('every item has its own model and a fair price', () {
      final fallback = furnitureFor('plant');
      for (final i in roomItems) {
        expect(i.price, greaterThanOrEqualTo(0));
        expect(i.price, lessThanOrEqualTo(100));
        if (i.id != 'plant') {
          expect(furnitureFor(i.id), isNot(same(fallback)), reason: i.id);
        }
        expect(furnitureFor(i.id).boxes, isNotEmpty, reason: i.id);
      }
    });

    test('there are plenty of pieces in every category', () {
      for (final c in RoomCategory.values) {
        expect(roomItems.where((i) => i.category == c).length, greaterThan(2));
      }
      expect(roomItems.length, greaterThanOrEqualTo(40));
    });
  });

  group('suggestSpot', () {
    final scene = WorldScene(placeById(bedroomLevel));
    final area = scene.areaNamed(livingRoom)!;

    test('floor pieces get a spot clear of the others', () {
      final placed = <PlacedItem>[];
      for (final i in roomItems) {
        final m = furnitureFor(i.id);
        if (m.wall || m.flat || placed.length > 5) continue;
        scene.furnish(placed);
        final spot = suggestSpot(area, m);
        final at = WorldScene.inArea(area, spot.x, spot.y);
        for (final s in area.all) {
          if (s.model.wall || s.model.flat) continue;
          expect(
            (Offset(s.pos.x, s.pos.z) - at).distance,
            greaterThan((m.radius + s.model.radius) * .5),
            reason: '${i.id} on ${s.id}',
          );
        }
        placed.add(PlacedItem(id: i.id, x: spot.x, y: spot.y));
      }
    });

    test('wall pieces spread out along the wall', () {
      scene.furnish(const []);
      final a = suggestSpot(area, furnitureFor('frames'));
      scene.furnish([PlacedItem(id: 'frames', x: a.x, y: a.y)]);
      final b = suggestSpot(area, furnitureFor('mirror'));
      expect((a.x - b.x).abs() + (a.y - b.y).abs(), greaterThan(0.1));
    });
  });

  group('interactions', () {
    test('there is a good choice of moves', () {
      expect(Interaction.values.length, greaterThanOrEqualTo(12));
    });

    test('nobody just stands there: every move changes the poses', () {
      for (final k in Interaction.values) {
        Pose at(double t) => posesFor(
          k,
          t,
          meFrom: const Offset(-2, 0.2),
          partnerFrom: const Offset(2, 0.2),
          meLeft: true,
        ).me;
        var moved = false;
        for (var t = 0.0; t < k.seconds; t += 0.2) {
          final p = at(t);
          for (final v in [p.x, p.z, p.y, p.facing, p.arms, p.jump, p.tilt]) {
            expect(v.isFinite, isTrue, reason: '${k.name} at $t');
          }
          final first = at(0.1);
          if ((p.x - first.x).abs() > 0.05 ||
              (p.arms - first.arms).abs() > 0.05 ||
              (p.jump - first.jump).abs() > 0.02 ||
              (p.tilt - first.tilt).abs() > 0.02 ||
              (p.facing - first.facing).abs() > 0.05) {
            moved = true;
          }
        }
        expect(moved, isTrue, reason: k.name);
      }
    });

    test('afterwards they stay close instead of walking off', () {
      for (final k in Interaction.values) {
        final end = posesFor(
          k,
          k.seconds - 0.001,
          meFrom: const Offset(-2, 0.2),
          partnerFrom: const Offset(2, 0.2),
          meLeft: true,
        );
        // Waving, bowing and the like are done from where they stand.
        final far = (end.partner.x - end.me.x).abs();
        expect(far, anyOf(closeTo(1.45, .05), closeTo(4, .05)), reason: k.name);
        expect(math.sin(end.me.facing), closeTo(1, .01), reason: k.name);
      }
    });
  });

  group('Double HUSS', () {
    test('an unknown saved move falls back to a hug', () {
      expect(doubleHussMoveOf('nope'), Interaction.hug);
      expect(doubleHussMoveOf('dance'), Interaction.dance);
    });

    test('the chosen move is remembered by the settings', () {
      final s = AppSettings()..setDoubleHussMove('spinRound');
      expect(s.doubleHussMove, 'spinRound');
    });

    testWidgets('the celebration plays the chosen move and then closes', (
      tester,
    ) async {
      final settings = AppSettings()..doubleHussMove = 'dance';
      late BuildContext ctx;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appSettingsProvider.overrideWithValue(settings)],
          child: MaterialApp(
            home: Builder(
              builder: (c) {
                ctx = c;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      showDoubleHuss(
        ctx,
        mine: AvatarConfig.defaults,
        theirs: AvatarConfig.defaults,
        theirName: 'Sam',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('DOUBLE HUSS!'), findsOneWidget);
      expect(find.byType(DoubleHussStage), findsOneWidget);
      final stage = tester.widget<DoubleHussStage>(
        find.byType(DoubleHussStage),
      );
      expect(stage.move, Interaction.dance);
      expect(stage.seconds, greaterThan(0));
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
      expect(find.text('DOUBLE HUSS!'), findsNothing);
    });
  });
}
