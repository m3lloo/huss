// Whether the films make sense: the people a line speaks of are there to be
// seen, a room has walls wherever the camera looks, whoever hides is hidden,
// and in the love story she is always on his left and they look at each other
// when they meet.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/graphics/solid.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/world/films.dart';

const _a = AvatarConfig(skin: 2, hairColor: 1, shirt: 2, accessory: 3, body: 2);
const _b = AvatarConfig(skin: 1, hair: 5, hairColor: 6, shirt: 10, body: 1);
const _size = Size(900, 410);

bool _same(AvatarConfig x, AvatarConfig y) =>
    x.skin == y.skin && x.hair == y.hair && x.hairColor == y.hairColor;

String _name(Film f, int i) {
  final s = f.shots[i];
  return '${f.id} #$i "${s.lines.isEmpty ? s.title : s.lines.first.text}"';
}

void _none(Iterable<String> wrong) =>
    expect(wrong, isEmpty, reason: wrong.take(30).join('\n'));

/// Whether the head of [p] is in the picture.
bool _seen(SolidCamera cam, Actor p) {
  final h = p.pos + V3(0, (p.sit > .5 ? 1.5 : 2.3) * p.size, 0);
  if (cam.depthOf(h) < .6) return false;
  return (Offset.zero & _size).inflate(-6).contains(cam.project(h));
}

/// What a line says of other people, and how many of them have to be there.
final _words = <RegExp, int>{
  RegExp(r'\b(neighbou?rs?|(whole|the) town|people say|villagers?)\b'): 2,
  RegExp(r'\b(everybody|everyone|every face|they all)\b'): 2,
  RegExp(
    r'\b(crowd|crowds|so many people|whole city|audience|people everywhere)\b',
  ): 4,
  RegExp(r'\b(class|children|pupils|kids|students|classmates)\b'): 4,
  RegExp(r'\b(look at the line|guests?|strangers|passers)\b'): 2,
  RegExp(r'\bgraduated?\b'): 3,
  RegExp(r'\bi was not in that room\b'): 0,
};

/// Lines that only think of people, who are not there. Each with the reason:
/// a new one has to be put here on purpose, or the people into the scene.
const _onlyWords = {
  // Memories, wishes and comparisons.
  'Ours began with a school, and two people who did not know.',
  'Not in the same room. Not in the same class.',
  'Then the quiet parts, the ones you do not sing for everyone.',
  'A mountain. A trophy. A crowd shouting my name.',
  'We used to be two students with nothing but dreams.',
  'You smiled for everybody, all day long,',
  // The guest is a bottle.
  'Well, little bottle. Tonight you are my guest.',
  'through crowds, through rain, through all the years,',
  // She is on the stage, and they are the ones she will teach one day.
  'and I thought of all the children who did not know it yet:',
};

/// Where the ray from [eye] along [to] first meets one of [faces], or null.
double? _hit(V3 eye, V3 to, List<Poly> faces) {
  double? near;
  for (final q in faces) {
    final along = q.n.dot(to);
    if (along.abs() < 1e-9) continue;
    final k = (q.d - q.n.dot(eye)) / along;
    if (k < 1e-3 || near != null && k >= near) continue;
    final x = eye + to * k, p = q.pts;
    var side = 0, inside = true;
    for (var i = 0; i < p.length && inside; i += 3) {
      final j = (i + 3) % p.length;
      final u = V3(p[i], p[i + 1], p[i + 2]);
      final v = V3(p[j], p[j + 1], p[j + 2]);
      final c = (v - u).cross(x - u).dot(q.n);
      if (c.abs() < 1e-7) continue;
      if (side == 0) {
        side = c.sign.toInt();
      } else if (c.sign != side) {
        inside = false;
      }
    }
    if (inside) near = k;
  }
  return near;
}

double _wrap(double a) => math.atan2(math.sin(a), math.cos(a));

