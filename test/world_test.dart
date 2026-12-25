import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/theme/new_year.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/models/space.dart' show PlacedItem;
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/world/level.dart';
import 'package:huss/features/together/world/places.dart';
import 'package:huss/features/together/world/props.dart';
import 'package:huss/features/together/world/uses.dart';
import 'package:huss/features/together/world/world_painter.dart';

final _shots = Platform.environment['SHOTS'] != null;

void main() {
  final scenes = {for (final l in places) l.id: WorldScene(l)};

  // With the New Year decorations up as well.
  NewYear.today = DateTime(2026, 12, 25);
  final dressed = [for (final l in places) WorldScene(l)];
  NewYear.today = DateTime(2026, 6, 15);

  for (final scene in [...scenes.values, ...dressed]) {
    final level = scene.level;
    final season = dressed.contains(scene) ? ', New Year' : '';
    group('${level.id}$season', () {
      test('every room, exit and useful thing can be walked to', () {
        final from = scene.walk.nearest(level.start);
        expect((from - level.start).distance, lessThan(.5), reason: 'start');
        final bad = <String>[];
        for (final a in scene.areas) {
          if (a.room.ground == Ground.water) continue;
          final p = scene.walk.nearest(a.rect.center, from: from);
          if (!a.rect.contains(p)) bad.add('room ${a.room.id} ends at $p');
        }
        for (final e in level.exits) {
          final p = scene.walk.nearest(e.at, from: from);
          if ((p - e.at).distance > .7) bad.add('exit ${e.label} ends at $p');
        }
        for (final (s, _) in scene.uses) {
          final at = Offset(s.pos.x, s.pos.z);
          final p = scene.walk.nearest(at, from: from);
          final f = (s.footprint() ?? s.footprint(99)!).inflate(1.0);
          if (!f.contains(p)) bad.add('${s.key} ${s.id} ends at $p');
        }
        expect(bad, isEmpty, reason: bad.join('\n'));
      });

      test('exits lead somewhere real, clear of the way back', () {
        final bad = <String>[];
        for (final e in level.exits) {
          final to = scenes[e.to];
          if (to == null) {
            bad.add('no ${e.to}');
            continue;
          }
          final p = to.walk.nearest(e.arrive);
          if ((p - e.arrive).distance > .6) {
            bad.add('${e.label} arrives in something: ${e.arrive} -> $p');
          }
          if (!to.walk.connected(to.level.start, e.arrive)) {
            bad.add('${e.label} arrives shut in');
          }
          for (final b in to.level.exits) {
            if ((b.at - e.arrive).distance < 1.5) {
              bad.add('${e.label} arrives on exit ${b.label}');
            }
          }
          if (!to.level.exits.any((b) => b.to == level.id)) {
            bad.add('no way back from ${e.to}');
          }
        }
        expect(bad, isEmpty, reason: bad.join('\n'));
      });

      test('pieces stay in their rooms and out of each other and doors', () {
        final bad = <String>[];
        for (final a in scene.areas) {
          final solid = <(Standing, Rect)>[];
          for (final s in a.all) {
            if (furnitureFor(s.id) == furnitureFor('plant') &&
                s.id != 'plant') {
              bad.add('unknown model ${s.id}');
            }
            final f = s.footprint(99);
            if (f == null) continue;
            final r = a.rect.inflate(level.outdoors ? 1.2 : .12);
            if (f.left < r.left ||
                f.right > r.right ||
                f.top < r.top ||
                f.bottom > r.bottom) {
              bad.add('${s.key} ${s.id} sticks out: $f of ${a.rect}');
            }
            if (s.model.flat || s.model.wall || s.model.height < .4) continue;
            final low = s.footprint();
            if (low != null) solid.add((s, low.deflate(.05)));
          }
          for (var i = 0; i < solid.length; i++) {
            for (var j = 0; j < i; j++) {
              if (solid[i].$2.overlaps(solid[j].$2)) {
                bad.add(
                  '${solid[i].$1.key} ${solid[i].$1.id} is in '
                  '${solid[j].$1.key} ${solid[j].$1.id}',
                );
              }
            }
          }
        }
        expect(bad, isEmpty, reason: bad.join('\n'));
      });

      test('nothing stands in a doorway or hangs across it', () {
        final bad = <String>[];
        for (final a in scene.areas) {
          for (final d in WorldScene.doorways(a)) {
            for (final s in a.all) {
              if (s.model.flat) continue;
              final f = s.footprint(Line.doorTop - .15);
              if (f != null && f.overlaps(d.deflate(.02))) {
                bad.add('${s.key} ${s.id} is in the door at ${d.center}');
              }
            }
            for (final e in a.room.people) {
              if (d.contains(a.rect.center + Offset(e.x, e.z))) {
                bad.add('${e.id} stands in the door at ${d.center}');
              }
            }
          }
        }
        expect(bad, isEmpty, reason: bad.join('\n'));
      });

      test('things are used from where a hand gets to them', () {
        final from = scene.walk.nearest(level.start), bad = <String>[];
        for (final (s, _) in scene.uses) {
          final p = scene.walk.before(s, from);
          if (scene.walk.gapTo(p, s) >= 1.15 ||
              !scene.walk.reaches(p, s) ||
              !scene.walk.connected(from, p)) {
            bad.add('${s.key} ${s.id} from $p');
          }
        }
        expect(bad, isEmpty, reason: bad.join('\n'));
      });
    });
  }

  test('our own furniture never ends up in a doorway', () {
    for (final scene in [scenes['home']!, scenes['home2']!]) {
      for (final a in scene.areas.where((a) => a.room.yours)) {
        for (final d in WorldScene.doorways(a)) {
          for (final id in ['bed', 'sofa', 'arcade', 'bookshelf', 'frames']) {
            for (var r = 0; r < 4; r++) {
              final (x, y) = WorldScene.fractions(a, d.center);
              final s = scene.stand(
                a,
                PlacedItem(id: id, x: x, y: y, r: r, room: a.room.id),
              );
              final f = s.footprint(Line.doorTop - .15)!;
              final why = '$id turned $r in ${a.room.id} at ${d.center}';
              for (final other in WorldScene.doorways(a)) {
                expect(f.overlaps(other.deflate(.03)), isFalse, reason: why);
              }
              expect(a.rect.inflate(.01).contains(f.center), isTrue);
            }
          }
        }
      }
    }
  });

  test('lights and flags on a string stay on their wall, off the doors', () {
    final scene = WorldScene(places.first);
    for (final a in scene.areas.where((a) => a.room.yours)) {
      for (final id in ['fairy', 'bunting']) {
        for (final (x, y) in [
          (0.0, .02), (1.0, .02), (.02, .0), (.98, 1.0), // corners
          (.0, .7), (1.0, .7), (.5, 1.0), (.5, .0),
        ]) {
          final s = scene.stand(
            a,
            PlacedItem(id: id, x: x, y: y, room: a.room.id),
          );
          final r = a.rect.inflate(.01), why = '$id at $x,$y in ${a.room.id}';
          for (final b in s.model.boxes) {
            for (final c in [V3(b.x0, 0, b.z0), V3(b.x1, 0, b.z1)]) {
              final w = s.world(c);
              expect(
                w.x >= r.left &&
                    w.x <= r.right &&
                    w.z >= r.top &&
                    w.z <= r.bottom,
                isTrue,
                reason: '$why sticks out',
              );
            }
          }
        }
      }
    }
  });

  test('every use has a model and every place is on the way', () {
    for (final id in usesOf.keys) {
      expect(
        worldModels.containsKey(id) ||
            !identical(furnitureFor(id), furnitureFor('plant')),
        isTrue,
        reason: id,
      );
    }
    final seen = <String>{'home'}, todo = ['home'];
    while (todo.isNotEmpty) {
      for (final e in placeById(todo.removeLast()).exits) {
        if (seen.add(e.to)) todo.add(e.to);
      }
    }
    expect(seen, {for (final l in places) l.id});
  });

  testWidgets('shots', (tester) async {
    final out = Platform.environment['SHOT_DIR']!;
    final only = Platform.environment['ONLY']?.split(',');
    tester.view.physicalSize = const ui.Size(1600, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final level in places) {
      if (only != null && !only.contains(level.id)) continue;
      final scene = WorldScene(level);
      final turn = double.parse(Platform.environment['YAW'] ?? '.25');
      final spots = [
        for (final a in scene.areas)
          if (a.room.ground != Ground.water) (a.room.id, a.rect.center),
      ];
      for (final (name, c) in spots) {
        final p = scene.walk.nearest(c, from: level.start);
        final dark = name.hashCode.isEven && level.id != 'home';
        final cam = RoomCamera(
          yaw: turn,
          pitch: level.pitch,
          dist: level.distance,
          target: V3(p.dx, 1.3, p.dy),
        );
        for (final l in scene.lines) {
          l.aim(cam.eye, p, 1);
        }
        scene.clearView(cam.eye, p, 1);
        final key = GlobalKey();
        final clock = Stopwatch()..start();
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: RepaintBoundary(
              key: key,
              child: CustomPaint(
                size: const ui.Size(1600, 720),
                painter: WorldPainter(
                  scene: scene,
                  camera: cam,
                  focus: p,
                  actors: [
                    Actor(
                      config: AvatarConfig.defaults,
                      pos: V3(p.dx, 0, p.dy),
                      facing: .4,
                    ),
                  ],
                  bodies: level.motion?.call().at(12, .016, [p]) ?? const [],
                  accent: const Color(0xFFFF8FC8),
                  dark: dark,
                ),
              ),
            ),
          ),
        );
        final first = clock.elapsedMicroseconds;
        await tester.runAsync(() async {
          final b =
              key.currentContext!.findRenderObject() as RenderRepaintBoundary;
          final img = await b.toImage();
          final data = await img.toByteData(format: ui.ImageByteFormat.png);
          File('$out/${level.id}_$name.png')
              .writeAsBytesSync(data!.buffer.asUint8List());
        });
        debugPrint('${level.id}/$name first ${first ~/ 1000} ms');
      }
    }
  }, skip: !_shots);

  test('frame cost', () {
    for (final level in places) {
      final scene = scenes[level.id]!;
      final p = level.start;
      var worst = 0, total = 0, n = 0;
      for (var i = 0; i < 40; i++) {
        final cam = RoomCamera(
          yaw: math.sin(i / 6) * .5,
          pitch: level.pitch,
          dist: level.distance,
          target: V3(p.dx, 1.3, p.dy),
        );
        for (final l in scene.lines) {
          l.aim(cam.eye, p, .2);
        }
        final rec = ui.PictureRecorder();
        final w = Stopwatch()..start();
        WorldPainter(
          scene: scene,
          camera: cam,
          focus: p,
          actors: [
            Actor(config: AvatarConfig.defaults, pos: V3(p.dx, 0, p.dy)),
            Actor(config: AvatarConfig.defaults, pos: V3(p.dx + 1, 0, p.dy)),
          ],
          accent: const Color(0xFFFF8FC8),
          dark: false,
        ).paint(ui.Canvas(rec), const ui.Size(900, 410));
        final us = w.elapsedMicroseconds;
        rec.endRecording().dispose();
        if (i > 15) {
          total += us;
          n++;
          worst = math.max(worst, us);
        }
      }
      debugPrint('${level.id}: ${total ~/ n} us, worst $worst us');
    }
  });
}
