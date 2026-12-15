enum TapJudge { perfect, good, miss }

/// The rules of one Sync Tap round, with no drawing, so they can be tested.
/// Time is in milliseconds from the start of the count-in.
class SyncRound {
  SyncRound({this.bpm = 96, this.beats = 24, this.countIn = 3});

  final int bpm;

  /// Beats that count.
  final int beats;

  /// Beats at the start that are only for getting the rhythm.
  final int countIn;

  static const goodMs = 150.0;
  static const perfectMs = 65.0;

  final Set<int> _scored = {};
  int hits = 0;
  int perfect = 0;

  double get intervalMs => 60000 / bpm;
  int get totalBeats => countIn + beats;
  double beatTime(int i) => i * intervalMs;

  /// When the round is over, a moment after the last beat.
  double get endMs => beatTime(totalBeats - 1) + 400;

  /// Judges a tap at [tMs]. Each beat can only be scored once.
  TapJudge tap(double tMs) {
    final i = (tMs / intervalMs).round();
    if (i < countIn || i >= totalBeats || _scored.contains(i)) {
      return TapJudge.miss;
    }
    final off = (tMs - beatTime(i)).abs();
    if (off > goodMs) return TapJudge.miss;
    _scored.add(i);
    hits++;
    if (off <= perfectMs) {
      perfect++;
      return TapJudge.perfect;
    }
    return TapJudge.good;
  }

  int get percent => (hits * 100 / beats).round();

  /// Coins a round earns for the couple.
  static int coinsFor(int hits) => hits ~/ 3;

  static int teamPercent(int a, int b) => ((a + b) / 2).round();
}
