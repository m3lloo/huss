import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../core/utils/shared_clock.dart';
import 'models/auth_user.dart' show AppFailure;
import 'models/space.dart' show DatePlan;

// What the two of them carry around town and how it changes. Everything here is
// a pure function of the old state, so the repository can run it again safely
// inside a transaction, and tests need no phone.

/// Something from the grocery.
class Grocery {
  const Grocery(this.id, this.name, this.price, this.color);
  final String id, name;
  final int price, color;
}

const groceries = [
  Grocery('rice', 'Rice', 1, 0xFFF3EFE2),
  Grocery('egg', 'Eggs', 1, 0xFFFFE9C9),
  Grocery('milk', 'Milk', 1, 0xFFDDEBFA),
  Grocery('flour', 'Flour', 1, 0xFFEADBC0),
  Grocery('carrot', 'Carrots', 1, 0xFFF28C38),
  Grocery('tomato', 'Tomatoes', 1, 0xFFE5484D),
  Grocery('greens', 'Greens', 1, 0xFF4FA36B),
  Grocery('noodles', 'Noodles', 2, 0xFFF2D27A),
  Grocery('chicken', 'Chicken', 2, 0xFFE8B48A),
  Grocery('fish', 'Fish', 2, 0xFF8FB9D8),
  Grocery('cheese', 'Cheese', 2, 0xFFFFC94D),
  Grocery('berries', 'Strawberries', 2, 0xFFFF5C84),
  Grocery('choco', 'Chocolate', 2, 0xFF7A4B30),
];

Grocery groceryById(String id) => groceries.firstWhere((g) => g.id == id);

/// Something to cook at home, out of the pantry.
class Recipe {
  const Recipe(this.id, this.name, this.needs, this.dish);
  final String id, name;
  final List<String> needs;

  /// The food model that lands on the table.
  final String dish;
}

const recipes = [
  Recipe('omelette', 'Heart omelette', ['egg', 'milk'], 'omelette'),
  Recipe('onigiri', 'Onigiri for two', ['rice', 'fish'], 'onigiri'),
  Recipe('pancakes', 'Pancake tower', ['flour', 'egg', 'milk'], 'pancakes'),
  Recipe('salad', 'Garden salad', ['greens', 'tomato', 'carrot'], 'salad'),
  Recipe('pasta', 'Tomato noodles', ['noodles', 'tomato', 'cheese'], 'pasta'),
  Recipe('curry', 'Cosy curry', ['rice', 'chicken', 'carrot'], 'curry'),
  Recipe('soup', 'Chicken noodle soup', [
    'noodles',
    'chicken',
    'greens',
  ], 'ramen'),
  Recipe('cake', 'Strawberry cake', [
    'flour',
    'egg',
    'milk',
    'berries',
  ], 'cake'),
  Recipe('brownies', 'Brownies', ['flour', 'egg', 'choco'], 'brownies'),
];

/// Something on a menu. [seated] dishes come to a table with a little scene.
class Dish {
  const Dish(this.id, this.name, this.about, this.price, {this.seated = false});
  final String id, name, about;
  final int price;
  final bool seated;
}

const hiromitsuMenu = [
  Dish(
    'sushi',
    'Sushi for two',
    'Twelve pieces, made in front of you',
    14,
    seated: true,
  ),
  Dish(
    'ramen',
    'Hiromitsu ramen',
    'Two bowls, one secret broth',
    12,
    seated: true,
  ),
  Dish(
    'tempura',
    'Tempura set',
    'Crisp prawns and vegetables',
    11,
    seated: true,
  ),
  Dish('gyoza', 'Gyoza', 'Eight, and nobody shares fairly', 7, seated: true),
  Dish('mochi', 'Mochi trio', 'Matcha, sesame and strawberry', 5),
  Dish('matcha', 'Matcha for two', 'Whisked by the chef', 4),
];

const cafeMenu = [
  Dish('latte', 'Two lattes', 'One with a heart, one with a star', 4),
  Dish('cocoa', 'Hot cocoa', 'With far too many marshmallows', 4),
  Dish('croissant', 'Warm croissants', 'Straight from the oven', 5),
  Dish('waffle', 'Waffle to share', 'One plate, two forks', 7, seated: true),
  Dish('parfait', 'Berry parfait', 'Tall, pink and wobbly', 6, seated: true),
];

const snackMenu = [
  Dish('popcorn', 'Popcorn', 'The big bucket', 3),
  Dish('icecream', 'Ice cream', 'Two scoops each', 3),
  Dish('candy', 'Candy floss', 'Bigger than your head', 3),
  Dish('soda', 'Soda', 'One cup, two straws', 2),
  Dish('hotdog', 'Hot dogs', 'Mustard on yours', 4),
];

Dish? dishById(String id) {
  for (final d in [...hiromitsuMenu, ...cafeMenu, ...snackMenu]) {
    if (d.id == id) return d;
  }
  return null;
}

const ticketPrice = 12, boothPrice = 6, prizePrice = 1, prizeCoins = 4;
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
  DailyTask('photo', 'Take a photo strip', 'mall'),
  DailyTask('movie', 'See a film', 'mall2'),
  DailyTask('bench', 'Sit on a bench outside', 'town'),
  DailyTask('sea', 'Fish, build or sit by the fire', 'beach'),
  DailyTask('wheel', 'Ride the giant wheel', 'fair'),
  DailyTask('hug', 'Hug each other', 'home'),
];

