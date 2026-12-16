import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/solo_logic.dart';

void main() {
  group('coins', () {
    test('nothing for a zero score, capped for a huge one', () {
      for (final g in SoloGame.values) {
        expect(g.coinsFor(0), 0);
        expect(g.coinsFor(1), greaterThan(0));
        expect(g.coinsFor(1000000), g.maxCoins);
      }
    });

    test('each person keeps their own best key', () {
      final scores = {
        SoloGame.popHearts.scoreKey('a'): 30,
        SoloGame.popHearts.scoreKey('b'): 12,
      };
      expect(SoloGame.popHearts.bestOf(scores, 'a'), 30);
      expect(SoloGame.popHearts.bestOf(scores, 'b'), 12);
      expect(SoloGame.popHearts.bestOf(scores, 'c'), 0);
      expect(SoloGame.heartCatch.bestOf(scores, 'a'), 0);
    });
  });

  group('Love 2048', () {
    test('slides and merges once per move', () {
      final b = Board2048.of([
        [2, 2, 2, 2],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ]);
      final n = b.move(Dir.left, math.Random(1));
      final row = n.grid[0];
      expect(row.sublist(0, 2), [4, 4]);
      expect(n.score, 8);
      expect(n.mergedIds.length, 2);
      expect(n.gone.length, 2);
    });

    test('does nothing when nothing can move', () {
      final b = Board2048.of([
        [2, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ]);
      expect(identical(b.move(Dir.left), b), isTrue);
    });

    test('moves right and down toward the far wall', () {
      final b = Board2048.of([
        [2, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ]);
      expect(b.move(Dir.right, math.Random(2)).grid[0][3], 2);
      expect(b.move(Dir.down, math.Random(2)).grid[3][0], 2);
    });

    test('knows when the game is over', () {
      final stuck = Board2048.of([
        [2, 4, 2, 4],
        [4, 2, 4, 2],
        [2, 4, 2, 4],
        [4, 2, 4, 2],
      ]);
      expect(stuck.canMove, isFalse);
      final open = Board2048.of([
        [2, 4, 2, 4],
        [4, 2, 4, 2],
        [2, 4, 2, 4],
        [4, 2, 4, 4],
      ]);
      expect(open.canMove, isTrue);
    });

    test('a fresh board has two tiles', () {
      expect(Board2048.fresh(math.Random(3)).tiles.length, 2);
    });
  });
}
