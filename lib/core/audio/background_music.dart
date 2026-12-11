import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The looping HUSS piano theme that plays after the splash screen.
///
/// `huss_loop.ogg` is a seamless loop (tail cross-faded into the head) at a
/// steady -20 LUFS. It is played at [volume], which keeps it well below the
/// -12 LUFS HUSS sound effects so it never competes with them.
///
/// Reliability rules (this must always play):
/// * [start] is idempotent and can be called from any screen.
/// * After starting, playback is *verified* by checking the position really
///   advances. If it does not, the player is thrown away and rebuilt, up to
///   [_maxAttempts] times, with a growing pause between attempts.
/// * A watchdog re-checks every few seconds and recovers if the music has
///   stopped or stalled for any reason (audio focus theft, a device quirk, a
///   dropped player).
/// * It pauses only when the app is truly in the background and resumes, with
///   verification, when the app returns. Brief "inactive" blips (notification
///   shade, dialogs) are ignored.
class BackgroundMusic with WidgetsBindingObserver {
  BackgroundMusic._();

  static final BackgroundMusic instance = BackgroundMusic._();

  static const _asset = 'sounds/huss_loop.ogg';

  /// Player gain (0..1). Change this one number to make the theme louder or
  /// quieter.
  static const double volume = 0.4;

  static const _fadeIn = Duration(milliseconds: 1500);
  static const _fadeToggle = Duration(milliseconds: 350);
  static const _maxAttempts = 4;

  /// One start attempt must finish within this, or the player is rebuilt.
  /// (The audio plugin itself would otherwise wait 30 seconds.)
  static const _attemptTimeout = Duration(seconds: 6);
  static const _watchdogEvery = Duration(seconds: 4);

  /// Turns the music off entirely. Only for automated tests, where there is no
  /// audio hardware and plugin calls never complete.
  bool disabledForTests = false;

  /// Whether the user has silenced the music. Listen to this to show state.
  final ValueNotifier<bool> muted = ValueNotifier(false);

  AudioPlayer? _player;

  /// The app wants music right now (set by [start]).
  bool _wanted = false;

  /// The app is in the background, so playback is intentionally paused.
  bool _inBackground = false;

  /// A start / recovery is in progress.
  bool _busy = false;

  /// The audio plugin is not available at all (e.g. widget tests): give up
  /// quietly instead of retrying.
  bool _unavailable = false;

  bool _observing = false;
  double _level = 0;
  Timer? _fade;
  Timer? _watchdog;
  Duration? _lastWatchdogPosition;

  /// Starts the loop with a gentle fade-in. Safe to call any number of times.
  Future<void> start() async {
    if (_unavailable || disabledForTests) return;
    _wanted = true;
    if (!_observing) {
      _observing = true;
      WidgetsBinding.instance.addObserver(this);
      _inBackground =
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.paused;
    }
    await _ensurePlaying();
  }

  /// Mutes or unmutes with a short fade.
  void toggleMute() {
    muted.value = !muted.value;
    _rampTo(muted.value ? 0 : volume, _fadeToggle);
  }

  // --- playback ------------------------------------------------------------

  Future<AudioPlayer> _createPlayer() async {
    // The id must be unique across hot restarts: a restarted Dart isolate that
    // reuses an id still registered natively by the previous run leaves
    // `play()` hanging for 30 seconds.
    final player = AudioPlayer(
      playerId: 'huss_music_${DateTime.now().microsecondsSinceEpoch}',
    );
    await player.setAudioContext(
      AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
    );
    await player.setReleaseMode(ReleaseMode.loop);
    _level = 0;
    await player.setVolume(0);
    return player;
  }

  Future<void> _disposePlayer() async {
    _fade?.cancel();
    final old = _player;
    _player = null;
    _lastWatchdogPosition = null;
    try {
      await old?.dispose().timeout(const Duration(seconds: 2));
    } catch (_) {
      // Already gone.
    }
  }

  /// Creates the player if needed and asks it to play.
  Future<AudioPlayer> _startPlayer() async {
    var player = _player;
    if (player == null) {
      player = await _createPlayer();
      _player = player;
    }
    if (player.state == PlayerState.paused) {
      await player.resume();
    } else if (player.state != PlayerState.playing) {
      await player.play(AssetSource(_asset));
    }
    return player;
  }

  /// True once the player's position visibly advances.
  Future<bool> _isAdvancing(AudioPlayer p) async {
    final first = await p.getCurrentPosition();
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final second = await p.getCurrentPosition();
    return first != null && second != null && second > first;
  }

  Future<void> _ensurePlaying() async {
    if (_busy || _inBackground || !_wanted || _unavailable) return;
    _busy = true;
    try {
      for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
        try {
          final player = await _startPlayer().timeout(_attemptTimeout);
          if (await _isAdvancing(player).timeout(_attemptTimeout)) {
            debugPrint('HUSS music: playing (attempt $attempt)');
            _rampTo(muted.value ? 0 : volume, _fadeIn);
            _armWatchdog();
            return;
          }
          throw StateError('position did not advance');
        } on MissingPluginException {
          _unavailable = true;
          _watchdog?.cancel();
          _watchdog = null;
          debugPrint('HUSS music: audio plugin unavailable');
          return;
        } catch (e) {
          debugPrint('HUSS music: attempt $attempt/$_maxAttempts failed: $e');
          await _disposePlayer();
          if (attempt < _maxAttempts) {
            await Future<void>.delayed(Duration(milliseconds: 300 * attempt));
          }
        }
      }
      debugPrint('HUSS music: giving up for now, the watchdog will retry');
      _armWatchdog();
    } finally {
      _busy = false;
    }
  }

  /// The watchdog only exists once the audio plugin has proven to be present.
  void _armWatchdog() {
    if (_unavailable) return;
    _watchdog ??= Timer.periodic(_watchdogEvery, (_) => _check());
  }

  /// Watchdog: if the music should be playing but is not (or is stuck), fix it.
  Future<void> _check() async {
    if (!_wanted || _inBackground || _busy || _unavailable) return;
    final player = _player;
    if (player == null || player.state != PlayerState.playing) {
      debugPrint('HUSS music: watchdog found it not playing, recovering');
      await _ensurePlaying();
      return;
    }
    try {
      final pos = await player.getCurrentPosition();
      final last = _lastWatchdogPosition;
      _lastWatchdogPosition = pos;
      if (pos != null && last != null && pos == last) {
        debugPrint('HUSS music: watchdog found it stalled, rebuilding');
        await _disposePlayer();
        await _ensurePlaying();
      }
    } on MissingPluginException {
      _unavailable = true;
    } catch (e) {
      debugPrint('HUSS music: watchdog check failed: $e');
    }
  }

  void _rampTo(double target, Duration over) {
    _fade?.cancel();
    final player = _player;
    if (player == null) return;
    final from = _level;
    const step = Duration(milliseconds: 40);
    final steps = (over.inMilliseconds / step.inMilliseconds).ceil();
    var i = 0;
    _fade = Timer.periodic(step, (timer) {
      i++;
      _level = from + (target - from) * (i / steps).clamp(0.0, 1.0);
      player.setVolume(_level).catchError((Object _) {});
      if (i >= steps) timer.cancel();
    });
  }

  // --- app lifecycle ---------------------------------------------------------

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _inBackground = true;
        _player?.pause().catchError((Object _) {});
      case AppLifecycleState.resumed:
        _inBackground = false;
        if (_wanted) unawaited(_ensurePlaying());
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        // Transient (notification shade, dialogs). Keep playing.
        break;
    }
  }
}
