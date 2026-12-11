import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Shared animation timings, so the whole app moves with one rhythm.
abstract final class Motion {
  static const quick = Duration(milliseconds: 160);
  static const base = Duration(milliseconds: 280);
  static const page = Duration(milliseconds: 340);
  static const curve = Curves.easeOutCubic;
}

/// True when the person asked the system for less motion. Every animation in
/// the app falls back to an instant change when this is set.
bool reducedMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// A pushed screen fades in while rising a little. Instant with reduced motion.
CustomTransitionPage<T> hussPage<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: Motion.page,
    reverseTransitionDuration: Motion.base,
    transitionsBuilder: (context, animation, secondary, child) {
      if (reducedMotion(context)) return child;
      final curved = CurvedAnimation(parent: animation, curve: Motion.curve);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Fades and slides a list item in, a little later for each item. Plays once
/// when the item first appears; items far down the list do not wait.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (reducedMotion(context)) return child;
    final delay = Duration(milliseconds: 45 * index.clamp(0, 8));
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.base + delay,
      curve: Interval(
        delay.inMilliseconds / (Motion.base + delay).inMilliseconds,
        1,
        curve: Motion.curve,
      ),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Keeps every tab alive but cross-fades between them, instead of cutting.
/// A tab that has faded out is taken off screen completely (kept alive, but
/// not laid out, painted or hit-tested), so hidden tabs cost nothing.
class FadingBranches extends StatefulWidget {
  const FadingBranches({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<FadingBranches> createState() => _FadingBranchesState();
}

class _FadingBranchesState extends State<FadingBranches> {
  int? _leaving;

  @override
  void didUpdateWidget(FadingBranches old) {
    super.didUpdateWidget(old);
    if (old.currentIndex != widget.currentIndex) _leaving = old.currentIndex;
  }

  @override
  Widget build(BuildContext context) {
    final reduce = reducedMotion(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          Offstage(
            offstage: i != widget.currentIndex && (reduce || i != _leaving),
            child: IgnorePointer(
              ignoring: i != widget.currentIndex,
              child: AnimatedOpacity(
                opacity: i == widget.currentIndex ? 1 : 0,
                duration: reduce ? Duration.zero : Motion.base,
                curve: Motion.curve,
                onEnd: () {
                  if (_leaving != null && mounted) {
                    setState(() => _leaving = null);
                  }
                },
                child: TickerMode(
                  enabled: i == widget.currentIndex,
                  child: ExcludeSemantics(
                    excluding: i != widget.currentIndex,
                    child: widget.children[i],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
