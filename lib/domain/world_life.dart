import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../core/utils/shared_clock.dart';
import 'food.dart';
import 'models/auth_user.dart' show AppFailure;
import 'models/avatar_config.dart';
import 'models/space.dart' show DatePlan;

export 'food.dart';

// What the two of them carry around town and how it changes. Everything here is
// a pure function of the old state, so the repository can run it again safely
// inside a transaction, and tests need no phone.

const ticketPrice = 12, boothPrice = 6, soloPrice = 3;
const prizePrice = 1, prizeCoins = 4;
const prizePlays = 5, storyCoins = 12;

/// A little job for the day.
class DailyTask {
  const DailyTask(this.id, this.text, this.place);
  final String id, text;

  /// The place where it can be done.
  final String place;
}

const dailyTasks = [
  DailyTask('cook', 'Cook something at home', 'home'),
  DailyTask('music', 'Make some music', 'home2'),
  DailyTask('paint', 'Paint a picture', 'home2'),
  DailyTask('read', 'Read a book', 'home2'),
  DailyTask('gym', 'Work out in the gym', 'home2'),
  DailyTask('relax', 'Soak in the bath or the hot tub', 'home'),
  DailyTask('computer', 'Play a round on the computer', 'home'),
  DailyTask('chores', 'Do the laundry', 'home'),
  DailyTask('stars', 'Look through the telescope', 'home2'),
  DailyTask('eat', 'Have something at Hiromitsu', 'hiromitsu'),
  DailyTask('coffee', 'Get something at Sunny Cafe', 'cafe'),
  DailyTask('grocery', 'Go to the grocery', 'mall'),
  DailyTask('dance', 'Hit the dance machine', 'mall'),
  DailyTask('wish', 'Make a wish at the fountain', 'mall'),
  DailyTask('photo', 'Take a photo strip together', 'mall'),
  DailyTask('movie', 'See a film', 'mall2'),
  DailyTask('bench', 'Sit on a bench outside', 'town'),
  DailyTask('sea', 'Fish, build or sit by the fire', 'beach'),
  DailyTask('wheel', 'Ride the giant wheel', 'fair'),
  DailyTask('hug', 'Hug each other', 'home'),
  DailyTask('coaster', 'Ride the Comet roller coaster', 'fair'),
  DailyTask('rides', 'Try three different rides', 'fair'),
  DailyTask('slide', 'Go down the Rainbow Slide', 'fair'),
  DailyTask('fireworks', 'Watch the fireworks on the hill', 'fair'),
  DailyTask('share', 'Buy a snack for two', 'fair'),
  DailyTask('games', 'Win something at the fair', 'fair'),
];

const taskCoins = 6, allTasksCoins = 12, levelCoins = 10;

/// Tests take the jobs of this day on every date: a job done brings coins, and
/// what they count would depend on the day they run.
@visibleForTesting
String? jobsOfDay;

/// The three jobs of [day], the same on both phones.
List<DailyTask> tasksOf(String day) {
  var h = 17;
  for (final u in (jobsOfDay ?? day).codeUnits) {
    h = (h * 31 + u) & 0x3fffffff;
  }
  final r = math.Random(h);
  final left = [...dailyTasks];
  return [for (var i = 0; i < 3; i++) left.removeAt(r.nextInt(left.length))];
}

/// The experience at which level [n] starts (level 1 at 0).
int xpFor(int n) => 15 * n * (n - 1);

const levelNames = [
  'New in town',
  'Settling in',
  'Regulars',
  'Local favourites',
  'Talk of the town',
  'Sweethearts',
  'Dream team',
  'Town legends',
  'Inseparable',
  'Forever and ever',
];

String levelName(int level) =>
    levelNames[(level - 1).clamp(0, levelNames.length - 1)];

