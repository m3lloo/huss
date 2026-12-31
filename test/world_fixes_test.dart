// Things that once went wrong in "Our little world" and must stay fixed.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/graphics/solid.dart';
import 'package:huss/core/graphics/solid.dart' show V3;
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/domain/world_life.dart';
import 'package:huss/features/together/games/solo/solo_screens.dart';
import 'package:huss/features/together/games/together_games.dart';
import 'package:huss/features/together/games/ttt_screen.dart';
import 'package:huss/features/together/room/room_choreo.dart' show headingOf;
import 'package:huss/features/together/world/cinema.dart';
import 'package:huss/features/together/world/films.dart';
import 'package:huss/features/together/world/level.dart';
import 'package:huss/features/together/world/photobooth.dart';
import 'package:huss/features/together/world/places.dart';
import 'package:huss/features/together/world/uses.dart';
import 'package:huss/features/together/world/whereabouts.dart';
import 'package:huss/features/together/world/world_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/open_app.dart';

const wide = Size(851, 393);
const _home = '/together/u2/home';

extension on Standing {
  Offset get floor => Offset(pos.x, pos.z);
}

void main() {
  setUp(fakePhone);
  setUpAll(loadFonts);

  (Standing, Use) find1(WorldScreenState s, String id) =>
      s.scene.uses.firstWhere((u) => u.$1.id == id);

  /// The two of us in [level].
  Future<(Huss, WorldScreenState)> both(
    WidgetTester tester,
    String level, {
    Offset at = Offset.zero,
  }) async {
    final h = await openApp(
      tester,
      _home,
      wide,
      online: true,
      before: (h) async {
        h.space.space = const Space(coins: 200);
        await h.bobbyIn(level, at: at);
      },
    );
    final s = screenOf(tester);
    if (level != s.scene.level.id) await s.travelTo(tester, level);
    await wait(tester, 1);
    return (h, s);
  }

  testWidgets('my partner can sit down in the cinema first', (tester) async {
    final (h, s) = await both(tester, 'cinema');
    final (seat, _) = find1(s, 'cineseat');
    await h.bobbyIn('cinema', at: seat.floor, doing: '${seat.key}|0');
    await wait(tester, 1);
    expect(tester.takeException(), isNull);
    expect(s.you.busy, isNotNull);
    expect(worldOf(tester).actors[1].sit, 1);
  });

  testWidgets('two on the same seat: one moves over', (tester) async {
    final (h, s) = await both(tester, 'fair');
    final (wheel, use) = find1(s, 'wheelbase');
    s.useForTest(wheel, use);
    await wait(tester, 1);
    final seat = s.me.busy!.seat;
    // They had not heard of me when they chose.
    await h.bobbyIn('fair', at: wheel.floor, doing: '${wheel.key}|$seat');
    await wait(tester, .5);
    expect(s.you.busy!.seat, seat);
    expect(s.me.busy!.seat, seat ^ 1);
    expect(h.space.live['pos']!.data, contains('|${seat ^ 1}'));
    final [me, you] = worldOf(tester).actors.take(2).toList();
    // They ride side by side, not in each other.
    expect(me.stage, isNotNull);
    expect((me.pos - you.pos).length, closeTo(2.36, .05));
    // The talk up there begins after a while.
    await wait(tester, 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no walking on after a door or a talk took the stick away', (
    tester,
  ) async {
    await openApp(tester, _home, wide);
    final s = screenOf(tester);
    final thumb = await tester.startGesture(const Offset(72, 320));
    await thumb.moveBy(const Offset(0, -40));
    await wait(tester, .3);
    await s.travelTo(tester, 'beach');
    final at = s.me.pos;
    await wait(tester, 1.5);
    expect((s.me.pos - at).distance, lessThan(.05));
    await thumb.up();
  });

  for (final behind in [false, true]) {
    testWidgets(
      'still going out after the door, camera ${behind ? 'behind' : 'ahead'}',
      (tester) async {
        await openApp(tester, _home, wide);
        final s = screenOf(tester);
        if (behind) {
          // Half way round, so that up on the stick is out of the house.
          await tester.dragFrom(const Offset(200, 200), const Offset(449, 0));
          await wait(tester, 2);
        }
        final out = s.scene.level.exits.firstWhere((e) => e.to == 'town');
        // Straight at the door, the way the stick points on the screen.
        final yaw = worldOf(tester).camera.yaw + (behind ? math.pi : 0);
        s.me.pos = out.at - Offset(math.sin(yaw), math.cos(yaw)) * 2;
        final push = Offset(0, behind ? -40 : 40);
        for (var i = 0; i < 2; i++) {
          final thumb = await tester.startGesture(const Offset(72, 320));
          await thumb.moveBy(push);
          await wait(tester, 2.2);
          await thumb.up();
          s.story.finish();
          await wait(tester, .3);
          expect(s.scene.level.id, 'town', reason: 'push ${i + 1}');
        }
        // On down the street, away from our door.
        final door = s.scene.level.exits.firstWhere((e) => e.to == 'home');
        expect(s.me.pos.dy - door.at.dy, greaterThan(3));
      },
    );
  }

  testWidgets('the camera goes all the way round in the street', (
    tester,
  ) async {
    await openApp(tester, _home, wide);
    final s = screenOf(tester);
    await s.travelTo(tester, 'town');
    final from = worldOf(tester).camera.yaw;
    await tester.dragFrom(const Offset(200, 200), const Offset(449, 0));
    await wait(tester, 2);
    final now = worldOf(tester);
    expect((now.camera.yaw - from).abs(), greaterThan(2.6));
    // Our house is now between the camera and me: it makes way.
    final house = s.scene.areas
        .expand((a) => a.all)
        .firstWhere((x) => x.id == 'fhome');
    expect(house.seen, 0);
  });

  WorldLife lifeOf(Huss h) => WorldLife.decode(h.space.live['life']?.data);

  /// Tickets for [film], from [seat].
  Future<void> tickets(
    WidgetTester tester,
    WorldScreenState s,
    Standing seat, {
    String film = 'Jump Then Fall',
  }) async {
    s.useForTest(seat, usesOf['cineseat']!);
    await wait(tester, .6);
    final row = find.bySemanticsLabel(RegExp('Tickets for $film'));
    await tester.dragUntilVisible(
      row,
      find.byType(ListView).last,
      const Offset(0, -80),
    );
    await wait(tester, .4);
    await tester.tap(row);
    await wait(tester, 1.5);
  }

  testWidgets('alone a film can be had, but it waits for the other one', (
    tester,
  ) async {
    final h = await openApp(
      tester,
      _home,
      wide,
      online: true,
      before: (h) async => h.space.space = const Space(coins: 200),
    );
    final s = screenOf(tester);
    await s.travelTo(tester, 'cinema');
    final (seat, _) = find1(s, 'cineseat');
    await tickets(tester, s, seat, film: 'The Last');
    expect(tester.widget<CinemaView>(find.byType(CinemaView)).film.id, 'star');
    expect(h.space.space.coins, 200 - ticketPrice);
    expect(find.textContaining('when Bobby sits here too'), findsOneWidget);
    await tester.tap(find.text('I am ready'));
    await wait(tester, 6);
    expect(lifeOf(h).ticket!.ready, {'u1'});
    expect(lifeOf(h).ticket!.start, 0);
    await shot(tester, 'w_stage_alone');
    s.backForTest();
    await wait(tester, 1);
    expect(find.byType(CinemaView), findsNothing);
    expect(lifeOf(h).ticket!.ready, isEmpty, reason: 'gone is not ready');
    expect(lifeOf(h).ticket!.film, 'star', reason: 'the ticket stays good');
    expect(tester.takeException(), isNull);
  });

  for (final film in films) {
    testWidgets('${film.name}: ready together, paused, and on again', (
      tester,
    ) async {
      addTearDown(() => SharedClock.skew = Duration.zero);
      final (h, s) = await both(tester, 'cinema');
      final seats = [
        for (final a in s.scene.areas)
          for (final x in a.all)
            if (x.id == 'cineseat') x,
      ];
      Future<void> sits(bool on) => h.bobbyIn(
        'cinema',
        at: seats.last.floor,
        doing: on ? '${seats.last.key}|0' : '',
      );
      Future<void> bobby(WorldLife Function(WorldLife w) change) =>
          h.space.setLive('', 'life', change(lifeOf(h)).encode());
      Future<void> bobbyReady() =>
          bobby((w) => Life.ready(w, todayKey(), film.id, 'u2').life);
      // The film goes by the real clock, which hardly moves in a test.
      Future<void> pass(int seconds) async {
        SharedClock.skew += Duration(seconds: seconds);
        await wait(tester, .3);
      }

      Ticket ticket() => lifeOf(h).ticket!;
      final ready = find.text('I am ready');

      await tickets(tester, s, seats.first, film: film.name);
      expect(find.textContaining('when Bobby sits here too'), findsOneWidget);
      await sits(true);
      await wait(tester, 1);
      expect(find.text('It begins when you are both ready.'), findsOneWidget);
      if (film == films.first) await shot(tester, 'w_stage');
      await tester.tap(ready);
      await wait(tester, 2);
      expect(ticket().idle, isTrue);
      expect(ticket().ready, {'u1'});
      if (film == films.first) await shot(tester, 'w_stage_me');

      await bobbyReady();
      await wait(tester, .5);
      expect(ticket().idle, isFalse);
      expect(find.text('Both ready!'), findsOneWidget);
      await pass(2);
      if (film == films.first) await shot(tester, 'w_stage_count');
      await pass(3);
      expect(find.text('Both ready!'), findsNothing);
      expect(ready, findsNothing);
      await pass(60);

      // A moment out of sight is nothing; longer stops it where Bobby left.
      await sits(false);
      await wait(tester, 5);
      expect(ticket().idle, isFalse);
      await wait(tester, 5);
      expect(find.text('Bobby left'), findsOneWidget);
      expect(find.textContaining('paused at 1:0'), findsOneWidget);
      final stood = ticket().held!;
      expect(stood, inInclusiveRange(60000, 66000));
      if (film == films.first) await shot(tester, 'w_stage_left');
      await pass(300);
      expect(ticket().held, stood);

      await sits(true);
      await wait(tester, 2);
      expect(find.text('Bobby is back'), findsOneWidget);
      expect(ticket().idle, isTrue, reason: 'not before Bobby is ready');
      await bobbyReady();
      await wait(tester, .5);
      await pass(5);
      expect(
        ticket().at(SharedClock.ms),
        inInclusiveRange(stood, stood + 4000),
      );

      expect(find.text('Bobby is back'), findsNothing);
      expect(find.textContaining('paused at'), findsNothing);
      expect(find.text('Ready'), findsNothing, reason: 'nothing over the film');

      // Now I leave, with the button. It stops for Bobby at once.
      await tester.tap(find.bySemanticsLabel('Show the buttons'));
      await wait(tester, .5);
      await tester.tap(find.bySemanticsLabel('Leave the film'));
      await wait(tester, 1);
      expect(find.byType(CinemaView), findsNothing);
      expect((ticket().gone, ticket().idle), ('u1', true));
      expect(ticket().held, greaterThanOrEqualTo(stood));
      expect(s.me.busy, isNull);

      // And come back to the same scene, for no more coins.
      final coins = h.space.space.coins;
      s.useForTest(seats.first, usesOf['cineseat']!);
      await wait(tester, 1.5);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(h.space.space.coins, coins);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('one cinema seat never holds the two of us', (tester) async {
    final (h, s) = await both(tester, 'cinema');
    final (seat, _) = find1(s, 'cineseat');
    // Bobby is in the seat I choose: I get another one.
    await h.bobbyIn('cinema', at: seat.floor, doing: '${seat.key}|0');
    await wait(tester, 1);
    await tickets(tester, s, seat);
    await wait(tester, 2);
    expect(s.me.busy!.on.id, 'cineseat');
    expect(s.me.busy!.on.key, isNot(seat.key));
    expect(find.byType(CinemaView), findsOneWidget);

    // Bobby sat down in mine before hearing of me: I move, the film goes on.
    final mine = s.me.busy!.on;
    await h.bobbyIn('cinema', at: mine.floor, doing: '${mine.key}|0');
    await wait(tester, 12);
    expect(s.me.busy!.on.id, 'cineseat');
    expect(s.me.busy!.on.key, isNot(mine.key));
    expect(h.space.live['pos']!.data, contains(s.me.busy!.on.key));
    expect(find.byType(CinemaView), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a film asks to be seen online first', (tester) async {
    final (h, s) = await both(tester, 'cinema');
    h.settings.setShowOnline(false);
    final (seat, _) = find1(s, 'cineseat');
    await tickets(tester, s, seat);
    expect(find.byType(CinemaView), findsNothing);
    expect(find.textContaining('Show when I am online'), findsOneWidget);
    h.settings.setShowOnline(true);
    s.useForTest(seat, usesOf['cineseat']!);
    await wait(tester, 1);
    expect(find.byType(CinemaView), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the head turns to my partner calmly, never in jerks', (
    tester,
  ) async {
    final (h, s) = await both(tester, 'beach');
    final spot = s.scene.level.start;
    await h.bobbyIn('beach', at: spot);
    await wait(tester, 3);
    final heads = <double>[];
    Future<void> watch(double seconds) async {
      for (var i = 0; i < seconds * 60; i++) {
        await tester.pump(const Duration(microseconds: 16667));
        heads.add(worldOf(tester).actors.first.turn);
      }
    }

    double jerk() =>
        [for (var i = 1; i < heads.length; i++) (heads[i] - heads[i - 1]).abs()]
            .reduce(math.max);

    // Past them and back, close by all the time.
    final by = s.you.pos;
    for (final side in [1.4, -1.4, 1.4]) {
      s.me.way = [by + Offset(side, 1.2)];
      await watch(1.6);
    }
    expect(jerk(), lessThan(.12));
    // Standing there, it does look at them.
    await watch(2);
    expect(heads.last.abs(), greaterThan(.2));

    // Right behind my back it stays on the side it is on.
    heads.clear();
    for (var i = 0; i < 40; i++) {
      s.me.face = headingOf(s.me.pos, by) + math.pi + (i.isEven ? .02 : -.02);
      await watch(.05);
    }
    expect(jerk(), lessThan(.12));
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving during a hug leaves the hug behind', (tester) async {
    final (_, s) = await both(tester, 'home', at: const Offset(6.4, -5));
    await tester.tap(find.bySemanticsLabel('Together'));
    await wait(tester, .6);
    await tester.tap(find.bySemanticsLabel('Hug'));
    await wait(tester, 4);
    await s.travelTo(tester, 'beach');
    final at = s.me.pos;
    await wait(tester, 7);
    expect((s.me.pos - at).distance, lessThan(.05));
    expect(tester.takeException(), isNull);
  });

  testWidgets('my own steps do not restart what my partner does', (
    tester,
  ) async {
    final (h, s) = await both(tester, 'town');
    final (swings, _) = find1(s, 'swings');
    await h.bobbyIn('town', at: swings.floor, doing: '${swings.key}|0');
    await wait(tester, .5);
    final since = s.you.since;
    expect(s.you.busy, isNotNull);
    // The same message once more, as after a connection that was gone.
    await h.space.setLive('', 'where', h.space.live['where']!.data);
    await wait(tester, .5);
    expect(s.you.since, since);
  });

  testWidgets('the swings stay whole and carry whoever is on them', (
    tester,
  ) async {
    final (h, s) = await both(tester, 'town');
    final (swings, use) = find1(s, 'swings');
    s.useForTest(swings, use);
    await wait(tester, 6);

    /// How far I am from the nearest of the two seats, and where I am.
    (double, V3) mine() {
      final w = worldOf(tester), at = w.actors.first.pos;
      final far = w.bodies
          .where((b) => b.x1 - b.x0 < 2.4 && b.z1 - b.z0 < 4)
          .map(
            (b) => math.max(
              math.max(b.x0 - at.x, at.x - b.x1),
              math.max(b.z0 - at.z, at.z - b.z1),
            ),
          )
          .reduce(math.min);
      return (far, at);
    }

    final path = <V3>[];
    for (var i = 0; i < 12; i++) {
      SharedClock.skew += const Duration(milliseconds: 270);
      await wait(tester, .1);
      final (far, at) = mine();
      expect(far, lessThan(.1));
      expect(swings.seen, 1);
      path.add(at);
    }
    // Well over a metre from front to back.
    final z = path.map((p) => p.z);
    expect(z.reduce(math.max) - z.reduce(math.min), greaterThan(1.2));
    await tester.tap(find.text('Get up'));
    await wait(tester, 1);

    // I stand behind a post, so it is between me and the camera. With my
    // partner on one they still do not fade.
    s.me.pos = swings.floor + const Offset(-2.5, -1.4);
    await wait(tester, 3);
    expect(swings.between(s.camera.eye, s.me.pos), isTrue);
    expect(swings.seen, lessThan(.1));
    await h.bobbyIn('town', at: swings.floor, doing: '${swings.key}|0');
    await wait(tester, 1.5);
    expect(s.you.busy, isNotNull);
    expect(swings.seen, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without a seat they are where they say they are', (
    tester,
  ) async {
    final (h, s) = await both(tester, 'beach');
    final (rod, _) = find1(s, 'fishrod');
    final spot = s.scene.walk.nearest(rod.floor + const Offset(0, 1.4));
    await h.bobbyIn('beach', at: spot, doing: '${rod.key}|0');
    await wait(tester, .3);
    expect((s.you.pos - spot).distance, lessThan(.05));
  });

  testWidgets('a sleeper leaves me my side of the bed', (tester) async {
    await openApp(tester, _home, wide);
    final s = screenOf(tester);
    final (bed, use) = s.scene.uses.firstWhere((u) => u.$1.id == bedId);
    s.useForTest(bed, use);
    await wait(tester, 1);
    expect(s.me.busy!.seat, isNot(s.you.busy!.seat));
  });

  bool canStart(WidgetTester tester) => tester
      .widget<FilledButton>(
        find.ancestor(
          of: find.textContaining('Start,'),
          matching: find.bySubtype<FilledButton>(),
        ),
      )
      .enabled;

  testWidgets('the photobooth takes a strip of just me', (tester) async {
    final h = await openApp(
      tester,
      _home,
      wide,
      before: (h) async => h.space.space = const Space(coins: 200),
    );
    final s = screenOf(tester);
    await s.travelTo(tester, 'mall');
    final (booth, use) = find1(s, 'photobooth');
    // Nobody but me in our little world.
    s.useForTest(booth, use);
    await wait(tester, .5);
    expect(find.bySemanticsLabel('Just me, chosen'), findsOneWidget);
    await shot(tester, 'w_solo_booth');
    await tester.tap(find.bySemanticsLabel('Both of us'));
    await wait(tester, .5);
    expect(find.textContaining('not in Our little world'), findsOneWidget);
    expect(canStart(tester), isFalse);
    await shot(tester, 'w_booth_missing');
    await tester.tap(find.bySemanticsLabel('Just me'));
    await wait(tester, .5);
    expect(canStart(tester), isTrue);
    await tester.tap(find.textContaining('Start,'));
    await pass(tester, .5);
    for (final n in [1, 2, 3, 4]) {
      expect(find.text('Photo $n of 4'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Surprise'));
      await pass(tester, .3);
      if (n == 2) await shot(tester, 'w_solo_posing');
      await tester.tap(find.text('Take photo $n'));
      await pass(tester, 4.6);
    }
    await pass(tester, 1);
    expect(find.text('Look at you!'), findsOneWidget);
    await shot(tester, 'w_solo_strip');
    final card = lifeOf(h).gallery.single;
    expect((card.b, card.poses.toSet().length), (null, 4));
    expect(h.space.space.coins, 200 - soloPrice);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('no photos of two while my partner is somewhere else', (
    tester,
  ) async {
    final (h, s) = await both(tester, 'mall');
    final (booth, use) = find1(s, 'photobooth');
    s.useForTest(booth, use);
    await wait(tester, .5);
    expect(find.bySemanticsLabel('Both of us, chosen'), findsOneWidget);
    expect(canStart(tester), isTrue);
    await h.bobbyIn('beach', at: Offset.zero);
    await wait(tester, 1);
    expect(find.textContaining('Meet up first'), findsOneWidget);
    expect(canStart(tester), isFalse);
    await h.bobbyIn('mall', at: Offset.zero);
    await wait(tester, 1);
    expect(canStart(tester), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a strip from the booth hangs in the gallery of Our space', (
    tester,
  ) async {
    final (h, s) = await both(tester, 'mall');
    final (booth, use) = find1(s, 'photobooth');
    s.useForTest(booth, use);
    await wait(tester, .5);
    // Farther on in the row.
    final curtain = find.bySemanticsLabel('Sweethearts curtain');
    for (var i = 0; i < 12 && curtain.evaluate().isEmpty; i++) {
      await tester.drag(
        find.bySemanticsLabel(RegExp(r' curtain$')).last,
        const Offset(-160, 0),
      );
      await wait(tester, .3);
    }
    await tester.ensureVisible(curtain);
    await wait(tester, .3);
    await tester.tap(curtain);
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Paper'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Film roll paper'));
    await tester.pump();
    await tester.tap(find.textContaining('Start,'));
    await pass(tester, .5);
    for (final n in [1, 2, 3, 4]) {
      await tester.tap(find.bySemanticsLabel('Surprise'));
      await pass(tester, .3);
      await tester.tap(find.text('Take photo $n'));
      await pass(tester, 4.6);
    }
    await pass(tester, 1);
    expect(find.text('Look at you two!'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final life = WorldLife.decode(h.space.live['life']!.data);
    final card = life.gallery.single;
    expect((card.curtain, card.paper), ('Sweethearts', 'Film roll'));
    expect(card.poses.toSet(), hasLength(4));
    // Paid once. On some days a strip is one of the jobs, which pays too.
    expect(
      h.space.space.coins,
      200 -
          boothPrice +
          life.done.length * taskCoins +
          (life.level - 1) * levelCoins,
    );
    await tester.pumpWidget(const SizedBox());

    // On to Our space, on a phone held upright.
    final again = await openApp(
      tester,
      '/together/u2',
      const Size(393, 851),
      before: (n) async => n.space.live['life'] = h.space.live['life']!,
    );
    await wait(tester, 1);
    await tester.scrollUntilVisible(
      find.text('One picture of you two'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('One picture of you two'));
    await wait(tester, 1);
    expect(find.byType(StripView), findsOneWidget);
    await tester.tap(find.byType(StripView));
    await wait(tester, 1);
    await tester.tap(find.text('Delete'));
    await wait(tester, .3);
    expect(find.textContaining('both of you'), findsOneWidget);
    expect(WorldLife.decode(again.space.live['life']!.data).gallery.length, 1);
    await tester.tap(find.text('Yes, delete'));
    await wait(tester, 1);
    expect(WorldLife.decode(again.space.live['life']!.data).gallery, isEmpty);
    expect(find.text('No strips yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the games are in the arcade, not in Our space', (tester) async {
    await openApp(tester, '/together/u2', const Size(393, 2400));
    await wait(tester, 1);
    expect(find.text('Date calendar'), findsOneWidget);
    expect(find.text('Photo strips'), findsOneWidget);
    for (final t in [
      for (final g in togetherGames) g.title,
      for (final g in soloRoutes) g.game.title,
    ]) {
      expect(find.text(t), findsNothing, reason: t);
    }
    await tester.pumpWidget(const SizedBox());

    await openApp(tester, _home, const Size(851, 3000));
    final s = screenOf(tester);
    final (machine, use) = find1(s, 'arcade2');
    s.useForTest(machine, use);
    await wait(tester, .5);
    for (final t in [
      for (final g in togetherGames) g.title,
      for (final g in soloRoutes) g.game.title,
    ]) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    await tester.tap(find.bySemanticsLabel('Play Hearts & Stars'));
    await wait(tester, 1.5);
    expect(find.byType(TttScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('in bed I look down on us, and back up when I am out of it', (
    tester,
  ) async {
    final (h, s) = await both(tester, 'home', at: const Offset(-10, 6));
    final (bed, use) = find1(s, bedId);
    final before = worldOf(tester).camera.pitch;
    s.useForTest(bed, use);
    final side = s.me.busy!.seat ^ 1;
    await h.bobbyIn('home', at: bed.floor, doing: '${bed.key}|$side');
    await wait(tester, 4);
    final w = worldOf(tester);
    expect(w.camera.pitch, greaterThan(.9));
    // The faces turn to each other, and no arm is over them.
    final [me, you] = w.actors.take(2).toList();
    expect(me.turn * you.turn, lessThan(-.1));
    expect(
      [me.tuckLeft, me.tuckRight, you.tuckLeft, you.tuckRight],
      [for (var i = 0; i < 4; i++) closeTo(0, .01)],
    );
    expect(tester.takeException(), isNull);
    s.me.way = [];
    await tester.tap(find.text('Get up'));
    await wait(tester, 2);
    expect(s.me.busy, isNull);
    expect(worldOf(tester).camera.pitch, closeTo(before, .05));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('no leaving the photobooth between paying and the photos', (
    tester,
  ) async {
    final (_, s) = await both(tester, 'mall');
    final (booth, use) = find1(s, 'photobooth');
    s.useForTest(booth, use);
    await wait(tester, 1);
    tester.widget<PhotoBooth>(find.byType(PhotoBooth)).onBusy!(true);
    s.backForTest();
    await wait(tester, .3);
    expect(find.byType(PhotoBooth), findsOneWidget);
    tester.widget<PhotoBooth>(find.byType(PhotoBooth)).onBusy!(false);
    s.backForTest();
    await wait(tester, .3);
    expect(find.byType(PhotoBooth), findsNothing);
  });

  testWidgets('a tap picks a piece of furniture up while decorating', (
    tester,
  ) async {
    final h = await openApp(
      tester,
      _home,
      wide,
      before: (h) async {
        h.space.space = const Space(
          coins: 200,
          owned: ['lamp'],
          placed: [PlacedItem(id: 'lamp', x: .5, y: .5)],
        );
      },
    );
    final s = screenOf(tester);
    await tester.tap(find.bySemanticsLabel('Decorate'));
    await wait(tester, 1.5);
    final lamp = s.scene.areas
        .expand((a) => a.all)
        .firstWhere((x) => x.mine != null);
    final w = worldOf(tester);
    final at = w.camera.project(lamp.pos + const V3(0, .8, 0), wide).at;
    await tester.tapAt(at);
    await wait(tester, .3);
    expect(find.bySemanticsLabel(RegExp('Rotate')), findsWidgets);
    expect(h.space.space.placed, hasLength(1));
  });

  testWidgets('a bed is not used through the arcade beside it', (tester) async {
    PlacedItem put(Area a, String id, Offset at, int r) {
      final (x, y) = WorldScene.fractions(a, at);
      return PlacedItem(id: id, x: x, y: y, r: r);
    }

    await openApp(
      tester,
      _home,
      wide,
      before: (h) async {
        final living = WorldScene(placeById('home')).areaNamed('')!;
        h.space.space = Space(
          coins: 200,
          owned: const ['bed', 'arcade'],
          placed: [
            put(living, 'bed', const Offset(3, -8), 0),
            put(living, 'arcade', const Offset(5.45, -8), 1),
          ],
        );
      },
    );
    final s = screenOf(tester);
    final bed = s.scene.find('mine/bed')!;
    final lie = find.text('Lie down'), play = find.text('Play');

    // The bed is near enough, but the machine is in between.
    s.me.pos = const Offset(6.2, -8);
    await wait(tester, .3);
    expect(s.me.pos, const Offset(6.2, -8));
    expect(s.scene.walk.gapTo(s.me.pos, bed), lessThan(1.15));
    expect(lie, findsNothing);
    expect(play, findsOneWidget);

    // From its free side it is as before.
    s.me.pos = const Offset(.3, -8);
    await wait(tester, .3);
    expect(lie, findsOneWidget);

    // A tap on it goes round the machine first.
    s.me.pos = const Offset(6.2, -8);
    await wait(tester, 2);
    final c = worldOf(tester).camera;
    await tester.tapAt(c.project(bed.pos + const V3(-.3, .75, .5), wide).at);
    await wait(tester, .2);
    expect(s.me.busy, isNull);
    await wait(tester, 5);
    expect(s.me.busy?.on.key, bed.key);
    expect(tester.takeException(), isNull);
  });

  test('one day for both, whatever the time zones', () {
    final at = DateTime.utc(2026, 12, 23, 23, 30);
    expect(todayKey(at), '2026-12-23');
    expect(todayKey(at.toLocal()), '2026-12-23');
  });

  test('a phone with a wrong clock still writes the right time', () {
    addTearDown(() => SharedClock.skew = Duration.zero);
    SharedClock.skew = const Duration(minutes: 7);
    final w = Whereabouts('fair', SharedClock.ms);
    final real = DateTime.now().add(const Duration(minutes: 7));
    expect(w.fresh(real), isTrue);
    expect(w.fresh(DateTime.now()), isFalse);
  });
}
