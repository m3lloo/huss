import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/widgets/blocky_character.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/features/together/world/cinema.dart';
import 'package:huss/features/together/world/films.dart';
import 'package:huss/features/together/world/sounds.dart';
import 'package:material_ui/material_ui.dart';

final _shots = Platform.environment['SHOTS'] != null;
const _a = AvatarConfig(skin: 2, hairColor: 1, shirt: 2, accessory: 3);
const _b = AvatarConfig(skin: 1, hair: 5, hairColor: 6, shirt: 10, body: 1);

Future<void> _save(ui.Picture p, int w, int h, String path) async {
  final img = await p.toImage(w, h);
  final d = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(d!.buffer.asUint8List());
}

void main() {
  test('there are fourteen films, each worth a ticket', () {
    expect(films.map((f) => f.id).toSet(), {
      'moon',
      'star',
      'sea',
      'bolt',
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
    });
    for (final f in films) {
      expect(f.seconds, greaterThanOrEqualTo(600), reason: f.id);
      for (final (i, s) in f.shots.indexed) {
        for (final (j, l) in s.lines.indexed) {
          final reason = '${f.id} shot $i line $j "${l.text}"';
          expect(l.at, lessThan(s.seconds - 1.2), reason: reason);
          // Long enough on screen to be read.
          final next = j + 1 < s.lines.length ? s.lines[j + 1].at : s.seconds;
          expect(
            next - l.at,
            greaterThan(math.min(4.2, .8 + l.text.length * .04)),
            reason: reason,
          );
        }
      }
    }
  });

  test('the music is cut to the shots', () {
    // Sections in tool/make_sounds.py: (seconds, [chords], bpm, 'layers'...
    final tool = File('tool/make_sounds.py').readAsStringSync();
    for (final f in films.where((f) => f.cues.isEmpty)) {
      final from = tool.indexOf("'film_${f.id}': (");
      final part = tool.substring(from, tool.indexOf(']),', from));
      expect(
        [
          for (final m in RegExp(
            r"^        \((\d+), ",
            multiLine: true,
          ).allMatches(part))
            double.parse(m[1]!),
        ],
        [for (final s in f.shots) s.seconds],
        reason: f.id,
      );
    }
  });

  test('every film has chapters to go to', () {
    for (final f in films) {
      final all = f.chapters;
      expect(all.length, greaterThan(9), reason: f.id);
      expect(all.first.at, 0, reason: f.id);
      expect({for (final c in all) c.name}, hasLength(all.length));
      for (final (i, c) in all.indexed) {
        expect(c.name, isNotEmpty);
        if (i > 0) expect(c.at, greaterThan(all[i - 1].at), reason: c.name);
        expect(c.at, lessThan(f.seconds));
        // A chapter opens with a scene, not in the middle of one.
        expect(f.at(c.at + .01).$2, closeTo(.01, .001), reason: c.name);
        expect(f.chapterAt(c.at), i);
        expect(f.chapterAt(c.at + 5), i);
      }
    }
  });

  final moon = films.firstWhere((f) => f.id == 'moon');

  test('the love story is a long one, and every chapter has its song', () {
    expect(moon.seconds, greaterThan(45 * 60));
    expect(moon.cues.first.at, 0);
    expect(File(filmPhoto).existsSync(), isTrue);
    for (final (i, c) in moon.cues.indexed) {
      if (i > 0) expect(c.at, greaterThan(moon.cues[i - 1].at));
      if (c.song case final song?) {
        expect(File('assets/film/$song').existsSync(), isTrue, reason: song);
      }
      // A chapter opens with a picture, not in the middle of one.
      expect(moon.at(c.at + .01).$2, closeTo(.01, .001));
    }
  });

  test('songs fade into each other but stop dead at the cut', () {
    final cues = moon.cues;
    final quiet = cues.indexWhere((c) => c.song == null);
    double loud(double t) => FilmSound.mix(cues, t).volume;
    expect(loud(cues[1].at - .1), lessThan(.1));
    expect(loud(cues[1].at + 5), .8);
    expect(loud(cues[quiet].at - .05), .8);
    expect(loud(cues[quiet].at + .05), 0);
    expect(FilmSound.mix(cues, moon.seconds + 9).cue, cues.length - 1);
    // The last scene before it is cut off, not faded out.
    expect(moon.at(cues[quiet].at - .1).$1.cut, isTrue);
  });

  test('the girl of a boy and a girl is the one it is told to', () {
    const boy = AvatarConfig(), girl = AvatarConfig(body: 1);
    expect(moon.flips(girl, boy), isTrue);
    expect(moon.flips(boy, girl), isFalse);
    expect(moon.flips(girl, girl), isFalse);
    expect(films.last.flips(girl, boy), isFalse);
  });

  testWidgets('its words, messages and photograph fit any phone', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    for (final size in const [Size(568, 320), Size(915, 412)]) {
      tester.view.physicalSize = size;
      var photo = false, chat = false;
      for (final s in moon.shots) {
        final from = moon.startOf(s);
        for (final at in {
          if (s.title.isNotEmpty) 2.0,
          for (final l in s.lines) l.at + .5,
          if (s.photo || s.under.isNotEmpty) s.seconds - 3,
        }) {
          await tester.pumpWidget(
            MaterialApp(
              home: FilmWords(
                film: moon,
                time: from + at,
                fill: (s) =>
                    s.replaceAll('{a}', 'Bartholomew').replaceAll('{b}', 'Mia'),
                nameA: 'Bartholomew',
                nameB: 'Mia',
                a: _a,
                b: _b,
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: '$size $at');
          photo |= find.byType(Image).evaluate().isNotEmpty;
          chat |= find.text('Thanks!').evaluate().isNotEmpty;
        }
      }
      expect(photo && chat, isTrue);
    }
  });

  testWidgets('a line says who speaks, with a colon', (tester) async {
    for (final f in films) {
      final (shot, line) = [
        for (final s in f.shots)
          for (final l in s.lines)
            if (l.who == 'a') (s, l),
      ].first;
      await tester.pumpWidget(
        MaterialApp(
          home: FilmWords(
            film: f,
            time: f.startOf(shot) + line.at + .3,
            fill: (s) => s,
            nameA: 'Ann',
            nameB: 'Bo',
            a: _a,
            b: _b,
          ),
        ),
      );
      expect(
        find.textContaining('Ann: ${line.text}', findRichText: true),
        findsOneWidget,
      );
    }
  });

  test('there is a face for every line, and a place round every shot', () {
    for (final f in films) {
      for (final (i, s) in f.shots.indexed) {
        expect(facesOf(s), math.max(1, s.lines.length), reason: '${f.id} $i');
        final (still, far, moving) = weightOf(s, _a);
        // All but the one that is black.
        if (s.top != 0) {
          expect(still + far + moving, greaterThan(90), reason: '${f.id} $i');
        }
        // What a phone can draw sixty times a second.
        expect(still + far + moving, lessThan(3600), reason: '${f.id} $i');
      }
    }
  });

  test('a hug is close, and the big one leaves the ground', () {
    var hugs = 0, lifted = 0;
    for (final f in films) {
      for (final s in f.shots) {
        for (var t = 2.0; t < s.seconds; t += .5) {
          final who = s.play(t, _a, _b).actors;
          if (who.length != 2 ||
              who.any((p) => p.busy < 1) ||
              who.first.reach < .4 ||
              who.first.reach > .6 ||
              who.last.wrap < .1) {
            continue;
          }
          final d = who[1].pos - who[0].pos;
          expect(
            math.sqrt(d.x * d.x + d.z * d.z),
            inInclusiveRange(.6, 1.0),
            reason: '${f.id} ${f.shots.indexOf(s)} at $t',
          );
          hugs++;
          if (who[1].jump > .4) lifted++;
        }
      }
    }
    expect(hugs, greaterThan(40));
    expect(lifted, greaterThan(4));
  });

  test('the coming shots are made ready beside the film', () async {
    final f = films.last;
    final ready = FilmReady(f);
    final next = f.shots.first.seconds + 1;
    final w = Stopwatch()..start();
    while (!(ready.has(0) && ready.has(next)) && w.elapsed.inSeconds < 20) {
      ready.tick(0);
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(ready.has(0) && ready.has(next), isTrue);
    // What is long gone makes room.
    ready.tick(f.seconds - 1);
    expect(ready.has(0), isFalse);
    ready.dispose();
    expect(ready.has(next), isFalse);
    await FilmReady.posters();
    expect(FilmReady(f).has(posterTime[f.id]!), isTrue);
  });

  test('a poster shows a moment of its film', () {
    expect(posterTime.keys.toSet(), {for (final f in films) f.id});
    for (final f in films) {
      expect(posterTime[f.id], lessThan(f.seconds));
      expect(f.kind, isNotEmpty);
    }
  });

  test('the light of every scene holds at every single frame', () {
    for (final f in films) {
      for (final (i, s) in f.shots.indexed) {
        for (var n = 0; n <= s.seconds * 120; n++) {
          final light =
              (s.shade?.call(n / 120) ?? 0) + (s.flash?.call(n / 120) ?? 0);
          expect(light.isFinite, isTrue, reason: '${f.id} $i');
        }
      }
    }
  });

  test('every moment of every film can be drawn, and quickly', () {
    const size = Size(900, 410);
    for (final f in films) {
      var worst = 0, total = 0, n = 0;
      for (var t = 0.0; t < f.seconds + 1; t += .61) {
        final rec = ui.PictureRecorder();
        final w = Stopwatch()..start();
        FilmPainter(film: f, time: t, a: _a, b: _b).paint(Canvas(rec), size);
        final us = w.elapsedMicroseconds;
        rec.endRecording().dispose();
        final (s, at) = f.at(t);
        for (final p in s.play(at, _a, _b).actors) {
          expect(p.pos.x.isFinite && p.pos.y.isFinite, isTrue);
        }
        worst = math.max(worst, us);
        total += us;
        n++;
      }
      debugPrint('${f.id}: ${f.seconds} s, ${total ~/ n} us, worst $worst us');
    }
  });

  testWidgets('shots', (tester) async {
    final out = Platform.environment['SHOT_DIR']!;
    await tester.runAsync(() async {
      const w = 640.0, h = 290.0;
      final only = Platform.environment['ONLY'];
      for (final f in films) {
        if (only != null && f.id != only) continue;
        // A picture taller than 16384 comes out empty at the bottom.
        const page = 11;
        for (var p = 0; p * page < f.shots.length; p++) {
          final rec = ui.PictureRecorder();
          final c = Canvas(rec);
          final some = f.shots.skip(p * page).take(page).toList();
          for (final (i, s) in some.indexed) {
            for (final (j, k) in [.12, .45, .85].indexed) {
              c.save();
              c.translate(j * w, i * h);
              final before = f.startOf(s);
              FilmPainter(
                film: f,
                time: before + s.seconds * k,
                a: _a,
                b: _b,
              ).paint(c, const Size(w, h));
              c.restore();
            }
          }
          await _save(
            rec.endRecording(),
            (w * 3).round(),
            (h * some.length).round(),
            '$out/film_${f.id}_$p.png',
          );
        }
      }
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      c.drawColor(const Color(0xFFE9E4F2), BlendMode.src);
      for (final (i, m) in AvatarConfig.matchLooks.indexed) {
        for (var k = 0; k < 2; k++) {
          c.save();
          c.translate((i % 7) * 250.0 + k * 115, (i ~/ 7) * 330.0);
          BlockyCharacterPainter(config: m.half(k, k == 0 ? _a : _b))
              .paint(c, const Size(140, 320));
          c.restore();
        }
      }
      await _save(rec.endRecording(), 1750, 660, '$out/match.png');
    });
  }, skip: !_shots);
}
