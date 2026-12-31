import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/ui.dart';
import '../../../../domain/solo_logic.dart';
import 'solo_shell.dart';

const _heartPink = Color(0xFFFF5C84);
const _gold = Color(0xFFFFC857);
const _bombGrey = Color(0xFF8A93A6);

/// Score, lives and time along the top of a running game.
class _Hud extends StatelessWidget {
  const _Hud({required this.score, required this.timeFraction, this.lives});

  final int score;
  final double timeFraction;
  final int? lives;

  @override
  Widget build(BuildContext context) {
    final l = lives;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Column(
        children: [
          Row(
            children: [
              Text('Score ', style: TextStyle(color: AppColors.textMuted)),
              AnimatedSwitcher(
                duration: Motion.quick,
                transitionBuilder: (w, a) =>
                    ScaleTransition(scale: a, child: w),
                child: Text(
                  '$score',
                  key: ValueKey(score),
                  style: displayStyle(26),
                ),
              ),
              const Spacer(),
              if (l != null)
                for (var i = 0; i < 3; i++)
                  AnimatedScale(
                    scale: i < l ? 1 : 0.6,
                    duration: Motion.base,
                    curve: Curves.easeOutBack,
                    child: Icon(
                      i < l
                          ? Icons.favorite_rounded
                          : Icons.heart_broken_rounded,
                      color: i < l
                          ? _heartPink
                          : AppColors.textMuted.withValues(alpha: 0.5),
                    ),
                  ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: timeFraction.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.surface,
              valueColor: AlwaysStoppedAnimation(
                timeFraction < 0.2 ? AppColors.error : AppColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _floatLayer(List<FloatText> floats, double now) => IgnorePointer(
  child: Stack(
    children: [
      for (final f in floats)
        if (now - f.born < 0.8)
          Positioned(
            left: f.x - 30,
            top: f.y - 24 * ((now - f.born) / 0.8) - 20,
            width: 60,
            child: Opacity(
              opacity: (1 - (now - f.born) / 0.8).clamp(0.0, 1.0),
              child: Text(
                f.text,
                textAlign: TextAlign.center,
                style: displayStyle(22, color: f.color),
              ),
            ),
          ),
    ],
  ),
);

// --- Heart Catch -------------------------------------------------------------

class _Falling {
  _Falling(this.x, this.y, this.kind, this.speed, this.spin);

  final double x;
  double y;

  /// 0 heart, 1 star, 2 broken heart.
  final int kind;
  final double speed;
  final double spin;
}

/// Slide the basket and catch the falling hearts. Stars are worth more, broken
/// hearts cost a life.
class HeartCatchGame extends StatefulWidget {
  const HeartCatchGame({super.key, required this.run});

  final SoloRun run;

  @override
  State<HeartCatchGame> createState() => _HeartCatchGameState();
}

class _HeartCatchGameState extends State<HeartCatchGame>
    with SingleTickerProviderStateMixin {
  static const _length = 45.0;
  final _rng = math.Random();
  final _clock = ValueNotifier<double>(0);
  late final Ticker _ticker;
  final _items = <_Falling>[];
  final _floats = <FloatText>[];
  Size _size = Size.zero;
  double _basket = 0.5;
  double _lastT = 0, _played = 0;
  double _spawn = 0.4;
  double _flash = -9;
  int _score = 0;
  int _lives = 3;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  void _tick(Duration d) {
    final at = d.inMicroseconds / 1e6;
    final dt = (at - _lastT).clamp(0.0, 0.05);
    _lastT = at;
    // Away in another app does not count.
    final t = _played += dt;
    if (_done || _size.isEmpty) {
      _clock.value = t;
      return;
    }
    _spawn -= dt;
    if (_spawn <= 0) {
      _spawn =
          math.max(0.32, 0.85 - t * 0.011) * (0.8 + _rng.nextDouble() * 0.5);
      final roll = _rng.nextDouble();
      _items.add(
        _Falling(
          0.08 + _rng.nextDouble() * 0.84,
          -30,
          roll < 0.1 ? 1 : (roll < 0.3 + math.min(0.15, t * 0.003) ? 2 : 0),
          _size.height * (0.34 + t * 0.006) * (0.9 + _rng.nextDouble() * 0.35),
          (_rng.nextDouble() - 0.5) * 3,
        ),
      );
    }
    final basketTop = _size.height - 86;
    final bx = _basket * _size.width;
    for (final i in List.of(_items)) {
      i.y += i.speed * dt;
      final ix = i.x * _size.width;
      if (i.y > basketTop - 14 &&
          i.y < basketTop + 26 &&
          (ix - bx).abs() < 54) {
        _items.remove(i);
        if (i.kind == 2) {
          _lives--;
          _flash = t;
          HapticFeedback.heavyImpact();
          _floats.add(FloatText('Ouch', ix, basketTop, t, _bombGrey));
        } else {
          final gain = i.kind == 1 ? 5 : 1;
          _score += gain;
          HapticFeedback.selectionClick();
          _floats.add(
            FloatText(
              '+$gain',
              ix,
              basketTop,
              t,
              i.kind == 1 ? _gold : _heartPink,
            ),
          );
        }
      } else if (i.y > _size.height + 40) {
        _items.remove(i);
      }
    }
    _floats.removeWhere((f) => t - f.born > 0.9);
    _clock.value = t;
    if (_lives <= 0 || t >= _length) {
      _done = true;
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) widget.run.finish(_score);
      });
    }
  }

  void _drag(double dx) {
    if (_size.width == 0) return;
    _basket = (dx / _size.width).clamp(0.06, 0.94);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListenableBuilder(
          listenable: _clock,
          builder: (context, _) => _Hud(
            score: _score,
            lives: _lives,
            timeFraction: 1 - _clock.value / _length,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: LayoutBuilder(
                builder: (context, box) {
                  _size = Size(box.maxWidth, box.maxHeight);
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanStart: (d) => _drag(d.localPosition.dx),
                    onPanUpdate: (d) => _drag(d.localPosition.dx),
                    onTapDown: (d) => _drag(d.localPosition.dx),
                    child: ListenableBuilder(
                      listenable: _clock,
                      builder: (context, _) {
                        final t = _clock.value;
                        final hurt = (1 - (t - _flash) / 0.4).clamp(0.0, 1.0);
                        return Stack(
                          children: [
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      AppColors.surface,
                                      Color.lerp(
                                        AppColors.surface,
                                        _heartPink,
                                        0.18 + hurt * 0.3,
                                      )!,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            for (final i in _items)
                              Positioned(
                                left: i.x * box.maxWidth - 20,
                                top: i.y,
                                child: Transform.rotate(
                                  angle: i.y * 0.01 * i.spin,
                                  child: Icon(
                                    switch (i.kind) {
                                      1 => Icons.star_rounded,
                                      2 => Icons.heart_broken_rounded,
                                      _ => Icons.favorite_rounded,
                                    },
                                    size: i.kind == 1 ? 40 : 36,
                                    color: switch (i.kind) {
                                      1 => _gold,
                                      2 => _bombGrey,
                                      _ => _heartPink,
                                    },
                                  ),
                                ),
                              ),
                            Positioned(
                              left: _basket * box.maxWidth - 54,
                              bottom: 18,
                              width: 108,
                              child: Transform.rotate(
                                angle: (_basket - 0.5) * 0.12,
                                child: Icon(
                                  Icons.shopping_basket_rounded,
                                  size: 78,
                                  color: AppColors.accent,
                                ),
                              ),
                            ),
                            _floatLayer(_floats, t),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// --- Pop Hearts --------------------------------------------------------------

class _Hole {
  _Hole(this.kind, this.born, this.life);

  /// 0 heart, 1 golden heart, 2 storm cloud.
  final int kind;
  final double born;
  final double life;
  double? hit;
}

/// Hearts pop out of nine holes. Tap them before they hide; skip the clouds.
class PopHeartsGame extends StatefulWidget {
  const PopHeartsGame({super.key, required this.run});

  final SoloRun run;

  @override
  State<PopHeartsGame> createState() => _PopHeartsGameState();
}

class _PopHeartsGameState extends State<PopHeartsGame>
    with SingleTickerProviderStateMixin {
  static const _length = 30.0;
  final _rng = math.Random();
  final _clock = ValueNotifier<double>(0);
  late final Ticker _ticker;
  final _holes = List<_Hole?>.filled(9, null);
  final _floats = <FloatText>[];
  double _lastT = 0, _played = 0;
  double _spawn = 0.3;
  double _shake = -9;
  int _score = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  void _tick(Duration d) {
    final at = d.inMicroseconds / 1e6;
    final dt = (at - _lastT).clamp(0.0, 0.05);
    _lastT = at;
    // Away in another app does not count.
    final t = _played += dt;
    if (!_done) {
      for (var i = 0; i < 9; i++) {
        final h = _holes[i];
        if (h == null) continue;
        final end = h.hit != null ? h.hit! + 0.25 : h.born + h.life;
        if (t > end) _holes[i] = null;
      }
      _spawn -= dt;
      if (_spawn <= 0) {
        final p = t / _length;
        _spawn = (0.62 - 0.32 * p) * (0.7 + _rng.nextDouble() * 0.6);
        final free = [
          for (var i = 0; i < 9; i++)
            if (_holes[i] == null) i,
        ];
        if (free.isNotEmpty) {
          final roll = _rng.nextDouble();
          _holes[free[_rng.nextInt(free.length)]] = _Hole(
            roll < 0.08 ? 1 : (roll < 0.27 ? 2 : 0),
            t,
            (1.15 - 0.5 * p) * (0.85 + _rng.nextDouble() * 0.3),
          );
        }
      }
      if (t >= _length) {
        _done = true;
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) widget.run.finish(_score);
        });
      }
    }
    _clock.value = t;
  }

  void _tap(int i, Offset at) {
    final h = _holes[i];
    final t = _clock.value;
    if (h == null || h.hit != null || _done) return;
    h.hit = t;
    final gain = switch (h.kind) {
      1 => 5,
      2 => -2,
      _ => 1,
    };
    _score = math.max(0, _score + gain);
    if (h.kind == 2) {
      _shake = t;
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    _floats.add(
      FloatText(
        gain > 0 ? '+$gain' : '$gain',
        at.dx,
        at.dy,
        t,
        gain > 0 ? (h.kind == 1 ? _gold : _heartPink) : _bombGrey,
      ),
    );
    _floats.removeWhere((f) => t - f.born > 1);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListenableBuilder(
          listenable: _clock,
          builder: (context, _) =>
              _Hud(score: _score, timeFraction: 1 - _clock.value / _length),
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400, maxHeight: 400),
              child: AspectRatio(
                aspectRatio: 1,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ListenableBuilder(
                    listenable: _clock,
                    builder: (context, _) {
                      final t = _clock.value;
                      final sh = (1 - (t - _shake) / 0.3).clamp(0.0, 1.0);
                      return Transform.translate(
                        offset: Offset(math.sin(t * 60) * 7 * sh, 0),
                        child: LayoutBuilder(
                          builder: (context, box) {
                            final cell = box.maxWidth / 3;
                            return Stack(
                              children: [
                                for (var i = 0; i < 9; i++)
                                  Positioned(
                                    left: (i % 3) * cell,
                                    top: (i ~/ 3) * cell,
                                    width: cell,
                                    height: cell,
                                    child: _HoleView(
                                      hole: _holes[i],
                                      now: t,
                                      onTap: () => _tap(
                                        i,
                                        Offset(
                                          (i % 3) * cell + cell / 2,
                                          (i ~/ 3) * cell + cell / 3,
                                        ),
                                      ),
                                    ),
                                  ),
                                _floatLayer(_floats, t),
                              ],
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HoleView extends StatelessWidget {
  const _HoleView({required this.hole, required this.now, required this.onTap});

  final _Hole? hole;
  final double now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final h = hole;
    var scale = 0.0;
    var fade = 1.0;
    if (h != null) {
      final age = now - h.born;
      final leave = h.life - age;
      scale = Curves.elasticOut.transform((age / 0.35).clamp(0.0, 1.0));
      if (leave < 0.15) scale *= (leave / 0.15).clamp(0.0, 1.0);
      final hit = h.hit;
      if (hit != null) {
        scale = 1 + (now - hit) * 1.6;
        fade = (1 - (now - hit) / 0.25).clamp(0.0, 1.0);
      }
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => onTap(),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: const Alignment(0, 0.55),
              child: FractionallySizedBox(
                widthFactor: 0.86,
                heightFactor: 0.34,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
            ),
            if (h != null)
              Opacity(
                opacity: fade,
                child: Transform.scale(
                  scale: scale.clamp(0.0, 2.2),
                  alignment: const Alignment(0, 0.6),
                  child: Icon(
                    h.kind == 2
                        ? Icons.thunderstorm_rounded
                        : Icons.favorite_rounded,
                    size: 62,
                    color: switch (h.kind) {
                      1 => _gold,
                      2 => _bombGrey,
                      _ => _heartPink,
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// --- Memory Rush -------------------------------------------------------------

const _rushKinds = <(IconData, Color)>[
  (Icons.favorite_rounded, Color(0xFFFF5C84)),
  (Icons.star_rounded, Color(0xFFFFC857)),
  (Icons.pets_rounded, Color(0xFFF0A04B)),
  (Icons.local_florist_rounded, Color(0xFF4FBF82)),
  (Icons.cake_rounded, Color(0xFFFF8FC8)),
  (Icons.music_note_rounded, Color(0xFF6CCBFF)),
];

/// Six pairs, one phone, against the clock. Fewer flips and less time scores
/// more.
class MemoryRushGame extends StatefulWidget {
  const MemoryRushGame({super.key, required this.run});

  final SoloRun run;

  @override
  State<MemoryRushGame> createState() => _MemoryRushGameState();
}

class _MemoryRushGameState extends State<MemoryRushGame> {
  late final List<int> _deck = [
    for (var i = 0; i < 6; i++) ...[i, i],
  ]..shuffle();
  final _up = <int>[];
  final _matched = <int>{};
  final _watch = Stopwatch()..start();

  /// Away in another app does not count.
  late final _life = AppLifecycleListener(
    onHide: _watch.stop,
    onShow: () {
      if (_matched.length < _deck.length) _watch.start();
    },
  );
  Timer? _tick;
  Timer? _back;
  int _moves = 0;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    _life;
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _back?.cancel();
    _life.dispose();
    super.dispose();
  }

  int get _seconds => _watch.elapsed.inSeconds;

  void _flip(int i) {
    if (_locked || _up.contains(i) || _matched.contains(i)) return;
    HapticFeedback.selectionClick();
    setState(() => _up.add(i));
    if (_up.length < 2) return;
    _moves++;
    _locked = true;
    if (_deck[_up[0]] == _deck[_up[1]]) {
      HapticFeedback.mediumImpact();
      Timer(const Duration(milliseconds: 420), () {
        if (!mounted) return;
        setState(() {
          _matched.addAll(_up);
          _up.clear();
          _locked = false;
        });
        if (_matched.length == _deck.length) {
          _watch.stop();
          Future.delayed(const Duration(milliseconds: 700), () {
            if (mounted) {
              widget.run.finish(math.max(5, 150 - _moves * 5 - _seconds * 2));
            }
          });
        }
      });
    } else {
      _back = Timer(const Duration(milliseconds: 750), () {
        if (!mounted) return;
        setState(() {
          _up.clear();
          _locked = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: Row(
            children: [
              Tag('$_moves flips', icon: Icons.touch_app_rounded),
              const Spacer(),
              Tag('${_seconds}s', icon: Icons.timer_rounded),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              // As wide as all the rows still fit on the screen.
              final rows = (_deck.length / 3).ceil();
              final card = (box.maxHeight - 40 - (rows - 1) * 10) / rows * .85;
              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: (card * 3 + 60).clamp(120.0, 380.0),
                  ),
                  child: GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(20),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.85,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      for (var i = 0; i < _deck.length; i++)
                        _FlipCard(
                          kind: _deck[i],
                          up: _up.contains(i) || _matched.contains(i),
                          matched: _matched.contains(i),
                          onTap: () => _flip(i),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FlipCard extends StatelessWidget {
  const _FlipCard({
    required this.kind,
    required this.up,
    required this.matched,
    required this.onTap,
  });

  final int kind;
  final bool up;
  final bool matched;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _rushKinds[kind % _rushKinds.length];
    final reduce = reducedMotion(context);
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: up ? 1.0 : 0.0),
        duration: reduce ? Duration.zero : const Duration(milliseconds: 340),
        curve: Curves.easeInOutCubic,
        builder: (context, v, _) {
          final showFront = v > 0.5;
          final pop = matched ? 1 + 0.06 * math.sin(v * math.pi) : 1.0;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(v * math.pi)
              ..scaleByDouble(pop, pop, 1, 1),
            child: Container(
              decoration: BoxDecoration(
                color: showFront
                    ? color.withValues(alpha: matched ? 0.3 : 0.2)
                    : AppColors.accent,
                borderRadius: BorderRadius.circular(18),
                border: matched ? Border.all(color: color, width: 2.5) : null,
              ),
              child: Center(
                child: showFront
                    ? Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.rotationY(math.pi),
                        child: Icon(icon, color: color, size: 38),
                      )
                    : Icon(
                        Icons.favorite_rounded,
                        color: AppColors.onAccent.withValues(alpha: 0.5),
                        size: 24,
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- Love 2048 ---------------------------------------------------------------

Color _tileColor(int v) => switch (v) {
  2 => const Color(0xFFFFE0E8),
  4 => const Color(0xFFFFC2D2),
  8 => const Color(0xFFFF9FB8),
  16 => const Color(0xFFFF7A9C),
  32 => const Color(0xFFFF5C84),
  64 => const Color(0xFFE8396A),
  128 => const Color(0xFFFFC857),
  256 => const Color(0xFFFFB02E),
  512 => const Color(0xFFFF8F3D),
  1024 => const Color(0xFFB56CE0),
  _ => const Color(0xFF7A4FE0),
};

/// Swipe to slide the hearts together. Matching numbers merge and grow.
class Love2048Game extends StatefulWidget {
  const Love2048Game({super.key, required this.run});

  final SoloRun run;

  @override
  State<Love2048Game> createState() => _Love2048GameState();
}

class _Love2048GameState extends State<Love2048Game> {
  Board2048 _board = Board2048.fresh();
  List<Tile2048> _ghosts = const [];
  Timer? _clear;
  bool _over = false;

  @override
  void dispose() {
    _clear?.cancel();
    super.dispose();
  }

  void _swipe(Dir d) {
    if (_over) return;
    final next = _board.move(d);
    if (identical(next, _board)) return;
    HapticFeedback.selectionClick();
    setState(() {
      _board = next;
      _ghosts = next.gone;
    });
    _clear?.cancel();
    _clear = Timer(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => _ghosts = const []);
    });
    if (!next.canMove) {
      _over = true;
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) widget.run.finish(next.score);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanEnd: (d) {
        final v = d.velocity.pixelsPerSecond;
        if (v.distance < 180) return;
        if (v.dx.abs() > v.dy.abs()) {
          _swipe(v.dx > 0 ? Dir.right : Dir.left);
        } else {
          _swipe(v.dy > 0 ? Dir.down : Dir.up);
        }
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
            child: Row(
              children: [
                Text('Score ', style: TextStyle(color: AppColors.textMuted)),
                Text('${_board.score}', style: displayStyle(26)),
                const Spacer(),
                TextButton.icon(
                  onPressed: _over
                      ? null
                      : () => widget.run.finish(_board.score),
                  icon: const Icon(Icons.savings_rounded),
                  label: const Text('Cash out'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: LayoutBuilder(
                builder: (context, box) {
                  final side = math.max(
                    120.0,
                    math.min(
                      math.min(box.maxWidth - 32, box.maxHeight - 16),
                      380.0,
                    ),
                  );
                  const gap = 8.0;
                  final cell = (side - gap * 5) / 4;
                  Widget tile(Tile2048 t, {bool ghost = false}) {
                    final merged = _board.mergedIds.contains(t.id);
                    return AnimatedPositioned(
                      key: ValueKey(ghost ? 'g${t.id}' : 't${t.id}'),
                      duration: const Duration(milliseconds: 130),
                      curve: Curves.easeOutCubic,
                      left: gap + t.col * (cell + gap),
                      top: gap + t.row * (cell + gap),
                      width: cell,
                      height: cell,
                      child: _TileBox(
                        key: ValueKey('${t.id}:${t.value}:$ghost'),
                        value: t.value,
                        pop: ghost ? 1 : (merged ? 1.2 : 0),
                      ),
                    );
                  }

                  return Container(
                    width: side,
                    height: side,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Stack(
                      children: [
                        for (var i = 0; i < 16; i++)
                          Positioned(
                            left: gap + (i % 4) * (cell + gap),
                            top: gap + (i ~/ 4) * (cell + gap),
                            width: cell,
                            height: cell,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.surfaceHigh,
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        for (final g in _ghosts) tile(g, ghost: true),
                        for (final t in _board.tiles) tile(t),
                        if (_over)
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.background.withValues(
                                  alpha: 0.6,
                                ),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Center(
                                child: Text(
                                  'No more moves',
                                  style: displayStyle(26),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(
              'Swipe anywhere',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _TileBox extends StatelessWidget {
  const _TileBox({super.key, required this.value, required this.pop});

  final int value;

  /// Starts at this scale and settles to 1. 0 grows in from nothing.
  final double pop;

  @override
  Widget build(BuildContext context) {
    final dark = value <= 8;
    final digits = '$value'.length;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: pop, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: pop == 0 ? Curves.easeOutBack : Curves.easeOutCubic,
      builder: (context, s, child) =>
          Transform.scale(scale: s.clamp(0.0, 1.4), child: child),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _tileColor(value),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Text(
            '$value',
            style: displayStyle(
              digits >= 4 ? 20 : (digits == 3 ? 24 : 30),
              color: dark ? const Color(0xFF5A2236) : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