void main() {
  for (final f in films) {
    test('${f.id}: whoever a line speaks of is there', () {
      final wrong = <String>[];
      for (final (i, s) in f.shots.indexed) {
        for (final l in s.lines) {
          if (_onlyWords.contains(l.text)) continue;
          final text = l.text.toLowerCase();
          var need = 0;
          for (final e in _words.entries) {
            if (e.key.hasMatch(text)) need = math.max(need, e.value);
          }
          if (need == 0) continue;
          // At some moment while it is being said.
          var most = 0;
          for (var t = l.at; t < math.min(l.at + 4, s.seconds); t += .25) {
            final cam = s.camera(t).at(_size);
            final n = shownIn(f, s, t, _a, _b).actors.where(
              (p) =>
                  !_same(p.config, _a) && !_same(p.config, _b) && _seen(cam, p),
            );
            most = math.max(most, n.length);
          }
          if (most < need) wrong.add('${_name(f, i)}: "${l.text}" $most/$need');
        }
      }
      _none(wrong);
    });

    test('${f.id}: a teacher has children to teach', () {
      final wrong = <String>[];
      for (final (i, s) in f.shots.indexed) {
        if (!s.set.any((o) => o.id == 'blackboard')) continue;
        // Late in the evening, alone with everything she has to correct.
        if (s.set.any((o) => o.id == 'papers')) continue;
        for (var t = .5; t < s.seconds; t += .5) {
          final cam = s.camera(t).at(_size);
          final n = shownIn(
            f,
            s,
            t,
            _a,
            _b,
          ).actors.where((p) => p.size < .8 && _seen(cam, p)).length;
          if (n < 2) wrong.add('${_name(f, i)} at $t: $n children');
        }
      }
      _none(wrong);
    });

    test('${f.id}: a room has a wall wherever we look', () {
      final wrong = <String>{};
      for (final (i, s) in f.shots.indexed) {
        final walls = s.set.where((o) => o.id.endsWith('wall'));
        final stage = s.set.where((o) => o.id == 'stage');
        if (walls.isEmpty && stage.isEmpty) continue;
        final back = walls.isEmpty ? -5.6 : walls.first.z;
        for (var j = 0; j <= 8; j++) {
          final t = s.seconds * j / 8 * .999;
          // As wide as the longest phone there is.
          final cam = s.camera(t).at(const Size(980, 410));
          final faces = solidsOf(s, cam.eye);
          for (var x = 0; x <= 12; x++) {
            for (var y = 0; y <= 5; y++) {
              final dx = (980 * x / 12 - cam.center.dx) / cam.focal;
              final dy = (cam.center.dy - 410 * y / 5) / cam.focal;
              final to = cam.forward + cam.right * dx + cam.up * dy;
              if (_hit(cam.eye, to, faces) != null) continue;
              if (to.y < 0) {
                final at = cam.eye + to * (-cam.eye.y / to.y);
                if (at.z > back - .4) continue;
              }
              wrong.add('${_name(f, i)} at ${t.toStringAsFixed(1)}: $x $y');
              x = 99;
              break;
            }
          }
        }
      }
      _none(wrong);
    });

    test('${f.id}: nobody stands before the lens', () {
      final wrong = <String, double>{};
      for (final (i, s) in f.shots.indexed) {
        for (var t = .1; t < s.seconds; t += .3) {
          final cam = s.camera(t).at(_size);
          for (final p in shownIn(f, s, t, _a, _b).actors) {
            // The head and the shoulders, as they fall on the picture.
            final top = (p.sit > .5 ? 1.75 : 2.7) * p.size;
            final low = p.pos + V3(0, top - 1.5 * p.size, 0);
            final high = p.pos + V3(0, top, 0);
            final deep = cam.depthOf(high);
            if (deep < .2 || deep > 2.2) continue;
            final wide = .45 * p.size * cam.focal / deep;
            final box = Rect.fromLTRB(
              cam.project(high).dx - wide,
              cam.project(high).dy,
              cam.project(high).dx + wide,
              cam.project(low).dy,
            ).intersect(Offset.zero & _size);
            if (box.width <= 0 || box.height <= 0) continue;
            // Up close on purpose is only for the ones the film is about.
            if (_same(p.config, _a) || _same(p.config, _b)) continue;
            if (box.width * box.height / (_size.width * _size.height) > .22) {
              wrong[_name(f, i)] = (wrong[_name(f, i)] ?? 0) + .3;
            }
          }
        }
      }
      _none([
        for (final e in wrong.entries)
          if (e.value > .7) '${e.key} for ${e.value.toStringAsFixed(1)}s',
      ]);
    });

    test('${f.id}: whoever hides can not be seen', () {
      final wrong = <String>{};
      final says = RegExp(
        r'\b(hide|hides|hid|hiding|hidden|held their breath|find us)\b|'
        'LISTEN FOR',
      );
      for (final (i, s) in f.shots.indexed) {
        final from = s.seeker;
        if (from == null) {
          for (final l in s.lines) {
            if (says.hasMatch(l.text) && !_noHiding.contains(l.text)) {
              wrong.add('${_name(f, i)}: "${l.text}" and nobody seeks');
            }
          }
          continue;
        }
        for (var t = .2; t < s.seconds; t += .4) {
          final eye = from(t), faces = <Poly>[];
          for (final e in [eye, s.camera(t).eye]) {
            faces.addAll(solidsOf(s, e));
          }
          for (final p in shownIn(f, s, t, _a, _b).actors) {
            for (final (dx, y) in const [(0.0, .4), (-.3, 1.5), (.3, 1.5)]) {
              final to = p.pos + V3(dx, y, 0);
              final k = _hit(eye, to - eye, faces);
              if (k == null || k > .97) {
                wrong.add('${_name(f, i)} at ${t.toStringAsFixed(1)}');
              }
            }
          }
        }
      }
      _none(wrong);
    });
  }

  final moon = films.firstWhere((f) => f.id == 'moon');

  for (final f in films) {
    test('she is always on his left: ${f.id}', () {
      final wrong = <String, double>{};
      for (final (i, s) in f.shots.indexed) {
        for (var t = .1; t < s.seconds; t += .25) {
          final who = shownIn(f, s, t, _a, _b).actors;
          final a = who.where((p) => _same(p.config, _a)).firstOrNull;
          final b = who.where((p) => _same(p.config, _b)).firstOrNull;
          if (a == null || b == null) continue;
          final d = b.pos - a.pos;
          if (d.x * d.x + d.z * d.z > 9) continue;
          // Side by side, looking the same way, more or less.
          if (_wrap(a.facing - b.facing).abs() > 1) continue;
          final ahead = V3(math.sin(a.facing), 0, math.cos(a.facing));
          final left = V3(math.cos(a.facing), 0, -math.sin(a.facing));
          if (d.dot(ahead).abs() > 1.3) continue;
          if (d.dot(left) < -.3) {
            wrong[_name(f, i)] = (wrong[_name(f, i)] ?? 0) + .25;
          }
        }
      }
      _none([
        for (final e in wrong.entries)
          // Where they turn round and run, right is left for a moment.
          if (e.value > (f.id == 'moon' ? .6 : 2.1)) '${e.key} for ${e.value}s',
      ]);
    });
  }

  test('whoever faces the other does not look away', () {
    final wrong = <String, double>{};
    for (final (i, s) in moon.shots.indexed) {
      for (var t = .1; t < s.seconds; t += .25) {
        final who = shownIn(moon, s, t, _a, _b).actors;
        final a = who.where((p) => _same(p.config, _a)).firstOrNull;
        final b = who.where((p) => _same(p.config, _b)).firstOrNull;
        if (a == null || b == null) continue;
        for (final (n, p, q) in [('he', a, b), ('she', b, a)]) {
          final d = q.pos - p.pos;
          if (d.x * d.x + d.z * d.z > 20) continue;
          final to = math.atan2(d.x, d.z);
          final body = _wrap(to - p.facing);
          if (body.abs() > 1.1) continue;
          final head = _wrap(to - p.facing - p.turn);
          // Turned the wrong way, past where the body looks.
          if (head.abs() > body.abs() + .3) {
            final key = '${_name(moon, i)} $n';
            wrong[key] = (wrong[key] ?? 0) + .25;
          }
        }
      }
    }
    _none([
      for (final e in wrong.entries)
        if (e.value > .8) '${e.key} for ${e.value}s',
    ]);
  });
}

/// Hiding that is only spoken of.
const _noHiding = {
  'Even the leaves held their breath.',
  'And you hid your face, and the whole room turned pink.',
  '{a} hid the bottle, and found an old compass there.',
};
