import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/huss_mark.dart';
import '../../core/widgets/ui.dart';

/// HUSS opening sequence (~6.1s), choreographed to `huss_huss_huss.mp3`:
///
/// 1. A character drops in and whispers "psst... turn your volume up."
/// 2. Burst one: HUSS. HUSS. HUSS. A warm-up, smaller hops and white captions.
/// 3. Burst two: HUSS. HUSS. HUSS!!! Bigger hops, arms up, lime captions,
///    screen shake and a flash on the last hit.
/// 4. The logo slams in and the tagline lands.
///
/// Every beat is keyed to the *audio clock*, not the animation clock. While
/// the sound plays, the player's real playback position is sampled every 20ms
/// and the median offset between wall time and audio time is used, so hits
/// land on the visuals whatever the device's start-up latency. With reduced
/// motion enabled the sequence is skipped to the final frame.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  /// When playback is requested (wall seconds since the splash opened).
  static const _audioStart = 0.80;

  /// Start-up latency assumed until the first real position samples arrive.
  static const _predictedStartLatency = 0.12;

  /// Time between the player's reported position and the sound leaving the
  /// speaker (buffering), subtracted so the visuals meet what you hear.
  static const _outputLatency = 0.04;

  /// Where the six HUSS hits sit in `huss_huss_huss.mp3` (audio seconds),
  /// measured from the file's waveform. Each value is 20ms before the sound's
  /// peak so the visual peak lands with the audible one. The file begins with
  /// 120ms of silence that gives the app time to calibrate before hit one.
  static const _hitOffsets = [0.176, 0.393, 0.578, 1.145, 1.361, 1.549];

  /// How hard each hit lands (hop height, shake, haptic strength).
  static const _weights = [0.55, 0.6, 0.7, 0.85, 0.95, 1.0];
  static const _shakeWeights = [0.0, 0.0, 1.0, 5.0, 8.0, 13.0];

  static const _haptics = [
    HapticFeedback.lightImpact,
    HapticFeedback.lightImpact,
    HapticFeedback.mediumImpact,
    HapticFeedback.mediumImpact,
    HapticFeedback.heavyImpact,
    HapticFeedback.heavyImpact,
  ];

  /// Haptic motors take a few ms to spin up, so fire them slightly early.
  static const _hapticLead = 0.015;

  final _clock = Stopwatch();
  double _playRequestedAt = _audioStart;

  /// Wall time at which audio position 0 became audible. Null until measured.
  double? _audioZero;
  final _zeroSamples = <double>[];
  Timer? _poll;
  bool _sampling = false;

  /// Seconds since the splash opened (forced to "finished" under reduced
  /// motion).
  double get _wall => _reduceMotion ? 99 : _clock.elapsedMicroseconds / 1e6;

  /// Seconds into the audio file, as best as can be known right now.
  double get _audioT =>
      _wall - (_audioZero ?? (_playRequestedAt + _predictedStartLatency));

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5600),
  );
  final _fired = <int>{};
  final _player = AudioPlayer();
  bool _audioFired = false;
  bool _started = false;
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduceMotion = MediaQuery.disableAnimationsOf(context);

    if (_reduceMotion) {
      _c.value = 0.97; // builds once, in its final state
      _leaveAfter(const Duration(milliseconds: 1400));
      return;
    }
    _clock.start();
    _prepareAudio();
    _c.addListener(_onTick);
    _c.forward().whenComplete(
      () => _leaveAfter(const Duration(milliseconds: 500)),
    );
  }

  Future<void> _prepareAudio() async {
    try {
      await _player.setReleaseMode(ReleaseMode.stop);
      _player.onPlayerComplete.listen(
        (_) => _poll?.cancel(),
        onError: (Object _) => _poll?.cancel(),
      );
    } catch (e) {
      debugPrint('HUSS splash audio unavailable: $e');
    }
  }

  Future<void> _playHuss() async {
    try {
      await _player.play(AssetSource('sounds/huss_huss_huss.mp3'));
    } catch (e) {
      debugPrint('HUSS splash audio failed: $e');
    }
  }

  /// Samples the player's real position and keeps the median offset between
  /// wall time and audio time. Positions of zero (not started yet) are
  /// ignored.
  Future<void> _sampleAudioClock() async {
    if (_sampling) return;
    _sampling = true;
    try {
      final before = _wall;
      final pos = await _player.getCurrentPosition();
      final after = _wall;
      if (pos != null && pos > Duration.zero) {
        final mid = (before + after) / 2;
        _zeroSamples.add(mid - pos.inMicroseconds / 1e6 + _outputLatency);
        if (_zeroSamples.length > 9) _zeroSamples.removeAt(0);
        final sorted = [..._zeroSamples]..sort();
        _audioZero = sorted[sorted.length ~/ 2];
      }
    } catch (_) {
      // Position unavailable: keep using the prediction.
    } finally {
      _sampling = false;
    }
  }

  void _onTick() {
    final wall = _wall;
    if (!_audioFired && wall >= _audioStart) {
      _audioFired = true;
      _playRequestedAt = wall;
      _playHuss();
      _poll = Timer.periodic(const Duration(milliseconds: 20), (_) {
        // Audio is only ~2s long; stop sampling a little after it ends.
        if (_wall > _playRequestedAt + 3.0) {
          _poll?.cancel();
          debugPrint(
            'HUSS splash sync: requested=${_playRequestedAt.toStringAsFixed(3)}s '
            'audioZero=${_audioZero?.toStringAsFixed(3)}s '
            'startLatency=${_audioZero == null ? 'n/a' : (_audioZero! - _playRequestedAt).toStringAsFixed(3)}s '
            'samples=${_zeroSamples.length}',
          );
        } else {
          _sampleAudioClock();
        }
      });
    }
    final a = _audioT;
    for (var i = 0; i < _hitOffsets.length; i++) {
      if (a >= _hitOffsets[i] - _hapticLead && _fired.add(i)) {
        _haptics[i]();
      }
    }
  }

  void _leaveAfter(Duration d) {
    Future<void>.delayed(d, () async {
      if (!mounted) return;
      // Do not flash the welcome screen at someone who is already signed in:
      // wait (briefly) until the saved session has been restored.
      final session = ProviderScope.containerOf(context).read(sessionProvider);
      await session.whenResolved();
      if (!mounted) return;
      context.go(Routes.welcome);
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _c.dispose();
    _player.dispose();
    super.dispose();
  }

  // --- animation helpers ---------------------------------------------------

  static double _seg(
    double t,
    double a,
    double b, [
    Curve curve = Curves.linear,
  ]) => curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  /// Sharp attack, exponential decay, starting at [start].
  static double _pulse(double t, double start, [double decay = 0.11]) {
    if (t < start) return 0;
    final d = t - start;
    final attack = (d / 0.02).clamp(0.0, 1.0);
    return attack * math.exp(-d / decay);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _wall; // seconds since opening
          final a = _audioT; // seconds into the audio
          final size = MediaQuery.sizeOf(context);
          const beats = _hitOffsets;

          // The logo lands shortly after the last hit.
          final logoAt = beats.last + 0.75;

          final pulses = [
            for (var i = 0; i < beats.length; i++) _pulse(a, beats[i]),
          ];
          final hop = [
            for (var i = 0; i < pulses.length; i++) pulses[i] * _weights[i],
          ].reduce(math.max);
          final enter = _seg(t, 0, 0.7, Curves.easeOutBack);
          final victory =
              _seg(a, logoAt, logoAt + 1.5) *
              (1 - _seg(a, logoAt + 1.5, logoAt + 2.0));
          final celebrate = victory * (math.sin(a * 12) + 1) / 2 * 0.35;

          // Soundwave rings: one per hit, with an echo on the finishing hits.
          final rings = <double>[
            for (final b in beats) (a - b) / 1.0,
            (a - (beats[2] + 0.12)) / 1.0,
            (a - (beats.last + 0.16)) / 1.0,
          ];

          var shake = 0.0;
          for (var i = 0; i < pulses.length; i++) {
            shake += pulses[i] * _shakeWeights[i];
          }
          if (_reduceMotion) shake = 0;

          final flash =
              _pulse(a, beats[2], 0.08) * 0.14 +
              _pulse(a, beats.last, 0.1) * 0.34 +
              _pulse(a, logoAt, 0.13) * 0.28;

          final charH = math.min(size.height * 0.4, 330.0);

          return Transform.translate(
            offset: Offset(
              math.sin(t * 170) * shake,
              math.cos(t * 135) * shake * 0.6,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              fit: StackFit.expand,
              children: [
                // Soft vignette glow that swells with each HUSS.
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, 0.3),
                        radius: 0.9,
                        colors: [
                          AppColors.accent.withValues(alpha: 0.04 + hop * 0.12),
                          AppColors.background,
                        ],
                      ),
                    ),
                  ),
                ),

                // Whisper line.
                Align(
                  alignment: const Alignment(0, -0.5),
                  child: Opacity(
                    opacity: _seg(t, 0.2, 0.5) * (1 - _seg(t, 0.72, 0.85)),
                    child: Text(
                      'psst... turn your volume up.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),

                // Two rows of captions, one word per hit.
                Align(
                  alignment: const Alignment(0, -0.58),
                  child: Opacity(
                    opacity: 1 - _seg(a, logoAt - 0.3, logoAt),
                    child: _Captions(
                      t: a,
                      beats: beats,
                      maxWidth: size.width * 0.88,
                    ),
                  ),
                ),

                // Logo + tagline.
                Align(
                  alignment: const Alignment(0, -0.5),
                  child: SizedBox(
                    width: size.width,
                    height: size.height * 0.46,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _Logo(t: a, at: logoAt, pulse: hop),
                    ),
                  ),
                ),

                // Character.
                Align(
                  alignment: const Alignment(0, 0.62),
                  child: Transform.translate(
                    offset: Offset(0, (1 - enter) * size.height * 0.5),
                    child: Opacity(
                      opacity: enter.clamp(0.0, 1.0),
                      child: CustomPaint(
                        size: Size(charH * 0.72, charH),
                        painter: BlockyCharacterPainter(
                          yaw: -0.12 + math.sin(a * 6) * 0.18,
                          jump: math.min(1.0, math.max(hop, celebrate)),
                          mouth: math.min(1.0, math.max(hop, celebrate * 0.8)),
                          arms: math.min(1.0, math.max(hop, celebrate * 1.4)),
                          rings: rings,
                          tilt:
                              (pulses[4] - pulses[3]) * 0.05 +
                              math.sin(a * 10) * victory * 0.03,
                        ),
                      ),
                    ),
                  ),
                ),

                // Impact flash.
                IgnorePointer(
                  child: ColoredBox(
                    color: AppColors.accent.withValues(
                      alpha: flash.clamp(0.0, 1.0),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// "HUSS HUSS HUSS" (small, white) over "HUSS HUSS HUSS!!!" (big, lime).
class _Captions extends StatelessWidget {
  const _Captions({
    required this.t,
    required this.beats,
    required this.maxWidth,
  });

  final double t;
  final List<double> beats;
  final double maxWidth;

  static const _words = ['HUSS', 'HUSS', 'HUSS', 'HUSS', 'HUSS', 'HUSS!!!'];
  static const _sizes = [30.0, 30.0, 30.0, 42.0, 52.0, 66.0];

  Widget _word(int i) {
    final scale = t < beats[i]
        ? 0.0
        : Curves.elasticOut.transform(((t - beats[i]) / 0.4).clamp(0.0, 1.0));
    final big = i >= 3;
    return Transform.scale(
      scale: scale,
      child: Text(
        _words[i],
        style:
            displayStyle(
              _sizes[i],
              color: big ? AppColors.accent : AppColors.text,
            ).copyWith(
              height: 1.05,
              shadows: i == 5
                  ? [
                      Shadow(
                        color: AppColors.accent.withValues(alpha: 0.7),
                        blurRadius: 28,
                      ),
                    ]
                  : null,
            ),
      ),
    );
  }

  Widget _row(List<int> ids) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var k = 0; k < ids.length; k++) ...[
          if (k > 0) const SizedBox(width: 12),
          _word(ids[k]),
        ],
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: maxWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _row(const [0, 1, 2]),
          const SizedBox(height: 4),
          _row(const [3, 4, 5]),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.t, required this.at, required this.pulse});

  final double t;
  final double pulse;

  /// Animation time (seconds) at which the logo slams in.
  final double at;

  @override
  Widget build(BuildContext context) {
    final slam = Curves.elasticOut.transform(((t - at) / 0.6).clamp(0.0, 1.0));
    final visible = t >= at;
    final tagline = Curves.easeOut.transform(
      ((t - (at + 0.5)) / 0.45).clamp(0.0, 1.0),
    );
    final sub = Curves.easeOut.transform(
      ((t - (at + 0.85)) / 0.45).clamp(0.0, 1.0),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.scale(
          scale: visible ? 0.4 + 0.6 * slam : 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(34),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.35),
                      blurRadius: 48,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: HussMark(size: 116, pulse: pulse),
              ),
              const SizedBox(height: 14),
              Text('HUSS', style: displayStyle(88, color: AppColors.text)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Opacity(
          opacity: tagline,
          child: Transform.translate(
            offset: Offset(0, (1 - tagline) * 12),
            child: Text(
              'Make some noise.',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Opacity(
          opacity: sub,
          child: Text(
            'A little notification. A lot of HUSS.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
        ),
      ],
    );
  }
}
