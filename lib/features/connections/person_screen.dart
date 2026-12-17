import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/session.dart';
import '../../core/responsive/responsive.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/settings/app_settings.dart';
import '../../core/widgets/presence.dart';
import '../../core/widgets/ui.dart';
import '../../core/widgets/states.dart';
import '../../domain/huss_logic.dart';
import '../../domain/milestones.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/avatar_config.dart';
import '../../domain/models/connection.dart';
import '../../domain/models/huss_event.dart';
import '../activity/activity_screen.dart' show timeAgo;
import '../home/milestone_ui.dart';
import '../settings/sub_screen.dart';

/// One connection: who they are, your history together, and the actions.
class PersonScreen extends ConsumerWidget {
  const PersonScreen({super.key, required this.uid});

  final String uid;

  Future<void> _confirm(
    BuildContext context,
    WidgetRef ref, {
    required Connection c,
    required bool block,
  }) async {
    final name = '@${c.other.username}';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(block ? 'Block $name?' : 'Remove $name?'),
        content: Text(
          block
              ? 'You will be disconnected and they can no longer HUSS you or send you a request. '
                    'They are not told. You can unblock them in Privacy.'
              : 'You will stop being connected. You can add each other again later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: () => Navigator.pop(context, true),
            child: Text(block ? 'Block' : 'Remove'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final repo = ref.read(connectionRepositoryProvider);
    final me = ref.read(sessionProvider).user?.uid ?? '';
    try {
      if (block) {
        await repo.block(myUid: me, target: c.other);
      } else {
        await repo.remove(connectionId: c.id);
      }
      if (!context.mounted) return;
      showSnack(context, block ? 'Blocked $name' : 'Removed $name');
      context.pop();
    } catch (e) {
      if (context.mounted) {
        showSnack(
          context,
          e is AppFailure
              ? e.message
              : 'Something went wrong. Please try again.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = isOnline(ref);
    final conns = ref.watch(connectionsProvider);
    return conns.when(
      loading: () => const Scaffold(body: LoadingState()),
      error: (_, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorState(
          message: 'Could not load this connection.',
          onRetry: () => ref.invalidate(connectionsProvider),
        ),
      ),
      data: (all) {
        final c = all
            .where((c) => c.other.uid == uid && c.isConnected)
            .firstOrNull;
        if (c == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              title: 'Not connected',
              message: 'You are no longer connected to this person.',
            ),
          );
        }
        final events =
            (ref.watch(recentEventsProvider).value ?? const <HussEvent>[])
                .where((e) => e.other.uid == uid)
                .toList();
        final restored =
            ref.watch(streakRestoresProvider(c.id)).value ?? const <int>{};
        final streak = computeStreak(
          events,
          DateTime.now(),
          restored: restored,
        );
        final restoresLeft = math.max(0, maxStreakRestores - restored.length);
        final sent = events.where((e) => e.sentByMe).length;
        final received = events.length - sent;
        final last = events.isEmpty ? null : events.first;
        final settings = ref.watch(appSettingsProvider);
        return Scaffold(
          backgroundColor: AppColors.background,
          body: ListView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewPaddingOf(context).bottom + 32,
            ),
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  8,
                  MediaQuery.paddingOf(context).top + 4,
                  8,
                  0,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const Spacer(),
                    ListenableBuilder(
                      listenable: settings,
                      builder: (context, _) => IconButton(
                        tooltip: settings.isFavorite(uid)
                            ? 'Unpin from Home'
                            : 'Pin to Home',
                        onPressed: () => settings.toggleFavorite(uid),
                        icon: Icon(
                          settings.isFavorite(uid)
                              ? Icons.push_pin_rounded
                              : Icons.push_pin_outlined,
                          color: settings.isFavorite(uid)
                              ? AppColors.accent
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: context.fluid(280),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            radius: 0.5,
                            colors: [
                              AppColors.accent.withValues(
                                alpha: AppPalette.current.dark ? 0.26 : 0.2,
                              ),
                              AppColors.accent.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    IdleBlockyCharacter(
                      height: context.fluid(260),
                      config: c.other.avatar,
                      interactive: true,
                    ),
                  ],
                ),
              ),
              Center(child: Text(c.other.displayName, style: displayStyle(32))),
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: PresenceText(
                    uid: c.other.uid,
                    fontSize: 14,
                    showDot: true,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Center(
                child: Text(
                  '@${c.other.username}',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (c.other.status.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Center(
                    child: Text(
                      c.other.status,
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                child: _ProfileStats(
                  items: [
                    (
                      value: '${c.other.connectionCount}',
                      label: c.other.connectionCount == 1
                          ? 'connection'
                          : 'connections',
                    ),
                    (value: '${streak.current}', label: 'day streak'),
                    (value: '${events.length}', label: 'HUSSes'),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: FilledButton.icon(
                  onPressed: () =>
                      context.go('${Routes.home}?to=${c.other.uid}'),
                  icon: const Icon(Icons.graphic_eq_rounded),
                  label: Text('HUSS ${c.other.displayName}'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () =>
                      context.push('${Routes.together}/${c.other.uid}'),
                  icon: const Icon(Icons.favorite_rounded),
                  label: const Text('Our space'),
                ),
              ),
              const SectionLabel('Badges'),
              MilestoneBadges(
                reached: reachedMilestones(
                  streak: streak,
                  hussCount: events.length,
                ),
                next: nextStreakMilestone(streak),
                since: firstHussDay(events) == null
                    ? null
                    : _joined(firstHussDay(events)!),
              ),
              const SectionLabel('About'),
              InfoRow(
                leading: const IconBubble(Icons.cake_rounded),
                title: 'On HUSS since',
                subtitle: c.other.joinedAt == null
                    ? 'A while ago'
                    : _joined(c.other.joinedAt!),
              ),
              InfoRow(
                leading: IconBubble(
                  Icons.checkroom_rounded,
                  color: AppColors.warning,
                ),
                title: 'Wearing',
                subtitle: _outfit(c.other.avatar),
                divider: false,
              ),
              const SectionLabel('Together'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: _Figure(
                        icon: Icons.local_fire_department_rounded,
                        value: '${streak.current}',
                        label: 'day streak',
                        hot: streak.current > 0,
                      ),
                    ),
                    Expanded(
                      child: _Figure(
                        icon: Icons.emoji_events_rounded,
                        value: '${streak.longest}',
                        label: 'best streak',
                      ),
                    ),
                    Expanded(
                      child: _Figure(
                        icon: Icons.calendar_month_rounded,
                        value: '${streak.total}',
                        label: 'days',
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'You sent $sent, they sent $received (recent history)',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      streak.current > 0 && !streak.doneToday
                          ? 'Both of you need to HUSS today to keep the streak.'
                          : streak.total > 0 && streak.current == 0
                          ? 'The streak ended after a missed day.'
                          : 'A streak grows when you both HUSS each day.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$restoresLeft of $maxStreakRestores streak restores left',
                      style: TextStyle(
                        color: restoresLeft == 0
                            ? AppColors.warning
                            : AppColors.textMuted,
                      ),
                    ),
                    if (last != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Last HUSS: ${last.sentByMe ? 'you' : c.other.displayName}, ${timeAgo(last.createdAt)}',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
              const SectionLabel('Manage'),
              InfoRow(
                leading: IconBubble(
                  Icons.person_remove_rounded,
                  color: AppColors.textMuted,
                ),
                title: 'Remove connection',
                subtitle: online
                    ? 'You can add each other again later'
                    : 'Needs a connection',
                onTap: online
                    ? () => _confirm(context, ref, c: c, block: false)
                    : null,
              ),
              InfoRow(
                leading: IconBubble(
                  Icons.block_rounded,
                  color: AppColors.error,
                ),
                title: 'Block',
                titleColor: AppColors.error,
                subtitle: online
                    ? 'They can no longer HUSS you'
                    : 'Needs a connection',
                divider: false,
                onTap: online
                    ? () => _confirm(context, ref, c: c, block: true)
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.icon,
    required this.value,
    required this.label,
    this.hot = false,
  });

  final IconData icon;
  final String value;
  final String label;
  final bool hot;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$value $label',
      excludeSemantics: true,
      child: Column(
        children: [
          Icon(icon, color: hot ? AppColors.accent : AppColors.textMuted),
          const SizedBox(height: 4),
          Text(
            value,
            style: displayStyle(
              34,
              color: hot ? AppColors.accent : AppColors.text,
            ),
          ),
          Text(
            label,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String _joined(DateTime d) => '${_monthNames[d.month - 1]} ${d.year}';

/// What they have on, in words: "Wedding gown, Bridal heels, Wedding veil".
String _outfit(AvatarConfig a) {
  final worn = <String>[
    AvatarConfig.topNames[a.top],
    AvatarConfig.bottomNames[a.bottom],
    AvatarConfig.shoeNames[a.shoes],
    for (var i = 1; i < AvatarConfig.accessoryCount; i++)
      if (a.wears(i)) AvatarConfig.accessoryNames[i],
  ];
  return worn.join(', ');
}

/// Big numbers in a row: connections, streak, HUSSes.
class _ProfileStats extends StatelessWidget {
  const _ProfileStats({required this.items});

  final List<({String value, String label})> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                height: 34,
                color: AppColors.textMuted.withValues(alpha: 0.25),
              ),
            Expanded(
              child: Semantics(
                label: '${items[i].value} ${items[i].label}',
                excludeSemantics: true,
                child: Column(
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(
                        begin: 0,
                        end: double.tryParse(items[i].value) ?? 0,
                      ),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      builder: (context, v, _) =>
                          Text('${v.round()}', style: displayStyle(28)),
                    ),
                    Text(
                      items[i].label,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
