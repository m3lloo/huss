import 'dart:convert';
import 'dart:math' as math;

/// The rules of the turn-based couple games. Each game keeps its whole state in
/// one JSON string that both phones read and change through a transaction, so
/// these classes only turn that string into rules and back.

// --- Hearts & Kisses (tic-tac-toe) -------------------------------------------

class TttState {
  const TttState({
    required this.board,
    required this.x,
    required this.o,
    required this.turn,
    this.winner = '',
    this.wins = const {},
  });

  /// Nine cells: `X` (hearts), `O` (kisses) or `-`.
  final String board;
  final String x;
  final String o;
  final String turn;

  /// '' while playing, the winner's uid, or 'draw'.
  final String winner;
  final Map<String, int> wins;

  static const lines = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  static TttState fresh(
    String x,
    String o, [
    Map<String, int> wins = const {},
  ]) => TttState(board: '---------', x: x, o: o, turn: x, wins: wins);

  bool get over => winner.isNotEmpty;

  String markOf(String uid) => uid == x ? 'X' : 'O';

  /// The three cells of the winning line, if someone won.
  List<int>? get winningLine {
    for (final l in lines) {
      final c = board[l[0]];
      if (c != '-' && c == board[l[1]] && c == board[l[2]]) return l;
    }
    return null;
  }

  /// [uid] plays [cell]. Returns the same state if it is not allowed.
  TttState play(int cell, String uid) {
    if (over || uid != turn || cell < 0 || cell > 8 || board[cell] != '-') {
      return this;
    }
    final b = board.split('')..[cell] = markOf(uid);
    final next = TttState(
      board: b.join(),
      x: x,
      o: o,
      turn: uid == x ? o : x,
      wins: wins,
    );
    final line = next.winningLine;
    if (line != null) {
      return TttState(
        board: next.board,
        x: x,
        o: o,
        turn: next.turn,
        winner: uid,
        wins: {...wins, uid: (wins[uid] ?? 0) + 1},
      );
    }
    if (!next.board.contains('-')) {
      return TttState(
        board: next.board,
        x: x,
        o: o,
        turn: next.turn,
        winner: 'draw',
        wins: wins,
      );
    }
    return next;
  }

  /// The next game: the other person starts, scores carry over.
  TttState rematch() => fresh(o, x, wins);

  String encode() => jsonEncode({
    'b': board,
    'x': x,
    'o': o,
    't': turn,
    'w': winner,
    's': wins,
  });

  static TttState? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      final b = m['b'] as String;
      if (b.length != 9) return null;
      return TttState(
        board: b,
        x: m['x'] as String,
        o: m['o'] as String,
        turn: m['t'] as String,
        winner: m['w'] as String? ?? '',
        wins: {
          for (final e in ((m['s'] as Map?) ?? {}).entries)
            if (e.value is num) e.key as String: (e.value as num).toInt(),
        },
      );
    } catch (_) {
      return null;
    }
  }
}

// --- Memory Match -----------------------------------------------------------

class MemoryState {
  const MemoryState({
    required this.deck,
    required this.turn,
    this.matched = const [],
    this.flipped = const [],
    this.pairs = const {},
    this.flips = 0,
  });

  /// Eight kinds, two of each, shuffled.
  final List<int> deck;
  final String turn;
  final List<int> matched;
  final List<int> flipped;
  final Map<String, int> pairs;
  final int flips;

  static const kinds = 8;

  static MemoryState fresh(String first, [math.Random? random]) {
    final d = [
      for (var i = 0; i < kinds; i++) ...[i, i],
    ]..shuffle(random ?? math.Random());
    return MemoryState(deck: d, turn: first);
  }

  bool get done => matched.length == deck.length;
  bool get waiting => flipped.length == 2;

  /// [uid] turns over [cell]. Two cards face up that do not match stay up
  /// until [resolve] is called.
  MemoryState flip(int cell, String uid, String partner) {
    if (done ||
        uid != turn ||
        waiting ||
        cell < 0 ||
        cell >= deck.length ||
        matched.contains(cell) ||
        flipped.contains(cell)) {
      return this;
    }
    final f = [...flipped, cell];
    if (f.length == 2 && deck[f[0]] == deck[f[1]]) {
      return MemoryState(
        deck: deck,
        turn: turn,
        matched: [...matched, ...f],
        pairs: {...pairs, uid: (pairs[uid] ?? 0) + 1},
        flips: flips + 1,
      );
    }
    return MemoryState(
      deck: deck,
      turn: turn,
      matched: matched,
      flipped: f,
      pairs: pairs,
      flips: flips + 1,
    );
  }

