import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/huss_logic.dart';
import 'package:huss/domain/milestones.dart';
import 'package:huss/domain/models/huss_event.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/features/home/milestone_ui.dart';

const _p = UserProfile(
  uid: 'b',
  username: 'bob',
  displayName: 'Bob',
  hussCode: '111111',
);

HussEvent _e(DateTime at) => HussEvent(
  id: '${at.microsecondsSinceEpoch}',
  other: _p,
  sentByMe: true,
  createdAt: at,
);

void main() {
  test('streak badges use the best streak and are never lost', () {
    final r = reachedMilestones(
      streak: const StreakStats(current: 0, longest: 8, total: 8),
      hussCount: 0,
    );
    expect(r.map((m) => m.id), ['streak_3', 'streak_7']);
  });

  test('HUSS count badges appear at their thresholds', () {
    final r = reachedMilestones(streak: const StreakStats(), hussCount: 100);
    expect(r.map((m) => m.id), ['huss_10', 'huss_50', 'huss_100']);
  });

  test('next streak badge counts down from the current streak', () {
    final n = nextStreakMilestone(
      const StreakStats(current: 5, longest: 5, total: 5),
    );
    expect((n!.milestone.value, n.remaining), (7, 2));
    expect(
      nextStreakMilestone(const StreakStats(current: 365, longest: 365)),
      isNull,
    );
  });

  test('only the biggest new badge is celebrated, and only once', () {
    final reached = reachedMilestones(
      streak: const StreakStats(current: 8, longest: 8, total: 8),
      hussCount: 12,
    );
    expect(milestoneToCelebrate(reached, {})!.id, 'streak_7');
    expect(
      milestoneToCelebrate(reached, {for (final m in reached) m.id}),
      isNull,
    );
    expect(milestoneToCelebrate(reached, {'streak_7'})!.id, 'streak_3');
  });

  test('first HUSS day is only known when the whole history is loaded', () {
    final a = DateTime.utc(2026, 1, 5);
    final b = DateTime.utc(2026, 2, 1);
    expect(firstHussDay([_e(b), _e(a)]), a);
    expect(firstHussDay(const []), isNull);
    expect(firstHussDay([_e(a), _e(b)], historyLimit: 2), isNull);
  });

  testWidgets('badges list shows earned badges and the next one', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MilestoneBadges(
            reached: [Milestone(MilestoneKind.streak, 3)],
            next: (
              milestone: Milestone(MilestoneKind.streak, 7),
              remaining: 4,
            ),
          ),
        ),
      ),
    );
    expect(find.text('3-day streak'), findsOneWidget);
    expect(find.textContaining('7-day streak, 4 more days'), findsOneWidget);
  });

  testWidgets('celebration dialog names the badge and closes', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () => showMilestoneCelebration(
              c,
              name: 'Bob',
              milestone: const Milestone(MilestoneKind.streak, 7),
            ),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await t.tap(find.text('go'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('New badge: 7-day streak'), findsOneWidget);
    await t.tap(find.text('Nice!'));
    await t.pumpAndSettle();
    expect(find.text('Nice!'), findsNothing);
  });
}
