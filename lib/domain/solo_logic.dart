import 'dart:math' as math;

/// The solo games: things you can play on your own, even while the person you
/// are connected to is away. Every run earns coins for the shared purse, and
/// each person's best score is kept so you can compare.
enum SoloGame {
  heartCatch('heart', 'Heart Catch', 12, 4),
  popHearts('pop', 'Pop Hearts', 10, 3),
  memoryRush('rush', 'Memory Rush', 10, 8),
  love2048('2048', 'Love 2048', 15, 120);

  const SoloGame(this.key, this.title, this.maxCoins, this.pointsPerCoin);

  /// Short id used in the stored score key.
  final String key;
  final String title;

  /// The most coins a single run can earn, so the shop stays worth saving for.
  final int maxCoins;

  /// Score needed for each coin.
  final int pointsPerCoin;

  /// Coins for a run that scored [score].
  int coinsFor(int score) =>
      score <= 0 ? 0 : math.min(maxCoins, 1 + score ~/ pointsPerCoin);

  /// The key in the space's `scores` map that holds [uid]'s best here.
  String scoreKey(String uid) => 'solo_${key}_$uid';

  /// [uid]'s best score in [scores], or 0.
  int bestOf(Map<String, int> scores, String uid) => scores[scoreKey(uid)] ?? 0;
}

// --- Love 2048 ---------------------------------------------------------------

enum Dir { up, down, left, right }

/// One tile on the 4x4 board. [id] stays the same while it slides, so the
/// screen can animate it from one square to the next.
class Tile2048 {
  const Tile2048(this.id, this.value, this.row, this.col);

  final int id;
  final int value;
  final int row;
  final int col;

  Tile2048 at(int r, int c, [int? v]) => Tile2048(id, v ?? value, r, c);
}

class Board2048 {
  Board2048._(this.tiles, this.score, this._nextId, this.mergedIds, this.gone);

  /// The tiles that stay on the board.
  final List<Tile2048> tiles;
  final int score;
  final int _nextId;

  /// Tiles that just became bigger by merging (to pop).
  final Set<int> mergedIds;

  /// Tiles that slid into another and vanished, shown for a moment while they
  /// finish sliding.
  final List<Tile2048> gone;

  static const size = 4;

  factory Board2048.fresh([math.Random? random]) {
    final r = random ?? math.Random();
    var b = Board2048._(const [], 0, 1, const {}, const []);
    b = b._spawn(r)._spawn(r);
    return b;
  }

  /// A board from explicit values (rows of four, 0 for empty). For tests.
  factory Board2048.of(List<List<int>> rows, {int score = 0}) {
    final tiles = <Tile2048>[];
    var id = 1;
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (rows[r][c] != 0) tiles.add(Tile2048(id++, rows[r][c], r, c));
      }
    }
    return Board2048._(tiles, score, id, const {}, const []);
  }

  List<List<int>> get grid {
    final g = List.generate(size, (_) => List.filled(size, 0));
    for (final t in tiles) {
      g[t.row][t.col] = t.value;
    }
    return g;
  }

  int get biggest => tiles.fold(0, (m, t) => math.max(m, t.value));

  Board2048 _spawn(math.Random r) {
    final taken = {for (final t in tiles) t.row * size + t.col};
    final free = [
      for (var i = 0; i < size * size; i++)
        if (!taken.contains(i)) i,
    ];
    if (free.isEmpty) return this;
    final at = free[r.nextInt(free.length)];
    final v = r.nextInt(10) == 0 ? 4 : 2;
    return Board2048._(
      [...tiles, Tile2048(_nextId, v, at ~/ size, at % size)],
      score,
      _nextId + 1,
      mergedIds,
      gone,
    );
  }

  /// Slides everything toward [dir]. Returns this same board if nothing moved.
  Board2048 move(Dir dir, [math.Random? random]) {
    final r = random ?? math.Random();
    final moved = <Tile2048>[];
    final vanished = <Tile2048>[];
    final merged = <int>{};
    var gained = 0;
    var changed = false;

    for (var line = 0; line < size; line++) {
      // The tiles on this line, nearest the wall first.
      final onLine = [
        for (final t in tiles)
          if ((dir == Dir.left || dir == Dir.right ? t.row : t.col) == line) t,
      ];
      int pos(Tile2048 t) =>
          dir == Dir.left || dir == Dir.right ? t.col : t.row;
      final forward = dir == Dir.left || dir == Dir.up;
      onLine.sort((a, b) => forward ? pos(a) - pos(b) : pos(b) - pos(a));
      var slot = 0;
      Tile2048? last;
      var lastMergeable = false;
      for (final t in onLine) {
        if (last != null && lastMergeable && last.value == t.value) {
          // Slides into the previous tile and doubles it.
          final target = moved.removeLast();
          final v = target.value * 2;
          moved.add(target.at(target.row, target.col, v));
          merged.add(target.id);
          vanished.add(t.at(target.row, target.col));
          gained += v;
          changed = true;
          lastMergeable = false;
          continue;
        }
        final index = forward ? slot : size - 1 - slot;
        final nr = dir == Dir.left || dir == Dir.right ? line : index;
        final nc = dir == Dir.left || dir == Dir.right ? index : line;
        if (nr != t.row || nc != t.col) changed = true;
        final n = t.at(nr, nc);
        moved.add(n);
        last = n;
        lastMergeable = true;
        slot++;
      }
    }
    if (!changed) return this;
    return Board2048._(
      moved,
      score + gained,
      _nextId,
      merged,
      vanished,
    )._spawn(r);
  }

  bool get canMove {
    if (tiles.length < size * size) return true;
    final g = grid;
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (c + 1 < size && g[r][c] == g[r][c + 1]) return true;
        if (r + 1 < size && g[r][c] == g[r + 1][c]) return true;
      }
    }
    return false;
  }
}