/// A film ticket for two. [start] is when the film began, or 0 before that.
@immutable
class Ticket {
  const Ticket(
    this.film, {
    this.start = 0,
    this.held,
    this.go = 0,
    this.ready = const {},
    this.gone,
    this.alone,
  });
  final String film;
  final int start;

  /// How many milliseconds in it stands still, or null while it runs.
  final int? held;

  /// The end of the countdown: nothing moves before it, on either phone.
  final int go;

  /// Who said to be ready, while it stands still.
  final Set<String> ready;

  /// Who left, so that it stopped.
  final String? gone;

  /// Who began it without the other one, while it runs. It does not stop for
  /// the other one, who can still come and sit down.
  final String? alone;

  /// Nobody is watching it right now: it has not begun, or it is paused.
  bool get idle => start == 0 || held != null;

  /// How many milliseconds into the film it is at [nowMs].
  int at(int nowMs) =>
      held ?? (start == 0 ? 0 : math.max(0, math.max(nowMs, go) - start));
}

/// Something done for the one who was asleep, to be read after waking up.
@immutable
class SleepNote {
  const SleepNote(this.by, this.kind, this.at);

  /// [kind] is `kissed` or `tucked`.
  final String by, kind;
  final int at;
}

/// Someone asked the other to wear the matching half of a look.
@immutable
class MatchAsk {
  const MatchAsk(this.by, this.look, this.half);
  final String by, look;

  /// Which half the asker wears (0 or 1).
  final int half;
}

/// A strip from the photobooth: not the picture, only what it takes to draw it
/// again, which is next to nothing.
@immutable
class StripCard {
  const StripCard({
    required this.at,
    required this.poses,
    required this.curtain,
    required this.paper,
    required this.a,
    required this.b,
    required this.names,
    this.shoot = 0,
  });

  /// Which photos these are: the same on both phones that took them.
  final int shoot;

  /// When it was taken, in milliseconds. No two of a pair are the same.
  final int at;

  /// The poses, the curtain and the paper, by name.
  final List<String> poses;
  final String curtain, paper;

  /// What the two of you looked like then. One of just one person has no [b].
  final AvatarConfig a;
  final AvatarConfig? b;
  final String names;

  /// The same, taken at [at].
  StripCard takenAt(int at) => _with(at: at);

  /// The same, with [props] on the first and the second of us.
  StripCard wearing(int first, int second) => _with(
    a: a.copyWith(props: first),
    b: b?.copyWith(props: second),
  );

  StripCard _with({int? at, AvatarConfig? a, AvatarConfig? b}) => StripCard(
    at: at ?? this.at,
    poses: poses,
    curtain: curtain,
    paper: paper,
    a: a ?? this.a,
    b: b ?? this.b,
    names: names,
    shoot: shoot,
  );

