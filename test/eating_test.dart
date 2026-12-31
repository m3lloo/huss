// Food in our little world: two of something, giving one away, eating it bite
// by bite, and a dish that is brought to the table.
import 'dart:ui' show Offset, Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/domain/world_life.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/world/eating.dart';
import 'package:huss/features/together/world/food.dart';
import 'package:huss/features/together/world/level.dart';
import 'package:huss/features/together/world/places.dart';
import 'package:huss/features/together/world/steps.dart';
import 'package:huss/features/together/world/world_screen.dart';

import 'fakes/open_app.dart';

const wide = Size(851, 393);
const _home = '/together/u2/home';

void main() {
  group('eating', () {
    test('goes bite by bite until nothing but the plate is left', () {
      for (final d in [
        for (final m in menus)
          for (final d in m) d.id,
        for (final r in recipes) r.dish,
      ]) {
        final n = Eating.mouthfulsOf(d);
        expect(Eating.eatenAt(d, 0), 0, reason: d);
        expect(Eating.eatenAt(d, Eating.secondsOf(d)), 1, reason: d);
        var last = 999;
        for (var i = 0; i <= n; i++) {
          final left = mealFor(d).left(i / n).boxes.length;
          expect(left, lessThan(last), reason: '$d after $i bites');
          last = left;
        }
        expect(last, mealFor(d).dish.length, reason: d);
      }
    });

    test('takes less than a quarter of a minute', () {
      for (final m in menus) {
        for (final d in m) {
          expect(Eating.secondsOf(d.id), inInclusiveRange(5, 15));
        }
      }
    });

    test('the hand is at the mouth when it opens, and down in between', () {
      for (final d in ['burger', 'lemonade']) {
        final bite = Eating.actAt(d, 1.6 + .5);
        expect(bite.up, greaterThan(.9));
        expect(Eating.actAt(d, 1.6).up, lessThan(.05));
        expect(Eating.actAt(d, 99).up, 0);
      }
    });

    test('hands: right first, both at most, and none is lost on the way', () {
      final h = Hands();
      expect(h.code, '');
      expect(h.take('icecream'), isTrue);
      expect(h.take('candy'), isTrue);
      expect(h.take('soda'), isFalse);
      expect(Hands.of(h.code).code, h.code);
      expect((h.toEat, h.toGive), (0, 1));
      expect(h.drop(0), 'icecream');
      expect((h.toEat, h.toGive), (1, 1));
      expect(Hands.of(h.code).left, 'candy');
      expect(Hands.of('nonsense,,,').empty, isTrue);
      final s = Footstep.decode(
        Footstep(level: 'fair', at: 5, hands: h.code, eats: 9).encode('a'),
        'a',
      )!;
      expect((s.hands, s.eats), (h.code, 9));
    });

    test('for two costs a coin less than twice one', () {
      final ice = iceMenu.first, sushi = hiromitsuMenu.first;
      expect(ice.priceFor(two: true), ice.price * 2 - 1);
      expect(sushi.priceFor(two: true), sushi.price);
    });
  });

  group('an arm', () {
    Actor person(
      int body, {
      double left = 0,
      double right = 0,
      double sit = 0,
    }) => Actor(
      config: AvatarConfig(body: body),
      pos: const V3(0, 0, 0),
      holdLeft: left,
      holdRight: right,
      sit: sit,
    );

    test('brings the hand to the chest and to the mouth', () {
      for (final body in [0, 1, 2]) {
        for (final left in [true, false]) {
          Actor at(double h) =>
              person(body, left: left ? h : 0, right: left ? 0 : h);
          final low = at(0).palm(left: left);
          final chest = at(1).palm(left: left), lips = at(2).palm(left: left);
          expect(low.y, lessThan(1.2));
          expect(chest.y, inInclusiveRange(1.3, 1.7));
          expect(chest.z, greaterThan(.4));
          expect(lips.y, greaterThan(1.95));
          expect(lips.x.abs(), lessThan(.15));
          // The other hand hangs as before.
          expect(at(2).palm(left: !left).y, closeTo(low.y, .05));
        }
      }
    });

    test('ends at the hand, whatever it holds', () {
      for (var h = .1; h <= 2; h += .1) {
        final a = person(2, right: h);
        final hand = a.palm(left: false);
        var near = 9.0;
        for (final q in a.faces(null)) {
          for (var i = 0; i < q.pts.length; i += 3) {
            final p = V3(q.pts[i], q.pts[i + 1], q.pts[i + 2]);
            near = near < (p - hand).length ? near : (p - hand).length;
          }
        }
        expect(near, lessThan(.42), reason: 'holding $h');
      }
    });
  });

  test('the chef can walk to every table, in good time', () {
    for (final (level, who) in [('hiromitsu', 'chef'), ('cafe', 'barista')]) {
      final scene = WorldScene(placeById(level));
      final area = scene.areas.firstWhere(
        (a) => a.room.people.any((p) => p.id == who),
      );
      final e = area.room.people.firstWhere((p) => p.id == who);
      final spot = area.rect.center + Offset(e.x, e.z);
      final tables = [
        for (final a in scene.areas)
          for (final s in a.all)
            if (s.id == 'chabudai' || s.id == 'roundtable') s,
      ];
      expect(tables, isNotEmpty);
      for (final t in tables) {
        final at = Offset(t.pos.x, t.pos.z);
        final to = scene.walk.nearest(
          at + const Offset(0, 1.7),
          from: scene.level.start,
        );
        final way = scene.walk.path(spot, to);
        expect(way, isNotEmpty);
        expect((way.last - at).distance, lessThan(2.6), reason: t.key);
        final w = Waiter(area, e, spot, way, at);
        var time = 0.0;
        while (!w.served) {
          w.tick(1 / 60);
          time += 1 / 60;
          expect(time, lessThan(6.5));
        }
        expect((w.pos - at).distance, lessThan(2.6));
        w.thanked();
        while (!w.gone) {
          w.tick(1 / 60);
          time += 1 / 60;
          expect(time, lessThan(14));
        }
        expect((w.pos - spot).distance, lessThan(.05));
      }
    }
  });

  group('in the world', () {
    setUp(fakePhone);
    setUpAll(loadFonts);

    Future<void> rich(Huss h) async => h.space.space = const Space(coins: 200);

    Future<(Huss, WorldScreenState)> both(
      WidgetTester tester,
      String level,
      Offset at,
    ) async {
      final h = await openApp(
        tester,
        _home,
        wide,
        online: true,
        before: (h) async {
          await rich(h);
          await h.bobbyIn(level, at: at);
        },
      );
      final s = screenOf(tester);
      await s.travelTo(tester, level);
      return (h, s);
    }

    Future<void> open(
      WidgetTester tester,
      WorldScreenState s,
      String id,
    ) async {
      final u = s.scene.uses.firstWhere((u) => u.$1.id == id);
      s.useForTest(u.$1, u.$2);
      await wait(tester, 1);
    }

    testWidgets('ice cream for two: one is given away, both eat', (
      tester,
    ) async {
      final (h, s) = await both(tester, 'fair', const Offset(2, 7));
      await open(tester, s, 'icecart');
      await shot(tester, 'f_menu');
      await tester.tap(find.text('Just me'));
      await wait(tester, .3);
      expect(find.text('Double scoop'), findsOneWidget);
      await tester.tap(find.text('For two'));
      await wait(tester, .3);
      await tester.tap(find.bySemanticsLabel(RegExp('^Order Double scoop x2')));
      await wait(tester, 1);
      expect(s.me.hands.count, 2);
      // On some days a snack for two is one of the jobs, which pays too.
      final done = WorldLife.decode(h.space.live['life']?.data).done.length;
      final coins = 200 - (2 * 3 - 1) + done * taskCoins;
      expect(h.space.space.coins, coins);
      await shot(tester, 'f_two');
      // No room for a third.
      await open(tester, s, 'candystall');
      await tester.tap(
        find.bySemanticsLabel(RegExp('^Order Pink candy')).first,
      );
      await wait(tester, .5);
      expect(find.textContaining('hands are full'), findsOneWidget);
      expect(h.space.space.coins, coins);
      s.backForTest();
      await wait(tester, .5);

      await tester.tap(find.text('Give one to Bobby'));
      for (var i = 0; i < 80 && s.you.hands.empty; i++) {
        await wait(tester, .1);
        if (i % 4 == 0) await shot(tester, 'f_give$i');
      }
      expect(s.me.hands.code, 'icecream,');
      expect(s.you.hands.right, 'icecream');
      expect(h.space.live['room']!.data, contains('give'));
      await wait(tester, .5);
      // Bobby starts too, on their own phone.
      final from = Footstep.decode(h.space.live['where']!.data, 'u2')!;
      await h.space.setLive(
        '',
        'where',
        Footstep(
          level: 'fair',
          at: from.at + 1000,
          pos: s.you.pos,
          hands: 'icecream,',
          eats: SharedClock.ms,
        ).encode('u2'),
      );
      await tester.tap(find.text('Eat it'));
      await wait(tester, .8);
      expect(s.me.eating, isNotNull);
      expect(s.you.eating, isNotNull);
      await shot(tester, 'f_bite');
      await wait(tester, 4);
      await shot(tester, 'f_half');
      await wait(tester, 9);
      expect(s.me.hands.empty, isTrue);
      expect(s.me.eating, isNull);
      expect(s.you.hands.empty, isTrue);
      expect(find.text('Eat it'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Bobby gives me a drink, and I drink it on a bench', (
      tester,
    ) async {
      final (h, s) = await both(tester, 'fair', const Offset(1.4, 8.4));
      await h.bobbyDoes({
        'k': 'give',
        'd': 'lemonade',
        'h': 0,
        'mx': s.me.pos.dx + 1.2,
        'mz': s.me.pos.dy,
        'l': 'fair',
      });
      await wait(tester, 2.5);
      expect(s.me.hands.right, 'lemonade');
      final bench = s.scene.uses.firstWhere((u) => u.$1.id == 'parkbench');
      s.useForTest(bench.$1, bench.$2);
      await wait(tester, 1);
      await tester.tap(find.text('Drink it'));
      await wait(tester, .9);
      await shot(tester, 'f_drink');
      await wait(tester, 13);
      expect(s.me.hands.empty, isTrue);
      expect(s.me.busy, isNotNull, reason: 'still on the bench');
      // Given while I look at the map: not lost.
      await tester.tap(find.bySemanticsLabel('Map'));
      await wait(tester, 1);
      await h.bobbyDoes({'k': 'give', 'd': 'churro', 'h': 0, 'l': 'fair'});
      await wait(tester, 1);
      expect(s.me.hands.right, 'churro');
    });

    testWidgets('a gift that took minutes to get here is not lost', (
      tester,
    ) async {
      final (h, s) = await both(tester, 'fair', const Offset(1.4, 8.4));
      await h.bobbyDoes({
        'k': 'give',
        'd': 'churro',
        'h': 0,
        'l': 'fair',
        'n': DateTime.now().millisecondsSinceEpoch - 5 * 60000,
      });
      await wait(tester, 2.5);
      expect(s.me.hands.right, 'churro');
    });

    testWidgets('Hiromitsu brings the dish, is thanked, and we eat', (
      tester,
    ) async {
      final (h, s) = await both(tester, 'hiromitsu', const Offset(0, 4));
      await open(tester, s, 'sushibar');
      await shot(tester, 'f_hiromitsu');
      await tester.tap(find.text('Noodles'));
      await wait(tester, .5);
      expect(find.text('Sushi for two'), findsNothing);
      await tester.tap(find.bySemanticsLabel(RegExp('^Order Hiromitsu ramen')));
      await wait(tester, .6);
      expect(s.me.busy, isNotNull);
      expect(s.you.busy, isNotNull);
      expect(worldOf(tester).actors, hasLength(3), reason: 'the chef comes');
      for (var i = 0; i < 12 && !s.story.playing; i++) {
        await shot(tester, 'f_serve$i');
        await wait(tester, .5);
      }
      expect(s.story.playing, isTrue);
      expect(s.story.text, contains('Hiromitsu ramen'));
      await wait(tester, 1);
      await shot(tester, 'f_thanks');
      while (s.story.playing) {
        s.story.tap();
        await wait(tester, .2);
      }
      await wait(tester, .6);
      await shot(tester, 'f_bow');
      expect(h.space.live['room']!.data, contains('meal'));
      await tester.tap(find.text('Eat together'));
      await wait(tester, .8);
      expect(h.space.live['room']!.data, contains('eat'));
      await shot(tester, 'f_eating');
      await wait(tester, 5);
      await shot(tester, 'f_eating2');
      await wait(tester, 7);
      expect(s.story.playing, isTrue, reason: 'a few words after it');
      await shot(tester, 'f_eaten');
      s.story.finish();
      await wait(tester, 1);
      expect(worldOf(tester).actors, hasLength(2), reason: 'the chef is back');
      expect(s.me.busy, isNotNull);
      await tester.tap(find.text('Get up'));
      await wait(tester, 1);
      expect(s.me.busy, isNull);
      // And the other way round: Bobby pays, and starts first.
      final table = s.scene.areas
          .expand((a) => a.all)
          .firstWhere((t) => t.id == 'chabudai')
          .key;
      await h.bobbyDoes({
        'k': 'meal',
        'd': 'dango',
        'l': 'hiromitsu',
        't': table,
      });
      await wait(tester, 1);
      expect(s.me.busy, isNotNull);
      await h.bobbyDoes({'k': 'eat', 'l': 'hiromitsu', 't': table});
      await wait(tester, 1.2);
      expect(s.story.playing, isFalse);
      await shot(tester, 'f_treat');
      // Off in the middle of it.
      s.walkForTest(const Offset(-4, 6));
      await wait(tester, 2);
      expect(s.me.busy, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dinner at home by myself', (tester) async {
      final h = await openApp(
        tester,
        _home,
        wide,
        before: (h) async {
          await rich(h);
          await h.space.editLive(
            '',
            'life',
            (_) => const WorldLife(
              pantry: {'spaghetti': 1, 'beef': 1, 'tomato': 1},
            ).encode(),
          );
        },
      );
      final s = screenOf(tester);
      await open(tester, s, 'stove');
      await shot(tester, 'f_kitchen');
      await tester.tap(
        find.bySemanticsLabel(RegExp('^Cook Spaghetti and meatballs')),
      );
      await wait(tester, 1.5);
      expect(s.story.playing, isTrue);
      s.story.finish();
      await wait(tester, .5);
      // On a day whose tasks bring enough, a new level is told first.
      for (var i = 0; i < 4 && s.story.playing; i++) {
        s.story.finish();
        await wait(tester, .5);
      }
      await tester.tap(find.text('Eat'));
      await wait(tester, 3.4);
      await shot(tester, 'f_home');
      await wait(tester, 9);
      s.story.finish();
      await wait(tester, .5);
      expect(tester.takeException(), isNull);
      expect(h.space.space.coins, greaterThan(199));
    });
  });
}
