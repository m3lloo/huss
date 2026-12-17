import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui.dart';
import '../../core/widgets/offline_banner.dart';
import '../../domain/models/connection.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/huss_event.dart';
import '../../domain/models/reaction.dart';

enum _ActivityFilter {
  all('All'),
  received('Received'),
  sent('Sent'),
  requests('Requests');

  const _ActivityFilter(this.label);
  final String label;
}

String timeAgo(DateTime t, [DateTime? now]) {
  final d = (now ?? DateTime.now()).difference(t);
  if (d.inSeconds < 45) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (d.inHours < 24) return '${d.inHours} h ago';
  if (d.inDays < 7) return '${d.inDays} d ago';
  return '${t.day}/${t.month}/${t.year}';
}

class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  _ActivityFilter _filter = _ActivityFilter.all;

  @override
  Widget build(BuildContext context) {
    final pending =
        ref
            .watch(connectionsProvider)
            .value
            ?.where((c) => c.status == ConnectionStatus.pending)
            .length ??
        0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TabHeader(eyebrow: 'Your noise', title: 'Activity'),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: SegmentedPills<_ActivityFilter>(
            value: _filter,
            onChanged: (f) => setState(() => _filter = f),
            options: [
              for (final f in _ActivityFilter.values)
                (
                  f,
                  f == _ActivityFilter.requests && pending > 0
                      ? '${f.label} $pending'
                      : f.label,
                  null,
                ),
            ],
          ),
        ),
        Expanded(
          child: _filter == _ActivityFilter.requests
              ? const _Requests()
              : _Events(_filter),
        ),
      ],
    );
  }
}

String _dayLabel(DateTime t, DateTime now) {
  final d0 = DateTime(now.year, now.month, now.day);
  final d1 = DateTime(t.year, t.month, t.day);
  final diff = d0.difference(d1).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[t.month - 1]} ${t.day}';
}

class _Events extends ConsumerWidget {
  const _Events(this.filter);

  final _ActivityFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(hussEventsProvider)
        .when(
          loading: () => const LoadingState(),
          error: (e, _) => ErrorState(
            message: 'Could not load your activity.',
            onRetry: () => ref.invalidate(hussEventsProvider),
          ),
          data: (all) {
            final events = all.where((e) {
              switch (filter) {
                case _ActivityFilter.received:
                  return !e.sentByMe;
                case _ActivityFilter.sent:
                  return e.sentByMe;
                default:
                  return true;
              }
            }).toList();
            if (events.isEmpty) {
              return const EmptyState(
                title: 'Nothing yet',
                message:
                    'HUSSes you send and receive show up here, newest first.',
              );
            }
            final limit = ref.watch(activityLimitProvider);
            final byHuss = <String, List<Reaction>>{};
            for (final r
                in ref.watch(reactionsProvider).value ?? const <Reaction>[]) {
              (byHuss[r.hussId] ??= []).add(r);
            }
            // A full page means there may be older HUSSes still to load.
            final more = all.length >= limit;
            final now = DateTime.now();
            // Flatten into: week chart, then day headers and events.
            final items = <Object>[];
            if (filter == _ActivityFilter.all) items.add(all);
            String? lastDay;
            for (final e in events) {
              final d = _dayLabel(e.createdAt, now);
              if (d != lastDay) {
                items.add(d);
                lastDay = d;
              }
              items.add(e);
            }
            if (more) items.add(#more);
            var n = 0;
            return ListView.builder(
              padding: EdgeInsets.only(bottom: navClearance(context)),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final it = items[i];
                if (it is List<HussEvent>) return _WeekSummary(events: it);
                if (it is String) return SectionLabel(it);
                if (it is HussEvent) {
                  return FadeSlideIn(
                    key: ValueKey(it.id),
                    index: n++,
                    child: _EventTile(it, reactions: byHuss[it.id] ?? const []),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: !isOnline(ref)
                        ? null
                        : () => ref.read(activityLimitProvider.notifier).more(),
                    child: const Text('Load older'),
                  ),
                );
              },
            );
          },
        );
  }
}

/// This week at a glance: totals and a bar for each day. Drawn straight on the
/// page, not in a box.
class _WeekSummary extends StatelessWidget {
  const _WeekSummary({required this.events});

