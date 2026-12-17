import 'huss_logic.dart';
import 'models/huss_event.dart';

enum MilestoneKind { streak, huss }

const streakMilestoneDays = [3, 7, 14, 30, 50, 100, 200, 365];
const hussMilestoneCounts = [10, 50, 100, 250, 500, 1000];

/// A badge a pair earns: a best streak or a number of HUSSes.
class Milestone {
  const Milestone(this.kind, this.value);

  final MilestoneKind kind;
  final int value;

  String get id => '${kind.name}_$value';

  String get title =>
      kind == MilestoneKind.streak ? '$value-day streak' : '$value HUSSes';

  /// Larger is rarer, so the dialog shows the biggest new one.
  int get rank => kind == MilestoneKind.streak ? value * 10 : value;

  @override
  bool operator ==(Object other) =>
      other is Milestone && other.kind == kind && other.value == value;

  @override
  int get hashCode => Object.hash(kind, value);
}

/// Every badge earned so far. Streak badges use the best streak, so a broken
/// streak never takes one away.
List<Milestone> reachedMilestones({
  required StreakStats streak,
  required int hussCount,
}) => [
  for (final d in streakMilestoneDays)
    if (streak.longest >= d) Milestone(MilestoneKind.streak, d),
  for (final n in hussMilestoneCounts)
    if (hussCount >= n) Milestone(MilestoneKind.huss, n),
];

/// The next streak badge and how many days are still needed for it.
({Milestone milestone, int remaining})? nextStreakMilestone(StreakStats s) {
  for (final d in streakMilestoneDays) {
    if (s.longest < d) {
      return (
        milestone: Milestone(MilestoneKind.streak, d),
        remaining: d - s.current,
      );
    }
  }
  return null;
}

/// The one badge worth celebrating now: the biggest earned badge not yet
/// celebrated. The caller marks all [reached] as celebrated afterwards, so an
/// old pair is not greeted with a pile of old badges.
Milestone? milestoneToCelebrate(
  List<Milestone> reached,
  Set<String> celebratedIds,
) {
  Milestone? best;
  for (final m in reached) {
    if (celebratedIds.contains(m.id)) continue;
    if (best == null || m.rank > best.rank) best = m;
  }
  return best;
}

/// The day of the first HUSS, only when the whole history was loaded (the
/// recent list is capped, so a full list means the real start is unknown).
DateTime? firstHussDay(List<HussEvent> events, {int historyLimit = 200}) {
  if (events.isEmpty || events.length >= historyLimit) return null;
  return events.map((e) => e.createdAt).reduce((a, b) => a.isBefore(b) ? a : b);
}
