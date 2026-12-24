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

void main() {
  group('paying', () {
    test('nothing can be had without the coins for it', () {
      const w = WorldLife();
      expect(() => Life.order(w, _day, 13, hiromitsuMenu.first), _poor);
      expect(() => Life.photos(w, _day, boothPrice - 1), _poor);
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

  test('a ticket is for one showing', () {
    LifeChange buy(WorldLife w, int now) =>
        Life.buyTicket(w, _day, 50, 'star', nowMs: now, lengthOf: _length);
    final len = _length('star');
    var w = buy(const WorldLife(), 1000).life;
    expect(() => buy(w, 2000), _poor, reason: 'one at a time');
    w = Life.startFilm(w, _day, 5000, len).life;
    // The other phone joins the same showing.
    expect(Life.startFilm(w, _day, 9000, len).life.ticket!.start, 5000);
    final late = 5000 + len.inMilliseconds;
    expect(() => Life.startFilm(w, _day, late, len), _poor);
    expect(buy(w, late).life.ticket!.start, 0);
    final end = Life.endFilm(w, _day, 'star').life;
    expect(end.ticket, isNull);
    expect(end.films, {'star'});
    // Both phones say the film ended; it counts once.
    expect(Life.endFilm(end, _day, 'star').life.xp, end.xp);
  });

  test('a film for two waits for the other one', () {
    bool two(String film) => film == 'moon';
    LifeChange buy(WorldLife w, String film) => Life.buyTicket(
      w,
      _day,
      50,
      film,
      nowMs: 1000,
      lengthOf: _length,
      forTwo: two,
    );
    final len = _length('moon');
    var w = buy(const WorldLife(), 'moon').life;
    // Not playing, so it can be handed in for something else.
    final other = buy(w, 'star');
    expect(other.coins, 0);
    expect(other.life.ticket!.film, 'star');
    expect(() => buy(other.life, 'moon'), _poor);

    w = Life.startFilm(w, _day, 5000, len, waits: true).life;
    w = WorldLife.decode(w.encode());
    expect(w.ticket!.held, 0);
    // However long it waits, the ticket stays good.
    expect(Life.over(w.ticket!, 5000 + len.inMilliseconds * 9, len), isFalse);
    w = Life.goOn(w, _day, 'moon', 90000).life;
    expect(w.ticket!.start, 90000);
    expect(w.ticket!.held, isNull);
    expect(() => buy(w, 'star'), _poor);
    // The second phone to say so changes nothing.
    expect(Life.goOn(w, _day, 'moon', 95000).life.ticket!.start, 90000);

    w = Life.holdFilm(w, _day, 'moon', 7000).life;
    w = Life.holdFilm(w, _day, 'moon', 8000).life;
    expect(w.ticket!.held, 7000);
    w = Life.goOn(w, _day, 'moon', 200000).life;
    expect(w.ticket!.start, 193000);
  });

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
      for (final d in [...hiromitsuMenu, ...cafeMenu, ...snackMenu]) d.id,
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
    final now = DateTime(2026, 12, 23, 12);
    var doc = Whereabouts.write(null, 'a', 'mall', now);
    doc = Whereabouts.write(doc, 'b', 'beach', now);
    expect(Whereabouts.of(doc, 'a')!.level, 'mall');
    expect(Whereabouts.of(doc, 'a')!.fresh(now), isTrue);
    expect(
      Whereabouts.of(doc, 'a')!.fresh(now.add(const Duration(minutes: 3))),
      isFalse,
    );
    doc = Whereabouts.write(doc, 'a', '', now);
    expect(Whereabouts.of(doc, 'a')!.fresh(now), isFalse);
    expect(Whereabouts.of(doc, 'b')!.fresh(now), isTrue);
    expect(Whereabouts.of('{oops', 'a'), isNull);
    expect(
      Whereabouts.of(Whereabouts.write('{oops', 'a', 'home', now), 'a')!.level,
      'home',
    );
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
    const w = WorldLife(pantry: {'rice': 97});
    final o = Life.buyGroceries(w, _day, 50, {'rice': 9});
    expect(o.life.pantry['rice'], 99);
    expect(o.coins, -2 * groceryById('rice').price);
    expect(() => Life.buyGroceries(o.life, _day, 50, {'rice': 1}), _poor);
  });

  test('the end of an old showing leaves new tickets alone', () {
    const w = WorldLife(ticket: Ticket('star'));
    expect(Life.endFilm(w, _day, 'star', start: 5).life.ticket, isNotNull);
    const on = WorldLife(ticket: Ticket('star', start: 5));
    expect(Life.endFilm(on, _day, 'star', start: 5).life.ticket, isNull);
  });
}
