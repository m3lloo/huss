import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/block.dart';
import '../../domain/models/reaction.dart';

/// The bright face behind each reaction, so they are told apart at a glance.
Color reactionColor(ReactionKind k) => switch (k) {
  ReactionKind.hussBack => const Color(0xFF9BE15D),
  ReactionKind.laugh => const Color(0xFFFFD23F),
  ReactionKind.eyes => const Color(0xFF6EC6FF),
  ReactionKind.fire => const Color(0xFFFF9248),
  ReactionKind.bruh => const Color(0xFFC9A7FF),
};

/// One button that opens a floating bar of reactions. Tap it and choose, or
/// hold it, slide to a reaction and let go.
class ReactionButton extends StatefulWidget {
  const ReactionButton({super.key, required this.name, required this.onPick});

  /// Whose HUSS this is, for screen readers.
  final String name;

  /// Sends the reaction and says whether it worked. Null while offline.
  final Future<bool> Function(ReactionKind kind)? onPick;

  @override
  State<ReactionButton> createState() => _ReactionButtonState();
}

class _ReactionButtonState extends State<ReactionButton>
    with SingleTickerProviderStateMixin {
  static const _cell = 52.0, _pad = 8.0, _height = 64.0;
  static const _kinds = ReactionKind.values;

  final _portal = OverlayPortalController();
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
    reverseDuration: Motion.quick,
  );

  /// Where the bar is on screen, to know what a sliding finger is over.
  Rect _bar = Rect.zero;
  Rect _button = Rect.zero;
  bool _open = false;
  ReactionKind? _over;
  ReactionKind? _sending;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _show() {
    if (_open || _sending != null || widget.onPick == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _open = true;
      _over = null;
    });
    _portal.show();
    if (reducedMotion(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  Future<void> _close() async {
    if (!_open) return;
    setState(() => _open = false);
    if (reducedMotion(context)) {
      _c.value = 0;
    } else {
      await _c.reverse().orCancel.catchError((_) {});
    }
    // It may have been opened again while it was closing.
    if (mounted && !_open) _portal.hide();
  }

  Future<void> _pick(ReactionKind kind) async {
    final send = widget.onPick;
    if (!_open || send == null) return;
    HapticFeedback.mediumImpact();
    setState(() => _sending = kind);
    _close();
    final ok = await send(kind);
    if (!ok && mounted) setState(() => _sending = null);
  }

  void _slide(Offset at) {
    ReactionKind? over;
    // Generous above and below: the finger hides what it is on.
    final reach = _bar.expandToInclude(_button).inflate(24);
    if (_open && reach.contains(at) && !_button.contains(at)) {
      final i = ((at.dx - _bar.left - _pad) / _cell).floor();
      if (i >= 0 && i < _kinds.length) over = _kinds[i];
    }
    _hover(over);
  }

  void _hover(ReactionKind? kind) {
    if (kind == _over) return;
    if (kind != null) HapticFeedback.selectionClick();
    setState(() => _over = kind);
  }

  @override
  Widget build(BuildContext context) {
    final sending = _sending;
    final enabled = widget.onPick != null && sending == null;
    final color = enabled ? AppColors.text : AppColors.textMuted;
    return PopScope(
      canPop: !_open,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: OverlayPortal.overlayChildLayoutBuilder(
        controller: _portal,
        overlayLocation: OverlayChildLocation.rootOverlay,
        overlayChildBuilder: _overlay,
        child: Semantics(
          container: true,
          button: true,
          enabled: enabled,
          label: 'React to ${widget.name}',
          onTap: enabled ? _show : null,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? _show : null,
            onLongPressStart: enabled ? (_) => _show() : null,
            onLongPressMoveUpdate: (d) => _slide(d.globalPosition),
            onLongPressEnd: (_) {
              final over = _over;
              if (over != null) _pick(over);
            },
            onLongPressCancel: () => _hover(null),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: 1,
                heightFactor: 1,
                child: AnimatedContainer(
                  duration: reducedMotion(context)
                      ? Duration.zero
                      : Motion.quick,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _open ? AppColors.surfaceHigh : AppColors.background,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        sending?.icon ?? Icons.add_reaction_outlined,
                        size: 20,
                        color: color,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          sending?.label ?? 'React',
                          style: TextStyle(
                            color: color,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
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
      ),
    );
  }

  Widget _overlay(BuildContext context, OverlayChildLayoutInfo info) {
    final button = MatrixUtils.transformRect(
      info.childPaintTransform,
      Offset.zero & info.childSize,
    );
    final screen = info.overlaySize;
    final top = MediaQueryData.fromView(View.of(context)).viewPadding.top;
    final width = _cell * _kinds.length + _pad * 2;
    // A very narrow window has less room than that beside the bar.
    final side = ((screen.width - width) / 2).clamp(0.0, 12.0);
    // Above the button, or below it when there is no room for the bar and the
    // name that pops up over it.
    final above = button.top - _height - 6;
    final bar = Rect.fromLTWH(
      (button.left - 8).clamp(
        side,
        math.max(side, screen.width - width - side),
      ),
      above - 40 < top ? button.bottom + 34 : above,
      width,
      _height,
    );
    _bar = bar;
    _button = button;
    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            container: true,
            label: 'Close reactions',
            button: true,
            onTap: _close,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: _close,
              onVerticalDragStart: (_) => _close(),
            ),
          ),
        ),
        Positioned.fromRect(
          rect: bar,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => Opacity(
              opacity: (_c.value * 3).clamp(0.0, 1.0),
              child: Transform.scale(
                scale: 0.85 + 0.15 * Motion.curve.transform(_c.value),
                alignment: Alignment.bottomLeft,
                child: Material(
                  color: AppColors.surfaceHigh,
                  elevation: 8,
                  shadowColor: Colors.black54,
                  shape: BlockBorder(
                    edge: edgeOf(AppColors.surfaceHigh),
                    radius: 26,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(_pad, 4, _pad, 8),
                    child: Row(
                      children: [
                        for (final (i, k) in _kinds.indexed) _option(i, k),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _option(int i, ReactionKind k) {
    final over = _over == k;
    // Each one hops in a moment after the one before it.
    final hop = Interval(
      i * 0.09,
      0.6 + i * 0.09,
      curve: Curves.easeOutBack,
    ).transform(_c.value);
    final dur = reducedMotion(context) ? Duration.zero : Motion.quick;
    return Semantics(
      container: true,
      button: true,
      label: 'React ${k.label}',
      onTap: () => _pick(k),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _hover(k),
        onTapCancel: () => _hover(null),
        onTap: () => _pick(k),
        child: SizedBox(
          width: _cell,
          height: _cell,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Transform.translate(
                offset: Offset(0, 18 * (1 - hop)),
                child: Transform.scale(
                  scale: hop,
                  child: AnimatedScale(
                    scale: over ? 1.35 : 1,
                    alignment: Alignment.bottomCenter,
                    duration: dur,
                    curve: Motion.curve,
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: reactionColor(k),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        k.icon,
                        size: 25,
                        color: const Color(0xFF1C1B1A),
                      ),
                    ),
                  ),
                ),
              ),
              if (over)
                Positioned(
                  bottom: _cell + 12,
                  left: -40,
                  right: -40,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.text,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        k.label,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: AppColors.background,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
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
}
