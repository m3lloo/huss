import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/session.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/ui.dart';
import '../../../../domain/models/connection.dart';
import '../../../../domain/solo_logic.dart';
import '../../../settings/sub_screen.dart' show showSnack;
import '../../together_providers.dart';
import '../game_frame.dart';

/// Handed to a solo game so it can say the run is over.
class SoloRun {
  SoloRun(this.finish);

  /// Ends the run with [score]. The shell saves it and shows the result.
  final void Function(int score) finish;
}

enum _Phase { intro, playing, over }

/// Everything around a solo game: an intro with the rules and both of your
/// best scores, the result with the coins you earned, and saving. The game
/// itself is [playBuilder]. Nothing here needs the other person to be online:
/// coins and scores go to the shared space and they see them next time.
class SoloShell extends ConsumerStatefulWidget {
  const SoloShell({
    super.key,
    required this.uid,
    required this.game,
    required this.icon,
    required this.color,
    required this.howTo,
    required this.playBuilder,
  });

  final String uid;
  final SoloGame game;
  final IconData icon;
  final Color color;
  final String howTo;
  final Widget Function(BuildContext context, SoloRun run) playBuilder;

  @override
  ConsumerState<SoloShell> createState() => _SoloShellState();
}

class _SoloShellState extends ConsumerState<SoloShell> {
  _Phase _phase = _Phase.intro;
  int _round = 0;
  int _score = 0;
  int _coins = 0;
  bool _newBest = false;
  bool _saving = false;

