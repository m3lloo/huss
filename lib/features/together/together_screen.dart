import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/session.dart';
import '../../core/responsive/responsive.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/presence.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/connection.dart';
import '../../domain/models/space.dart';
import '../settings/sub_screen.dart';
import 'countdowns_section.dart';
import 'games/solo/solo_screens.dart';
import 'together_providers.dart';

/// The connection with [uid] as a couple's space: the hub for the shared
/// room, Cuddle Catch and the date calendar. Returns `null` content while
/// loading, and shows a message if they are no longer connected.
class PartnerGate extends ConsumerWidget {
  const PartnerGate({super.key, required this.uid, required this.builder});

  final String uid;
  final Widget Function(BuildContext context, Connection partner) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conns = ref.watch(connectionsProvider);
    return conns.when(
      loading: () => const Scaffold(body: LoadingState()),
      error: (_, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorState(
          message: 'Could not load your connection.',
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
        return builder(context, c);
      },
    );
  }
}

class TogetherScreen extends ConsumerWidget {
  const TogetherScreen({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PartnerGate(
      uid: uid,
      builder: (context, c) {
        final me = ref.watch(sessionProvider).profile;
        final space = ref.watch(spaceProvider(uid)).value ?? const Space();
        final dates = ref.watch(datesProvider(uid)).value ?? const [];
        final today = DatePlan.dayKey(DateTime.now());
        final next = dates
            .where((d) => d.day.compareTo(today) >= 0)
            .firstOrNull;
        final counts = ref.watch(countdownsProvider(uid)).value ?? const [];
        final nextCount = nextCountdown(counts, DateTime.now());
        final base = '${Routes.together}/$uid';
        return SubScreen(
          title: 'Us & ${c.other.displayName}',
          children: [
            SizedBox(
              height: context.fluid(190),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          radius: 0.6,
                          colors: [
                            AppColors.accent.withValues(alpha: 0.22),
                            AppColors.accent.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (me != null)
                          IdleBlockyCharacter(
                            height: context.fluid(170),
                            config: me.avatar,
                          ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 70),
                          child: Icon(
                            Icons.favorite_rounded,
                            color: AppColors.accent,
                            size: 30,
                          ),
                        ),
                        IdleBlockyCharacter(
                          height: context.fluid(170),
                          config: c.other.avatar,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Center(child: PresenceText(uid: uid, showDot: true)),
            const SizedBox(height: 8),
            InfoRow(
              leading: const IconBubble(Icons.chair_rounded),
              title: 'Our little home',
              subtitle: '3D room, decorate and cuddle (landscape)',
              trailing: chevron,
              onTap: () => context.push('$base/home'),
            ),
            InfoRow(
              leading: IconBubble(Icons.event_rounded, color: AppColors.error),
              title: 'Date calendar',
              subtitle: next == null
                  ? 'Plan your next date and keep the photos'
                  : 'Next: ${next.title.isEmpty ? 'Date' : next.title}, ${_pretty(next.date)}',
              trailing: chevron,
              onTap: () => context.push('$base/dates'),
            ),
            InfoRow(
              leading: const IconBubble(
                Icons.photo_library_rounded,
                color: Color(0xFFFF8FC8),
              ),
              title: 'Photo wall',
              subtitle: 'Every photo you shared, plus a photo of the day',
              trailing: chevron,
              onTap: () => context.push('$base/photos'),
            ),
            InfoRow(
              leading: const IconBubble(
                Icons.hourglass_bottom_rounded,
                color: Color(0xFF6CCBFF),
              ),
              title: 'Countdowns',
              subtitle: nextCount == null
                  ? 'Count down to your next big day'
                  : '${nextCount.title}: ${countdownLabel(nextCount, DateTime.now())}',
              trailing: chevron,
              onTap: () => context.push('$base/dates'),
            ),
            InfoRow(
              leading: const IconBubble(
                Icons.chat_bubble_rounded,
                color: Color(0xFFB69CFF),
              ),
              title: 'Question of the day',
              subtitle: 'One question, answer it together',
              trailing: chevron,
              divider: false,
              onTap: () => context.push('$base/daily'),
            ),
            const SectionLabel('Games'),
            InfoRow(
              leading: const IconBubble(Icons.favorite_rounded),
              title: 'Sync Tap',
              subtitle: space.bestTeam > 0
                  ? 'Best sync ${space.bestTeam}%'
                  : 'Tap to the heartbeat together',
              trailing: chevron,
              onTap: () => context.push('$base/sync'),
            ),
            InfoRow(
              leading: IconBubble(
                Icons.grid_3x3_rounded,
                color: AppColors.warning,
              ),
              title: 'Hearts & Stars',
              subtitle: 'Tic-tac-toe, a turn each',
              trailing: chevron,
              onTap: () => context.push('$base/ttt'),
            ),
            InfoRow(
              leading: IconBubble(
                Icons.style_rounded,
                color: AppColors.success,
              ),
              title: 'Memory Match',
              subtitle: 'Find the pairs together',
              trailing: chevron,
              onTap: () => context.push('$base/memory'),
            ),
            InfoRow(
              leading: const IconBubble(
                Icons.brush_rounded,
                color: Color(0xFF6CCBFF),
              ),
              title: 'Draw Together',
              subtitle: 'One shared page for doodles and notes',
              trailing: chevron,
              onTap: () => context.push('$base/doodle'),
            ),
            InfoRow(
              leading: const IconBubble(
                Icons.quiz_rounded,
                color: Color(0xFFB69CFF),
              ),
              title: 'Match Me',
              subtitle: 'Ten questions, how often do you match?',
              trailing: chevron,
              onTap: () => context.push('$base/quiz'),
            ),
            InfoRow(
              leading: const IconBubble(
                Icons.casino_rounded,
                color: Color(0xFFFF8F7A),
              ),
              title: 'Date Roulette',
              subtitle: 'Spin for a date idea, then plan it',
              trailing: chevron,
              divider: false,
              onTap: () => context.push('$base/roulette'),
            ),
            const SectionLabel('Solo games'),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 6),
              child: Text(
                'Play on your own, any time. Coins go to the purse you share, even when ${c.other.displayName} is away.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ),
            for (var i = 0; i < soloRoutes.length; i++)
              InfoRow(
                leading: IconBubble(
                  soloRoutes[i].icon,
                  color: soloRoutes[i].color,
                ),
                title: soloRoutes[i].game.title,
                subtitle: _soloSubtitle(
                  soloRoutes[i],
                  space,
                  me?.uid ?? '',
                  c.other.uid,
                ),
                trailing: chevron,
                divider: i != soloRoutes.length - 1,
                onTap: () => context.push('$base/solo/${soloRoutes[i].path}'),
              ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                '${space.coins} shared coins',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

String _soloSubtitle(SoloEntry e, Space space, String me, String them) {
  final mine = e.game.bestOf(space.scores, me);
  final theirs = e.game.bestOf(space.scores, them);
  if (mine == 0 && theirs == 0) return e.blurb;
  return 'Best: you $mine, them $theirs';
}

const _months = [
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

String _pretty(DateTime d) => '${_months[d.month - 1]} ${d.day}';