  /// Turns a missed pair back over and gives the turn to [next].
  MemoryState resolve(String next) {
    if (!waiting) return this;
    return MemoryState(
      deck: deck,
      turn: next,
      matched: matched,
      pairs: pairs,
      flips: flips,
    );
  }

  String encode() => jsonEncode({
    'd': deck,
    't': turn,
    'm': matched,
    'f': flipped,
    's': pairs,
    'c': flips,
  });

  static MemoryState? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return MemoryState(
        deck: (m['d'] as List).cast<int>(),
        turn: m['t'] as String,
        matched: (m['m'] as List).cast<int>(),
        flipped: (m['f'] as List).cast<int>(),
        pairs: {
          for (final e in ((m['s'] as Map?) ?? {}).entries)
            if (e.value is num) e.key as String: (e.value as num).toInt(),
        },
        flips: (m['c'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return null;
    }
  }

  /// Coins for finishing: fewer flips is better.
  int get coins => math.max(4, 16 - (flips - kinds) ~/ 2);
}

// --- Love quiz --------------------------------------------------------------

class QuizQuestion {
  const QuizQuestion(this.text, this.options);
  final String text;
  final List<String> options;
}

const quizBank = <QuizQuestion>[
  QuizQuestion('Perfect evening?', [
    'Movie night in',
    'Dinner out',
    'Long walk',
    'Games together',
  ]),
  QuizQuestion('Pick a holiday', [
    'Beach',
    'Mountains',
    'City trip',
    'Cosy cabin',
  ]),
  QuizQuestion('Sweet or salty?', ['Sweet', 'Salty']),
  QuizQuestion('Morning or night?', ['Early bird', 'Night owl']),
  QuizQuestion('Better pet?', ['Cat', 'Dog', 'Bunny', 'No pets']),
  QuizQuestion('Surprise gift?', [
    'Flowers',
    'Handwritten letter',
    'A trip',
    'Something homemade',
  ]),
  QuizQuestion('Weekend morning?', [
    'Sleep in',
    'Brunch',
    'Gym or walk',
    'Chores then relax',
  ]),
  QuizQuestion('Cuddle style?', [
    'Big spoon',
    'Little spoon',
    'Face to face',
    'Hold hands only',
  ]),
  QuizQuestion('Pizza topping?', [
    'Cheese only',
    'Pepperoni',
    'Pineapple',
    'Veggies',
  ]),
  QuizQuestion('Rainy day plan?', [
    'Blanket fort',
    'Bake something',
    'Series marathon',
    'Dance in the rain',
  ]),
  QuizQuestion('Best date?', [
    'Picnic',
    'Cinema',
    'Cooking together',
    'Stargazing',
  ]),
  QuizQuestion('Texting style?', [
    'Constant chat',
    'A few good ones',
    'Voice notes',
    'Memes only',
  ]),
  QuizQuestion('Ice cream?', ['Chocolate', 'Vanilla', 'Strawberry', 'Mint']),
  QuizQuestion('Dream home?', [
    'City flat',
    'Countryside',
    'By the sea',
    'Treehouse',
  ]),
  QuizQuestion('Music mood?', ['Pop', 'Chill', 'Rock', 'Old love songs']),
  // Rounds being played point at places in this list: change questions where
  // they are. "Me" and "You" as answers would mean the opposite on each phone.
  QuizQuestion('Being on time?', ['Always early', 'Always late', 'Depends']),
  QuizQuestion('After a fight?', [
    'Sorry right away',
    'A little space first',
    'A long hug',
    'A silly joke',
  ]),
  QuizQuestion('Planning a date?', [
    'Every minute',
    'Just the big things',
    'See what happens',
  ]),
  QuizQuestion('Superpower?', ['Fly', 'Read minds', 'Freeze time', 'Teleport']),
  QuizQuestion('Hot drink?', ['Coffee', 'Tea', 'Hot chocolate', 'None']),
  QuizQuestion('Celebration?', [
    'Big party',
    'Just us two',
    'Family dinner',
    'Trip away',
  ]),
  QuizQuestion('Favourite season?', ['Spring', 'Summer', 'Autumn', 'Winter']),
  QuizQuestion('Love language?', ['Words', 'Time together', 'Gifts', 'Touch']),
  QuizQuestion('Movie genre?', ['Romance', 'Comedy', 'Horror', 'Animation']),
];

class QuizState {
  const QuizState({
    required this.questions,
    this.round = 0,
    this.answers = const {},
    this.matches = 0,
    this.done = false,
  });

  static const rounds = 10;

  /// Indexes into [quizBank].
  final List<int> questions;
  final int round;
  final Map<String, int> answers;
  final int matches;
  final bool done;

