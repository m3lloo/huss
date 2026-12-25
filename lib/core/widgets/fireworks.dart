import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/motion.dart';

/// Rockets that go up and burst, for as long as this is on the screen. They
/// stand still for whoever asked their phone for less movement.
class Fireworks extends StatefulWidget {
  const Fireworks({super.key, this.count = 5, this.size = 1});

  /// How many are in the air at the same time, and how big they get.
  final int count;
  final double size;

  @override
  State<Fireworks> createState() => _FireworksState();
}

class _FireworksState extends State<Fireworks>
    with SingleTickerProviderStateMixin {
  final _time = ValueNotifier(0.0);
  late final Ticker _ticker = createTicker(
    (d) => _time.value = d.inMicroseconds / 1e6,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = reducedMotion(context);
    if (still && _ticker.isActive) _ticker.stop();
    if (!still && !_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _FireworksPainter(
        _time,
        widget.count,
        widget.size,
        still: reducedMotion(context),
      ),
    ),
  );
}

class _FireworksPainter extends CustomPainter {
  _FireworksPainter(this.time, this.count, this.scale, {required this.still})
    : super(repaint: time);

  final ValueNotifier<double> time;
  final int count;
  final double scale;
  final bool still;

  static const _colors = [
    Color(0xFFFFD76E),
    Color(0xFFFF7BAC),
    Color(0xFF7FD8FF),
    Color(0xFFB69BFF),
    Color(0xFF8CF0B4),
  ];

  static double _dice(int i, int k) {
    final x = math.sin(i * 127.1 + k * 311.7) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const every = 2.8, rise = .6;
    final unit = math.min(size.width * .5, size.height) * scale;
    for (var k = 0; k < count; k++) {
      final beat = still ? k + .4 : time.value / every + k / count;
      final i = beat.floor() * count + k + 1;
      final t = (beat - beat.floor()) * every;
      final at = Offset(
        size.width * (.08 + .84 * _dice(i, 1)),
        size.height * (.16 + .45 * _dice(i, 2)),
      );
      final color = _colors[(_dice(i, 3) * _colors.length).floor()];
      if (t < rise && !still) {
        final y = size.height + (at.dy - size.height) * (t / rise);
        canvas.drawLine(
          Offset(at.dx, y),
          Offset(at.dx, y + unit * .09),
          Paint()
            ..strokeWidth = math.max(1.5, unit * .012)
            ..strokeCap = StrokeCap.round
            ..color = const Color(0xFFFFE9B0),
        );
        continue;
      }
      final age = still ? .35 : (t - rise) / (every - rise);
      final r = unit * (.2 + .16 * _dice(i, 4)) * (1 - math.exp(-age * 5));
      final fall = unit * .14 * age * age;
      final fade = 1 - age * age;
      for (final (ring, k2, c) in [
        (22, 1.0, color),
        (14, .55, const Color(0xFFFFF3CF)),
      ]) {
        final pts = Float32List(ring * 2);
        for (var j = 0; j < ring; j++) {
          final w = j * 2 * math.pi / ring + i;
          pts[j * 2] = at.dx + math.cos(w) * r * k2;
          pts[j * 2 + 1] = at.dy + math.sin(w) * r * k2 + fall;
        }
        canvas.drawRawPoints(
          ui.PointMode.points,
          pts,
          Paint()
            ..strokeWidth = math.max(2, unit * .026 * (k2 + .2) * (1 - age / 2))
            ..color = c.withValues(alpha: fade),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_FireworksPainter old) =>
      old.count != count || old.scale != scale || old.still != still;
}
