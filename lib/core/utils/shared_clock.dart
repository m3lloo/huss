/// The time both phones agree on: this phone's clock, put right with the
/// server's. Anything one phone writes down for the other to compare (when a
/// film began, when somebody was last seen somewhere) uses this, so a phone
/// that is a few minutes off still shows the same as the other.
abstract final class SharedClock {
  /// How far the server is ahead of this phone. Set by the presence repository
  /// each time it measures it.
  static Duration skew = Duration.zero;

  static DateTime now() => DateTime.now().add(skew);
  static int get ms => now().millisecondsSinceEpoch;
}