  Future<void> _finish(int score, Connection partner) async {
    if (_phase != _Phase.playing) return;
    final game = widget.game;
    final me = ref.read(sessionProvider).user?.uid ?? '';
    final scores =
        ref.read(spaceProvider(widget.uid)).value?.scores ?? const {};
    final coins = game.coinsFor(score);
    HapticFeedback.mediumImpact();
    setState(() {
      _phase = _Phase.over;
      _score = score;
      _coins = coins;
      _newBest = score > game.bestOf(scores, me);
      _saving = true;
    });
    try {
      await ref
          .read(spaceRepositoryProvider)
          .submitSolo(
            pairIdFor(ref.read(sessionProvider), widget.uid),
            scoreKey: game.scoreKey(me),
            score: score,
            coins: coins,
          );
    } catch (_) {
      if (mounted) {
        showSnack(context, 'Could not save that run. Check your connection.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _start() {
    HapticFeedback.selectionClick();
    setState(() {
      _phase = _Phase.playing;
      _round++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameFrame(
      uid: widget.uid,
      title: widget.game.title,
      builder: (context, c, live) {
        final scores =
            ref.watch(spaceProvider(widget.uid)).value?.scores ?? const {};
        final me = live.me;
        final reduce = reducedMotion(context);
        final child = switch (_phase) {
          _Phase.intro => _Intro(
            key: const ValueKey('intro'),
            game: widget.game,
            icon: widget.icon,
            color: widget.color,
            howTo: widget.howTo,
            mine: widget.game.bestOf(scores, me),
            theirs: widget.game.bestOf(scores, c.other.uid),
            theirName: c.other.displayName,
            onStart: _start,
          ),
          _Phase.playing => KeyedSubtree(
            key: ValueKey('play$_round'),
            child: widget.playBuilder(
              context,
              SoloRun((score) => _finish(score, c)),
            ),
          ),
          _Phase.over => _Over(
            key: const ValueKey('over'),
            game: widget.game,
            color: widget.color,
            score: _score,
            coins: _coins,
            newBest: _newBest,
            saving: _saving,
            onAgain: _start,
            onDone: () => Navigator.of(context).maybePop(),
          ),
        };
        return AnimatedSwitcher(
          duration: reduce ? Duration.zero : const Duration(milliseconds: 380),
          // The bounce goes past 1, so only the size may use it.
          transitionBuilder: (w, a) => FadeTransition(
            opacity: a.drive(CurveTween(curve: Curves.easeOut)),
            child: ScaleTransition(
              scale: a.drive(
                Tween(
                  begin: 0.92,
                  end: 1.0,
                ).chain(CurveTween(curve: Curves.easeOutBack)),
              ),
              child: w,
            ),
          ),
          child: child,
        );
      },
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({
    super.key,
    required this.game,
    required this.icon,
    required this.color,
    required this.howTo,
    required this.mine,
    required this.theirs,
    required this.theirName,
    required this.onStart,
  });

  final SoloGame game;
  final IconData icon;
  final Color color;
  final String howTo;
  final int mine;
  final int theirs;
  final String theirName;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      children: [
        const SizedBox(height: 12),
        Center(
          child: _Bobbing(
            child: _BigIcon(icon: icon, color: color),
          ),
        ),
        const SizedBox(height: 18),
        Center(child: Text(game.title, style: displayStyle(32))),
        const SizedBox(height: 8),
        Text(
          howTo,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, height: 1.35),
        ),
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Tag('Earn up to ${game.maxCoins}', icon: Icons.toll_rounded),
            const Tag('Solo, play anytime', icon: Icons.person_rounded),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: _Best(label: 'Your best', value: mine, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Best(
                label: '$theirName\'s best',
                value: theirs,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Coins go to the purse you share, even if $theirName is away.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onStart,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Play'),
        ),
      ],
    );
  }
}

class _Best extends StatelessWidget {
  const _Best({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            value == 0 ? '-' : '$value',
            style: displayStyle(28, color: value == 0 ? null : color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

class _BigIcon extends StatelessWidget {
  const _BigIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.18),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
      ),
      child: Icon(icon, size: 54, color: color),
    );
  }
}

/// Floats gently up and down.
class _Bobbing extends StatefulWidget {
  const _Bobbing({required this.child});

  final Widget child;

  @override
  State<_Bobbing> createState() => _BobbingState();
}

class _BobbingState extends State<_Bobbing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reducedMotion(context)) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -8 * Curves.easeInOut.transform(_c.value)),
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _Over extends StatelessWidget {
  const _Over({
    super.key,
    required this.game,
    required this.color,
    required this.score,
    required this.coins,
    required this.newBest,
    required this.saving,
    required this.onAgain,
    required this.onDone,
  });

  final SoloGame game;
  final Color color;
  final int score;
  final int coins;
  final bool newBest;
  final bool saving;
  final VoidCallback onAgain;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final reduce = reducedMotion(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      children: [
        const SizedBox(height: 24),
        Center(
          child: Text(
            newBest ? 'New best!' : 'Nice run',
            style: displayStyle(30, color: newBest ? color : null),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: score.toDouble()),
            duration: reduce
                ? Duration.zero
                : const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) =>
                Text('${v.round()}', style: displayStyle(84, color: color)),
          ),
        ),
        Center(
          child: Text('points', style: TextStyle(color: AppColors.textMuted)),
        ),
        const SizedBox(height: 22),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: reduce
                ? Duration.zero
                : const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (context, v, child) =>
                Transform.scale(scale: v.clamp(0.0, 1.4), child: child),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.toll_rounded, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Text(
                    coins == 0 ? 'No coins this time' : '+$coins coins, shared',
                    style: displayStyle(22, color: AppColors.accent),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: AnimatedOpacity(
            opacity: saving ? 1 : 0,
            duration: Motion.quick,
            child: Text(
              'Saving...',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
            ),
          ),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: onAgain,
          icon: const Icon(Icons.replay_rounded),
          label: const Text('Play again'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
          onPressed: onDone,
          child: const Text('Back to games'),
        ),
      ],
    );
  }
}

/// A short "+1" that floats up and fades, drawn by the games for feedback.
class FloatText {
  FloatText(this.text, this.x, this.y, this.born, this.color);

  final String text;
  final double x;
  final double y;
  final double born;
  final Color color;
}
