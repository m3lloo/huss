import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/milestones.dart';

IconData _icon(Milestone m) => m.kind == MilestoneKind.streak
    ? Icons.local_fire_department_rounded
    : Icons.graphic_eq_rounded;

/// A small celebration for a new badge. Still when motion is reduced.
Future<void> showMilestoneCelebration(
  BuildContext context, {
  required String name,
  required Milestone milestone,
}) => showDialog<void>(
  context: context,
  builder: (_) => _MilestoneDialog(name: name, milestone: milestone),
);

class _MilestoneDialog extends StatelessWidget {
  const _MilestoneDialog({required this.name, required this.milestone});

  final String name;
  final Milestone milestone;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final badge = Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.accent.withValues(alpha: 0.18),
      ),
      child: Icon(_icon(milestone), size: 52, color: AppColors.accent),
    );
    return AlertDialog(
      scrollable: true,
      title: Semantics(
        liveRegion: true,
        child: Text(
          'New badge: ${milestone.title}',
          textAlign: TextAlign.center,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          still
              ? badge
              : TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.3, end: 1),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.elasticOut,
                  builder: (_, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: badge,
                ),
          const SizedBox(height: 16),
          Text(
            milestone.kind == MilestoneKind.streak
                ? 'You and $name kept it going for ${milestone.value} days in a row.'
                : 'You and $name have sent ${milestone.value} HUSSes.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Nice!'),
        ),
      ],
    );
  }
}

/// The badges a pair has earned, plus how far the next streak badge is.
class MilestoneBadges extends StatelessWidget {
  const MilestoneBadges({
    super.key,
    required this.reached,
    required this.next,
    this.since,
  });

  final List<Milestone> reached;
  final ({Milestone milestone, int remaining})? next;
  final String? since;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (reached.isEmpty)
            Text(
              'No badges yet. Your first one is a 3-day streak.',
              style: TextStyle(color: AppColors.textMuted),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in reached)
                  Semantics(
                    label: 'Badge: ${m.title}',
                    excludeSemantics: true,
                    child: Chip(
                      avatar: Icon(_icon(m), size: 18, color: AppColors.accent),
                      label: Text(m.title),
                    ),
                  ),
              ],
            ),
          if (next != null) ...[
            const SizedBox(height: 10),
            Text(
              next!.remaining <= 0
                  ? 'Next badge: ${next!.milestone.title}. Keep today going.'
                  : 'Next badge: ${next!.milestone.title}, ${next!.remaining} more ${next!.remaining == 1 ? 'day' : 'days'} in a row.',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ],
          if (since != null) ...[
            const SizedBox(height: 4),
            Text(
              'First HUSS together: $since',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}
