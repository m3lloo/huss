import 'models/huss_event.dart';

/// How close together two HUSSes must be to count as a Double HUSS.
const doubleHussWindow = Duration(seconds: 30);

/// Spots a Double HUSS: you HUSS someone and they HUSS you back (or the other
/// way round) within [window]. Pure logic, so it is easy to test.
class DoubleHussTracker {
  DoubleHussTracker({this.window = doubleHussWindow});

  final Duration window;
  final _sent = <String, DateTime>{};
  final _received = <String, DateTime>{};

  /// I just sent to [uid]. True if they HUSSed me within the window.
  bool noteSent(String uid, DateTime now) {
    _sent[uid] = now;
    return _within(_received[uid], now);
  }

  /// [uid] just HUSSed me. True if I HUSSed them within the window.
  bool noteReceived(String uid, DateTime now) {
    _received[uid] = now;
    return _within(_sent[uid], now);
  }

  bool _within(DateTime? other, DateTime now) =>
      other != null && now.difference(other).abs() <= window;
}

/// Streak numbers for one connection.
class StreakStats {
  const StreakStats({this.current = 0, this.longest = 0, this.total = 0});

  /// Consecutive days, ending today (or yesterday, while today is still open).
  final int current;
  final int longest;

  /// Days on which both people HUSSed each other.
  final int total;
}

/// A day counts when BOTH people sent at least one HUSS that day, so one
/// person spamming never builds a streak, and ten HUSSes in a day count once.
/// Days are UTC days, so both phones agree whatever their time zones.
StreakStats computeStreak(
  Iterable<HussEvent> eventsWithOnePerson,
  DateTime now,
) {
  final mine = <int>{};
  final theirs = <int>{};
  for (final e in eventsWithOnePerson) {
    (e.sentByMe ? mine : theirs).add(_dayNumber(e.createdAt));
  }
  final days = (mine.intersection(theirs)).toList()..sort();
  if (days.isEmpty) return const StreakStats();

  var longest = 1, run = 1;
  for (var i = 1; i < days.length; i++) {
    run = days[i] == days[i - 1] + 1 ? run + 1 : 1;
    if (run > longest) longest = run;
  }
  // Current streak: the run that ends today, or yesterday if today is not done.
  final today = _dayNumber(now);
  var current = 0;
  if (days.last == today || days.last == today - 1) {
    current = 1;
    for (var i = days.length - 1; i > 0 && days[i] == days[i - 1] + 1; i--) {
      current++;
    }
  }
  return StreakStats(current: current, longest: longest, total: days.length);
}

int _dayNumber(DateTime t) =>
    t.toUtc().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
