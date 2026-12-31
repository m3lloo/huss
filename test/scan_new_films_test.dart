// What the ten new films got wrong once and never may again: who holds what,
// things that jump or vanish, and people who are turned round in one blink.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/world/films.dart';
import 'package:huss/features/together/world/level.dart' show Body;

const _a = AvatarConfig(skin: 2, hairColor: 1, shirt: 2, accessory: 3, body: 2);
const _b = AvatarConfig(skin: 1, hair: 5, hairColor: 6, shirt: 10, body: 1);
const _step = .05;

/// The shot of [film] in which [text] is said.
FilmShot _shot(String film, String text) =>
    filmById(film).shots
        .firstWhere((s) => s.lines.any((l) => l.text.startsWith(text)));

Moment _at(String film, FilmShot s, double t) =>
    shownIn(filmById(film), s, t, _a, _b);

Actor _who(Moment m, AvatarConfig c) => m.actors.firstWhere(
  (p) => p.config.skin == c.skin && p.config.hair == c.hair,
);

V3? _middle(Body o) {
  if (o.polys.isEmpty) return null;
  var sum = const V3(0, 0, 0);
  var n = 0;
  for (final q in o.polys) {
    for (var i = 0; i < q.pts.length; i += 3) {
      sum = sum + V3(q.pts[i], q.pts[i + 1], q.pts[i + 2]);
      n++;
    }
  }
  return sum * (1 / n);
}

double _far(V3 p, V3 q) => (p - q).length;

/// The most that the first thing that moves goes in one blink.
double _jump(String film, FilmShot s, double from, double to) {
  var most = 0.0;
  V3? was;
  for (var t = from; t <= to; t += _step) {
    final now = _middle(_at(film, s, t).bodies.first);
    if (was != null && now != null) most = math.max(most, _far(now, was));
    was = now;
  }
  return most;
}

