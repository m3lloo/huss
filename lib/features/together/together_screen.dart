import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/session.dart';
import '../../core/responsive/responsive.dart';
import '../../core/theme/app_colors.dart';
import '../../core/motion/motion.dart';
import '../../core/widgets/block.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/scene.dart';
import '../../core/widgets/presence.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/avatar_config.dart';
import '../../domain/models/connection.dart';
import '../../domain/models/space.dart';
import '../settings/sub_screen.dart';
import 'countdowns_section.dart';
import 'games/solo/solo_screens.dart';
import 'together_providers.dart';
import 'world/whereabouts.dart';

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
      loading: () => const Scaffold(body: LoadingState(hero: true)),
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
          padding: false,
          children: [
            _Couple(
              mine: me?.avatar,
              theirs: c.other.avatar,
              uid: uid,
              coins: space.coins,
              onHome: () => context.push('$base/home'),
            ),
            const SizedBox(height: 14),
            InTheWorld(
              people: [c],
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            ),
            _TileGrid([
              _Tile(
                icon: Icons.event_rounded,
                color: AppColors.error,
                title: 'Date calendar',
                subtitle: next == null
                    ? 'Plan your next date'
                    : '${next.title.isEmpty ? 'Date' : next.title}, ${_pretty(next.date)}',
                onTap: () => context.push('$base/dates'),
              ),
              _Tile(
                icon: Icons.chat_bubble_rounded,
                color: _violet,
                title: 'Question of the day',
                subtitle: 'Answer it together',
                onTap: () => context.push('$base/daily'),
              ),
              _Tile(
                icon: Icons.photo_library_rounded,
                color: _pink,
                title: 'Photo wall',
                subtitle: 'Your photos, and one for today',
                onTap: () => context.push('$base/photos'),
              ),
              _Tile(
                icon: Icons.hourglass_bottom_rounded,
                color: _sky,
                title: 'Countdowns',
                subtitle: nextCount == null
                    ? 'To your next big day'
                    : '${nextCount.title}: ${countdownLabel(nextCount, DateTime.now())}',
                onTap: () => context.push('$base/dates'),
              ),
            ]),
            const SectionLabel('Play together'),
            _TileGrid([
              _Tile(
                icon: Icons.favorite_rounded,
                color: AppColors.accent,
                title: 'Sync Tap',
                subtitle: space.bestTeam > 0
                    ? 'Best sync ${space.bestTeam}%'
                    : 'Tap to the heartbeat',
                onTap: () => context.push('$base/sync'),
              ),
              _Tile(
                icon: Icons.grid_3x3_rounded,
                color: AppColors.warning,
                title: 'Hearts & Stars',
                subtitle: 'Tic-tac-toe, a turn each',
                onTap: () => context.push('$base/ttt'),
              ),
              _Tile(
                icon: Icons.style_rounded,
                color: AppColors.success,
                title: 'Memory Match',
                subtitle: 'Find the pairs',
                onTap: () => context.push('$base/memory'),
              ),
              _Tile(
                icon: Icons.brush_rounded,
                color: _sky,
                title: 'Draw Together',
                subtitle: 'One shared page',
                onTap: () => context.push('$base/doodle'),
              ),
              _Tile(
                icon: Icons.quiz_rounded,
                color: _violet,
                title: 'Match Me',
                subtitle: 'Do your answers match?',
                onTap: () => context.push('$base/quiz'),
              ),
              _Tile(
                icon: Icons.casino_rounded,
                color: const Color(0xFFFF8F7A),
                title: 'Date Roulette',
                subtitle: 'Spin for a date idea',
                onTap: () => context.push('$base/roulette'),
              ),
            ]),
            const SectionLabel('Solo games'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                'Play any time. The coins go to the purse you share, even when ${c.other.displayName} is away.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ),
            RowGroup(
              children: [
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
                    onTap: () =>
                        context.push('$base/solo/${soloRoutes[i].path}'),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

const _violet = Color(0xFFB69CFF);
const _pink = Color(0xFFFF8FC8);
const _sky = Color(0xFF6CCBFF);

/// The two of you in your scene, the coins you share, and the door home.
class _Couple extends StatelessWidget {
  const _Couple({
    required this.mine,
    required this.theirs,
    required this.uid,
    required this.coins,
    required this.onHome,
  });

  final AvatarConfig? mine;
  final AvatarConfig theirs;
  final String uid;
  final int coins;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Scene(
      floor: 0.36,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: PresenceText(uid: uid, showDot: true)),
                Semantics(
                  label: '$coins shared coins',
                  excludeSemantics: true,
                  child: Row(
                    children: [
                      Icon(
                        Icons.monetization_on_rounded,
                        size: 20,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 5),
                      CountingText(value: coins, style: displayStyle(18)),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(
              height: context.fluid(190),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (mine != null)
                      IdleBlockyCharacter(
                        height: context.fluid(180),
                        config: mine!,
                        interactive: true,
                      ),
                    IdleBlockyCharacter(
                      height: context.fluid(180),
                      config: theirs,
                      interactive: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onHome,
              icon: const Icon(Icons.public_rounded),
              label: const Text('Our little world'),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Tiles two or more across, each row as tall as its tallest. One per row on
/// very narrow screens or with large text.
class _TileGrid extends StatelessWidget {
  const _TileGrid(this.tiles);

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: LayoutBuilder(
      builder: (context, box) {
        final least = 140 * MediaQuery.textScalerOf(context).scale(1);
        final across = (box.maxWidth / least).floor().clamp(1, 3);
        return Column(
          children: [
            for (var i = 0; i < tiles.length; i += across)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var j = i; j < i + across; j++) ...[
                        if (j > i) const SizedBox(width: 12),
                        Expanded(
                          child: j < tiles.length
                              ? FadeSlideIn(index: j, child: tiles[j])
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = AppPalette.current.dark;
    // Pastels vanish on white, so light mode uses a deeper shade of each.
    final ink = dark ? color : Color.lerp(color, Colors.black, 0.42)!;
    return BlockCard(
      onTap: onTap,
      color: Color.lerp(AppColors.card, color, dark ? 0.16 : 0.3),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 30, color: ink),
            const SizedBox(height: 14),
            Text(title, style: displayStyle(17, weight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ],
        ),
      ),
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
