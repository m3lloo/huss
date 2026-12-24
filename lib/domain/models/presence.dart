/// Whether someone has the app open, and when they were last seen.
class Presence {
  const Presence({
    required this.online,
    required this.lastSeen,
    this.hidden = false,
  });

  /// The app was open the last time they reported.
  final bool online;
  final DateTime lastSeen;

  /// They chose not to share their status.
  final bool hidden;

  /// How often an open app reports.
  static const reportEvery = Duration(seconds: 90);

  /// Two missed reports: the app was closed or lost its connection. (Closing it
  /// normally is reported straight away.)
  static const staleAfter = Duration(seconds: 200);

  bool isOnline(DateTime now) =>
      !hidden && online && now.difference(lastSeen) < staleAfter;

  /// "Online", "Offline for 5m", or `null` when they hide their status.
  String? label(DateTime now) {
    if (hidden) return null;
    if (isOnline(now)) return 'Online';
    return 'Offline for ${_span(now.difference(lastSeen))}';
  }

  static String _span(Duration d) {
    if (d.inMinutes < 1) return 'under a minute';
    if (d.inMinutes < 60) return '${d.inMinutes}m';
    if (d.inHours < 24) return '${d.inHours}h';
    if (d.inDays < 30) return '${d.inDays}d';
    return 'over a month';
  }
}