void main() {
  group('the blue umbrella', () {
    final rain = _shot('left', 'Here. There is room for two.');
    final parting = _shot('left', 'My train. Keep it.');

    test('{a} has it in the first rain, and offers the room under it', () {
      final line = rain.lines.firstWhere(
        (l) => l.text == 'Here. There is room for two.',
      );
      expect(line.who, 'a');
      for (var t = 0.0; t <= rain.seconds; t += .5) {
        final m = _at('left', rain, t);
        expect(_who(m, _a).grip, 1, reason: 'at $t');
        expect(_who(m, _b).grip, 0, reason: 'at $t');
      }
    });

    test('{a} gives it to {b}, who says it will come back', () {
      expect(_who(_at('left', parting, 1), _a).grip, 1);
      expect(_who(_at('left', parting, 1), _b).grip, 0);
      for (var t = 7.9; t <= parting.seconds; t += .5) {
        final m = _at('left', parting, t);
        expect(_who(m, _b).grip, 1, reason: 'at $t');
        expect(_who(m, _a).grip, 0, reason: 'at $t');
      }
      expect(_jump('left', parting, .5, 9), lessThan(.2));
    });

    test('{b} holds it over them at the end, as {a} asked', () {
      expect(
        _shot('left', 'Then do not. Hold it over us.').lines.last.who,
        'a',
      );
      for (final s in [
        _shot('left', 'They left the station together.'),
        _shot('left', 'The office is empty now.'),
      ]) {
        for (var t = .5; t < s.seconds; t += 2) {
          final m = _at('left', s, t);
          expect(_who(m, _b).grip, 1, reason: '${s.lines.first.text} $t');
          expect(_who(m, _a).grip, 0, reason: '${s.lines.first.text} $t');
        }
      }
    });
  });

  test('once it is dusk on the last day, it is not day again', () {
    final film = filmById('left');
    final knew = film.shots.indexWhere(
      (s) => s.lines.any((l) => l.text == 'You knew?'),
    );
    final day = film.shots.first, why = _shot('left', 'Then why did you keep');
    expect(film.shots.indexOf(why), greaterThan(knew));
    expect(day.dark, isFalse);
    expect(film.shots[knew].dark, isTrue);
    expect(why.dark, isTrue);
  });

  test('nobody jumps from a seat to the door of the train', () {
    for (final (text, from, to) in const [
      ('An old train station', 6.5, 22.5),
      ('Years ago. A bad year', 4.5, 25.0),
      ('My train. Keep it.', .5, 17.5),
    ]) {
      final s = _shot('left', text);
      var was = _at('left', s, from).actors;
      for (var t = from + _step; t < to; t += _step) {
        final now = _at('left', s, t).actors;
        expect(now.length, was.length, reason: '$text $t');
        for (var i = 0; i < now.length; i++) {
          expect(
            _far(now[i].pos, was[i].pos),
            lessThan(.35),
            reason: '$text $t, number $i',
          );
        }
        was = now;
      }
    }
  });

  test('what goes from hand to hand does not jump', () {
    for (final (film, text, from, to) in const [
      ('left', 'I made you something.', 1.0, 12.0),
      ('left', 'You knew?', 1.0, 20.0),
      ('show', 'Two tickets for the last show.', 2.0, 24.0),
      ('show', 'My phone. There is a new film.', 1.0, 12.0),
    ]) {
      expect(
        _jump(film, _shot(film, text), from, to),
        lessThan(.35),
        reason: '$film: $text',
      );
    }
  });

  test('the box and the case get off the bus with their people', () {
    final tells = _shot('passenger', 'I cannot remember. That is the worst.');
    final woman = _at(
      'passenger',
      tells,
      5,
    ).actors.firstWhere((p) => p.grip == 1).config;
    final halt = _shot('passenger', 'At last, the bus stopped.');
    for (final (t, people) in const [
      (1.0, 2),
      (6.0, 2),
      (12.0, 2),
      (18.0, 2),
    ]) {
      final m = _at('passenger', halt, t);
      final hold = [
        for (final p in m.actors)
          if (p.grip == 1) p,
      ];
      expect(hold, hasLength(people), reason: 'at $t');
      expect(hold.map((p) => p.config), contains(woman));
      for (final p in hold) {
        final hands = (p.palm(left: true) + p.palm(left: false)) * .5;
        expect(
          m.bodies.any((o) {
            final at = _middle(o);
            return at != null && _far(at, hands) < .6;
          }),
          isTrue,
          reason: 'something in the hands at $t',
        );
      }
    }
  });

  test('the two cups of tea stay on the table', () {
    for (final text in const [
      'At the very end there was one sentence.',
      '{b} looked up, with wet eyes.',
      'Two cups of tea.',
    ]) {
      expect(
        _shot('table', text).set.where((o) => o.id == 'table_cup'),
        hasLength(2),
        reason: text,
      );
    }
  });

  // Somebody who walks round a corner may turn a quarter at once, but nobody is
  // looking the other way from one picture to the next.
  for (final id in const [
    'house',
    'treasure',
    'percent',
    'table',
    'letters',
    'passenger',
    'light',
    'show',
    'left',
    'distance',
  ]) {
    test('$id: nobody is turned round in one blink', () {
      const size = Size(900, 410);
      final wrong = <String>[];
      for (final (i, s) in filmById(id).shots.indexed) {
        if (s.road != null) continue;
        List<Actor>? was;
        for (var t = 0.0; t <= s.seconds; t += _step) {
          final now = _at(id, s, t).actors;
          final old = was;
          was = now;
          if (old == null || old.length != now.length) continue;
          final cam = s.camera(t).at(size);
          for (var j = 0; j < now.length; j++) {
            if (now[j].config != old[j].config) continue;
            final head = now[j].pos + const V3(0, 1.4, 0);
            if (cam.depthOf(head) < .6 ||
                !(Offset.zero & size).contains(cam.project(head))) {
              continue;
            }
            final d = now[j].facing - old[j].facing;
            final turn = math.atan2(math.sin(d), math.cos(d)).abs();
            if (turn > 1.65) {
              wrong.add(
                '$id #$i at ${t.toStringAsFixed(2)}: number $j turns '
                '${turn.toStringAsFixed(2)}',
              );
            }
          }
        }
      }
      expect(wrong, isEmpty, reason: wrong.join('\n'));
    });
  }

  test('one stretch right after another begins with no jerk', () {
    for (final (text, from, to) in const [
      ('My phone. There is a new film.', 5.0, 8.0),
    ]) {
      _smooth('show', _shot('show', text), from, to);
    }
    for (final s in filmById('letters').shots) {
      if (s.title.isNotEmpty || s == filmById('letters').shots.last) continue;
      _smooth('letters', s, 0, s.seconds);
    }
    _smooth(
      'house',
      _shot('house', 'They unpacked until it was dark.'),
      7.5,
      12,
    );
    _smooth('house', _shot('house', 'Did you send me a message'), 8, 10.5);
    _smooth('percent', _shot('percent', 'Look at all that snow.'), 0, 23);
    _smooth('percent', _shot('percent', 'I almost flew past.'), .5, 23);
    _smooth(
      'treasure',
      _shot('treasure', 'Forgive me. Is that a map?'),
      0,
      5.5,
    );
    _smooth(
      'passenger',
      _shot('passenger', 'At last, the bus stopped.'),
      0,
      26,
    );
  });
}

/// {a}, {b} and everybody else turn, and are not turned.
void _smooth(String film, FilmShot s, double from, double to) {
  var was = _at(film, s, from).actors;
  for (var t = from + _step; t < to; t += _step) {
    final now = _at(film, s, t).actors;
    if (now.length == was.length) {
      for (var j = 0; j < now.length; j++) {
        if (now[j].config != was[j].config) continue;
        final d = now[j].facing - was[j].facing;
        expect(
          math.atan2(math.sin(d), math.cos(d)).abs(),
          lessThan(.55),
          reason: '$film "${s.lines.firstOrNull?.text}" $t, number $j',
        );
      }
    }
    was = now;
  }
}
