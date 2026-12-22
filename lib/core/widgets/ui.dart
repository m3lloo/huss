import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../motion/motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'block.dart';

/// Space to leave under scrolling content so the floating nav bar never hides
/// the last item. Inside the tabs, the padding is the real height of the bar
/// including the phone's own buttons; the view padding there is already zero.
double navClearance(BuildContext context) {
  final view = MediaQuery.viewPaddingOf(context).bottom;
  if (usesRail(context)) return 24 + view;
  return math.max(MediaQuery.paddingOf(context).bottom, 78 + view) + 20;
}

/// Wide screens (phones on their side, tablets) have the tabs down the left
/// side instead of along the bottom, where height is precious.
bool usesRail(BuildContext context) => MediaQuery.sizeOf(context).width >= 600;

/// The big title at the top of a tab: a small line above, a display-size
/// title, and actions on the right. No app bar, no box.
class TabHeader extends StatelessWidget {
  const TabHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.actions = const [],
  });

  final String title;
  final String? eyebrow;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 12,
        16,
        8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null)
                  Text(
                    eyebrow!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// A round icon button with a soft tinted background.
class SoftIconButton extends StatelessWidget {
  const SoftIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.accent = false,
    this.badge = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool accent;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton.filledTonal(
            tooltip: tooltip,
            onPressed: onPressed,
            style: IconButton.styleFrom(
              minimumSize: const Size(48, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: accent ? AppColors.accent : AppColors.card,
              foregroundColor: accent ? AppColors.onAccent : AppColors.text,
            ),
            icon: Icon(icon, size: 22),
          ),
          if (badge > 0)
            Positioned(
              right: 2,
              top: 2,
              child: IgnorePointer(
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: AppColors.background, width: 2),
                  ),
                  child: Text(
                    '$badge',
                    style: TextStyle(
                      color: AppColors.onAccent,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The heading above a group of rows.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing, this.padding});

  final String text;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding ?? const EdgeInsets.fromLTRB(20, 26, 20, 8),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(text, style: displayStyle(20, weight: FontWeight.w700)),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// An icon on a soft tinted block, the leading mark for rows.
class IconBubble extends StatelessWidget {
  const IconBubble(this.icon, {super.key, this.color, this.size = 44});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.accent;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        color: c.withValues(alpha: AppPalette.current.dark ? 0.18 : 0.14),
      ),
      child: Icon(icon, size: size * 0.5, color: c),
    );
  }
}

/// Rows that belong together, in one block with hairlines between them.
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: BlockCard(
      padding: EdgeInsets.zero,
      child: _InGroup(
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    ),
  );
}

/// Tells an [InfoRow] that a block is already drawn around it.
class _InGroup extends InheritedWidget {
  const _InGroup({required super.child});

  @override
  bool updateShouldNotify(_InGroup old) => false;
}

/// A list row: leading mark, title, subtitle, trailing widget. Inside a
/// [RowGroup] it is a plain row; on its own it is a block.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.subtitleWidget,
    this.trailing,
    this.onTap,
    this.titleColor,
    this.divider = true,
    this.dividerIndent,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  });

  final Widget? leading;
  final String title;
  final String? subtitle;

  /// An extra line under the title, above [subtitle] (for example a status).
  final Widget? subtitleWidget;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;
  final bool divider;
  final double? dividerIndent;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: padding,
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 16)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: titleColor ?? AppColors.text,
                  ),
                ),
                if (subtitleWidget != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: subtitleWidget,
                  ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle!,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13.5,
                        height: 1.3,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
    if (context.dependOnInheritedWidgetOfExactType<_InGroup>() == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: BlockCard(
          onTap: onTap,
          padding: EdgeInsets.zero,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: row,
          ),
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: row,
          ),
        ),
        if (divider)
          Padding(
            padding: EdgeInsets.only(
              left: dividerIndent ?? (leading != null ? 76 : 16),
              right: 16,
            ),
            child: Divider(
              height: 1,
              color: AppColors.border.withValues(alpha: 0.7),
            ),
          ),
      ],
    );
  }
}

/// The chevron used at the end of tappable rows.
Widget get chevron =>
    Icon(Icons.chevron_right_rounded, color: AppColors.textMuted);

/// A rounded tinted label such as "New" or "3 day streak".
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.icon, this.color});

  final String text;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: AppPalette.current.dark ? 0.16 : 0.13),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: c),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: c,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A pill-shaped segmented switch, used for filters and tab-like choices.
class SegmentedPills<T> extends StatelessWidget {
  const SegmentedPills({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final List<(T, String, IconData?)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final dur = reducedMotion(context) ? Duration.zero : Motion.base;
    final at = options.indexWhere((o) => o.$1 == value);
    final n = options.length;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          // One marker that glides to the choice, rather than each lighting up.
          if (at >= 0)
            Positioned.fill(
              child: AnimatedAlign(
                duration: dur,
                curve: Motion.curve,
                alignment: Alignment(n < 2 ? 0 : at / (n - 1) * 2 - 1, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / n,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: AppColors.accent,
                      shape: BlockBorder(
                        edge: edgeOf(AppColors.accent),
                        radius: 16,
                        depth: 3,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Row(
            children: [
              for (final o in options)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: o.$1 == value,
                    label: o.$2,
                    excludeSemantics: true,
                    onTap: () => onChanged(o.$1),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(o.$1),
                      child: SizedBox(
                        height: 48,
                        child: TweenAnimationBuilder<Color?>(
                          duration: dur,
                          tween: ColorTween(
                            end: o.$1 == value
                                ? AppColors.onAccent
                                : AppColors.textMuted,
                          ),
                          builder: (context, color, _) => Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (o.$3 != null) ...[
                                Icon(o.$3, size: 18, color: color),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                child: Text(
                                  o.$2,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Heading text in the display font.
TextStyle displayStyle(
  double size, {
  Color? color,
  FontWeight weight = FontWeight.w800,
}) => TextStyle(
  fontFamily: displayFont,
  fontSize: size,
  fontWeight: weight,
  letterSpacing: -size * 0.025,
  height: 1.05,
  color: color ?? AppColors.text,
);

/// A switch that reads out what it controls.
class LabeledSwitch extends StatelessWidget {
  const LabeledSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    toggled: value,
    excludeSemantics: true,
    onTap: () => onChanged(!value),
    child: Switch(value: value, onChanged: onChanged),
  );
}
