// Things that once went wrong in "Our little world" and must stay fixed.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/graphics/solid.dart' show V3;
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/domain/world_life.dart';
import 'package:huss/features/together/world/cinema.dart';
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
    await wait(tester, .2);
    final seat = s.me.busy!.seat;
    // They had not heard of me when they chose.
    await h.bobbyIn('fair', at: wheel.floor, doing: '${wheel.key}|$seat');
    await wait(tester, .5);
    expect(s.you.busy!.seat, seat);
    expect(s.me.busy!.seat, seat ^ 1);
    expect(h.space.live['pos']!.data, contains('|${seat ^ 1}'));
    final [me, you] = worldOf(tester).actors.take(2).toList();
    expect((me.pos - you.pos).length, closeTo(1.12, .05));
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

  testWidgets('a film can be had from the seat, alone', (tester) async {
    final h = await openApp(
      tester,
      _home,
      wide,
      before: (h) async => h.space.space = const Space(coins: 200),
    );
    final s = screenOf(tester);
    await s.travelTo(tester, 'cinema');
    final (seat, use) = find1(s, 'cineseat');
    s.useForTest(seat, use);
    await wait(tester, .6);
    final star = find.bySemanticsLabel(RegExp('Tickets for The Last'));
    await tester.dragUntilVisible(
      star,
      find.byType(ListView).last,
      const Offset(0, -80),
    );
    await wait(tester, .4);
    await tester.tap(star);
    await wait(tester, 1);
    final cinema = tester.widget<CinemaView>(find.byType(CinemaView));
    expect(cinema.film.id, 'star');
    expect(cinema.partner, isNull);
    expect(find.textContaining('Waiting for'), findsNothing);
    expect(h.space.space.coins, lessThan(200));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('nobody sees Jump Then Fall alone', (tester) async {
    final (h, s) = await both(tester, 'cinema');
    Ticket? ticket() =>
        WorldLife.decode(h.space.live['life']?.data ?? '').ticket;
    final seats = s.scene.areas
        .expand((a) => a.all)
        .where((x) => x.id == 'cineseat')
        .toList();
    s.useForTest(seats.first, usesOf['cineseat']!);
    await wait(tester, .6);
    expect(find.text('Only together with Bobby'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('Tickets for Jump')));
    await wait(tester, 2);
    // Bobby is in the room but has not sat down.
    expect(find.text('Jump Then Fall is for two'), findsOneWidget);
    await shot(tester, 'w_for_two');
    await wait(tester, 5);
    expect(ticket()!.held, 0);

    Future<void> sits(bool on) => h.bobbyIn(
      'cinema',
      at: seats.last.floor,
      doing: on ? '${seats.last.key}|0' : '',
    );
    await sits(true);
    await wait(tester, 2);
    expect(find.text('Jump Then Fall is for two'), findsNothing);
    expect(ticket()!.held, isNull);
    await wait(tester, 6);

    // A moment out of sight is nothing; longer stops it where Bobby left.
    await sits(false);
    await wait(tester, 4);
    expect(find.text('Jump Then Fall is for two'), findsNothing);
    await wait(tester, 6);
    expect(find.text('Jump Then Fall is for two'), findsOneWidget);
    final held = ticket()!.held!;
    // The clock of a test hardly moves: the film stopped where it was.
    expect(held, inInclusiveRange(0, 60000));
    await sits(true);
    await wait(tester, 2);
    expect(find.text('Jump Then Fall is for two'), findsNothing);
    final t = ticket()!;
    expect(t.held, isNull);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  /// Tickets for the film for two, from [seat].
  Future<void> tickets(
    WidgetTester tester,
    WorldScreenState s,
    Standing seat,
  ) async {
    s.useForTest(seat, usesOf['cineseat']!);
    await wait(tester, .6);
    await tester.tap(find.bySemanticsLabel(RegExp('Tickets for Jump')));
    await wait(tester, 2);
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
    expect(find.text('Jump Then Fall is for two'), findsNothing);

    // Bobby sat down in mine before hearing of me: I move, the film goes on.
    final mine = s.me.busy!.on;
    await h.bobbyIn('cinema', at: mine.floor, doing: '${mine.key}|0');
    await wait(tester, 12);
    expect(s.me.busy!.on.id, 'cineseat');
    expect(s.me.busy!.on.key, isNot(mine.key));
    expect(h.space.live['pos']!.data, contains(s.me.busy!.on.key));
    expect(find.byType(CinemaView), findsOneWidget);
    expect(find.text('Jump Then Fall is for two'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a film for two asks to be seen online first', (tester) async {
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

  testWidgets('leaving during a hug leaves the hug behind', (tester) async {
    final (_, s) = await both(tester, 'home', at: const Offset(6.4, -5));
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
    // My phone writes where I am, and the document comes back with theirs.
    await h.space.editLive('', 'pos', (cur) => '$cur ');
    await wait(tester, .5);
    expect(s.you.since, since);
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

  test('one day for both, whatever the time zones', () {
    final at = DateTime.utc(2026, 12, 23, 23, 30);
    expect(todayKey(at), '2026-12-23');
    expect(todayKey(at.toLocal()), '2026-12-23');
  });

  test('a phone with a wrong clock still writes the right time', () {
    addTearDown(() => SharedClock.skew = Duration.zero);
    SharedClock.skew = const Duration(minutes: 7);
    final w = Whereabouts.of(
      Whereabouts.write(null, 'me', 'fair', SharedClock.now()),
      'me',
    )!;
    final real = DateTime.now().add(const Duration(minutes: 7));
    expect(w.fresh(real), isTrue);
    expect(w.fresh(DateTime.now()), isFalse);
  });
}
