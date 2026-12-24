import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ui.dart';
import '../../../domain/world_life.dart';
import 'world_ui.dart';

/// The claw machine and the balloon stall: one tap at the right moment.
class PrizeGame extends StatefulWidget {
  const PrizeGame({
    super.key,
    required this.balloons,
    required this.left,
    required this.coins,
    required this.onPlay,
    required this.onSound,
    required this.onClose,
    this.seed,
  });

  /// Darts at balloons instead of the claw.
  final bool balloons;

  /// Goes left today, and the coins in the purse.
  final int left, coins;

  /// Reports the result; false when the go did not count.
  final Future<bool> Function(bool won) onPlay;
  final ValueChanged<String> onSound;
  final VoidCallback onClose;
  final int? seed;

  @override
  State<PrizeGame> createState() => _PrizeGameState();
}

/// How close to the middle of a prize counts, as a part of the width.
const prizeReach = .055;

/// Where the claw or the dart is [t] seconds in: to and fro, 0 to 1.
double prizeSweep(double t, double speed) => .5 - .44 * math.cos(t * speed);

/// Whether [x] is close enough to one of [prizes].
int? prizeHit(double x, List<double> prizes) {
  for (final (i, p) in prizes.indexed) {
    if ((p - x).abs() <= prizeReach) return i;
  }
  return null;
}