  final List<HussEvent> events;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sent = List.filled(7, 0), got = List.filled(7, 0);
    for (final e in events) {
      final d = DateTime(e.createdAt.year, e.createdAt.month, e.createdAt.day);
      final ago = today.difference(d).inDays;
      if (ago < 0 || ago > 6) continue;
      (e.sentByMe ? sent : got)[6 - ago]++;
    }
    final totalSent = sent.fold<int>(0, (a, b) => a + b);
    final totalGot = got.fold<int>(0, (a, b) => a + b);
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
      child: Semantics(
        label: 'This week: $totalGot received and $totalSent sent',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'THIS WEEK',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(
                  '$totalGot',
                  style: displayStyle(48, color: AppColors.accent),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'received',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                Text('$totalSent', style: displayStyle(48)),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'sent',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 96,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: reducedMotion(context) ? 1 : 0, end: 1),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, t, _) => CustomPaint(
                  size: Size.infinite,
                  painter: _WeekPainter(
                    sent: sent,
                    got: got,
                    t: t,
                    labels: [
                      for (var i = 0; i < 7; i++)
                        names[today.subtract(Duration(days: 6 - i)).weekday -
                            1],
                    ],
                    accent: AppColors.accent,
                    muted: AppColors.textMuted,
                    sentColor: AppColors.border,
                    textStyle: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Jakarta',
                    ),
                    todayStyle: TextStyle(
                      color: AppColors.text,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Jakarta',
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 16,
              children: [
                _Legend(AppColors.accent, 'Received'),
                _Legend(AppColors.border, 'Sent'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.color, this.label);

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 6),
      Text(
        label,
        style: TextStyle(
          color: AppColors.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

class _WeekPainter extends CustomPainter {
  _WeekPainter({
    required this.sent,
    required this.got,
    required this.t,
    required this.labels,
    required this.accent,
    required this.muted,
    required this.sentColor,
    required this.textStyle,
    required this.todayStyle,
  });

  final List<int> sent, got;
  final double t;
  final List<String> labels;
  final Color accent, muted, sentColor;
  final TextStyle textStyle, todayStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final maxV = math.max(1, [...sent, ...got].reduce(math.max));
    const labelH = 18.0;
    final chartH = size.height - labelH;
    final slot = size.width / 7;
    const barW = 11.0;
    for (var i = 0; i < 7; i++) {
      final cx = slot * i + slot / 2;
      void bar(double x, int v, Color c) {
        final h = math.max(v == 0 ? 3.0 : 8.0, chartH * (v / maxV)) * t;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, chartH - h, barW, h),
            const Radius.circular(5),
          ),
          Paint()..color = v == 0 ? c.withValues(alpha: 0.35) : c,
        );
      }

      bar(cx - barW - 1.5, got[i], accent);
      bar(cx + 1.5, sent[i], sentColor);
      final tp = TextPainter(
        text: TextSpan(text: labels[i], style: i == 6 ? todayStyle : textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, size.height - tp.height));
    }
  }

  @override
  bool shouldRepaint(_WeekPainter old) =>
      old.t != t || old.accent != accent || old.sentColor != sentColor;
}

class _EventTile extends ConsumerWidget {
  const _EventTile(this.event, {this.reactions = const []});

  final HussEvent event;
  final List<Reaction> reactions;

  Future<void> _react(
    BuildContext context,
    WidgetRef ref,
    ReactionKind kind,
  ) async {
    final me = ref.read(sessionProvider).user?.uid;
    if (me == null) return;
    try {
      await ref
          .read(hussRepositoryProvider)
          .react(
            myUid: me,
            toUid: event.other.uid,
            hussId: event.id,
            kind: kind,
          );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              e is AppFailure
                  ? e.message
                  : 'Something went wrong. Please try again.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = event.other.displayName;
    final me = ref.watch(sessionProvider).user?.uid;
    final mineReaction = reactions.where((r) => r.fromUid == me).firstOrNull;
    final theirReaction = reactions.where((r) => r.fromUid != me).firstOrNull;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AvatarBadge(config: event.other.avatar, size: 48),
                  Positioned(
                    right: -3,
                    bottom: -3,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: event.sentByMe
                            ? AppColors.surfaceHigh
                            : AppColors.accent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.background,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        event.sentByMe
                            ? Icons.north_east_rounded
                            : Icons.south_west_rounded,
                        size: 12,
                        color: event.sentByMe
                            ? AppColors.text
                            : AppColors.onAccent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: event.sentByMe
                            ? [
                                const TextSpan(text: 'You HUSSed '),
                                TextSpan(
                                  text: name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ]
                            : [
                                TextSpan(
                                  text: name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const TextSpan(text: ' HUSSed you'),
                              ],
                      ),
                      style: const TextStyle(fontSize: 15.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      timeAgo(event.createdAt),
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                    if (event.note.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          event.note,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    if (theirReaction != null || mineReaction != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            if (theirReaction != null)
                              Tag(
                                '$name: ${theirReaction.kind.label}',
                                icon: theirReaction.kind.icon,
                              ),
                            if (mineReaction != null)
                              Tag(
                                'You: ${mineReaction.kind.label}',
                                icon: mineReaction.kind.icon,
                                color: AppColors.textMuted,
                              ),
                          ],
                        ),
                      ),
                    if (!event.sentByMe && mineReaction == null)
                      AnimatedSize(
                        duration: reducedMotion(context)
                            ? Duration.zero
                            : Motion.base,
                        curve: Motion.curve,
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final k in ReactionKind.values)
                                Semantics(
                                  button: true,
                                  label: 'React ${k.label}',
                                  excludeSemantics: true,
                                  child: InkResponse(
                                    onTap: !isOnline(ref)
                                        ? null
                                        : () => _react(context, ref, k),
                                    radius: 26,
                                    child: Container(
                                      width: 48,
                                      height: 40,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Icon(
                                        k.icon,
                                        size: 22,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 86, right: 24),
          child: Divider(
            height: 1,
            color: AppColors.border.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}

class _Requests extends ConsumerWidget {
  const _Requests();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(connectionsProvider)
        .when(
          loading: () => const LoadingState(),
          error: (e, _) =>
              const ErrorState(message: 'Could not load your requests.'),
          data: (all) {
            final pending = all
                .where((c) => c.status == ConnectionStatus.pending)
                .toList();
            if (pending.isEmpty) {
              return const EmptyState(
                title: 'No requests',
                message: 'Requests you send and receive show up here. Manage them in People.',
              );
            }
            return ListView(
              padding: EdgeInsets.only(top: 8, bottom: navClearance(context)),
              children: [
                for (final c in pending)
                  InfoRow(
                    dividerIndent: 86,
                    leading: AvatarBadge(config: c.other.avatar, size: 48),
                    title: c.other.displayName,
                    subtitle: c.requestedByMe
                        ? 'You asked @${c.other.username} to connect'
                        : '@${c.other.username} wants to connect',
                    trailing: Tag(
                      c.requestedByMe ? 'Sent' : 'New',
                      color: c.requestedByMe ? AppColors.textMuted : null,
                    ),
                  ),
              ],
            );
          },
        );
  }
}
