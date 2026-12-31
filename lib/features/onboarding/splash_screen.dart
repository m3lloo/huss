import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/session.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/models/avatar_config.dart';
import 'splash_stage.dart';

/// HUSS opening sequence (~6.1s), choreographed to `huss_huss_huss.mp3` and
/// played by the user's own character (the HUSS character before signing in).
/// What there is to see is in [SplashStage]:
///
/// 1. Eyes in a slit, then a finger to the lips: "psst... turn your volume up."
/// 2. Six hits, HUSS HUSS HUSS, HUSS HUSS HUSS!!!, each one a cut to another
///    camera, and louder than the one before.
/// 3. The picture closes into the HUSS logo with the character in it, and the
///    tagline.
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
  static const _hitOffsets = SplashStage.hits;

  /// How hard each hit lands in the hand.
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

  /// Who shouts.
  AvatarConfig _look = AvatarConfig.defaults;
  SessionController? _session;

  /// Nobody is remembered yet, as right after an update: whoever turns out to be
  /// signed in still takes over, but not once the shouting has begun.
  void _whoIsIt() {
    final mine = _session?.profile?.avatar;
    if (mine == null || _audioFired || !mounted) return;
    setState(() => _look = mine);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    final app = ProviderScope.containerOf(context, listen: false);
    if (app.read(appSettingsProvider).look case final known?) {
      _look = known;
    } else {
      final session = app.read(sessionProvider);
      _look = session.profile?.avatar ?? _look;
      _session = session..addListener(_whoIsIt);
    }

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
    // Sound off or quiet hours: it only hops.
    final settings = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(appSettingsProvider);
    if (!settings.shouldPlaySound(DateTime.now())) return;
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
    _session?.removeListener(_whoIsIt);
    _c.dispose();
    _player.dispose();
    super.dispose();
  }

  /// Only forward: a better measure of the clock would else show the shot from
  /// before a hit again, for one frame.
  double _heard = double.negativeInfinity;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => SplashStage(
          wall: _wall,
          audio: _heard = math.max(_heard, _audioT),
          look: _look,
          still: _reduceMotion,
        ),
      ),
    );
  }
}