  static StripCard? decode(Object? v) {
    if (v is! Map) return null;
    final at = v['t'], poses = v['p'];
    if (at is! num || poses is! List || poses.isEmpty) return null;
    AvatarConfig look(Object? m) =>
        AvatarConfig.fromMap(m is Map ? m.cast<String, dynamic>() : null);
    return StripCard(
      at: at.toInt(),
      poses: [for (final p in poses.take(6)) '$p'],
      curtain: '${v['c']}',
      paper: '${v['s']}',
      a: look(v['a']),
      b: v['b'] is Map ? look(v['b']) : null,
      names: '${v['n'] ?? ''}',
      shoot: (v['i'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, Object> encode() => {
    't': at,
    'p': poses,
    'c': curtain,
    's': paper,
    'a': a.toMap(),
    'b': ?b?.toMap(),
    'n': names,
    if (shoot != 0) 'i': shoot,
  };
}

/// How many strips the gallery keeps. The oldest make room.
const galleryStrips = 60;

@immutable
class WorldLife {
  const WorldLife({
    this.pantry = const {},
    this.xp = 0,
    this.day = '',
    this.done = const {},
    this.wishes = const {},
    this.plays = const {},
    this.ticket,
    this.ask,
    this.cooked = const {},
    this.strips = 0,
    this.films = const {},
    this.places = const {},
    this.friends = const {},
    this.met = const {},
    this.gallery = const [],
    this.notes = const [],
    this.rest = const {},
  });

  final Map<String, int> pantry;
  final int xp;

  /// The day [done], [wishes] and [plays] are about.
  final String day;
  final Set<String> done;

  /// Who has made a wish, and how often each has played for prizes.
  final Set<String> wishes;
  final Map<String, int> plays;
  final Ticket? ticket;
  final MatchAsk? ask;

  /// Recipes made, films seen and places visited, ever.
  final Set<String> cooked, films, places;

  /// How many chapters of each townsperson's story you have heard, and who you
  /// talked to today.
  final Map<String, int> friends;
  final Set<String> met;
  final int strips;

  /// The strips from the photobooth, oldest first.
  final List<StripCard> gallery;

  /// What was done for the one who is asleep and has not been read yet.
  final List<SleepNote> notes;

  /// Whether [by] tucked the other one in, and they are still sleeping on it.
  bool tuckedBy(String by) =>
      notes.any((n) => n.by == by && n.kind == 'tucked');

  /// What a newer version of the app wrote here. It is kept as it is, so the
  /// phone that was not updated yet does not wipe it out.
  final Map<String, dynamic> rest;

  int get level {
    var n = 1;
    while (xp >= xpFor(n + 1)) {
      n++;
    }
    return n;
  }

  /// How far into this level, 0 to 1.
  double get progress {
    final n = level;
    return (xp - xpFor(n)) / (xpFor(n + 1) - xpFor(n));
  }

  /// This, with a new day begun if [today] is one.
  WorldLife on(String today) => day == today
      ? this
      : _with(day: today, done: {}, wishes: {}, plays: {}, met: {});

  WorldLife _with({
    Map<String, int>? pantry,
    int? xp,
    String? day,
    Set<String>? done,
    Set<String>? wishes,
    Map<String, int>? plays,
    Ticket? Function()? ticket,
    MatchAsk? Function()? ask,
    Set<String>? cooked,
    Set<String>? films,
    Set<String>? places,
    int? strips,
    Map<String, int>? friends,
    Set<String>? met,
    List<StripCard>? gallery,
    List<SleepNote>? notes,
  }) => WorldLife(
    pantry: pantry ?? this.pantry,
    xp: xp ?? this.xp,
    day: day ?? this.day,
    done: done ?? this.done,
    wishes: wishes ?? this.wishes,
    plays: plays ?? this.plays,
    ticket: ticket == null ? this.ticket : ticket(),
    ask: ask == null ? this.ask : ask(),
    cooked: cooked ?? this.cooked,
    films: films ?? this.films,
    places: places ?? this.places,
    strips: strips ?? this.strips,
    friends: friends ?? this.friends,
    met: met ?? this.met,
    gallery: gallery ?? this.gallery,
    notes: notes ?? this.notes,
    rest: rest,
  );

  static const _known = {
    'pantry',
    'xp',
    'day',
    'done',
    'wishes',
    'plays',
    'ticket',
    'ask',
    'cooked',
    'films',
    'places',
    'strips',
    'friends',
    'met',
    'gallery',
    'notes',
    'dress',
    'solo',
  };

  /// The strip of the two of you that was printed just before [now], if any.
  StripCard? printed(int now) {
    for (final s in gallery.reversed) {
      final ago = now - s.at;
      if (s.b != null && ago > -5000 && ago < 20000) return s;
    }
    return null;
  }

  /// [card] as it was printed already: both phones print the strip they took
  /// together, and it is paid for once.
  StripCard? printedAs(StripCard card, int now) {
    if (card.b == null) return null;
    if (card.shoot != 0) {
      // However long ago: it may have failed here and be tried again.
      for (final s in gallery.reversed) {
        if (s.shoot == card.shoot) return s;
      }
    }
    final s = printed(now);
    return s != null &&
            (s.shoot == 0 || card.shoot == 0) &&
            s.poses.join('/') == card.poses.join('/')
        ? s
        : null;
  }

  static WorldLife decode(String? text) {
    if (text == null || text.isEmpty) return const WorldLife();
    try {
      final m = jsonDecode(text) as Map<String, dynamic>;
      Set<String> names(String k) => {
        for (final v in (m[k] as List?) ?? const []) v.toString(),
      };
      Map<String, int> counts(String k) => {
        for (final e in ((m[k] as Map?) ?? const {}).entries)
          if (e.value is num && (e.value as num) > 0)
            e.key.toString(): (e.value as num).toInt(),
      };
      final t = m['ticket'], a = m['ask'], solo = m['solo'];
      final dress = m['dress'] is Map ? m['dress'] as Map : const {};
      StripCard? strip(Object? v) {
        final s = StripCard.decode(v), d = s == null ? null : dress['${s.at}'];
        const most = 1 << 40;
        return d is List &&
                d.length == 2 &&
                d.every((n) => n is int && n >= 0 && n < most)
            ? s!.wearing(d[0] as int, d[1] as int)
            : s;
      }

      return WorldLife(
        pantry: counts('pantry'),
        xp: math.max(0, (m['xp'] as num?)?.toInt() ?? 0),
        day: m['day'] as String? ?? '',
        done: names('done'),
        wishes: names('wishes'),
        plays: counts('plays'),
        ticket: t is Map
            ? Ticket(
                '${t['f']}',
                start: (t['s'] as num?)?.toInt() ?? 0,
                held: (t['h'] as num?)?.toInt(),
                go: (t['g'] as num?)?.toInt() ?? 0,
                ready: {
                  if (t['r'] case final List all)
                    for (final v in all) '$v',
                },
                gone: t['b'] as String?,
                alone: solo is Map && t['h'] == null && solo['s'] == t['s']
                    ? solo['by'] as String?
                    : null,
              )
            : null,
        ask: a is Map
            ? MatchAsk(
                '${a['by']}',
                '${a['l']}',
                (a['h'] as num?)?.toInt() ?? 0,
              )
            : null,
        cooked: names('cooked'),
        films: names('films'),
        places: names('places'),
        strips: (m['strips'] as num?)?.toInt() ?? 0,
        friends: counts('friends'),
        met: names('met'),
        gallery: [
          if (m['gallery'] case final List all)
            for (final v in all) ?strip(v),
        ],
        notes: [
          if (m['notes'] case final List all)
            for (final v in all)
              if (v is Map && v['t'] is num)
                SleepNote('${v['b']}', '${v['k']}', (v['t'] as num).toInt()),
        ],
        rest: {
          for (final e in m.entries)
            if (!_known.contains(e.key)) e.key: e.value,
        },
      );
    } catch (_) {
      // A broken document must not lock anyone out of town.
      return const WorldLife();
    }
  }

  String encode() => jsonEncode({
    ...rest,
    'pantry': pantry,
    'xp': xp,
    'day': day,
    'done': [...done],
    'wishes': [...wishes],
    'plays': plays,
    if (ticket != null)
      'ticket': {
        'f': ticket!.film,
        's': ticket!.start,
        'h': ?ticket!.held,
        if (ticket!.go > 0) 'g': ticket!.go,
        if (ticket!.ready.isNotEmpty) 'r': [...ticket!.ready],
        'b': ?ticket!.gone,
      },
    // Apart from the ticket: a phone with an older version writes that again
    // without it, and the film would stop for the one who is not there. It
    // counts for the film that began then, and only while that runs.
    if (ticket?.alone case final by?) 'solo': {'by': by, 's': ticket!.start},
    if (ask != null) 'ask': {'by': ask!.by, 'l': ask!.look, 'h': ask!.half},
    'cooked': [...cooked],
    'films': [...films],
    'places': [...places],
    'strips': strips,
    'friends': friends,
    'met': [...met],
    if (gallery.isNotEmpty) 'gallery': [for (final s in gallery) s.encode()],
    // What you wore in the booth, apart from the strips: a phone with an older
    // version writes those again without it, but leaves this as it is.
    if (gallery.any((s) => s.a.props != 0 || (s.b?.props ?? 0) != 0))
      'dress': {
        for (final s in gallery)
          if (s.a.props != 0 || (s.b?.props ?? 0) != 0)
            '${s.at}': [s.a.props, s.b?.props ?? 0],
      },
    if (notes.isNotEmpty)
      'notes': [
        for (final n in notes) {'b': n.by, 'k': n.kind, 't': n.at},
      ],
  });
}

/// The state after something happened, and the coins it brought or cost.
typedef LifeChange = ({WorldLife life, int coins});

/// The day it is for both of you, wherever you are: the UTC one, like the
/// streaks and the daily question. With each phone's own date, two time zones
/// would keep starting the day over for each other.
String todayKey([DateTime? now]) =>
    DatePlan.dayKey((now ?? SharedClock.now()).toUtc());

void _pay(int coins, int price) {
  if (coins < price) {
    throw AppFailure(
      'That costs $price coins and you two have $coins. '
      'Play a game or finish a task to earn more.',
    );
  }
}

/// [xp] more, the daily [task] ticked off if it is one of today's, and the
/// rewards that come with both. [coins] is what the act itself cost or paid.
LifeChange _after(WorldLife w, int xp, {String? task, int coins = 0}) {
  final before = w.level;
  var gain = xp, pay = coins;
  var done = w.done;
  final today = tasksOf(w.day);
  if (task != null && !done.contains(task) && today.any((t) => t.id == task)) {
    done = {...done, task};
    gain += 10;
    pay += taskCoins;
    if (today.every((t) => done.contains(t.id))) pay += allTasksCoins;
  }
  final next = w._with(xp: w.xp + gain, done: done);
  if (next.level > before) pay += levelCoins;
  return (life: next, coins: pay);
}

/// Everything that can happen to a [WorldLife].
abstract final class Life {
  /// Doing something that may be one of today's jobs.
  static LifeChange task(WorldLife w, String day, String task) {
    final now = w.on(day);
    if (now.done.contains(task) || !tasksOf(day).any((t) => t.id == task)) {
      return (life: now, coins: 0);
    }
    return _after(now, 0, task: task);
  }

  /// The first visit to a place is worth something.
  static LifeChange visit(WorldLife w, String day, String place) {
    final now = w.on(day);
    if (now.places.contains(place)) return (life: now, coins: 0);
    return _after(now._with(places: {...now.places, place}), 5);
  }

  static LifeChange buyGroceries(
    WorldLife w,
    String day,
    int coins,
    Map<String, int> basket,
  ) {
    var price = 0, full = false;
    final pantry = {...w.pantry};
    basket.forEach((id, n) {
      if (n <= 0) return;
      // Only what still fits in the kitchen is bought.
      final have = pantry[id] ?? 0, take = math.min(n, 99 - have);
      if (take <= 0) {
        full = true;
        return;
      }
      price += groceryById(id).price * take;
      pantry[id] = have + take;
    });
    if (price == 0 && full) {
      throw const AppFailure('Your kitchen is full of that already.');
    }
    if (price == 0) throw const AppFailure('Your basket is empty.');
    _pay(coins, price);
    return _after(
      w.on(day)._with(pantry: pantry),
      2,
      task: 'grocery',
      coins: -price,
    );
  }

  /// Cooking uses up the pantry. A dish made for the first time pays a little.
  static LifeChange cook(WorldLife w, String day, Recipe r) {
    final pantry = {...w.pantry};
    for (final id in r.needs) {
      final n = pantry[id] ?? 0;
      if (n == 0) {
        throw AppFailure(
          'You are out of ${groceryById(id).name.toLowerCase()}.',
        );
      }
      n == 1 ? pantry.remove(id) : pantry[id] = n - 1;
    }
    final first = !w.cooked.contains(r.id);
    return _after(
      w.on(day)._with(pantry: pantry, cooked: {...w.cooked, r.id}),
      first ? 15 : 8,
      task: 'cook',
      coins: first ? 5 : 0,
    );
  }

  /// Pays for [d], for one or for [two].
  static LifeChange order(
    WorldLife w,
    String day,
    int coins,
    Dish d, {
    bool two = false,
  }) {
    final price = d.priceFor(two: two);
    _pay(coins, price);
    return _after(
      w.on(day),
      price,
      task: hiromitsuMenu.contains(d)
          ? 'eat'
          : cafeMenu.contains(d)
          ? 'coffee'
          : two
          ? 'share'
          : null,
      coins: -price,
    );
  }

  /// Whether a film that began at [t]'s start has run its [length].
  static bool over(Ticket t, int nowMs, Duration length) =>
      t.start > 0 && t.held == null && nowMs - t.start >= length.inMilliseconds;

  static LifeChange buyTicket(
    WorldLife w,
    String day,
    int coins,
    String film, {
    required int nowMs,
    required Duration Function(String film) lengthOf,
  }) {
    final had = w.ticket;
    if (had != null && had.idle) {
      // It is not playing, so it can be handed in for another film.
      return (life: w.on(day)._with(ticket: () => Ticket(film)), coins: 0);
    }
    if (had != null && !over(had, nowMs, lengthOf(had.film))) {
      throw const AppFailure('You already have tickets. Enjoy the film first!');
    }
    _pay(coins, ticketPrice);
    return _after(
      w.on(day)._with(ticket: () => Ticket(film)),
      2,
      coins: -ticketPrice,
    );
  }

  /// How long the countdown is once both are ready: enough for the news to reach
  /// the slower phone, so the film begins on both at the same moment.
  static const countdown = Duration(seconds: 4);

  /// [uid] takes a seat. Nothing begins yet: that takes the two of you, see
  /// [ready]. A film that is playing is joined where it is, and one that began
  /// more than [length] ago is over, so its ticket is used up.
  static LifeChange sitDown(
    WorldLife w,
    String day,
    String uid,
    int nowMs,
    Duration length,
  ) {
    final t = w.ticket;
    if (t == null) {
      throw const AppFailure('You need tickets. The booth is in the lobby.');
    }
    if (over(t, nowMs, length)) {
      throw const AppFailure(
        'That film is over. Get new tickets for the next.',
      );
    }
    // Being ready the last time does not count.
    return ready(w, day, t.film, uid, on: false);
  }

  /// [uid] is ready for [film], or not after all.
  static LifeChange ready(
    WorldLife w,
    String day,
    String film,
    String uid, {
    bool on = true,
  }) {
    final t = w.ticket, now = w.on(day);
    if (t == null || t.film != film || !t.idle || t.ready.contains(uid) == on) {
      return (life: now, coins: 0);
    }
    return (
      life: now._with(
        ticket: () => Ticket(
          film,
          start: t.start,
          held: t.held,
          ready: on ? {...t.ready, uid} : t.ready.difference({uid}),
          gone: t.gone,
        ),
      ),
      coins: 0,
    );
  }

  /// All of [both] are ready: [film] begins, or goes on from where it stopped,
  /// when the countdown is over.
  static LifeChange goOn(
    WorldLife w,
    String day,
    String film,
    Set<String> both,
    int nowMs,
  ) {
    final t = w.ticket, now = w.on(day);
    if (t == null || t.film != film || !t.idle || !t.ready.containsAll(both)) {
      return (life: now, coins: 0);
    }
    final go = nowMs + countdown.inMilliseconds;
    return (
      life: now._with(
        ticket: () => Ticket(film, start: go - (t.held ?? 0), go: go),
      ),
      coins: 0,
    );
  }

  /// [uid] does not wait for the other one: [film] begins, or goes on from where
  /// it stopped, when the countdown is over.
  static LifeChange watchAlone(
    WorldLife w,
    String day,
    String film,
    String uid,
    int nowMs,
  ) {
    final t = w.ticket, now = w.on(day);
    if (t == null || t.film != film || !t.idle) return (life: now, coins: 0);
    final go = nowMs + countdown.inMilliseconds;
    return (
      life: now._with(
        ticket: () =>
            Ticket(film, start: go - (t.held ?? 0), go: go, alone: uid),
      ),
      coins: 0,
    );
  }

  /// [gone] left: [film] stops [at] milliseconds in, on both phones. Whoever
  /// [stays] is still ready, so it goes on as soon as the other one is. With
  /// [showing] only the one that began then: a phone that was late to hear of
  /// another chapter does not stop that. One that somebody watches alone only
  /// stops for them.
  static LifeChange holdFilm(
    WorldLife w,
    String day,
    String film,
    int at, {
    required String gone,
    String? stays,
    int? showing,
  }) {
    final t = w.ticket, now = w.on(day);
    if (t == null ||
        t.film != film ||
        (showing != null && t.start != showing) ||
        (t.alone != null && t.alone != gone)) {
      return (life: now, coins: 0);
    }
    final begun = !t.idle || t.held != null;
    return (
      life: now._with(
        ticket: () => Ticket(
          film,
          start: t.start,
          held: t.idle ? t.held : math.max(0, at),
          ready: t.idle ? t.ready.difference({gone}) : {?stays},
          gone: begun ? gone : null,
        ),
      ),
      coins: 0,
    );
  }

  /// [film] goes to [at] milliseconds, on both phones: another chapter. One that
  /// plays goes on from there after a countdown, one that stands still waits
  /// there until the two are ready.
  static LifeChange skipTo(
    WorldLife w,
    String day,
    String film,
    int at,
    int nowMs,
  ) {
    final t = w.ticket, now = w.on(day);
    if (t == null || t.film != film) return (life: now, coins: 0);
    final to = math.max(0, at), go = nowMs + countdown.inMilliseconds;
    return (
      life: now._with(
        ticket: () => t.idle
            ? Ticket(
                film,
                start: t.start,
                held: to == 0 && t.start == 0 ? null : to,
                ready: t.ready,
                gone: t.gone,
              )
            : Ticket(film, start: go - to, go: go, alone: t.alone),
      ),
      coins: 0,
    );
  }

  /// [by] did something for the one who is asleep: they read it later. Twice the
  /// same is told once.
  static LifeChange leaveNote(
    WorldLife w,
    String day,
    String by,
    String kind,
    int nowMs,
  ) => (
    life: w
        .on(day)
        ._with(
          notes: [
            for (final n in w.notes)
              if (n.by != by || n.kind != kind) n,
            SleepNote(by, kind, nowMs),
          ],
        ),
    coins: 0,
  );

  /// [uid] woke up and read what the other one did. What was not [told] yet,
  /// by the time it was done, is left for the next time.
  static LifeChange readNotes(
    WorldLife w,
    String day,
    String uid, {
    Set<int>? told,
  }) => (
    life: w
        .on(day)
        ._with(
          notes: [
            for (final n in w.notes)
              if (n.by == uid || told != null && !told.contains(n.at)) n,
          ],
        ),
    coins: 0,
  );

  /// The credits have rolled on the showing that began at [start]. New tickets
  /// for the same film are not used up by a phone that was late to see the end.
  static LifeChange endFilm(
    WorldLife w,
    String day,
    String film, {
    int? start,
  }) {
    final t = w.ticket;
    if (t?.film != film || (start != null && t?.start != start)) {
      return (life: w.on(day), coins: 0);
    }
    return _after(
      w.on(day)._with(ticket: () => null, films: {...w.films, film}),
      20,
      task: 'movie',
    );
  }

  /// A chat with [who], who has [chapters] chapters to tell, one a day. Hearing
  /// the whole story earns a present.
  static LifeChange talk(WorldLife w, String day, String who, int chapters) {
    final now = w.on(day);
    if (now.met.contains(who)) return (life: now, coins: 0);
    final heard = math.min(chapters, (now.friends[who] ?? 0) + 1);
    final ended = heard == chapters && (now.friends[who] ?? 0) < chapters;
    return _after(
      now._with(friends: {...now.friends, who: heard}, met: {...now.met, who}),
      4,
      coins: ended ? storyCoins : 0,
    );
  }

  /// A strip from the photobooth, which goes into the gallery of you both. One
  /// of a single person costs half, and is not the job for today.
  static LifeChange photos(WorldLife w, String day, int coins, StripCard card) {
    final solo = card.b == null, price = solo ? soloPrice : boothPrice;
    // Both phones print it: one strip, paid once.
    if (w.printedAs(card, card.at) != null) return (life: w, coins: 0);
    _pay(coins, price);
    final all = [
      for (final s in w.gallery)
        if (s.at != card.at) s,
      card,
    ];
    return _after(
      w
          .on(day)
          ._with(
            strips: w.strips + 1,
            gallery: all.sublist(math.max(0, all.length - galleryStrips)),
          ),
      solo ? 3 : 10,
      task: solo ? null : 'photo',
      coins: -price,
    );
  }

  /// Takes the strip of [at] out of the gallery.
  static LifeChange dropStrip(WorldLife w, String day, int at) => (
    life: w
        .on(day)
        ._with(
          gallery: [
            for (final s in w.gallery)
              if (s.at != at) s,
          ],
        ),
    coins: 0,
  );

  /// One wish each a day. The fountain gives [found] coins back.
  static LifeChange wish(WorldLife w, String day, String uid, int found) {
    final now = w.on(day);
    if (now.wishes.contains(uid)) {
      throw const AppFailure('One wish a day. Come back tomorrow!');
    }
    return _after(
      now._with(wishes: {...now.wishes, uid}),
      3,
      task: 'wish',
      coins: found.clamp(1, 8),
    );
  }

  /// How many goes [uid] has left today at [game]. Every game has its own.
  static int playsLeft(
    WorldLife w,
    String day,
    String uid, [
    String game = 'claw',
  ]) => prizePlays - (w.on(day).plays['$game:$uid'] ?? 0);

  /// A go at the claw, the balloons or another game with a prize.
  static LifeChange play(
    WorldLife w,
    String day,
    int coins,
    String uid, {
    required bool won,
    String game = 'claw',
  }) {
    final key = '$game:$uid';
    final now = w.on(day), n = now.plays[key] ?? 0;
    if (n >= prizePlays) {
      throw const AppFailure('That was your last go today. Back tomorrow!');
    }
    _pay(coins, prizePrice);
    return _after(
      now._with(plays: {...now.plays, key: n + 1}),
      won ? 4 : 1,
      coins: (won ? prizeCoins : 0) - prizePrice,
    );
  }

  static LifeChange askMatch(
    WorldLife w,
    String day,
    String uid,
    String look,
    int half,
  ) => (life: w.on(day)._with(ask: () => MatchAsk(uid, look, half)), coins: 0);

  static LifeChange endAsk(WorldLife w, String day, {bool wore = false}) => wore
      ? _after(w.on(day)._with(ask: () => null), 8)
      : (life: w.on(day)._with(ask: () => null), coins: 0);
}