  static QuizState fresh([math.Random? random]) {
    final idx = [for (var i = 0; i < quizBank.length; i++) i]
      ..shuffle(random ?? math.Random());
    return QuizState(questions: idx.take(rounds).toList());
  }

  QuizQuestion get question => quizBank[questions[round]];

  bool answered(String uid) => answers.containsKey(uid);

  bool bothAnswered(String a, String b) => answered(a) && answered(b);

  /// Both answered the same.
  bool matched(String a, String b) =>
      bothAnswered(a, b) && answers[a] == answers[b];

  /// [uid] picks [choice]. When the second answer arrives, a match is counted.
  QuizState answer(String uid, int choice, String partner) {
    if (done || answers.containsKey(uid)) return this;
    if (choice < 0 || choice >= question.options.length) return this;
    final next = {...answers, uid: choice};
    final both = next.containsKey(partner);
    final match = both && next[uid] == next[partner];
    return QuizState(
      questions: questions,
      round: round,
      answers: next,
      matches: matches + (match ? 1 : 0),
    );
  }

  /// Moves on once both have answered. After the last question the quiz ends.
  QuizState next(String a, String b) {
    if (done || !bothAnswered(a, b)) return this;
    if (round + 1 >= questions.length) {
      return QuizState(
        questions: questions,
        round: round,
        answers: answers,
        matches: matches,
        done: true,
      );
    }
    return QuizState(questions: questions, round: round + 1, matches: matches);
  }

  int get coins => 2 + matches * 2;

  String encode() => jsonEncode({
    'q': questions,
    'r': round,
    'a': answers,
    'm': matches,
    'd': done,
  });

  static QuizState? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      final q = (m['q'] as List).cast<int>();
      if (q.any((i) => i < 0 || i >= quizBank.length) || q.isEmpty) return null;
      final r = (m['r'] as num).toInt();
      if (r < 0 || r >= q.length) return null;
      return QuizState(
        questions: q,
        round: r,
        answers: {
          for (final e in ((m['a'] as Map?) ?? {}).entries)
            if (e.value is num) e.key as String: (e.value as num).toInt(),
        },
        matches: (m['m'] as num?)?.toInt() ?? 0,
        done: m['d'] == true,
      );
    } catch (_) {
      return null;
    }
  }
}

// --- Draw together ----------------------------------------------------------

class Stroke {
  const Stroke({
    required this.color,
    required this.width,
    required this.by,
    required this.points,
  });

  final int color;
  final int width;
  final String by;

  /// Alternating x, y in 0..1000.
  final List<int> points;

  Map<String, dynamic> toJson() => {
    'c': color,
    'w': width,
    'u': by,
    'p': points.join(','),
  };

  static Stroke? fromJson(Object? raw) {
    if (raw is! Map) return null;
    try {
      final pts = (raw['p'] as String)
          .split(',')
          .where((e) => e.isNotEmpty)
          .map(int.parse)
          .toList();
      if (pts.length < 2 || pts.length.isOdd) return null;
      return Stroke(
        color: (raw['c'] as num).toInt(),
        width: (raw['w'] as num).toInt(),
        by: raw['u'] as String,
        points: pts,
      );
    } catch (_) {
      return null;
    }
  }
}

class DoodleState {
  const DoodleState([this.strokes = const []]);

  final List<Stroke> strokes;

  /// A document holds 200 000 characters at most; stay well inside.
  static const maxChars = 150000;

  String encode() => jsonEncode({
    's': [for (final s in strokes) s.toJson()],
  });

  static DoodleState decode(String? raw) {
    if (raw == null || raw.isEmpty) return const DoodleState();
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return DoodleState([
        for (final s in (m['s'] as List)) ?Stroke.fromJson(s),
      ]);
    } catch (_) {
      return const DoodleState();
    }
  }

  /// Adds [s], or returns null if the page is full.
  String? withStroke(Stroke s) {
    final next = DoodleState([...strokes, s]).encode();
    return next.length > maxChars ? null : next;
  }

  /// Takes back [uid]'s last stroke.
  DoodleState undoBy(String uid) {
    final i = strokes.lastIndexWhere((s) => s.by == uid);
    if (i < 0) return this;
    return DoodleState([...strokes]..removeAt(i));
  }

  double get fullness => encode().length / maxChars;
}

// --- Date roulette ----------------------------------------------------------

const dateIdeas = <String>[
  'Cook a new recipe together',
  'Picnic in the park',
  'Movie marathon with snacks',
  'Stargazing night',
  'Build a blanket fort',
  'Go for a sunset walk',
  'Try a new cafe',
  'Make homemade pizza',
  'Board game night',
  'Take silly photos together',
  'Bake cookies',
  'Dance in the living room',
];