const taskCoins = 6, allTasksCoins = 12, levelCoins = 10;

/// The three jobs of [day], the same on both phones.
List<DailyTask> tasksOf(String day) {
  var h = 17;
  for (final u in day.codeUnits) {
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
  const Ticket(this.film, {this.start = 0, this.held});
  final String film;
  final int start;

  /// How many milliseconds in it stands still, waiting for the other one, or
  /// null while it runs.
  final int? held;

  /// Nobody is watching it right now.
  bool get idle => start == 0 || held != null;
}

/// Someone asked the other to wear the matching half of a look.
@immutable
class MatchAsk {
  const MatchAsk(this.by, this.look, this.half);
  final String by, look;

  /// Which half the asker wears (0 or 1).
  final int half;
}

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
  );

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
      final t = m['ticket'], a = m['ask'];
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
      );
    } catch (_) {
      // A broken document must not lock anyone out of town.
      return const WorldLife();
    }
  }

  String encode() => jsonEncode({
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
        if (ticket!.held != null) 'h': ticket!.held,
      },
    if (ask != null) 'ask': {'by': ask!.by, 'l': ask!.look, 'h': ask!.half},
    'cooked': [...cooked],
    'films': [...films],
    'places': [...places],
    'strips': strips,
    'friends': friends,
    'met': [...met],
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

  static LifeChange order(WorldLife w, String day, int coins, Dish d) {
    _pay(coins, d.price);
    return _after(
      w.on(day),
      d.price,
      task: hiromitsuMenu.contains(d)
          ? 'eat'
          : cafeMenu.contains(d)
          ? 'coffee'
          : null,
      coins: -d.price,
    );
  }

  /// Whether a film that began at [t]'s start has run its [length].
  static bool over(Ticket t, int nowMs, Duration length) =>
      t.start > 0 && t.held == null && nowMs - t.start >= length.inMilliseconds;

  /// Whether [t] can be handed in for another film: it is for one that takes two
  /// people, and it is not playing.
  static bool swaps(Ticket? t, bool Function(String film)? forTwo) =>
      t != null && t.idle && (forTwo?.call(t.film) ?? false);

  static LifeChange buyTicket(
    WorldLife w,
    String day,
    int coins,
    String film, {
    required int nowMs,
    required Duration Function(String film) lengthOf,
    bool Function(String film)? forTwo,
  }) {
    final had = w.ticket;
    if (swaps(had, forTwo)) {
      // The other one is not there: something else to see meanwhile.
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

  /// Starts the film for both of you, or joins it where it is. A film that
  /// began more than [length] ago is over, so its ticket is used up. With
  /// [waits] it stands still at its first picture until [goOn].
  static LifeChange startFilm(
    WorldLife w,
    String day,
    int nowMs,
    Duration length, {
    bool waits = false,
  }) {
    final t = w.ticket;
    if (t == null) {
      throw const AppFailure('You need tickets. The booth is in the lobby.');
    }
    if (over(t, nowMs, length)) {
      throw const AppFailure(
        'That film is over. Get new tickets for the next.',
      );
    }
    if (t.start > 0) return (life: w.on(day), coins: 0);
    return (
      life: w
          .on(day)
          ._with(
            ticket: () => Ticket(t.film, start: nowMs, held: waits ? 0 : null),
          ),
      coins: 0,
    );
  }

  /// One of the two is gone: [film] stops [at] milliseconds in, on both phones.
  static LifeChange holdFilm(WorldLife w, String day, String film, int at) {
    final t = w.ticket, now = w.on(day);
    if (t == null || t.film != film || t.idle) return (life: now, coins: 0);
    return (
      life: now._with(
        ticket: () => Ticket(film, start: t.start, held: math.max(0, at)),
      ),
      coins: 0,
    );
  }

  /// Both are there (again): [film] goes on from where it stopped.
  static LifeChange goOn(WorldLife w, String day, String film, int nowMs) {
    final held = w.ticket?.held, now = w.on(day);
    if (held == null || w.ticket!.film != film) return (life: now, coins: 0);
    return (
      life: now._with(ticket: () => Ticket(film, start: nowMs - held)),
      coins: 0,
    );
  }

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

  static LifeChange photos(WorldLife w, String day, int coins) {
    _pay(coins, boothPrice);
    return _after(
      w.on(day)._with(strips: w.strips + 1),
      10,
      task: 'photo',
      coins: -boothPrice,
    );
  }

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

  static int playsLeft(WorldLife w, String day, String uid) =>
      prizePlays - (w.on(day).plays[uid] ?? 0);

  /// A go at the claw or the balloons.
  static LifeChange play(
    WorldLife w,
    String day,
    int coins,
    String uid, {
    required bool won,
  }) {
    final now = w.on(day), n = now.plays[uid] ?? 0;
    if (n >= prizePlays) {
      throw const AppFailure('That was your last go today. Back tomorrow!');
    }
    _pay(coins, prizePrice);
    return _after(
      now._with(plays: {...now.plays, uid: n + 1}),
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
