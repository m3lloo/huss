import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ui.dart';
import '../../../domain/world_life.dart';
import 'world_ui.dart';

/// The games with a prize. Each has its own goes for the day.
enum Stall {
  claw('The claw', 'Drop', 1500, 'coin'),
  balloons('Pop a balloon', 'Throw', 420, 'pop'),
  striker('Hit the bell', 'Swing', 800, 'chime'),
  rings('Throw a ring', 'Throw', 850, 'coin'),
  ducks('Hook a duck', 'Hook', 1250, 'pop');

  const Stall(this.title, this.action, this.wait, this.cheer);
  final String title, action;

  /// Milliseconds from the tap until it is known how it went, and the sound
  /// of winning.
  final int wait;
  final String cheer;

  /// The game played at the thing called [id].
  static Stall at(String id) => switch (id) {
    'balloonstall' => balloons,
    'highstriker' => striker,
    'ringtoss' => rings,
    'duckpond' => ducks,
    _ => claw,
  };
}

/// The games at the fair and in the arcade: one tap at the right moment.
class PrizeGame extends StatefulWidget {
  const PrizeGame({
    super.key,
    required this.stall,
    required this.left,
    required this.coins,
    required this.onPlay,
    required this.onSound,
    required this.onClose,
    this.seed,
  });

