import 'models/huss_event.dart';
import 'models/user_profile.dart';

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

/// How often one person HUSSed me while I was away.
class HussTally {
  const HussTally(this.from, this.count, [this.note = '']);

  final UserProfile from;
  final int count;

  /// The last note they sent along, if any.
  final String note;
}

/// [events] (oldest first) counted for each person, whoever sent most first.
List<HussTally> tallyHusses(Iterable<HussEvent> events) {
  final by = <String, HussTally>{};
  for (final e in events) {
    final was = by[e.other.uid];
    by[e.other.uid] = HussTally(
      e.other,
      (was?.count ?? 0) + 1,
      e.note.isNotEmpty ? e.note : was?.note ?? '',
    );
  }
  return by.values.toList()..sort((a, b) => b.count.compareTo(a.count));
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

/// What is remembered about a pair's streak (`pairStreaks/{pairId}`), so it
/// does not depend on how much history a phone has loaded.
class PairStreak {
  const PairStreak({
    this.last = 0,
    this.run = 0,
    this.best = 0,
    this.total = 0,
  });

  static const none = PairStreak();

  /// The last day (UTC day number) that counted, and the run ending there.
  final int last;
  final int run;
  final int best;

  /// Days on which both people really HUSSed.
  final int total;

  /// Adds the days after [last]: [real] mutual days, and [restored] ones, which
  /// carry a run on without counting in [total]. Adding the same days again
  /// changes nothing, so both phones can do it.
  PairStreak fold(Set<int> real, [Set<int> restored = const {}]) {
    var last = this.last, run = this.run, best = this.best, total = this.total;
    final days = {...real, ...restored}.where((d) => d > last).toList()..sort();
    for (final d in days) {
      run = last > 0 && d == last + 1 ? run + 1 : 1;
      last = d;
      if (run > best) best = run;
      if (real.contains(d)) total++;
    }
    return PairStreak(last: last, run: run, best: best, total: total);
  }

  @override
  bool operator ==(Object other) =>
      other is PairStreak &&
      other.last == last &&
      other.run == run &&
      other.best == best &&
      other.total == total;

  @override
  int get hashCode => Object.hash(last, run, best, total);
}

/// A day counts when BOTH people sent at least one HUSS that day, so one
/// person spamming never builds a streak, and ten HUSSes in a day count once.
/// Days are UTC days, so both phones agree whatever their time zones.
/// A streak ends once a whole day passes without both of them. [restored]
/// are missed days the pair filled in; they bridge a run but are not counted
/// in `total`. [base] is what is already remembered about the pair.
StreakStats computeStreak(
  Iterable<HussEvent> eventsWithOnePerson,
  DateTime now, {
  Set<int> restored = const {},
  PairStreak base = PairStreak.none,
}) {
  final real = mutualDays(eventsWithOnePerson);
  final s = base.fold(real, restored);
  final today = dayNumber(now);
  return StreakStats(
    // The run that ends today, or yesterday if today is not done.
    current: s.last >= today - 1 ? s.run : 0,
    longest: s.best,
    total: s.total,
    doneToday:
        real.contains(today) || (s.last == today && !restored.contains(today)),
  );
}

/// The streak that just ended, if one day was missed (yesterday) after a run
/// of at least [minRun] days. Restoring it means filling [StreakBreak.day].
StreakBreak? restorableBreak(
  Iterable<HussEvent> eventsWithOnePerson,
  DateTime now, {
  Set<int> restored = const {},
  PairStreak base = PairStreak.none,
  int minRun = 2,
}) {
  final s = base.fold(mutualDays(eventsWithOnePerson), restored);
  final today = dayNumber(now);
  if (s.last != today - 2 || s.run < minRun) return null;
  return StreakBreak(day: today - 1, lost: s.run);
}

/// The days on which both people sent something.
Set<int> mutualDays(Iterable<HussEvent> events) {
  final mine = <int>{};
  final theirs = <int>{};
  for (final e in events) {
    (e.sentByMe ? mine : theirs).add(dayNumber(e.createdAt));
  }
  return mine.intersection(theirs);
}

/// The UTC day number of [t].
int dayNumber(DateTime t) =>
    t.toUtc().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
