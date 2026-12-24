import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ui.dart';
import '../../../domain/couple_games.dart';
import '../../../domain/models/connection.dart';
import '../together_providers.dart';
import 'game_frame.dart';

const _kinds = <(IconData, Color)>[
  (Icons.favorite_rounded, Color(0xFFFF5C84)),
  (Icons.star_rounded, Color(0xFFFFC857)),
  (Icons.pets_rounded, Color(0xFFF0A04B)),
  (Icons.local_florist_rounded, Color(0xFF4FBF82)),
  (Icons.cake_rounded, Color(0xFFFF8FC8)),
  (Icons.music_note_rounded, Color(0xFF6CCBFF)),
  (Icons.wb_sunny_rounded, Color(0xFFFFB02E)),
  (Icons.nightlight_round, Color(0xFFB69CFF)),
];

/// Memory Match: find the pairs together, taking turns from your own phones.
class MemoryScreen extends ConsumerStatefulWidget {
  const MemoryScreen({super.key, required this.uid});

  final String uid;

  @override
  ConsumerState<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends ConsumerState<MemoryScreen> {
  bool _creating = false;
  bool _createFailed = false;
  Timer? _resolve;
  int? _resolveFor;

  @override
  void dispose() {
    _resolve?.cancel();
    super.dispose();
  }

  /// A missed pair turns back over after a moment. The person whose turn it is
  /// does it quickly; the other phone steps in if that never happens.
  void _watchPair(
    BuildContext context,
    MemoryState s,
    Connection c,
    LiveGame live,
  ) {
    if (!s.waiting) {
      _resolveFor = null;
      _resolve?.cancel();
      return;
    }
    if (_resolveFor == s.flips) return;
    _resolveFor = s.flips;
    _resolve?.cancel();
    final mineTurn = s.turn == live.me;
    _resolve = Timer(Duration(milliseconds: mineTurn ? 1400 : 3600), () async {
      if (!mounted) return;
      final ok = await live.edit(context, 'memory', (cur) {
        final st = MemoryState.decode(cur);
        if (st == null || !st.waiting) return cur ?? '';
        final next = st.turn == live.me ? c.other.uid : live.me;
        return st.resolve(next).encode();
      });
      if (ok || !mounted) return;
      // No connection just then: the cards must not stay open for good.
      _resolve = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _resolveFor = null);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameFrame(
      uid: widget.uid,
      title: 'Memory Match',
      builder: (context, c, live) {
        final async = ref.watch(
          liveProvider((otherUid: widget.uid, game: 'memory')),
        );
        final s = MemoryState.decode(async.value?.data);
        if (async.hasValue && s == null && !_creating && !_createFailed) {
          _creating = true;
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            final ok = await live.edit(
              context,
              'memory',
              (cur) => MemoryState.decode(cur) != null
                  ? cur!
                  : MemoryState.fresh(live.me).encode(),
            );
            _creating = false;
            if (!ok && mounted) setState(() => _createFailed = true);
          });
        }
        if (s == null) {
          return GameLoading(
            failed: async.hasError || _createFailed,
            onRetry: () => setState(() {
              _createFailed = false;
              ref.invalidate(
                liveProvider((otherUid: widget.uid, game: 'memory')),
              );
            }),
          );
        }
        _watchPair(context, s, c, live);
        final me = live.me;
        final mine = s.turn == me;
        Future<void> tap(int i) async {
          var finished = false;
          var coins = 0;
          await live.edit(context, 'memory', (cur) {
            // This runs again when the other phone was first.
            finished = false;
            final st = MemoryState.decode(cur);
            if (st == null) return cur ?? '';
            final n = st.flip(i, me, c.other.uid);
            if (identical(n, st)) return cur!;
            finished = n.done;
            coins = n.coins;
            return n.encode();
          });
          if (finished) await live.coins(coins);
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Center(
              child: Text(
                s.done
                    ? 'You found them all in ${s.flips} flips!'
                    : mine
                    ? 'Your turn'
                    : "${c.other.displayName}'s turn",
                style: displayStyle(24),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                'You ${s.pairs[me] ?? 0}  ·  ${c.other.displayName} ${s.pairs[c.other.uid] ?? 0} pairs',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (var i = 0; i < s.deck.length; i++)
                      _Card(
                        kind: s.deck[i],
                        up: s.matched.contains(i) || s.flipped.contains(i),
                        matched: s.matched.contains(i),
                        enabled:
                            mine &&
                            !s.waiting &&
                            !s.done &&
                            !s.matched.contains(i) &&
                            !s.flipped.contains(i),
                        onTap: () => tap(i),
                      ),
                  ],
                ),
              ),
            ),
            if (s.done) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => live.edit(context, 'memory', (cur) {
                  final st = MemoryState.decode(cur);
                  return st != null && st.done
                      ? MemoryState.fresh(c.other.uid).encode()
                      : (cur ?? '');
                }),
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Play again'),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.kind,
    required this.up,
    required this.matched,
    required this.enabled,
    required this.onTap,
  });

  final int kind;
  final bool up;
  final bool matched;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _kinds[kind % _kinds.length];
    return Semantics(
      button: enabled,
      label: up ? 'Card' : 'Face down card',
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: up ? 1.0 : 0.0),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 340),
          curve: Curves.easeInOutCubic,
          builder: (context, v, _) {
            final front = v > 0.5;
            final pop = matched ? 1 + 0.07 * math.sin(v * math.pi) : 1.0;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(v * math.pi)
                ..scaleByDouble(pop, pop, 1, 1),
              child: Container(
                decoration: BoxDecoration(
                  color: front
                      ? color.withValues(alpha: matched ? 0.28 : 0.2)
                      : AppColors.accent,
                  borderRadius: BorderRadius.circular(18),
                  border: matched ? Border.all(color: color, width: 2.5) : null,
                ),
                child: Center(
                  child: front
                      ? Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.rotationY(math.pi),
                          child: Icon(icon, color: color, size: 34),
                        )
                      : Icon(
                          Icons.favorite_rounded,
                          color: AppColors.onAccent.withValues(alpha: 0.5),
                          size: 22,
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