class _PrizeGameState extends State<PrizeGame>
    with SingleTickerProviderStateMixin {
  late final math.Random _random = math.Random(widget.seed);
  late final Ticker _ticker;
  final _time = ValueNotifier<double>(0);
  double _last = 0;

  /// The moment it was let go, and where.
  double? _drop;
  double _x = 0;
  int? _hit;
  bool _busy = false;
  String _words = '';
  late double _speed;
  late List<double> _prizes;

  @override
  void initState() {
    super.initState();
    _deal();
    _ticker = createTicker((d) {
      final t = d.inMicroseconds / 1e6;
      _time.value += (t - _last).clamp(0.0, .1);
      _last = t;
    })..start();
  }

  void _deal() {
    _speed = 1.7 + _random.nextDouble() * .7;
    _prizes = [
      for (var i = 0; i < 3; i++) .2 + i * .3 + _random.nextDouble() * .1 - .05,
    ];
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_busy || widget.left <= 0 || widget.coins < prizePrice) return;
    HapticFeedback.mediumImpact();
    final t = _time.value;
    setState(() {
      _busy = true;
      _drop = t;
      _x = prizeSweep(t, _speed);
      _hit = prizeHit(_x, _prizes);
      _words = '';
    });
    final won = _hit != null;
    // Counted now, not after the show: leaving early changes nothing.
    final play = widget.onPlay(won);
    await Future<void>.delayed(
      Duration(milliseconds: widget.balloons ? 420 : 1500),
    );
    if (!mounted) return;
    widget.onSound(won ? (widget.balloons ? 'pop' : 'coin') : 'door');
    final counted = await play;
    if (!mounted) return;
    setState(
      () => _words = !counted
          ? ''
          : won
          ? 'You won $prizeCoins coins!'
          : 'So close!',
    );
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    setState(() {
      _busy = false;
      _drop = null;
      _hit = null;
      _deal();
    });
  }

  @override
  Widget build(BuildContext context) {
    final can = widget.left > 0 && widget.coins >= prizePrice;
    return Material(
      color: const Color(0xCC120C1A),
      child: SafeArea(
        minimum: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                RoundButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Leave the game',
                  onTap: widget.onClose,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.balloons ? 'Pop a balloon' : 'The claw',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: displayStyle(22, color: Colors.white),
                  ),
                ),
                CoinLabel(widget.coins, color: Colors.white),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: _go,
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1.7,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: RepaintBoundary(
                        child: ValueListenableBuilder<double>(
                          valueListenable: _time,
                          builder: (context, t, _) => CustomPaint(
                            size: Size.infinite,
                            painter: _PrizePainter(
                              balloons: widget.balloons,
                              x: _drop == null ? prizeSweep(t, _speed) : _x,
                              since: _drop == null ? -1 : t - _drop!,
                              time: t,
                              prizes: _prizes,
                              hit: _hit,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 14,
              runSpacing: 6,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _words.isNotEmpty
                        ? _words
                        : widget.left <= 0
                        ? 'No goes left today. Come back tomorrow!'
                        : '${widget.left} of $prizePlays goes left',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  onPressed: _busy || !can ? null : _go,
                  child: Text(
                    '${widget.balloons ? 'Throw' : 'Drop'}, $prizePrice coin',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PrizePainter extends CustomPainter {
  _PrizePainter({
    required this.balloons,
    required this.x,
    required this.since,
    required this.time,
    required this.prizes,
    required this.hit,
  });

  final bool balloons;
  final double x, since, time;
  final List<double> prizes;
  final int? hit;

  static const _colors = [
    Color(0xFFFF6FA8),
    Color(0xFF6CCBFF),
    Color(0xFFFFC857),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    balloons ? _stall(canvas, size) : _claw(canvas, size);
  }

  void _box(Canvas c, double x, double y, double w, double h, Color color) {
    c
      ..drawRect(Rect.fromLTWH(x, y, w, h), Paint()..color = color)
      ..drawRect(
        Rect.fromLTWH(x, y + h * .8, w, h * .2),
        Paint()..color = Colors.black.withValues(alpha: .14),
      );
  }

  void _claw(Canvas canvas, Size s) {
    final w = s.width, h = s.height, u = h / 20;
    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3D2A66), Color(0xFF7B4FA0)],
        ).createShader(Offset.zero & s),
    );
    _box(canvas, 0, h * .86, w, h * .14, const Color(0xFFFF8FC8));
    _box(canvas, 0, 0, w, h * .07, const Color(0xFFFF8FC8));
    // Down, a grab, and up again.
    final k = since < 0
        ? 0.0
        : since < .7
        ? Curves.easeIn.transform(since / .7)
        : 1 - Curves.easeOut.transform(((since - .8) / .7).clamp(0.0, 1.0));
    final cy = h * .2 + k * h * .38, cx = x * w;
    for (final (i, p) in prizes.indexed) {
      final up = hit == i && since > .75;
      _bear(
        canvas,
        up ? cx : p * w,
        up ? cy + u * 4.6 : h * .86,
        u,
        _colors[i],
      );
    }
    final steel = Paint()..color = const Color(0xFFD7DCE4);
    canvas.drawRect(
      Rect.fromLTWH(cx - u * .2, h * .07, u * .4, cy - h * .07),
      steel,
    );
    canvas.drawRect(Rect.fromLTWH(cx - u * 1.2, cy - u, u * 2.4, u), steel);
    final open = since > .7 ? .9 : 1.9;
    for (final d in [-1, 1]) {
      canvas
        ..drawRect(
          Rect.fromLTWH(cx + d * u * open - u * .25, cy, u * .5, u * 2.4),
          steel,
        )
        ..drawRect(
          Rect.fromLTWH(
            cx + d * u * (open - .4) - u * .45,
            cy + u * 2.2,
            u * .9,
            u * .45,
          ),
          steel,
        );
    }
    if (since < 0) {
      canvas.drawRect(
        Rect.fromLTWH(cx - 1, cy + u * 3, 2, h * .86 - cy - u * 3),
        Paint()..color = Colors.white.withValues(alpha: .16),
      );
    }
  }

  void _bear(Canvas c, double x, double y, double u, Color col) {
    _box(c, x - u * 1.5, y - u * 2.2, u * 3, u * 2.2, col);
    _box(c, x - u * 1.7, y - u * 4.6, u * 3.4, u * 2.5, col);
    for (final d in [-1.0, 1.0]) {
      _box(c, x + d * u * 1.35 - u * .5, y - u * 5.2, u, u, col);
      c.drawRect(
        Rect.fromLTWH(x + d * u * .7 - u * .2, y - u * 3.8, u * .4, u * .5),
        Paint()..color = const Color(0xFF2A2A30),
      );
    }
    c.drawRect(
      Rect.fromLTWH(x - u * .6, y - u * 3.2, u * 1.2, u * .7),
      Paint()..color = Colors.white.withValues(alpha: .8),
    );
  }

  void _stall(Canvas canvas, Size s) {
    final w = s.width, h = s.height, u = h / 20;
    for (var i = 0; i < 12; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * w / 12, 0, w / 12 + 1, h),
        Paint()
          ..color = i.isEven
              ? const Color(0xFFFFF3E2)
              : const Color(0xFFFFD9DF),
      );
    }
    _box(canvas, 0, h * .84, w, h * .16, const Color(0xFFB98A5E));
    for (final (i, p) in prizes.indexed) {
      final y = h * .4 + math.sin(time * 2 + i * 2) * u * .5;
      if (hit == i && since > .3) {
        // Bits of balloon.
        for (var j = 0; j < 10; j++) {
          final a = j * .628, r = u * (2 + (since - .3) * 9);
          final f = (1 - (since - .3) * 1.6).clamp(0.0, 1.0);
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(
                p * w + math.cos(a) * r,
                y + math.sin(a) * r + since * since * u * 6,
              ),
              width: u * .7,
              height: u * .7,
            ),
            Paint()..color = _colors[i].withValues(alpha: f),
          );
        }
        continue;
      }
      canvas.drawRect(
        Rect.fromLTWH(p * w - 1, y + u * 2.4, 2, h * .84 - y - u * 2.4),
        Paint()..color = Colors.black26,
      );
      _box(canvas, p * w - u * 1.5, y - u * 2.6, u * 3, u * 5, _colors[i]);
      _box(canvas, p * w - u * 2.1, y - u * 1.9, u * 4.2, u * 3.6, _colors[i]);
      canvas.drawRect(
        Rect.fromLTWH(p * w - u * 1.2, y - u * 1.7, u * .7, u * 1.2),
        Paint()..color = Colors.white60,
      );
    }
    // The dart, and the spot it is aimed at.
    final k = since < 0 ? 0.0 : (since / .3).clamp(0.0, 1.0);
    final y = h * .9 - k * h * .5, cx = x * w;
    if (since < 0) {
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = u * .3
        ..color = const Color(0xFFE5484D);
      canvas
        ..drawCircle(Offset(cx, h * .4), u * 1.5, ring)
        ..drawCircle(Offset(cx, h * .4), u * .2, ring);
    }
    if (hit == null || since < .3) {
      final d = u * (1 - k * .4);
      _box(
        canvas,
        cx - d * .2,
        y - d * 2.4,
        d * .4,
        d * 2.4,
        const Color(0xFF4A4F5C),
      );
      _box(canvas, cx - d * .8, y, d * 1.6, d * 1.6, AppColors.accent);
    }
  }

  @override
  bool shouldRepaint(_PrizePainter old) => true;
}
