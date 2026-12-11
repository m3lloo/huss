import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The HUSS emblem: a smiling block face with sound arcs on a rounded tile.
/// Drawn in code so it stays sharp at any size and follows the accent colour.
class HussMark extends StatelessWidget {
  const HussMark({super.key, this.size = 96, this.pulse = 0});

  final double size;

  /// 0..1, makes the sound arcs swell (used by the splash on each hit).
  final double pulse;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MarkPainter(AppColors.accent, pulse),
  );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.accent, this.pulse);

  final Color accent;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 1024;
    canvas.scale(u);
    const dark = Color(0xFF0B0D0D);
    final hsl = HSLColor.fromColor(accent);
    final top = hsl.withLightness((hsl.lightness + 0.08).clamp(0, 1)).toColor();
    final bottom = hsl
        .withLightness((hsl.lightness - 0.07).clamp(0, 1))
        .toColor();

    // Tile.
    final tile = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 1024, 1024),
      const Radius.circular(232),
    );
    canvas.drawRRect(
      tile,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(const Rect.fromLTWH(0, 0, 1024, 1024)),
    );
    // Gloss.
    canvas.save();
    canvas.clipRRect(tile);
    canvas.drawOval(
      const Rect.fromLTWH(-200, -520, 1424, 900),
      Paint()..color = Colors.white.withValues(alpha: 0.10),
    );
    canvas.restore();

    const c = Offset(512, 512);
    final ink = Paint()
      ..color = dark
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Sound arcs.
    for (final (r, w, s) in [(330.0, 40.0, 0.0), (415.0, 40.0, 1.0)]) {
      final swell = 1 + pulse * 0.05 * (s + 1);
      ink.strokeWidth = w;
      for (final right in [true, false]) {
        final start = (right ? -30.0 : 150.0) * math.pi / 180;
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: r * swell),
          start,
          60 * math.pi / 180,
          false,
          ink,
        );
      }
    }

    // Head with a soft drop shadow.
    final head = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: 410, height: 410),
      const Radius.circular(70),
    );
    canvas.drawRRect(
      head.shift(const Offset(0, 18)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    );
    canvas.drawRRect(head, Paint()..color = dark);

    // Face.
    final face = Paint()..color = top;
    for (final x in [-92.0, 92.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(c.dx + x - 24, c.dy - 80, c.dx + x + 24, c.dy + 6),
          const Radius.circular(24),
        ),
        face,
      );
    }
    canvas.drawArc(
      Rect.fromLTRB(c.dx - 100, c.dy - 60, c.dx + 100, c.dy + 120),
      28 * math.pi / 180,
      124 * math.pi / 180,
      false,
      Paint()
        ..color = top
        ..style = PaintingStyle.stroke
        ..strokeWidth = 30
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.accent != accent || old.pulse != pulse;
}
