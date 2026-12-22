import 'package:material_ui/material_ui.dart';

import '../motion/motion.dart';
import '../theme/app_colors.dart';

/// Shown while something loads: the outline of what is coming, gently
/// pulsing, so the page does not jump when it arrives.
class LoadingState extends StatefulWidget {
  const LoadingState({super.key, this.message, this.hero = false});

  final String? message;

  /// Starts with a big block, for pages that open with a character.
  final bool hero;

  @override
  State<LoadingState> createState() => _LoadingStateState();
}

class _LoadingStateState extends State<LoadingState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reducedMotion(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.message ?? 'Loading',
    child: ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final top = widget.hero ? MediaQuery.paddingOf(context).top : 0.0;
          final hero = widget.hero ? 296.0 : 0.0;
          final rows = box.hasBoundedHeight
              ? ((box.maxHeight - top - hero - 16) / 84).floor().clamp(1, 7)
              : 4;
          return ClipRect(
            child: FadeTransition(
              opacity: Tween(begin: 0.45, end: 1.0).animate(_c),
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16, top + 8, 16, 0),
                child: Column(
                  children: [
                    if (widget.hero) const _Bone(height: 280, radius: 32),
                    for (var i = 0; i < rows; i++)
                      Opacity(
                        opacity: 1 - i * 0.11,
                        child: const _Bone(height: 72),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _Bone extends StatelessWidget {
  const _Bone({required this.height, this.radius = 22});

  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: height > 100
        ? null
        : Row(
            children: [
              _bar(44, 44, 14),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FractionallySizedBox(
                      widthFactor: 0.5,
                      child: _bar(null, 12, 6),
                    ),
                    const SizedBox(height: 8),
                    FractionallySizedBox(
                      widthFactor: 0.75,
                      child: _bar(null, 10, 5),
                    ),
                  ],
                ),
              ),
            ],
          ),
  );

  Widget _bar(double? w, double h, double r) => Container(
    width: w,
    height: h,
    decoration: BoxDecoration(
      color: AppColors.border.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(r),
    ),
  );
}

/// Shown when a list or screen has nothing to display yet.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.graphic_eq_rounded,
    this.leading,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData icon;

  /// Replaces the icon, for example with the HUSS character.
  final Widget? leading;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return _CenteredScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading ??
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(icon, size: 42, color: AppColors.accent),
              ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 15),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 24),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

/// Shown when something failed, with an optional retry.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return _CenteredScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded, size: 48, color: AppColors.error),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 15),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 20),
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ],
      ),
    );
  }
}

/// Centres its child, and scrolls instead of overflowing when the screen is
/// short (landscape, large text).
class _CenteredScroll extends StatelessWidget {
  const _CenteredScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // Inside a list (unbounded height) just centre with padding.
        if (!box.hasBoundedHeight) {
          return Padding(
            padding: const EdgeInsets.all(32),
            child: Center(child: child),
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (box.maxHeight - 64).clamp(0, double.infinity),
            ),
            child: Center(child: child),
          ),
        );
      },
    );
  }
}
