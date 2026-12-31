import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/features/together/world/films.dart';

// What the first four films have in common, and a film has to have to be as
// good to look at: the picture keeps changing, and the camera is never asleep.

/// The shots without the credits.
List<FilmShot> _told(Film f) => f.shots.sublist(0, f.shots.length - 1);

Set<String> _ids(FilmShot s) => {for (final o in s.set) o.id};

/// Whether [q] starts with nearly the picture that [p] ended with.
bool _alike(FilmShot p, FilmShot q) {
  final a = _ids(p), b = _ids(q);
  final same = a.intersection(b).length / math.max(1, a.union(b).length) > .6;
  return same &&
      (p.to.yaw - q.from.yaw).abs() < .35 &&
      (p.to.pitch - q.from.pitch).abs() < .15 &&
      (p.to.dist - q.from.dist).abs() < 2 &&
      (p.to.x - q.from.x).abs() < 1;
}

double _mean(List<FilmShot> shots, double Function(FilmShot s) of) =>
    shots.fold(0.0, (n, s) => n + of(s)) / shots.length;

void main() {
  for (final f in films) {
    final shots = _told(f);

    test('${f.id}: a new shot is a new picture', () {
      final again = [
        for (var i = 1; i < shots.length; i++)
          if (_alike(shots[i - 1], shots[i])) i,
      ];
      expect(again.length / shots.length, lessThan(.12), reason: '$again');
      for (final i in again) {
        expect(again, isNot(contains(i + 1)), reason: 'three alike at $i');
      }
    });

    test('${f.id}: the camera moves', () {
      expect(
        _mean(shots, (s) => (s.from.dist - s.to.dist).abs()),
        greaterThan(2.4),
        reason: 'closer or farther',
      );
      expect(
        _mean(shots, (s) => (s.from.yaw - s.to.yaw).abs()),
        greaterThan(.36),
        reason: 'around them',
      );
    });

    test('${f.id}: it goes places', () {
      final sets = {for (final s in shots) (_ids(s).toList()..sort()).join()};
      expect(sets.length, greaterThanOrEqualTo(7));
    });
  }
}
