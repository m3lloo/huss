import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/couple_games.dart';

void main() {
  group('Hearts & Kisses', () {
    test('turns alternate, cells fill once, three in a row wins', () {
      var s = TttState.fresh('a', 'b');
      expect(s.play(0, 'b'), s, reason: 'not b\'s turn');
      s = s.play(0, 'a');
      expect(s.play(0, 'b').board, s.board, reason: 'cell taken');
      s = s.play(3, 'b').play(1, 'a').play(4, 'b').play(2, 'a');
      expect(s.winner, 'a');
      expect(s.wins['a'], 1);
      expect(s.winningLine, [0, 1, 2]);
      expect(s.play(5, 'b').board, s.board, reason: 'game is over');
      final r = s.rematch();
      expect(r.turn, 'b', reason: 'the other person starts the next game');
      expect(r.wins['a'], 1);
    });

    test('a full board with no line is a draw, and state round-trips', () {
      var s = TttState.fresh('a', 'b');
      for (final (i, who) in [
        (0, 'a'),
        (1, 'b'),
        (2, 'a'),
        (4, 'b'),
        (3, 'a'),
        (5, 'b'),
        (7, 'a'),
        (6, 'b'),
        (8, 'a'),
      ]) {
        s = s.play(i, who);
      }
      expect(s.winner, 'draw');
      expect(TttState.decode(s.encode())!.board, s.board);
      expect(TttState.decode('garbage'), isNull);
    });
  });

  group('Memory Match', () {
    test('a deck has eight pairs, matches keep the turn, misses pass it', () {
      final s0 = MemoryState.fresh('a', Random(2));
      expect(s0.deck.toSet().length, 8);
      final first = s0.deck.indexOf(s0.deck[0]);
      final pair = s0.deck.lastIndexOf(s0.deck[0]);
      var s = s0.flip(first, 'a', 'b').flip(pair, 'a', 'b');
      expect(s.matched, [first, pair]);
      expect(s.turn, 'a');
      expect(s.pairs['a'], 1);
      final miss = [
        for (var i = 0; i < 16; i++)
          if (!s.matched.contains(i)) i,
      ];
      final c1 = miss.first;
      final c2 = miss.firstWhere((i) => s.deck[i] != s.deck[c1]);
      s = s.flip(c1, 'a', 'b').flip(c2, 'a', 'b');
      expect(s.waiting, isTrue);
      expect(
        s.flip(miss.last, 'a', 'b'),
        s,
        reason: 'wait for the pair to turn back',
      );
      s = s.resolve('b');
      expect(s.turn, 'b');
      expect(s.flipped, isEmpty);
      expect(MemoryState.decode(s.encode())!.deck, s.deck);
    });

    test('a finished game has coins', () {
      expect(MemoryState.fresh('a').coins, greaterThanOrEqualTo(4));
    });
  });

  group('Love quiz', () {
    test('matches are counted when the second answer lands', () {
      var s = QuizState.fresh(Random(1));
      expect(s.questions.length, QuizState.rounds);
      s = s.answer('a', 0, 'b');
      expect(s.matches, 0);
      expect(s.next('a', 'b'), s, reason: 'wait for both');
      s = s.answer('b', 0, 'a');
      expect(s.matches, 1);
      expect(s.answer('b', 1, 'a'), s, reason: 'one answer each');
      s = s.next('a', 'b');
      expect(s.round, 1);
      expect(s.answers, isEmpty);
      expect(QuizState.decode(s.encode())!.matches, 1);
    });

    test('the quiz ends after the last question', () {
      var s = QuizState.fresh(Random(3));
      for (var i = 0; i < QuizState.rounds; i++) {
        s = s.answer('a', 0, 'b').answer('b', 1, 'a').next('a', 'b');
      }
      expect(s.done, isTrue);
      expect(s.coins, 2);
    });
  });

  group('Draw together', () {
    test(
      'strokes round-trip, undo takes back only my own, a full page stops',
      () {
        const mine = Stroke(color: 1, width: 4, by: 'a', points: [1, 2, 3, 4]);
        const theirs = Stroke(
          color: 2,
          width: 4,
          by: 'b',
          points: [5, 6, 7, 8],
        );
        final s = DoodleState.decode(
          const DoodleState([mine, theirs, mine]).encode(),
        );
        expect(s.strokes.length, 3);
        final u = s.undoBy('a');
        expect(u.strokes.map((e) => e.by), ['a', 'b']);
        final big = Stroke(
          color: 0,
          width: 4,
          by: 'a',
          points: List.generate(60000, (i) => i % 1000),
        );
        expect(const DoodleState().withStroke(big), isNull);
      },
    );
  });
}
