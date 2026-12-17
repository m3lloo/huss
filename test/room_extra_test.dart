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
    test('floor pieces get a spot clear of the others', () {
      final placed = <PlacedItem>[];
      for (final i in roomItems) {
        final m = furnitureFor(i.id);
        if (m.wall || m.flat) continue;
        final spot = suggestSpot(placed, m);
        final at = V3(fractionToWorld(spot.x), 0, fractionToWorld(spot.y));
        if (placed.length < 6) {
          for (final p in placed) {
            final o = placeOf(p, furnitureFor(p.id)).pos;
            final d = math.sqrt(
              math.pow(at.x - o.x, 2) + math.pow(at.z - o.z, 2),
            );
            expect(
              d,
              greaterThan((m.radius + furnitureFor(p.id).radius) * 0.5),
              reason: '${i.id} on ${p.id}',
            );
          }
        }
        placed.add(PlacedItem(id: i.id, x: spot.x, y: spot.y));
      }
    });

    test('wall pieces spread out along the wall', () {
      final a = suggestSpot(const [], furnitureFor('frames'));
      final b = suggestSpot([
        PlacedItem(id: 'frames', x: a.x, y: a.y),
      ], furnitureFor('mirror'));
      expect((a.x - b.x).abs() + (a.y - b.y).abs(), greaterThan(0.2));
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

    test('both characters are back where they started', () {
      for (final k in Interaction.values) {
        if (k == Interaction.cuddle) continue;
        final end = posesFor(
          k,
          k.seconds - 0.001,
          meFrom: const Offset(-2, 0.2),
          partnerFrom: const Offset(2, 0.2),
          meLeft: true,
        );
        expect(end.me.x, closeTo(-2, 0.15), reason: k.name);
        expect(end.partner.x, closeTo(2, 0.15), reason: k.name);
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
