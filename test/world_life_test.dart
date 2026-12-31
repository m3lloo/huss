import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/world_life.dart';
import 'package:huss/features/together/world/cutscene.dart';
import 'package:huss/features/together/world/films.dart';
import 'package:huss/features/together/world/food.dart';
import 'package:huss/features/together/world/places.dart';
import 'package:huss/features/together/world/prize_game.dart';
import 'package:huss/features/together/world/story.dart';
import 'package:huss/features/together/world/whereabouts.dart';

const _day = '2026-12-23';
Duration _length(String id) => filmById(id).length;
final _poor = throwsA(isA<AppFailure>());
StripCard _card(int at, {String paper = 'Film roll'}) => StripCard(
  at: at,
  poses: const ['A kiss', 'Jump', 'Peace', 'Too cool'],
  curtain: 'Sunset',
  paper: paper,
  a: const AvatarConfig(skin: 2, hair: 3),
  b: const AvatarConfig(skin: 1, hair: 5, body: 1),
  names: 'Ann & Bo',
);

void main() {
  // The real jobs of each day, unlike in the other tests.
  setUp(() => jobsOfDay = null);

  test('every job has its day', () {
    final all = {
      for (var i = 0; i < 365; i++)
        ...tasksOf(todayKey(DateTime.utc(2027, 1, 1 + i))).map((t) => t.id),
    };
    expect(all, {for (final t in dailyTasks) t.id});
  });

  group('the gallery', () {
    test('a strip is kept as it was taken, on both phones', () {
      final w = Life.photos(const WorldLife(), _day, 20, _card(7)).life;
      final s = WorldLife.decode(w.encode()).gallery.single;
      expect(s.at, 7);
      expect(s.poses, ['A kiss', 'Jump', 'Peace', 'Too cool']);
      expect(
        (s.curtain, s.paper, s.names),
        ('Sunset', 'Film roll', 'Ann & Bo'),
      );
      expect(s.a.toMap(), const AvatarConfig(skin: 2, hair: 3).toMap());
      expect(s.b!.toMap(), _card(7).b!.toMap());
      // Trying again after a bad connection does not print it twice.
      expect(Life.photos(w, _day, 20, _card(7)).life.gallery, hasLength(1));
    });

    test('printed by both phones it is paid once, however late', () {
      StripCard card(int at, int shoot) => StripCard(
        at: at,
        poses: const ['Hug', 'Jump', 'Peace', 'Kiss'],
        curtain: 'Sunset',
        paper: 'Film roll',
        a: const AvatarConfig(),
        b: const AvatarConfig(),
        names: 'Ann & Bo',
        shoot: shoot,
      );
      const w = WorldLife();
      final one = Life.photos(w, _day, 20, card(1000, 55));
      expect(one.coins, -boothPrice);
      // Saved and read again, and five minutes later.
      final read = WorldLife.decode(one.life.encode());
      final again = Life.photos(read, _day, 20, card(301000, 55));
      expect((again.coins, again.life.gallery.length), (0, 1));
      // The same four poses in new photos are a new strip, also right after.
      final other = Life.photos(read, _day, 20, card(9000, 56));
      expect((other.coins, other.life.gallery.length), (-boothPrice, 2));
    });

    test('a phone with the version before keeps the hats in the pictures', () {
      const card = StripCard(
        at: 7,
        poses: ['Hug', 'Jump', 'Peace', 'Kiss'],
        curtain: 'Sunset',
        paper: 'Film roll',
        a: AvatarConfig(props: 5),
        b: AvatarConfig(props: 2),
        names: 'Ann & Bo',
      );
      final w = Life.photos(const WorldLife(), _day, 20, card).life;
      // It writes the strips again without what it does not know.
      final m = jsonDecode(w.encode()) as Map<String, dynamic>;
      for (final s in m['gallery'] as List) {
        for (final who in ['a', 'b']) {
          ((s as Map)[who] as Map).remove('props');
        }
      }
      final back = WorldLife.decode(jsonEncode(m));
      final s = back.gallery.single;
      expect((s.a.props, s.b!.props), (5, 2));
      // And when the strip is thrown away, that goes too.
      final gone = Life.dropStrip(back, _day, 7).life;
      expect(gone.encode(), isNot(contains('dress')));
      m['dress'] = {
        '7': ['x', -3],
      };
      expect(WorldLife.decode(jsonEncode(m)).gallery, hasLength(1));
    });

    test('the oldest make room, and it stays small enough to save', () {
      var w = const WorldLife();
      for (var i = 0; i < galleryStrips + 5; i++) {
        w = Life.photos(w, _day, 20, _card(i * 60000)).life;
      }
      expect(w.gallery, hasLength(galleryStrips));
      expect(w.gallery.first.at, 5 * 60000);
      // The database takes 200000 letters.
      expect(w.encode().length, lessThan(50000));
    });

    test('one can be taken out, and the rest of the life stays', () {
      var w = const WorldLife(xp: 40, pantry: {'rice': 2});
      for (final at in [1, 2, 3]) {
        w = Life.photos(w, _day, 20, _card(at * 60000)).life;
      }
      final o = Life.dropStrip(w, _day, 120000);
      expect(o.coins, 0);
      expect(o.life.gallery.map((s) => s.at), [60000, 180000]);
      expect((o.life.xp, o.life.pantry), (w.xp, w.pantry));
    });

    test('a broken strip is left out, and nothing else is lost', () {
      final w = WorldLife.decode(
        '{"xp":12,"gallery":[5,{"t":"x"},{"t":3,"p":["Jump"],"a":9}]}',
      );
      expect(w.xp, 12);
      expect(w.gallery.single.at, 3);
      expect(WorldLife.decode('{"xp":12,"gallery":"no"}').xp, 12);
    });

    test('what a newer app wrote is not wiped out by this one', () {
      final w = WorldLife.decode('{"xp":3,"later":{"a":[1,2]}}');
      final next = Life.visit(w, _day, 'mall').life;
      expect(next.encode(), contains('"later":{"a":[1,2]}'));
    });
  });

  group('paying', () {
    test('nothing can be had without the coins for it', () {
      const w = WorldLife();
      expect(() => Life.order(w, _day, 13, hiromitsuMenu.first), _poor);
      expect(() => Life.photos(w, _day, boothPrice - 1, _card(1)), _poor);
      expect(() => Life.play(w, _day, 0, 'a', won: true), _poor);
      expect(() => Life.buyGroceries(w, _day, 1, {'rice': 2}), _poor);
      expect(() => Life.buyGroceries(w, _day, 99, {}), _poor);
      expect(
        () => Life.buyTicket(
          w,
          _day,
          ticketPrice - 1,
          'star',
          nowMs: 0,
          lengthOf: _length,
        ),
        _poor,
      );
    });

    test('no single thing ever pays more than the rules allow (60)', () {
      // The luckiest case: the last job of the day, and a new level with it.
      for (var i = 0; i < 60; i++) {
        final day = '2027-01-${(i % 28 + 1).toString().padLeft(2, '0')}';
        final jobs = tasksOf(day);
        final w = WorldLife(
          xp: xpFor(2) - 1,
          day: day,
          done: {jobs[0].id, jobs[1].id},
        );
        final o = Life.task(w, day, jobs[2].id);
        expect(o.coins, taskCoins + allTasksCoins + levelCoins);
        for (final c in [
          o,
          Life.wish(w, day, 'a', 8),
          Life.play(w, day, 5, 'a', won: true),
          Life.talk(w, day, 'x', 1),
          Life.visit(w, day, 'mall'),
          Life.endFilm(
            WorldLife(
              xp: w.xp,
              day: day,
              done: w.done,
              ticket: const Ticket('star', start: 1),
            ),
            day,
            'star',
          ),
        ]) {
          expect(c.coins, lessThanOrEqualTo(60));
        }
      }
    });
  });

  test('cooking uses what is in the pantry', () {
    final r = recipes.first;
    expect(() => Life.cook(const WorldLife(), _day, r), _poor);
    final w = Life.buyGroceries(const WorldLife(), _day, 50, {
      for (final n in r.needs) n: 1,
    }).life;
    final o = Life.cook(w, _day, r);
    expect(o.life.pantry, isEmpty);
    expect(o.life.cooked, {r.id});
    expect(() => Life.cook(o.life, _day, r), _poor);
  });

  test('a strip of just me costs less and is no task for two', () {
    const solo = StripCard(
      at: 3,
      poses: ['Jump'],
      curtain: 'Sunset',
      paper: 'Film roll',
      a: AvatarConfig(skin: 2),
      b: null,
      names: 'Ann',
    );
    final o = Life.photos(const WorldLife(), _day, soloPrice, solo);
    expect(o.coins, -soloPrice);
    expect(soloPrice, lessThan(boothPrice));
    expect(
      () => Life.photos(const WorldLife(), _day, soloPrice - 1, solo),
      _poor,
    );
    final back = WorldLife.decode(o.life.encode()).gallery.single;
    expect((back.b, back.names), (null, 'Ann'));
    final two = Life.photos(const WorldLife(), _day, 20, _card(7)).life;
    expect(two.xp, greaterThan(o.life.xp));
  });

  test('what was done for a sleeper is kept until they read it', () {
    var w = Life.leaveNote(const WorldLife(xp: 9), _day, 'a', 'kissed', 1).life;
    expect(w.tuckedBy('a'), isFalse);
    w = Life.leaveNote(w, _day, 'a', 'tucked', 2).life;
    w = Life.leaveNote(w, _day, 'a', 'tucked', 3).life;
    w = WorldLife.decode(w.encode());
    expect(
      [for (final n in w.notes) (n.by, n.kind)],
      [('a', 'kissed'), ('a', 'tucked')],
    );
    expect((w.tuckedBy('a'), w.tuckedBy('b')), (true, false));
    // Mine are not for me to read away.
    expect(Life.readNotes(w, _day, 'a').life.notes, hasLength(2));
    final read = Life.readNotes(w, _day, 'b').life;
    expect(read.notes, isEmpty);
    expect(read.xp, 9);
  });

  for (final film in ['star', 'moon']) {
    test('$film begins when both are ready and stops when one leaves', () {
      final len = _length(film);
      LifeChange buy(WorldLife w, String film, int now) =>
          Life.buyTicket(w, _day, 50, film, nowMs: now, lengthOf: _length);
      WorldLife sit(WorldLife w, String uid, int now) =>
          Life.sitDown(w, _day, uid, now, len).life;
      WorldLife ready(WorldLife w, String uid, {bool on = true}) =>
          Life.ready(w, _day, film, uid, on: on).life;
      WorldLife go(WorldLife w, int now) => WorldLife.decode(
        Life.goOn(w, _day, film, {'a', 'b'}, now).life.encode(),
      );
      const wait = 4000;
      expect(Life.countdown.inMilliseconds, wait);
      expect(() => sit(const WorldLife(), 'a', 1), _poor, reason: 'no ticket');

      // Until it plays, a ticket can be handed in for another film.
      final other = buy(const WorldLife(), 'cat', 1000).life;
      final swap = buy(other, film, 2000);
      expect(swap.coins, 0);
      var w = sit(sit(swap.life, 'a', 3000), 'b', 3000);
      expect((w.ticket!.idle, w.ticket!.at(999999)), (true, 0));
      w = ready(w, 'a');
      expect(go(w, 5000).ticket!.idle, isTrue, reason: 'one is not enough');
      expect(go(ready(ready(w, 'b'), 'a', on: false), 5000).ticket!.idle, true);
      w = go(ready(w, 'b'), 10000);
      expect(w.ticket!.idle, isFalse);
      // The countdown first, then it runs from the start.
      expect(w.ticket!.at(10000 + wait - 1), 0);
      expect(w.ticket!.at(10000 + wait + 1500), 1500);
      // The other phone says so as well: nothing jumps.
      expect(go(ready(w, 'b'), 11000).ticket!.start, w.ticket!.start);
      expect(() => buy(w, 'cat', 12000), _poor);

      // b leaves. Both phones may say so, only the first one counts.
      for (final at in [7000, 8000]) {
        w = Life.holdFilm(w, _day, film, at, gone: 'b', stays: 'a').life;
        w = WorldLife.decode(w.encode());
      }
      final t = w.ticket!;
      expect((t.idle, t.held, t.gone), (true, 7000, 'b'));
      expect(t.ready, {'a'});
      // However long it waits, the ticket stays good.
      expect(Life.over(t, 5000 + len.inMilliseconds * 9, len), isFalse);
      expect(go(w, 90000).ticket!.idle, isTrue, reason: 'b is not back');
      w = go(ready(sit(w, 'b', 90000), 'b'), 100000);
      expect(w.ticket!.gone, isNull);
      expect(w.ticket!.at(100000 + wait), 7000, reason: 'the same scene');
      expect(w.ticket!.at(100000 + wait + 900), 7900);

      // Another chapter: a countdown first, on both phones, then from there.
      WorldLife skip(WorldLife w, int at, int now) =>
          WorldLife.decode(Life.skipTo(w, _day, film, at, now).life.encode());
      final on = skip(w, 60000, 200000);
      expect(on.ticket!.idle, isFalse);
      expect(on.ticket!.go, 200000 + wait);
      expect(on.ticket!.at(200000), 60000);
      expect(on.ticket!.at(200000 + wait + 700), 60700);
      expect(skip(on, 0, 300000).ticket!.at(300000 + wait + 5), 5);
      // While it stands still, it only waits somewhere else.
      final held = Life.holdFilm(on, _day, film, 61000, gone: 'b', stays: 'a');
      final there = skip(held.life, 90000, 400000).ticket!;
      expect((there.idle, there.held, there.gone), (true, 90000, 'b'));
      expect(there.ready, {'a'});
      final before = sit(swap.life, 'a', 3000);
      expect(skip(before, 30000, 4000).ticket!.at(9999), 30000);
      expect(skip(before, 0, 4000).ticket!.held, isNull);
      expect(
        go(
          ready(ready(skip(before, 30000, 4000), 'a'), 'b'),
          5000,
        ).ticket!.at(5000 + wait + 10),
        30010,
      );
      expect(
        Life.skipTo(w, _day, 'cat', 5, 1).life.ticket!.start,
        w.ticket!.start,
      );

      final late = w.ticket!.start + len.inMilliseconds;
      expect(() => sit(w, 'a', late), _poor);
      expect(buy(w, 'cat', late).life.ticket!.film, 'cat');
      final end = Life.endFilm(w, _day, film).life;
      expect(end.ticket, isNull);
      expect(end.films, {film});
      // Both phones say the film ended; it counts once.
      expect(Life.endFilm(end, _day, film).life.xp, end.xp);
    });
  }

  test('wishes, prizes and jobs start again the next day', () {
    var w = Life.wish(const WorldLife(), _day, 'a', 3).life;
    expect(() => Life.wish(w, _day, 'a', 3), _poor);
    expect(Life.wish(w, _day, 'b', 3).life.wishes, {'a', 'b'});
    expect(Life.wish(w, '2026-12-24', 'a', 3).coins, greaterThan(0));
    for (var i = 0; i < prizePlays; i++) {
      w = Life.play(w, _day, 9, 'a', won: false).life;
    }
    expect(() => Life.play(w, _day, 9, 'a', won: false), _poor);
    expect(Life.playsLeft(w, '2026-12-24', 'a'), prizePlays);
  });

  test('a job counts once, and all three pay extra', () {
    final jobs = tasksOf(_day);
    expect(jobs.map((j) => j.id).toSet(), hasLength(3));
    var w = const WorldLife();
    var coins = 0;
    for (final j in [...jobs, ...jobs]) {
      final o = Life.task(w, _day, j.id);
      w = o.life;
      coins += o.coins;
    }
    expect(coins, 3 * taskCoins + allTasksCoins + (w.level - 1) * levelCoins);
  });

  test('what is saved comes back, and rubbish does no harm', () {
    final w = Life.talk(
      Life.askMatch(
        Life.buyGroceries(const WorldLife(), _day, 50, {'rice': 3}).life,
        _day,
        'a',
        'Half hearts',
        1,
      ).life,
      _day,
      'miko',
      3,
    ).life;
    expect(WorldLife.decode(w.encode()).encode(), w.encode());
    for (final bad in ['', '{', '[]', '{"xp":"no"}', '{"pantry":[1]}']) {
      expect(WorldLife.decode(bad).level, 1);
    }
  });

  test('every dish and recipe has something to look at', () {
    for (final id in [
      for (final d in menus.expand((m) => m)) d.id,
      for (final r in recipes) r.dish,
    ]) {
      expect(hasFood(id), isTrue, reason: id);
    }
    final ids = {for (final p in places) p.id};
    for (final t in dailyTasks) {
      expect(ids, contains(t.place), reason: t.id);
    }
  });

  test('matching looks match, whoever wears which half', () {
    expect(AvatarConfig.matchLooks.length, greaterThanOrEqualTo(12));
    final names = <String>{};
    for (final m in AvatarConfig.matchLooks) {
      expect(names.add(m.name), isTrue);
      const a = AvatarConfig(), b = AvatarConfig(skin: 3, hair: 4, body: 1);
      final x = m.half(0, a), y = m.half(1, b);
      expect(AvatarConfig.matchOf(x, y)?.name, m.name);
      expect(AvatarConfig.matchOf(y, x)?.name, m.name);
      expect(y.skin, 3, reason: 'only the clothes change');
      expect(y.body, 1);
    }
    expect(
      AvatarConfig.matchOf(const AvatarConfig(), const AvatarConfig()),
      isNull,
    );
  });

  test('where someone is goes stale by itself', () {
    final now = DateTime(2026, 12, 23, 12), ms = now.millisecondsSinceEpoch;
    expect(Whereabouts('mall', ms).fresh(now), isTrue);
    expect(
      Whereabouts('mall', ms).fresh(now.add(const Duration(minutes: 3))),
      isFalse,
    );
    expect(Whereabouts('', ms).fresh(now), isFalse, reason: 'they left');
  });

  test('scenes: words appear, a tap hurries, answers lead on', () async {
    final p = StoryPlayer()
      ..me = 'Mello'
      ..you = 'Bobby';
    addTearDown(p.dispose);
    final done = p.play([
      const Beat.say('', '{you} is here.'),
      const Beat.say(
        '',
        'Well?',
        answers: [
          Answer('Yes', [Beat.say('', 'Good.')], id: 'yes'),
          Answer('No', []),
        ],
      ),
    ]);
    expect(p.playing, isTrue);
    p.tick(.05);
    p.tap(); // all the words
    p.tap(); // the next line
    for (var i = 0; i < 100; i++) {
      p.tick(.05);
    }
    expect(p.beat!.answers, hasLength(2), reason: 'it waits for an answer');
    p.answer(p.beat!.answers.first);
    p.tick(.05);
    expect(p.playing, isTrue);
    p.finish();
    expect(await done, ['yes']);
    expect(p.playing, isFalse);
  });

  test('everybody in town has something to say', () {
    for (final t in cast.values) {
      expect(t.chapters, isNotEmpty, reason: t.name);
      expect(t.small, isNotEmpty, reason: t.name);
    }
    for (final id in arrivals.keys) {
      expect(places.any((p) => p.id == id), isTrue, reason: id);
    }
  });

  test('the claw can win and can miss', () {
    expect(prizeReach, greaterThan(0));
    expect(prizeReach, lessThan(.2));
  });

  test('only groceries that still fit are paid for', () {
    // Nothing to do with today's jobs, which pay coins.
    final day = [for (var i = 10; i < 29; i++) '2026-12-$i']
        .firstWhere((d) => !tasksOf(d).any((t) => t.id == 'grocery'));
    const w = WorldLife(pantry: {'rice': 97});
    final o = Life.buyGroceries(w, day, 50, {'rice': 9});
    expect(o.life.pantry['rice'], 99);
    expect(o.coins, -2 * groceryById('rice').price);
    expect(() => Life.buyGroceries(o.life, day, 50, {'rice': 1}), _poor);
  });

  test('the end of an old showing leaves new tickets alone', () {
    const w = WorldLife(ticket: Ticket('star'));
    expect(Life.endFilm(w, _day, 'star', start: 5).life.ticket, isNotNull);
    const on = WorldLife(ticket: Ticket('star', start: 5));
    expect(Life.endFilm(on, _day, 'star', start: 5).life.ticket, isNull);
  });
}
