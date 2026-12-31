// The photobooth with two people in it: what one chooses the other sees, the
// photos are taken on both phones at once, and it is paid only once.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/core/widgets/blocky_character.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/domain/world_life.dart';
import 'package:huss/features/together/world/booth_talk.dart';
import 'package:huss/features/together/world/photo_poses.dart';
import 'package:huss/features/together/world/photobooth.dart';
import 'package:huss/features/together/world/steps.dart';
import 'package:huss/features/together/world/strip_designs.dart';
import 'package:huss/features/together/world/world_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/open_app.dart';

const _home = '/together/u2/home';
const wide = ui.Size(851, 393);
const _day = '2026-12-25';
StripCard _card(int at, {bool solo = false, int props = 0}) => StripCard(
  at: at,
  poses: const ['A kiss', 'Jump', 'Peace', 'Too cool'],
  curtain: 'Sunset',
  paper: 'Film roll',
  a: const AvatarConfig(skin: 2, hair: 3, accessory: 1).dressedUp(props),
  b: solo ? null : const AvatarConfig(skin: 1, hair: 5, body: 1),
  names: 'Ann & Bo',
);
int _bit(PhotoProp p) => 1 << p.index;

void main() {
  setUpAll(loadFonts);
  setUp(fakePhone);

  group('the photos', () {
    test('go on the same way on both phones, whoever presses', () {
      const first = BoothShoot(id: 1000, pose: 'A kiss');
      final chosen = first.choose('Peace');
      expect(chosen.newerThan(first), isTrue);
      expect(first.newerThan(chosen), isFalse);
      // Both at the same time: one of the two wins, the same one on each phone.
      final here = chosen.press(5000), there = chosen.choose('Jump');
      expect(here.newerThan(there), isNot(there.newerThan(here)));
      expect(here.flash, 5000 + BoothShoot.count);
      // The photo is on the strip, and nothing from before it counts any more.
      final after = here.keep('Jump');
      expect(after.taken, ['Peace']);
      expect((after.flash, after.done), (0, false));
      expect(after.newerThan(here.choose('Selfie').press(9000)), isTrue);
      var s = after;
      while (!s.done) {
        s = s.press(1).keep('Selfie');
      }
      expect(s.taken, hasLength(BoothShoot.photos));
      expect(BoothShoot.decode(s.encode()), s);
      expect(BoothShoot.decode([1]), isNull);
      // A new strip is newer than all of an old one.
      expect(const BoothShoot(id: 1001, pose: 'A').newerThan(s), isTrue);
    });

    test('every pose has its own name, and many to choose from', () {
      final names = [for (final p in photoPoses) p.name];
      final alone = [for (final p in soloPoses) p.name];
      expect(names.length, greaterThanOrEqualTo(30));
      expect(alone.length, greaterThanOrEqualTo(20));
      expect({...names, ...alone}, hasLength(names.length + alone.length));
      const a = AvatarConfig(), b = AvatarConfig(body: 1, shirt: 4);
      for (final p in photoPoses) {
        expect(p.make(a, b).$2, isNotNull, reason: p.name);
        expect(isTurned(p.name), isFalse);
        // The other way round each does what the other did.
        final (x, y) = p.make(b, a);
        final (u, v) = poseNamed('${p.name}~').make(a, b);
        expect((u.x, v!.x), (y!.x, x.x), reason: p.name);
        expect(poseTitle(p.turned.name), p.name);
      }
      for (final p in soloPoses) {
        expect(p.make(a, null).$2, isNull, reason: p.name);
      }
      // What an old strip says is still known, and nonsense does no harm.
      expect(poseNamed('Too cool').name, 'Too cool');
      expect(poseNamed('Something else').name, 'Ready');
    });

    test('are paid once when both press the button', () {
      final first = Life.photos(const WorldLife(), _day, 20, _card(50000));
      expect(first.coins, lessThan(0));
      final second = Life.photos(first.life, _day, 20, _card(51000));
      expect(second.coins, 0);
      expect(second.life.gallery.single.at, 50000);
      // One alone goes on as ever, and so does the next one of us both.
      final alone = Life.photos(first.life, _day, 20, _card(51000, solo: true));
      expect(alone.life.gallery, hasLength(2));
      final later = _card(80000);
      expect(Life.photos(first.life, _day, 20, later).coins, lessThan(0));
    });
  });

  group('dressing up', () {
    test('takes the place of what is worn there every day', () {
      const cap = 1, glasses = 5, backpack = 20;
      const me = AvatarConfig(extras: 1 << cap | 1 << glasses | 1 << backpack);
      final up = me.dressedUp(_bit(PhotoProp.wizard));
      expect(up.has(PhotoProp.wizard), isTrue);
      expect([cap, glasses, backpack].map(up.wears), [false, true, true]);
      expect(me.dressedUp(_bit(PhotoProp.cape)).wears(backpack), isFalse);
      expect(me.dressedUp(0), me);
    });

    test('is one thing in every place', () {
      var on = PhotoProp.pirate.toggled(0);
      on = PhotoProp.clown.toggled(on);
      on = PhotoProp.cake.toggled(on);
      expect(on, _bit(PhotoProp.clown) | _bit(PhotoProp.cake));
      expect(PhotoProp.cake.toggled(on), _bit(PhotoProp.clown));
      for (final p in PropPlace.values) {
        expect(
          PhotoProp.values.where((x) => x.place == p).length,
          greaterThan(2),
          reason: p.label,
        );
      }
    });

    test('stays on the strip, and old strips can still be read', () {
      final dressed = _card(7, props: _bit(PhotoProp.wow) | 1);
      final back = StripCard.decode(dressed.encode())!;
      expect(back.a, dressed.a);
      expect(back.a.has(PhotoProp.wow), isTrue);
      final old = _card(7).encode();
      expect((old['a']! as Map).containsKey('props'), isFalse);
      expect(StripCard.decode(old)!.a.props, 0);
      // Something nobody knows is nothing at all.
      (old['a']! as Map)['props'] = 1 << 60;
      expect(StripCard.decode(old)!.a.props, 0);
    });

    test('every thing can be seen, on everybody', () {
      for (final (hair, body) in [(3, 0), (7, 1), (2, 1)]) {
        final plain = AvatarConfig(hair: hair, body: body);
        final bare = BlockyCharacterPainter(config: plain).faces().length;
        for (final p in PhotoProp.values) {
          final on = plain.dressedUp(_bit(p));
          expect(
            BlockyCharacterPainter(config: on).faces().length,
            isNot(bare),
            reason: p.label,
          );
        }
      }
    });

    test('no hat goes out of date', () {
      // An old strip is drawn again every time, and so is the list.
      for (final p in PhotoProp.values) {
        expect(p.label, isNot(matches(RegExp(r'20\d\d'))));
      }
      final drawn = File('lib/core/widgets/photo_props.dart');
      expect(drawn.readAsStringSync(), isNot(matches(RegExp(r"'20\d\d'"))));
    });

    testWidgets('a tall hat and a word stay in the photo', (tester) async {
      const size = ui.Size(280, 210);
      final tall = [
        for (final p in [
          PhotoProp.wizard,
          PhotoProp.balloons,
          PhotoProp.love,
          PhotoProp.haha,
          PhotoProp.sombrero,
          PhotoProp.butterfly,
        ])
          const AvatarConfig(hair: 7).dressedUp(_bit(p)),
        const AvatarConfig(hair: 7)
            .dressedUp(_bit(PhotoProp.wizard) | _bit(PhotoProp.haha)),
      ];
      final plain = backdrops.firstWhere((b) => b.name == 'Midnight');
      await tester.runAsync(() async {
        // The curtain alone, to compare the edge of each photo with.
        Future<List<int>> edge(void Function(Canvas c) draw) async {
          final rec = ui.PictureRecorder();
          draw(Canvas(rec));
          final img = await rec.endRecording().toImage(280, 210);
          final d = (await img.toByteData())!.buffer.asUint32List();
          img.dispose();
          return [for (var x = 0; x < 280; x++) d[x]];
        }

        final empty = await edge((c) => paintCurtain(c, size, plain));
        for (final pose in [...photoPoses, ...soloPoses]) {
          for (final (i, look) in tall.indexed) {
            final solo = soloPoses.contains(pose);
            final top = await edge(
              (c) => paintPhoto(c, size, pose, plain, look, solo ? null : look),
            );
            expect(top, empty, reason: '${pose.name}, look $i');
          }
        }
      });
    });
  });

  group('what they tell each other', () {
    test('comes through whole, and an old version is not bothered', () {
      const talk = BoothTalk(
        curtain: 'Hearts',
        paper: 'Classic',
        at: 9,
        props: 12,
        solo: true,
        shoot: BoothShoot(id: 7, pose: 'Peace', taken: ['A kiss'], flash: 8),
      );
      const step = Footstep(level: 'mall', at: 5, booth: talk);
      expect(Footstep.decode(step.encode('u2'), 'u2')!.booth, talk);
      const quiet = Footstep(level: 'mall', at: 5);
      expect(quiet.encode('u2'), isNot(contains('"b"')));
      expect(Footstep.decode(quiet.encode('u2'), 'u2')!.booth, isNull);
      expect(BoothTalk.decode(['a']), isNull);
      const plain = BoothTalk(curtain: 'Hearts', paper: 'Classic');
      expect(plain.encode(), hasLength(4));
      const two = BoothTalk(
        curtain: 'Hearts',
        paper: 'Classic',
        shoot: BoothShoot(id: 7, pose: 'Peace'),
      );
      expect(BoothTalk.decode(two.encode())!.solo, isFalse);
    });

    test('the newest choice counts, the same way on both phones', () {
      const a = BoothTalk(curtain: 'A', paper: 'P', at: 5);
      const b = BoothTalk(curtain: 'B', paper: 'P', at: 6);
      const c = BoothTalk(curtain: 'C', paper: 'P', at: 5);
      expect((a.newerThan(b), b.newerThan(a)), (false, true));
      expect(a.newerThan(c), isNot(c.newerThan(a)));
      expect(a.newerThan(a), isFalse);
    });
  });

  group('two in the booth', () {
    Future<(Huss, WorldScreenState)> both(
      WidgetTester tester, {
      ui.Size size = wide,
      double text = 1,
    }) async {
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final h = await openApp(
        tester,
        _home,
        size,
        online: true,
        before: (h) async {
          h.space.space = const Space(coins: 200);
          // On some days a photo is one of the jobs, which brings coins too.
          final day = todayKey();
          await h.space.setLive(
            '',
            'life',
            WorldLife(
              day: day,
              done: {for (final t in tasksOf(day)) t.id},
            ).encode(),
          );
          await h.bobbyIn('mall', at: Offset.zero);
        },
      );
      final s = screenOf(tester);
      await s.travelTo(tester, 'mall');
      await wait(tester, .5);
      return (h, s);
    }

    Future<void> enter(WidgetTester tester, WorldScreenState s) async {
      final (booth, use) = s.scene.uses.firstWhere(
        (u) => u.$1.id == 'photobooth',
      );
      s.useForTest(booth, use);
      await wait(tester, .5);
    }

    /// What this phone last told about the booth.
    BoothTalk? told(Huss h) =>
        Footstep.decode(h.space.live['pos']?.data, 'u1')?.booth;
    StripCard strip(WidgetTester tester) =>
        tester.widget<StripView>(find.byType(StripView)).card;
    WorldLife life(Huss h) => WorldLife.decode(h.space.live['life']?.data);
    int now() => SharedClock.ms;

    testWidgets('each sees at once what the other chooses', (tester) async {
      final (h, s) = await both(tester);
      await enter(tester, s);
      expect(find.textContaining('joins in when you start'), findsOneWidget);
      expect(told(h), isNotNull);
      await h.bobbyIn(
        'mall',
        at: Offset.zero,
        booth: BoothTalk(curtain: 'Sweethearts', paper: 'Classic', at: now()),
      );
      await wait(tester, .3);
      expect(strip(tester).curtain, 'Sweethearts');
      // Their pirate hat, on them and not on me.
      await h.bobbyIn(
        'mall',
        at: Offset.zero,
        booth: BoothTalk(
          curtain: 'Sweethearts',
          paper: 'Film roll',
          at: now() + 1,
          props: _bit(PhotoProp.pirate),
        ),
      );
      await wait(tester, .3);
      expect(find.textContaining('put on: Pirate hat'), findsOneWidget);
      expect(strip(tester).paper, 'Film roll');
      final [me, you] = s.meFirstForTest
          ? [strip(tester).a, strip(tester).b!]
          : [strip(tester).b!, strip(tester).a];
      expect((me.props, you.props), (0, _bit(PhotoProp.pirate)));
      await shot(tester, 'w_booth_two');
      // And mine goes to them.
      await tester.tap(find.bySemanticsLabel('Hats'));
      await wait(tester, .3);
      await tester.tap(find.bySemanticsLabel('Birthday cake'));
      await wait(tester, .3);
      expect(told(h)!.props, _bit(PhotoProp.cake));
      expect(told(h)!.curtain, 'Sweethearts');
      await shot(tester, 'w_booth_hats');
      await tester.tap(find.bySemanticsLabel('Curtain'));
      await wait(tester, .3);
      await tester.tap(find.bySemanticsLabel('${backdrops[1].name} curtain'));
      await wait(tester, .3);
      expect(told(h)!.curtain, backdrops[1].name);
      expect(told(h)!.at, greaterThan(now() - 5000));
      // Out of the booth there is nothing to tell.
      s.backForTest();
      await wait(tester, .5);
      expect(told(h), isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    BoothTalk talk(BoothShoot? s) =>
        BoothTalk(curtain: 'Sunset', paper: 'Classic', at: 5, shoot: s);
    Future<void> hear(Huss h, BoothShoot? s) =>
        h.bobbyIn('mall', at: Offset.zero, booth: talk(s));

    testWidgets('a pose, the button, a photo: four times', (tester) async {
      final (h, s) = await both(tester);
      await enter(tester, s);
      await hear(h, null);
      await pass(tester, .4);
      final had = h.space.space.coins;
      await tester.tap(find.textContaining('Start,'));
      await pass(tester, .5);
      expect(find.text('Photo 1 of 4'), findsOneWidget);
      await shot(tester, 'w_booth_pose');
      // I choose, and the other phone hears of it.
      await tester.tap(find.bySemanticsLabel('A kiss pose'));
      await pass(tester, .4);
      expect(told(h)!.shoot!.pose, 'A kiss');
      // They choose something else, and it is the same here.
      final theirs = told(h)!.shoot!.choose('Peace');
      await hear(h, theirs);
      await pass(tester, .4);
      expect(find.text('Bobby chose Peace.'), findsOneWidget);
      expect(told(h)!.shoot, theirs);
      // The other way round.
      await tester.tap(find.bySemanticsLabel('Switch'));
      await pass(tester, .4);
      expect(told(h)!.shoot!.pose, 'Peace~');
      // My photo. While it counts, nobody can do anything else.
      await tester.tap(find.text('Take photo 1'));
      await pass(tester, .5);
      expect(
        find.descendant(of: find.byType(PhotoBooth), matching: find.text('3')),
        findsOneWidget,
      );
      expect(told(h)!.shoot!.flash, greaterThan(now()));
      await tester.tap(
        find.bySemanticsLabel('A kiss pose'),
        warnIfMissed: false,
      );
      s.backForTest();
      await pass(tester, .3);
      expect(find.byType(PhotoBooth), findsOneWidget);
      expect(told(h)!.shoot!.pose, 'Peace~');
      await shot(tester, 'w_booth_count');
      await pass(tester, 4.2);
      expect(find.text('Photo 2 of 4'), findsOneWidget);
      expect(told(h)!.shoot!.taken, ['Peace~']);
      expect(strip(tester).poses, ['Peace~', 'Ready', 'Ready', 'Ready']);
      // Theirs: it counts here too.
      await hear(h, told(h)!.shoot!.press(now()));
      await pass(tester, .6);
      expect(find.text('Hold still...'), findsOneWidget);
      await pass(tester, 4.2);
      expect(find.text('Photo 3 of 4'), findsOneWidget);
      for (final n in [3, 4]) {
        await tester.tap(find.bySemanticsLabel('Surprise'));
        await pass(tester, .3);
        await tester.tap(find.text('Take photo $n'));
        await pass(tester, 4.6);
      }
      await pass(tester, .5);
      expect(find.text('Look at you two!'), findsOneWidget);
      await shot(tester, 'w_booth_done');
      final kept = life(h).gallery.single;
      expect({...kept.poses}, hasLength(4));
      expect(strip(tester).at, kept.at);
      expect(had - h.space.space.coins, greaterThan(0));
      expect(told(h)!.shoot, isNull);
      await tester.tap(find.text('Another strip'));
      await pass(tester, 1);
      expect(find.textContaining('Start,'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('it takes me along when I am outside, once', (tester) async {
      final (h, s) = await both(tester);
      await hear(h, null);
      await pass(tester, .6);
      expect(find.text('Photos with Bobby'), findsOneWidget);
      await shot(tester, 'w_booth_invite');
      var shoot = BoothShoot(id: now(), pose: 'A kiss');
      await hear(h, shoot);
      await pass(tester, .6);
      expect(find.byType(PhotoBooth), findsOneWidget);
      expect(find.text('Photo 1 of 4'), findsOneWidget);
      // They take them all, and their phone prints the strip.
      for (var i = 0; i < 4; i++) {
        shoot = shoot.press(now());
        await hear(h, shoot);
        await pass(tester, 4.4);
        shoot = shoot.keep(photoPoses[i + 4].name);
        await hear(h, shoot);
        await pass(tester, .3);
      }
      expect(find.text('All four!'), findsOneWidget);
      final had = h.space.space.coins;
      final card = StripCard(
        at: now(),
        poses: shoot.taken,
        curtain: 'Sunset',
        paper: 'Classic',
        a: _card(1).a,
        b: _card(1).b,
        names: 'Ann & Bo',
      );
      final o = Life.photos(life(h), todayKey(), 200, card);
      await h.space.editLive('', 'life', (_) => o.life.encode());
      await pass(tester, .6);
      expect(find.text('Look at you two!'), findsOneWidget);
      // Printed once, and paid by them.
      expect(life(h).gallery, hasLength(1));
      expect(h.space.space.coins, had);
      s.backForTest();
      await pass(tester, .5);
      expect(find.byType(PhotoBooth), findsNothing);
      // I walk out in the middle of the next one: nobody pulls me back in.
      shoot = BoothShoot(id: now(), pose: 'A kiss');
      await hear(h, shoot);
      await pass(tester, .6);
      expect(find.byType(PhotoBooth), findsOneWidget);
      s.backForTest();
      await pass(tester, .5);
      await hear(h, shoot.choose('Jump'));
      await pass(tester, .6);
      expect(find.byType(PhotoBooth), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('they press last and go away: it is printed here', (
      tester,
    ) async {
      final (h, s) = await both(tester);
      await enter(tester, s);
      var shoot = BoothShoot(id: now(), pose: 'Jump');
      for (var i = 0; i < 3; i++) {
        shoot = shoot.press(1).keep(photoPoses[i].name);
      }
      await hear(h, shoot.press(now()));
      await pass(tester, 5);
      expect(find.text('All four!'), findsOneWidget);
      expect(life(h).gallery, isEmpty);
      await pass(tester, 8);
      expect(find.text('Look at you two!'), findsOneWidget);
      expect(life(h).gallery, hasLength(1));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('I may leave while they print, and the next time back works', (
      tester,
    ) async {
      final (h, s) = await both(tester);
      await enter(tester, s);
      var shoot = BoothShoot(id: now(), pose: 'Jump');
      for (var i = 0; i < 3; i++) {
        shoot = shoot.press(1).keep(photoPoses[i].name);
      }
      await hear(h, shoot.press(now()));
      await pass(tester, 5);
      expect(find.text('All four!'), findsOneWidget);
      s.backForTest();
      await pass(tester, 1);
      expect(find.byType(PhotoBooth), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('without a connection here it is their strip, paid once', (
      tester,
    ) async {
      final (h, s) = await both(tester);
      await enter(tester, s);
      var shoot = BoothShoot(id: now(), pose: 'Jump');
      for (var i = 0; i < 3; i++) {
        shoot = shoot.press(1).keep(photoPoses[i].name);
      }
      shoot = shoot.press(now());
      await hear(h, shoot);
      h.space.offline = true;
      await pass(tester, 13);
      expect(find.textContaining('It did not print'), findsOneWidget);
      expect(life(h).gallery, isEmpty);
      // Theirs did, and I only try again much later.
      h.space.offline = false;
      final booth = tester.widget<PhotoBooth>(find.byType(PhotoBooth));
      final o = Life.photos(
        life(h),
        todayKey(),
        200,
        StripCard(
          at: now() - 60000,
          poses: [...shoot.taken, 'Jump'],
          curtain: 'Sunset',
          paper: 'Film roll',
          a: booth.a,
          b: booth.b,
          names: booth.names,
          shoot: shoot.id,
        ),
      );
      await h.space.setLive('', 'life', o.life.encode());
      final coins = h.space.space.coins;
      await pass(tester, 1);
      await tester.tap(find.text('Print it'));
      await pass(tester, 1);
      expect(find.text('Look at you two!'), findsOneWidget);
      expect(life(h).gallery, hasLength(1));
      expect(h.space.space.coins, coins);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('both press the button: one strip, one price', (tester) async {
      final (h, s) = await both(tester);
      await enter(tester, s);
      final pay = tester.widget<PhotoBooth>(find.byType(PhotoBooth)).onPay;
      final had = h.space.space.coins;
      final one = await pay(_card(1));
      final paid = had - h.space.space.coins;
      expect(paid, greaterThan(0));
      final two = await pay(_card(2));
      expect(two!.at, one!.at);
      expect(had - h.space.space.coins, paid);
      expect(life(h).gallery, hasLength(1));
      await wait(tester, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    for (final (size, text) in [
      (const ui.Size(640, 360), 1.0),
      (const ui.Size(740, 360), 1.6),
      (const ui.Size(360, 640), 1.4),
      (const ui.Size(1180, 820), 1.0),
    ]) {
      testWidgets('it fits on $size with text x$text', (tester) async {
        final (_, s) = await both(tester, size: size, text: text);
        await enter(tester, s);
        expect(
          tester.getRect(find.textContaining('Start,')).bottom,
          lessThan(size.height),
        );
        expect(tester.takeException(), isNull);
        await shot(tester, 'w_booth_${size.width.round()}');
        await tester.tap(find.textContaining('Start,'));
        await wait(tester, .5);
        expect(
          tester.getRect(find.text('Take photo 1')).bottom,
          lessThan(size.height),
        );
        expect(tester.takeException(), isNull);
        await shot(tester, 'w_booth_pose_${size.width.round()}');
        await tester.pumpWidget(const SizedBox());
      });
    }
  });
}