  final Stall stall;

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
    _prizes = widget.stall == Stall.striker
        // How hard it has to be hit.
        ? [.62 + _random.nextDouble() * .24]
        : [
            for (var i = 0; i < 3; i++)
              .2 + i * .3 + _random.nextDouble() * .1 - .05,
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
    await Future<void>.delayed(Duration(milliseconds: widget.stall.wait));
    if (!mounted) return;
    widget.onSound(won ? widget.stall.cheer : 'door');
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
                    widget.stall.title,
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
                              stall: widget.stall,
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
                  child: Text('${widget.stall.action}, $prizePrice coin'),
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
    required this.stall,
    required this.x,
    required this.since,
    required this.time,
    required this.prizes,
    required this.hit,
  });

  final Stall stall;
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
    switch (stall) {
      case Stall.claw:
        _claw(canvas, size);
      case Stall.balloons:
        _stall(canvas, size);
      case Stall.striker:
        _striker(canvas, size);
      case Stall.rings:
        _rings(canvas, size);
      case Stall.ducks:
        _ducks(canvas, size);
    }
  }

  void _evening(Canvas c, Size s, Color top, Color low) => c.drawRect(
    Offset.zero & s,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [top, low],
      ).createShader(Offset.zero & s),
  );

  /// Lamps along the top that run round.
  void _bulbs(Canvas c, Size s, double y) {
    final u = s.height / 20;
    for (var i = 0; i < 16; i++) {
      final on = ((time * 3).floor() + i) % 3 != 0;
      c.drawCircle(
        Offset((i + .5) * s.width / 16, y),
        u * .32,
        Paint()..color = on ? const Color(0xFFFFE9A8) : const Color(0x66FFE9A8),
      );
    }
  }

  /// The power goes up and down; swing while it is in the gold.
  void _striker(Canvas canvas, Size s) {
    final w = s.width, h = s.height, u = h / 20;
    _evening(canvas, s, const Color(0xFF20204A), const Color(0xFF6A4A8E));
    _box(canvas, 0, h * .9, w, h * .1, const Color(0xFF8A6A4A));
    _bulbs(canvas, s, u * .9);
    final top = h * .2, foot = h * .84, tall = foot - top;
    double level(double p) => foot - p * tall;
    // The tower, its bell and the part that rings it.
    final tx = w * .5;
    _box(canvas, tx - u * 1.7, top, u * 3.4, tall + u, const Color(0xFFF7F4EE));
    for (var i = 0; i < 6; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          tx - u * 1.3,
          level((i + 1) / 6) + u * .2,
          u * 2.6,
          tall / 6 - u * .4,
        ),
        Paint()
          ..color = [
            const Color(0xFFBFE6FF),
            const Color(0xFFBFF3DF),
            const Color(0xFFDDF5C8),
            const Color(0xFFFFEDC0),
            const Color(0xFFFFD9B8),
            const Color(0xFFFFC4CE),
          ][i],
      );
    }
    final rung = hit != null && since > .55;
    final shake = rung ? math.sin(since * 60) * u * .25 : 0.0;
    canvas
      ..drawCircle(
        Offset(tx + shake, top - u * 1.1),
        u * 1.5,
        Paint()..color = const Color(0xFFFFC857),
      )
      ..drawCircle(
        Offset(tx + shake, top - u * .1),
        u * .4,
        Paint()..color = const Color(0xFF8A5A1E),
      );
    if (rung) {
      for (var i = 0; i < 10; i++) {
        final a = i * .628 + .3, r = u * (2.2 + (since - .55) * 7);
        canvas.drawCircle(
          Offset(tx + math.cos(a) * r, top - u + math.sin(a) * r),
          u * .25,
          Paint()
            ..color = const Color(0xFFFFF3B0)
                .withValues(alpha: (1 - (since - .55) * 1.4).clamp(0.0, 1.0)),
        );
      }
    }
    // How far the weight flies: all the way when it was in the gold.
    final flown = since < .25
        ? 0.0
        : math.sin(((since - .25) / .62).clamp(0.0, 1.0) * math.pi * .5);
    final puck = since < 0
        ? 0.0
        : (hit != null ? 1.0 : math.min(.86, x * .9)) * flown;
    _box(
      canvas,
      tx - u * .7,
      level(puck) - u * .4,
      u * 1.4,
      u * .9,
      const Color(0xFFE5486A),
    );
    // The meter beside it, with the gold part.
    final mx = w * .74;
    _box(canvas, mx - u * .9, top, u * 1.8, tall, const Color(0xFF2A2E48));
    final p = prizes.first;
    canvas.drawRect(
      Rect.fromLTRB(
        mx - u * .9,
        level(p + prizeReach),
        mx + u * .9,
        level(p - prizeReach),
      ),
      Paint()..color = const Color(0xFFFFC857),
    );
    final y = level(x);
    canvas.drawPath(
      Path()
        ..moveTo(mx + u * .9, y)
        ..lineTo(mx + u * 2.3, y - u * .8)
        ..lineTo(mx + u * 2.3, y + u * .8)
        ..close(),
      Paint()..color = Colors.white,
    );
    // The hammer comes down on the pad.
    _box(
      canvas,
      tx - u * 2.6,
      foot + u * .5,
      u * 5.2,
      u * .8,
      const Color(0xFF3A2F6B),
    );
    final swing = since < 0
        ? .25 + .08 * math.sin(time * 3)
        : 1 - Curves.easeIn.transform((since / .22).clamp(0.0, 1.0));
    canvas
      ..save()
      ..translate(tx - u * 8, foot + u * .8)
      ..rotate(-swing * 1.35);
    _box(canvas, 0, -u * .3, u * 6.6, u * .6, const Color(0xFFB9875A));
    _box(canvas, u * 5.8, -u * 1.5, u * 1.7, u * 3, const Color(0xFFE5486A));
    canvas.restore();
  }

  /// Bottles in a row; the ring flies over in a bow.
  void _rings(Canvas canvas, Size s) {
    final w = s.width, h = s.height, u = h / 20;
    _evening(canvas, s, const Color(0xFF14463C), const Color(0xFF4FB58A));
    _bulbs(canvas, s, u * .9);
    _box(canvas, 0, h * .56, w, h * .08, const Color(0xFF6B4A2E));
    _box(canvas, 0, h * .9, w, h * .1, const Color(0xFFF7F4EE));
    final neck = h * .37;
    final k = since < 0 ? 0.0 : (since / .62).clamp(0.0, 1.0);
    final cx = x * w, from = h * .84;
    final fall = hit == null && since > .62
        ? ((since - .62) * 2.4).clamp(0.0, 1.0)
        : 0.0;
    final y =
        from +
        (neck - from) * k -
        math.sin(k * math.pi) * u * 3.4 +
        fall * fall * h * .5;
    final on = hit != null && since > .62;
    void ring(bool front) {
      final r = u * (2.1 - .5 * k);
      final at = Offset(
        on ? prizes[hit!] * w : cx + fall * u * 2,
        on ? neck + u * 1.0 * ((since - .62) * 5).clamp(0.0, 1.0) : y,
      );
      canvas.drawArc(
        Rect.fromCenter(center: at, width: r * 2, height: r * .9),
        front ? 0 : math.pi,
        math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = u * .5
          ..color = AppColors.accent,
      );
    }

    ring(false);
    for (final (i, p) in prizes.indexed) {
      final px = p * w;
      _box(canvas, px - u * 1.2, h * .42, u * 2.4, h * .14, _colors[i]);
      _box(canvas, px - u * .45, h * .33, u * .9, h * .1, _colors[i]);
      _box(canvas, px - u * .55, h * .31, u * 1.1, u * .5, Colors.white);
    }
    ring(true);
    if (since < 0) {
      canvas.drawRect(
        Rect.fromLTWH(cx - 1, h * .3, 2, from - h * .3 - u),
        Paint()..color = Colors.white.withValues(alpha: .16),
      );
    }
  }

  /// Ducks on the water; the hook goes down between them.
  void _ducks(Canvas canvas, Size s) {
    final w = s.width, h = s.height, u = h / 20;
    _evening(canvas, s, const Color(0xFFFFE3B8), const Color(0xFFFFF5DF));
    for (var i = 0; i < 9; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * w / 9, 0, w / 9 + 1, h * .08),
        Paint()..color = i.isEven ? const Color(0xFFFFC857) : Colors.white,
      );
    }
    final water = h * .66;
    canvas.drawRect(
      Rect.fromLTWH(0, water, w, h - water),
      Paint()..color = const Color(0xFF55B9E1),
    );
    for (var i = 0; i < 14; i++) {
      final wx = ((i * .137 + time * .02) % 1.1 - .05) * w;
      canvas.drawRect(
        Rect.fromLTWH(wx, water + u * (.9 + (i * 1.7) % 5), u * 2.2, u * .22),
        Paint()..color = const Color(0x88FFFFFF),
      );
    }
    final k = since < 0
        ? 0.0
        : since < .55
        ? Curves.easeInOut.transform(since / .55)
        : 1 - Curves.easeInOut.transform(((since - .65) / .55).clamp(0.0, 1.0));
    final cx = x * w, hook = h * .24 + k * (water - h * .3);
    for (final (i, p) in prizes.indexed) {
      final caught = hit == i && since > .55;
      _duck(
        canvas,
        caught ? cx : p * w + math.sin(time * 1.3 + i) * u * .3,
        caught
            ? hook + u * 3.6
            : water + u * .5 + math.sin(time * 2 + i * 2) * u * .25,
        u,
        _colors[i],
      );
    }
    final line = Paint()..color = const Color(0xFF4A4F5C);
    canvas
      ..drawRect(Rect.fromLTWH(cx - u * .1, 0, u * .2, hook), line)
      ..drawArc(
        Rect.fromCenter(
          center: Offset(cx - u * .5, hook),
          width: u * 1.2,
          height: u * 1.6,
        ),
        0,
        math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = u * .3
          ..color = const Color(0xFF4A4F5C),
      );
    if (since < 0) {
      canvas.drawRect(
        Rect.fromLTWH(cx - 1, hook + u, 2, water - hook - u),
        Paint()..color = Colors.black12,
      );
    }
  }

  void _duck(Canvas c, double x, double y, double u, Color bow) {
    const yellow = Color(0xFFFFD84D);
    _box(c, x - u * 2.1, y - u * 1.7, u * 3.8, u * 1.9, yellow);
    _box(c, x + u * .2, y - u * 3.6, u * 2, u * 2, yellow);
    _box(c, x + u * 2.2, y - u * 2.8, u * .9, u * .6, const Color(0xFFFF8A3D));
    _box(c, x - u * .1, y - u * 1.8, u * 2.4, u * .45, bow);
    c.drawRect(
      Rect.fromLTWH(x + u * 1.3, y - u * 3.1, u * .4, u * .5),
      Paint()..color = const Color(0xFF2A2A30),
    );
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
