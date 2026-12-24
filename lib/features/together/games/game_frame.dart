import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session.dart';
import '../../../core/motion/motion.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ui.dart';
import '../../../domain/models/auth_user.dart';
import '../../../domain/models/connection.dart';
import '../../../domain/models/space.dart';
import '../../../domain/repositories/space_repository.dart';
import '../../settings/sub_screen.dart' show showSnack;
import '../together_providers.dart';
import '../together_screen.dart';

/// Talks to the shared game documents for one partner.
class LiveGame {
  LiveGame(this.ref, this.uid);

  final WidgetRef ref;
  final String uid;

  // Kept from the first use on: a game that is won is also paid for when its
  // page is closed before it was saved.
  late final SpaceRepository _repo = ref.read(spaceRepositoryProvider);
  late final String pair = pairIdFor(ref.read(sessionProvider), uid);
  String get me => ref.read(sessionProvider).user?.uid ?? '';

  /// Reads the game's document, changes it, writes it back in one step.
  Future<bool> edit(
    BuildContext context,
    String game,
    String Function(String? current) change,
  ) async {
    try {
      await _repo.editLive(pair, game, change);
      return true;
    } catch (e) {
      if (context.mounted) {
        showSnack(
          context,
          e is AppFailure
              ? e.message
              : 'Something went wrong. Please try again.',
        );
      }
      return false;
    }
  }

  Future<void> coins(int n) async {
    if (n <= 0) return;
    try {
      await _repo.addCoins(pair, n);
    } catch (_) {
      // The game itself worked; a missed coin is not worth an error.
    }
  }
}

/// The frame every couple game shares: a back button, the title, the coins.
class GameFrame extends ConsumerWidget {
  const GameFrame({
    super.key,
    required this.uid,
    required this.title,
    required this.builder,
  });

  final String uid;
  final String title;
  final Widget Function(BuildContext context, Connection partner, LiveGame live)
  builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PartnerGate(
      uid: uid,
      builder: (context, c) {
        final space = ref.watch(spaceProvider(uid)).value ?? const Space();
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Back',
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      Expanded(
                        child: FadeSlideIn(
                          child: Text(title, style: displayStyle(24)),
                        ),
                      ),
                      _CoinPill(coins: space.coins),
                    ],
                  ),
                ),
                Expanded(
                  child: FadeSlideIn(
                    index: 1,
                    child: builder(context, c, LiveGame(ref, uid)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The shared coin purse. The number counts up and bumps when coins arrive.
class _CoinPill extends StatelessWidget {
  const _CoinPill({required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.accent;
    return Semantics(
      label: '$coins shared coins',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: c.withValues(alpha: AppPalette.current.dark ? 0.16 : 0.13),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.toll_rounded, size: 14, color: c),
            const SizedBox(width: 4),
            CountingText(
              value: coins,
              style: TextStyle(
                color: c,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What a game shows before its shared state is ready: a spinner, or, if the
/// shared document cannot be opened, a message and a way to try again.
class GameLoading extends StatelessWidget {
  const GameLoading({super.key, required this.failed, required this.onRetry});

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (!failed) return const Center(child: CircularProgressIndicator());
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 44, color: AppColors.textMuted),
            const SizedBox(height: 12),
            Text(
              "Couldn't open this game",
              style: displayStyle(22),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Check your connection and that you both have the latest HUSS, then try again.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
