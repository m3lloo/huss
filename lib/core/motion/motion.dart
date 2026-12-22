import 'dart:math' as math;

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

/// The fade for every [AnimatedSwitcher]. Flutter's own one gives the fade the
/// key of its child, so going there and back again before it has finished puts
/// two children with the same key on screen, which crashes.
Widget fadeSwitch(Widget child, Animation<double> a) =>
    FadeTransition(opacity: a, child: child);

/// A pushed screen slides in from the side over the one below, which moves
/// back a little. Going back plays it in reverse. Instant with reduced motion.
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
      return _Receding(
        secondary: secondary,
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Interval(0, 0.6, curve: Curves.easeOut),
          ),
          child: SlideTransition(
            position: Tween(begin: const Offset(0.18, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Motion.curve,
                    reverseCurve: Curves.easeInCubic,
                  ),
                ),
            child: child,
          ),
        ),
      );
    },
  );
}

/// The screen underneath stepping back while another covers it.
class _Receding extends StatelessWidget {
  const _Receding({required this.secondary, required this.child});

  final Animation<double> secondary;
  final Widget child;

  @override
  Widget build(BuildContext context) => SlideTransition(
    position: Tween(
      begin: Offset.zero,
      end: const Offset(-0.08, 0),
    ).animate(CurvedAnimation(parent: secondary, curve: Motion.curve)),
    child: child,
  );
}

/// A game opens by growing out of the screen with a soft fade, and closes by
/// shrinking back. Instant with reduced motion.
CustomTransitionPage<T> gamePage<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 420),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondary, child) {
      if (reducedMotion(context)) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween(begin: 0.9, end: 1.0).animate(curved),
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}

/// A whole number that counts up or down to its new value and gives a little
/// bump when it goes up, so coins feel earned.
class CountingText extends StatefulWidget {
  const CountingText({super.key, required this.value, this.style, this.suffix});

  final int value;
  final TextStyle? style;
  final String? suffix;

  @override
  State<CountingText> createState() => _CountingTextState();
}

class _CountingTextState extends State<CountingText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  int _from = 0;

  @override
  void initState() {
    super.initState();
    _from = widget.value;
  }

  @override
  void didUpdateWidget(CountingText old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _from = old.value;
      if (widget.value > old.value && !reducedMotion(context)) {
        _bump.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _bump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = reducedMotion(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey(widget.value),
      tween: Tween(begin: _from.toDouble(), end: widget.value.toDouble()),
      duration: reduce ? Duration.zero : const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => AnimatedBuilder(
        animation: _bump,
        builder: (context, _) => Transform.scale(
          scale: 1 + 0.25 * math.sin(_bump.value * math.pi),
          child: Text(
            '${v.round()}${widget.suffix ?? ''}',
            style: widget.style,
          ),
        ),
      ),
    );
  }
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

/// Keeps every tab alive and slides between them in the direction of the tab
/// that was tapped. A tab that has left is taken off screen completely (kept
/// alive, but not laid out, painted or hit-tested), so hidden tabs cost
/// nothing.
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

class _FadingBranchesState extends State<FadingBranches>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: Motion.base, value: 1)
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed && mounted) {
            setState(() => _leaving = null);
          }
        });
  int? _leaving;
  double _side = 1;

  @override
  void didUpdateWidget(FadingBranches old) {
    super.didUpdateWidget(old);
    if (old.currentIndex == widget.currentIndex) return;
    if (reducedMotion(context)) {
      _leaving = null;
      _c.value = 1;
      return;
    }
    _leaving = old.currentIndex;
    _side = widget.currentIndex > old.currentIndex ? 1 : -1;
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          Offstage(
            offstage: i != widget.currentIndex && i != _leaving,
            child: IgnorePointer(
              ignoring: i != widget.currentIndex,
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, child) {
                  final here = i == widget.currentIndex;
                  final t = Motion.curve.transform(_c.value);
                  // The old tab is gone by halfway, so they never blur
                  // together.
                  return Opacity(
                    opacity: here
                        ? ((t - 0.15) / 0.85).clamp(0.0, 1.0)
                        : (1 - t * 2).clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(_side * 36 * (here ? 1 - t : -t), 0),
                      child: child,
                    ),
                  );
                },
                child: TickerMode(
                  enabled: i == widget.currentIndex,
                  child: ExcludeSemantics(
                    excluding: i != widget.currentIndex,
                    child: RepaintBoundary(child: widget.children[i]),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
