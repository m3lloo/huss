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

/// Most streak restores a pair can ever use.
const maxStreakRestores = 3;

/// Streak numbers for one connection.
class StreakStats {
  const StreakStats({
    this.current = 0,
    this.longest = 0,
    this.total = 0,
    this.doneToday = false,
  });

  /// Consecutive days, ending today (or yesterday, while today is still open).
  final int current;
  final int longest;

  /// Days on which both people HUSSed each other.
  final int total;

  /// Both people have already HUSSed each other today.
  final bool doneToday;
}

/// A streak that ended because exactly one day was missed, and can still be
/// brought back by filling that day.
class StreakBreak {
  const StreakBreak({required this.day, required this.lost});

  /// The missed day (a UTC day number) a restore would fill.
  final int day;

  /// How long the streak was before the missed day.
  final int lost;
}

/// A day counts when BOTH people sent at least one HUSS that day, so one
/// person spamming never builds a streak, and ten HUSSes in a day count once.
/// Days are UTC days, so both phones agree whatever their time zones.
/// A streak ends once a whole day passes without both of them. [restored]
/// are missed days the pair filled in; they bridge a run but are not counted
/// in `total`.
StreakStats computeStreak(
  Iterable<HussEvent> eventsWithOnePerson,
  DateTime now, {
  Set<int> restored = const {},
}) {
  final real = _mutualDays(eventsWithOnePerson);
  final days = _merge(real, restored);
  if (days.isEmpty) return const StreakStats();

  var longest = 1, run = 1;
  for (var i = 1; i < days.length; i++) {
    run = days[i] == days[i - 1] + 1 ? run + 1 : 1;
    if (run > longest) longest = run;
  }
  // Current streak: the run that ends today, or yesterday if today is not done.
  final today = dayNumber(now);
  var current = 0;
  if (days.last == today || days.last == today - 1) {
    current = _runEndingAt(days, days.length - 1);
  }
  return StreakStats(
    current: current,
    longest: longest,
    total: real.length,
    doneToday: real.contains(today),
  );
}

/// The streak that just ended, if one day was missed (yesterday) after a run
/// of at least [minRun] days. Restoring it means filling [StreakBreak.day].
StreakBreak? restorableBreak(
  Iterable<HussEvent> eventsWithOnePerson,
  DateTime now, {
  Set<int> restored = const {},
  int minRun = 2,
}) {
  final days = _merge(_mutualDays(eventsWithOnePerson), restored);
  if (days.isEmpty) return null;
  final today = dayNumber(now);
  if (days.last != today - 2) return null;
  final run = _runEndingAt(days, days.length - 1);
  return run < minRun ? null : StreakBreak(day: today - 1, lost: run);
}

Set<int> _mutualDays(Iterable<HussEvent> events) {
  final mine = <int>{};
  final theirs = <int>{};
  for (final e in events) {
    (e.sentByMe ? mine : theirs).add(dayNumber(e.createdAt));
  }
  return mine.intersection(theirs);
}

List<int> _merge(Set<int> real, Set<int> restored) =>
    {...real, ...restored}.toList()..sort();

int _runEndingAt(List<int> days, int end) {
  var run = 1;
  for (var i = end; i > 0 && days[i] == days[i - 1] + 1; i--) {
    run++;
  }
  return run;
}

/// The UTC day number of [t].
int dayNumber(DateTime t) =>
    t.toUtc().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
