import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/motion/motion.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ui.dart';

/// Coins, everywhere they are shown in the world.
class CoinLabel extends StatelessWidget {
  const CoinLabel(this.coins, {super.key, this.size = 14, this.color});

  final int coins;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$coins coins',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.toll_rounded,
          size: size * 1.35,
          color: color ?? AppColors.warning,
        ),
        SizedBox(width: size * .35),
        Text(
          '$coins',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: size,
            color: color,
          ),
        ),
      ],
    ),
  );
}

/// A panel that slides in from the right: a menu, a shop, a list.
class SidePanel extends StatelessWidget {
  const SidePanel({
    super.key,
    required this.title,
    required this.onClose,
    required this.child,
    this.note,
    this.coins,
    this.footer,
  });

  final String title;
  final String? note;
  final int? coins;
  final VoidCallback onClose;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final reduce = reducedMotion(context);
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: onClose,
          ),
        ),
        Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width: w < 560 ? w : math.min(420, w * .54),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: reduce ? 0 : 1, end: 0),
            duration: Motion.page,
            curve: Motion.curve,
            builder: (context, v, child) =>
                FractionalTranslation(translation: Offset(v, 0), child: child),
            child: SafeArea(
              minimum: const EdgeInsets.all(10),
              child: Glass(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 6, 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: displayStyle(19),
                                ),
                                if (note != null)
                                  Text(
                                    note!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12.5,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (coins != null) ...[
                            const SizedBox(width: 8),
                            CoinLabel(coins!),
                          ],
                          IconButton(
                            tooltip: 'Close',
                            onPressed: onClose,
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: child),
                    ?footer,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A soft panel that floats over the room.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 26,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 18,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: Material(
      color: AppColors.surfaceHigh.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Shrinks a little while a finger is on it, so a press can be felt.
class Press extends StatefulWidget {
  const Press({
    super.key,
    required this.child,
    required this.onTap,
    this.label,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? label;

  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => Semantics(
    // On its own, so a card around it does not swallow its name.
    container: true,
    button: true,
    enabled: widget.onTap != null,
    label: widget.label,
    excludeSemantics: widget.label != null,
    onTap: widget.onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null
          ? null
          : (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.92 : 1,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 110),
        child: widget.child,
      ),
    ),
  );
}

class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Press(
    label: label,
    onTap: onTap,
    child: Glass(
      radius: 24,
      child: SizedBox.square(
        dimension: 48,
        child: Icon(icon, color: AppColors.text),
      ),
    ),
  );
}

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  /// Only the icon, where there is little room.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? AppColors.onAccent : AppColors.text;
    return Press(
      label: label,
      onTap: onTap,
      child: Glass(
        radius: 24,
        child: Container(
          height: 48,
          color: filled ? AppColors.accent : null,
          padding: EdgeInsets.symmetric(horizontal: compact ? 13 : 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: filled ? fg : AppColors.accent, size: 22),
              if (!compact) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w800, color: fg),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One thing to do together: an icon with its name under it.
class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.enabled = true,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool enabled, filled;

  @override
  Widget build(BuildContext context) => Press(
    label: label,
    onTap: enabled ? onTap : null,
    child: AnimatedOpacity(
      opacity: enabled ? 1 : 0.4,
      duration: const Duration(milliseconds: 160),
      child: Container(
        width: 72,
        height: 60,
        decoration: BoxDecoration(
          color: filled ? AppColors.accent : null,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: filled ? AppColors.onAccent : AppColors.accent,
              size: 24,
            ),
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.2),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                    color: filled ? AppColors.onAccent : AppColors.text,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// An on-screen thumb stick for walking. Reports a vector with each axis from
/// -1 to 1 (up is negative y), and zero when let go.
class Joystick extends StatefulWidget {
  const Joystick({super.key, required this.onChanged, this.enabled = true});

  final ValueChanged<Offset> onChanged;
  final bool enabled;

  @override
  State<Joystick> createState() => _JoystickState();
}

class _JoystickState extends State<Joystick> {
  static const _size = 104.0;
  Offset _knob = Offset.zero;

  void _set(Offset local) {
    final v = (local - const Offset(_size / 2, _size / 2)) / (_size / 2 - 14);
    final len = v.distance;
    final c = len > 1 ? v / len : v;
    setState(() => _knob = c);
    widget.onChanged(c);
  }

  void _release() {
    setState(() => _knob = Offset.zero);
    widget.onChanged(Offset.zero);
  }

  /// Taken away under a thumb (through a door, or a talk begins), no end of the
  /// drag is reported: let go, or you would walk on by yourself.
  @override
  void dispose() {
    if (_knob != Offset.zero) widget.onChanged(Offset.zero);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Walking stick: drag to walk around',
      child: Opacity(
        opacity: widget.enabled ? 1 : 0.4,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: widget.enabled ? (d) => _set(d.localPosition) : null,
          onPanUpdate: widget.enabled ? (d) => _set(d.localPosition) : null,
          onPanEnd: (_) => _release(),
          onPanCancel: _release,
          child: Container(
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceHigh.withValues(alpha: 0.55),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: Align(
              alignment: Alignment(_knob.dx * 0.58, _knob.dy * 0.58),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent,
                  boxShadow: const [
                    BoxShadow(color: Color(0x33000000), blurRadius: 6),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Covers the screen while the phone turns, with a phone icon that turns too.
class Curtain extends StatelessWidget {
  const Curtain({
    super.key,
    required this.visible,
    required this.leaving,
    this.label = 'Walking into your little world...',
  });

  final bool visible;
  final bool leaving;
  final String label;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: reduce ? Duration.zero : const Duration(milliseconds: 420),
        curve: Curves.easeInOut,
        child: ColoredBox(
          color: AppColors.background,
          child: Center(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(leaving),
              tween: Tween(begin: leaving ? 1 : 0, end: leaving ? 0 : 1),
              duration: reduce
                  ? Duration.zero
                  : const Duration(milliseconds: 750),
              curve: Curves.easeInOutCubic,
              builder: (context, v, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.rotate(
                    angle: v * math.pi / 2,
                    child: Icon(
                      Icons.smartphone_rounded,
                      size: 64,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    leaving ? 'Heading back...' : label,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
