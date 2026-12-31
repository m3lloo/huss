/// The time both phones agree on: this phone's clock, put right with the
/// server's. Anything one phone writes down for the other to compare (when a
/// film began, when somebody was last seen somewhere) uses this, so a phone
/// that is a few minutes off still shows the same as the other.
abstract final class SharedClock {
  /// How far the server is ahead of this phone. Set by the presence repository
  /// each time it measures it.
  static Duration skew = Duration.zero;

  /// The skew by a [server] time that was asked for at [before] and known here
  /// at [after]: it was written about half way. Null when the answer took so
  /// long (a bad connection, or the app was asleep) that it says too little.
  static Duration? measured(
    DateTime server, {
    required DateTime before,
    required DateTime after,
    Duration within = const Duration(seconds: 3),
  }) {
    final took = after.difference(before);
    if (took.isNegative || took > within) return null;
    return server.difference(before.add(took ~/ 2));
  }

  static DateTime now() => DateTime.now().add(skew);
  static int get ms => now().millisecondsSinceEpoch;
}
