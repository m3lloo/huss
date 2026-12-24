import 'package:material_ui/material_ui.dart';

/// One furniture item standing in the shared room. [x] and [y] are 0..1
/// fractions of the room, so the layout looks the same on every screen size.
@immutable
class PlacedItem {
  const PlacedItem({
    required this.id,
    required this.x,
    required this.y,
    this.r = 0,
    this.room = '',
  });

  final String id;
  final double x;
  final double y;

  /// Which room of the house it stands in. Empty is the living room, which is
  /// where everything stood before the house had more rooms.
  final String room;

  /// Quarter turns, 0 to 3.
  final int r;

  PlacedItem moved(double nx, double ny, {String? room}) => PlacedItem(
    id: id,
    x: nx.clamp(0.04, 0.96).toDouble(),
    y: ny.clamp(0.04, 0.96).toDouble(),
    r: r,
    room: room ?? this.room,
  );

  PlacedItem turned() =>
      PlacedItem(id: id, x: x, y: y, r: (r + 1) % 4, room: room);

  Map<String, dynamic> toMap() => {
    'id': id,
    'x': x,
    'y': y,
    'r': r,
    if (room.isNotEmpty) 'room': room,
  };

  static PlacedItem? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final x = raw['x'];
    final y = raw['y'];
    if (id is! String || x is! num || y is! num) return null;
    return PlacedItem(
      id: id,
      x: x.toDouble().clamp(0.0, 1.0),
      y: y.toDouble().clamp(0.0, 1.0),
      r: ((raw['r'] as num?)?.toInt() ?? 0).clamp(0, 3),
      room: raw['room'] is String ? raw['room'] as String : '',
    );
  }
}

/// What two connected people share (`spaces/{pairId}`): their coins, the
/// furniture they own and where it stands, and their Cuddle Catch scores.
@immutable
class Space {
  const Space({
    this.coins = startingCoins,
    this.owned = startingOwned,
    this.placed = startingPlaced,
    this.scores = const {},
    this.bestTeam = 0,
  });

  static const startingCoins = 20;
  static const startingOwned = ['plant', 'heart'];
  static const startingPlaced = [
    PlacedItem(id: 'plant', x: 0.1, y: 0.62),
    PlacedItem(id: 'heart', x: 0.5, y: 0.22),
  ];

  final int coins;
  final List<String> owned;
  final List<PlacedItem> placed;

  /// Each person's latest Cuddle Catch score, by uid.
  final Map<String, int> scores;
  final int bestTeam;

  Space copyWith({
    int? coins,
    List<String>? owned,
    List<PlacedItem>? placed,
    Map<String, int>? scores,
    int? bestTeam,
  }) => Space(
    coins: coins ?? this.coins,
    owned: owned ?? this.owned,
    placed: placed ?? this.placed,
    scores: scores ?? this.scores,
    bestTeam: bestTeam ?? this.bestTeam,
  );

