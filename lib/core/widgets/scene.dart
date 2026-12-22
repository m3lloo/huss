import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Where a character stands: a wall and a floor in the theme colour, with
/// sound waves spreading out behind them. The same place on every screen, so
/// the app feels like one world.
class Scene extends StatelessWidget {
  const Scene({
    super.key,
    required this.child,
    this.radius = 32,
    this.floor = 0.2,
    this.color,
  });

  final Widget child;
  final double radius;

  /// How much of the height the floor takes.
  final double floor;
  final Color? color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      painter: _ScenePainter(
        base: AppColors.background,
        tint: color ?? AppColors.accent,
        dark: AppPalette.current.dark,
        floor: floor,
      ),
      child: child,
    ),
  );
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter({
    required this.base,
    required this.tint,
    required this.dark,
    required this.floor,
  });

  final Color base, tint;
  final bool dark;
  final double floor;

  @override
  void paint(Canvas canvas, Size size) {
    Color mix(double t) => Color.lerp(base, tint, t)!;
    final horizon = size.height * (1 - floor);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = mix(dark ? 0.13 : 0.18),
    );
    // Sound waves, from the middle of the character outwards.
    final c = Offset(size.width / 2, horizon - size.height * 0.3);
    final step = math.max(34.0, size.shortestSide * 0.17);
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, 0, size.width, horizon));
    for (var i = 5; i >= 1; i--) {
      canvas.drawCircle(
        c,
        step * i,
        Paint()..color = tint.withValues(alpha: dark ? 0.035 : 0.05),
      );
    }
    canvas.restore();
    canvas.drawRect(
      Rect.fromLTRB(0, horizon, size.width, size.height),
      Paint()..color = mix(dark ? 0.24 : 0.34),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, horizon, size.width, 3),
      Paint()..color = mix(dark ? 0.34 : 0.46),
    );
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.base != base ||
      old.tint != tint ||
      old.dark != dark ||
      old.floor != floor;
}
