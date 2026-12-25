// The food looks like what it is, everywhere: nothing on a menu without its own
// model, nothing put together from a few plain blocks, nothing too heavy to
// draw, and never a different picture when it is drawn the quick way.
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/graphics/solid.dart' show SolidTree;
import 'package:huss/domain/food.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/world/food.dart';
import 'package:material_ui/material_ui.dart';

Iterable<Box> _boxes(FoodModel m) => m.whole.boxes;

void main() {
  test('everything on a menu and in a recipe has a model of its own', () {
    final seen = <String, String>{};
    for (final id in {
      for (final m in menus)
        for (final d in m) d.id,
      for (final r in recipes) r.dish,
    }) {
      expect(hasFood(id), isTrue, reason: '$id has no model');
      final look = [
        for (final q in mealFor(id).tree.faces)
          '${q.argb} ${q.pts[0].toStringAsFixed(2)} '
              '${q.pts[1].toStringAsFixed(2)}',
      ].join();
      expect(seen[look], isNull, reason: '$id looks like ${seen[look]}');
      seen[look] = id;
    }
  });

  test('none is made of plain blocks', () {
    for (final id in everyFood) {
      final all = _boxes(mealFor(id)).toList();
      final round = all.whereType<Shaped>().length;
      expect(round, greaterThan(0), reason: '$id is only blocks');
      expect(
        mealFor(id).tree.faces.length,
        greaterThan(90),
        reason: '$id has hardly any shape',
      );
    }
  });

  test('every one fits on a table and is light enough to draw', () {
    for (final id in everyFood) {
      final faces = mealFor(id).tree.faces;
      // What is seen of it from one side.
      var seen = 0;
      SolidTree.visit(mealFor(id).tree, const V3(3, 3, 3), (_) => seen++);
      expect(seen, lessThan(2800), reason: '$id: $seen');
      var low = 9.0, high = -9.0, wide = 0.0;
      for (final q in faces) {
        for (var i = 0; i < q.pts.length; i += 3) {
          final y = q.pts[i + 1];
          if (y < low) low = y;
          if (y > high) high = y;
          for (final v in [q.pts[i].abs(), q.pts[i + 2].abs()]) {
            if (v > wide) wide = v;
          }
        }
      }
      expect(low, greaterThan(-.05), reason: '$id goes through the table');
      expect(high, inExclusiveRange(.04, 1.3), reason: '$id is $high high');
      expect(wide, inExclusiveRange(.05, .75), reason: '$id is $wide wide');
    }
  });

  test('there is less of it after every bite, and it can be finished', () {
    for (final id in everyFood) {
      final m = mealFor(id);
      expect(m.bites.length, greaterThan(3), reason: id);
      var was = 1 << 30;
      for (var i = 0; i <= m.bites.length; i++) {
        final n = m.left(i / m.bites.length).boxes.length;
        expect(n, lessThan(was), reason: '$id, bite $i');
        was = n;
      }
      expect(was, m.dish.length, reason: id);
    }
  });

  testWidgets('sorted once or sorted again: the same picture', (tester) async {
    const size = Size(160, 130);
    await tester.runAsync(() async {
      Future<List<int>> draw(FurniturePainter p) async {
        final rec = ui.PictureRecorder();
        p.paint(Canvas(rec), size);
        final img = await rec.endRecording().toImage(160, 130);
        final d = (await img.toByteData())!.buffer.asUint8List();
        img.dispose();
        return d;
      }

      for (final id in ['ramen', 'sundae', 'takoyaki', 'churros', 'burger']) {
        if (!hasFood(id)) continue;
        final m = mealFor(id);
        final a = await draw(FurniturePainter(m.whole, near: true));
        final b = await draw(
          FurniturePainter(m.whole, near: true, tree: () => m.tree),
        );
        var off = 0;
        for (var i = 0; i < a.length; i += 4) {
          var d = 0;
          for (var k = 0; k < 4; k++) {
            d += (a[i + k] - b[i + k]).abs();
          }
          if (d > 90) off++;
        }
        expect(off / (160 * 130), lessThan(.01), reason: id);
      }
    });
  });

  test('carried through the air it stays in one piece', () {
    final m = mealFor('ramen');
    final up = m.served(0, (p) => p + const V3(3, 1, 2));
    expect(up.faces.length, m.tree.faces.length);
    expect(m.served(1, (p) => p).faces.length, lessThan(m.tree.faces.length));
  });
}