  factory Space.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const Space();
    final scores = <String, int>{};
    final rawScores = map['scores'];
    if (rawScores is Map) {
      rawScores.forEach((k, v) {
        if (k is String && v is num) scores[k] = v.toInt();
      });
    }
    return Space(
      coins: (map['coins'] as num?)?.toInt() ?? startingCoins,
      owned: ((map['owned'] as List?) ?? startingOwned)
          .whereType<String>()
          .toList(),
      placed: ((map['placed'] as List?) ?? const [])
          .map(PlacedItem.fromMap)
          .whereType<PlacedItem>()
          .toList(),
      scores: scores,
      bestTeam: (map['bestTeam'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'coins': coins,
    'owned': owned,
    'placed': [for (final p in placed) p.toMap()],
    'scores': scores,
    'bestTeam': bestTeam,
  };
}

/// A date the two of you planned or had (`spaces/{pairId}/dates/{day}`).
/// There is one date per day, and its id is the day, `2026-02-14`.
@immutable
class DatePlan {
  const DatePlan({
    required this.day,
    this.title = '',
    this.place = '',
    this.time = '',
    this.notes = '',
    this.mood = 0,
    this.createdBy = '',
  });

  /// `yyyy-MM-dd`.
  final String day;
  final String title;
  final String place;

  /// Free text such as `7:30 PM`.
  final String time;
  final String notes;

  /// 0 (not rated) to 5 hearts.
  final int mood;
  final String createdBy;

  DateTime get date => parseDay(day) ?? DateTime(1970);

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static DateTime? parseDay(String key) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(key);
    if (m == null) return null;
    return DateTime(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  }

  factory DatePlan.fromMap(String day, Map<String, dynamic> map) => DatePlan(
    day: day,
    title: map['title'] as String? ?? '',
    place: map['place'] as String? ?? '',
    time: map['time'] as String? ?? '',
    notes: map['notes'] as String? ?? '',
    mood: ((map['mood'] as num?)?.toInt() ?? 0).clamp(0, 5),
    createdBy: map['createdBy'] as String? ?? '',
  );
}

/// One photo on a date. The picture is a small JPEG kept in the document as
/// base64, so no separate file storage is needed.
@immutable
class DatePhoto {
  const DatePhoto({
    required this.id,
    required this.by,
    required this.data,
    this.createdAt,
  });

  final String id;
  final String by;
  final String data;
  final DateTime? createdAt;
}

/// How one person did in a Sync Tap round.
@immutable
class SyncResult {
  const SyncResult({
    required this.round,
    required this.hits,
    required this.perfect,
    required this.beats,
  });

  final int round;
  final int hits;
  final int perfect;
  final int beats;

  int get percent => beats == 0 ? 0 : (hits * 100 / beats).round();

  Map<String, dynamic> toMap() => {
    'round': round,
    'hits': hits,
    'perfect': perfect,
    'beats': beats,
  };

  static SyncResult? fromMap(Object? raw) {
    if (raw is! Map) return null;
    int n(String k) => (raw[k] as num?)?.toInt() ?? 0;
    return SyncResult(
      round: n('round'),
      hits: n('hits'),
      perfect: n('perfect'),
      beats: n('beats'),
    );
  }
}

/// The live Sync Tap lobby the two of you share
/// (`spaces/{pairId}/live/sync`). Pressing ready for round N+1 and having your
/// partner do the same starts round N+1 on both phones.
@immutable
class SyncSession {
  const SyncSession({
    this.round = 0,
    this.ready = const {},
    this.results = const {},
  });

  /// The round that has started most recently (0 = none yet).
  final int round;

  /// Who is ready, and for which round.
  final Map<String, int> ready;
  final Map<String, SyncResult> results;

  factory SyncSession.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const SyncSession();
    final ready = <String, int>{};
    final rawReady = map['ready'];
    if (rawReady is Map) {
      rawReady.forEach((k, v) {
        if (k is String && v is num) ready[k] = v.toInt();
      });
    }
    final results = <String, SyncResult>{};
    final rawResults = map['results'];
    if (rawResults is Map) {
      rawResults.forEach((k, v) {
        final r = SyncResult.fromMap(v);
        if (k is String && r != null) results[k] = r;
      });
    }
    return SyncSession(
      round: (map['round'] as num?)?.toInt() ?? 0,
      ready: ready,
      results: results,
    );
  }
}

/// A live shared document (`spaces/{pairId}/live/{game}`) that a game keeps its
/// state in, as a JSON string. [v] goes up with every change.
@immutable
class LiveDoc {
  const LiveDoc({this.v = 0, this.data = ''});

  final int v;
  final String data;

  static const empty = LiveDoc();

  factory LiveDoc.fromMap(Map<String, dynamic>? map) => map == null
      ? empty
      : LiveDoc(
          v: (map['v'] as num?)?.toInt() ?? 0,
          data: map['data'] as String? ?? '',
        );
}
