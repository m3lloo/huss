import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/new_year.dart';

/// Which song comes next: the theme first, then every song once in a random
/// order before any comes back, and never the same one twice in a row.
///
/// Around New Year, Auld Lang Syne comes right after the theme and then every
/// third time. The rest of the year it is not played by itself.
class SongQueue {
  SongQueue([math.Random? random]) : _random = random ?? math.Random();

  static const songs = [
    'huss_loop',
    'song_stroll',
    'song_sunny',
    'song_waves',
    'song_lamps',
    'song_arcade',
    'song_cafe',
    'song_garden',
    'song_carousel',
    'song_rain',
    'song_picnic',
    'song_stars',
    'song_snow',
    'song_sunset',
    'song_morning',
    'song_party',
    newYear,
  ];

  static const newYear = 'song_auld';

  final math.Random _random;
  final _left = [..._others.skip(1)];
  String current = songs.first;

  static final _others = [
    for (final s in songs)
      if (s != newYear) s,
  ];

  /// How many were played since the New Year one.
  int _since = 2;

  void next() {
    if (NewYear.season() && current != newYear && _since >= 2) {
      jump(newYear);
      return;
    }
    _since++;
    if (_left.isEmpty) _left.addAll(_others.where((s) => s != current));
    current = _left.removeAt(_random.nextInt(_left.length));
  }

  /// Makes [song] the current one. It counts as heard.
  void jump(String song) {
    _left.remove(song);
    current = song;
    song == newYear ? _since = 0 : _since++;
  }
}

/// The HUSS theme and the songs after it, from the splash screen on.
///
/// The theme (`huss_loop.ogg`) and the songs (made by `tool/make_music.py`) are
/// all at a steady -20 LUFS. They are played at [volume], which keeps them well
/// below the -12 LUFS HUSS sound effects so they never compete with them. Each
/// one fades out into the next.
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

  final _queue = SongQueue();

  /// Player gain (0..1). Change this one number to make the music louder or
  /// quieter.
  static const double volume = 0.4;

  static const _fadeIn = Duration(milliseconds: 1500);
  static const _fadeOut = Duration(milliseconds: 2500);
  static const _fadeToggle = Duration(milliseconds: 350);
  static const _fadeSwitch = Duration(milliseconds: 900);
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

  /// The app was opened again during it.
  bool _cameBack = false;

  /// The audio plugin is not available at all (e.g. widget tests): give up
  /// quietly instead of retrying.
  bool _unavailable = false;

  bool _observing = false;

  /// The watchdog is waiting for an answer.
  bool _checking = false;
  double _level = 0;
  Timer? _fade;
  Timer? _watchdog;

  /// Goes off when the song is about to end.
  Timer? _ending;
  Duration? _lastWatchdogPosition;

  /// Remembers whether the music was silenced last time. Call before [start].
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      muted.value = prefs.getBool(_mutedKey) ?? false;
    } catch (e) {
      debugPrint('HUSS music: mute not remembered ($e)');
    }
  }

  static const _mutedKey = 'musicMuted';

  Future<void> _saveMuted(bool on) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_mutedKey, on);
    } catch (e) {
      debugPrint('HUSS music: mute not saved ($e)');
    }
  }

  /// Starts the music with a gentle fade-in. Safe to call any number of times.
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
    unawaited(_saveMuted(muted.value));
    _rampTo(_target, _fadeToggle);
  }

  bool _hushed = false;

  /// Makes room for something else to be heard (a film), and comes back after.
  void hush(bool on) {
    if (_hushed == on) return;
    _hushed = on;
    _rampTo(_target, _fadeIn);
  }

  double get _target => muted.value || _hushed ? 0 : volume;

  // --- playback ------------------------------------------------------------

  /// Makes [_player]. It is known from the first moment, so an attempt that is
  /// given up on halfway cannot leave one behind that plays on by itself.
  Future<AudioPlayer> _createPlayer() async {
    // The id must be unique across hot restarts: a restarted Dart isolate that
    // reuses an id still registered natively by the previous run leaves
    // `play()` hanging for 30 seconds.
    //
    // Nobody follows the position, and by default it is asked for on every
    // frame.
    final player = _player = AudioPlayer(
      playerId: 'huss_music_${DateTime.now().microsecondsSinceEpoch}',
    )..positionUpdater = null;
    player.onPlayerComplete.listen(
      (_) {
        if (player == _player) unawaited(_ensurePlaying());
      },
      // The watchdog notices and starts again.
      onError: (Object e) => debugPrint('HUSS music: player error $e'),
    );
    _level = 0;
    await player.setAudioContext(
      AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
    );
    await player.setReleaseMode(ReleaseMode.stop);
    await player.setVolume(0);
    return player;
  }

  Future<void> _disposePlayer() async {
    _fade?.cancel();
    _ending?.cancel();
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
    final player = _player ?? await _createPlayer();
    if (player != _player) throw StateError('given up on');
    if (player.state == PlayerState.paused) {
      await player.resume();
    } else if (player.state != PlayerState.playing) {
      if (player.state == PlayerState.completed) {
        _queue.next();
        _fade?.cancel();
        _level = 0;
        await player.setVolume(0);
      }
      if (player != _player) throw StateError('given up on');
      _lastWatchdogPosition = null;
      await player.play(AssetSource('sounds/${_queue.current}.ogg'));
    }
    return player;
  }

  /// Lets the song fade out just before it is over.
  Future<void> _planEnding(AudioPlayer player) async {
    _ending?.cancel();
    final length = await player.getDuration();
    final at = await player.getCurrentPosition();
    if (length == null || at == null || player != _player) return;
    final left = length - at - _fadeOut;
    if (left > Duration.zero) {
      _ending = Timer(left, () => _rampTo(0, _fadeOut));
    }
  }

  /// The app was left while the music was still starting: be quiet after all.
  Future<bool> _leftMeanwhile() async {
    if (!_inBackground) return false;
    try {
      await _player?.pause();
    } catch (_) {}
    return true;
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
          if (await _leftMeanwhile()) return;
          final advancing = await _isAdvancing(player).timeout(_attemptTimeout);
          if (await _leftMeanwhile()) return;
          if (advancing) {
            debugPrint('HUSS music: ${_queue.current} (attempt $attempt)');
            _rampTo(_target, _fadeIn);
            _armWatchdog();
            await _planEnding(player);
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
          if (_inBackground) return;
          if (attempt < _maxAttempts) {
            await Future<void>.delayed(Duration(milliseconds: 300 * attempt));
            if (_inBackground) return;
          }
        }
      }
      debugPrint('HUSS music: giving up for now, the watchdog will retry');
      // Perhaps it is only this song.
      _queue.next();
      _armWatchdog();
    } finally {
      _busy = false;
      // Come back to while the last start was still giving way: that resume was
      // ignored, so start again. In here, because giving way returns early.
      final state = _player?.state;
      if (_cameBack && !_inBackground && state != PlayerState.playing) {
        _cameBack = false;
        await _ensurePlaying();
      }
      _cameBack = false;
    }
  }

  /// The watchdog only exists once the audio plugin has proven to be present.
  void _armWatchdog() {
    if (_unavailable) return;
    _watchdog ??= Timer.periodic(_watchdogEvery, (_) => _check());
  }

  /// Watchdog: if the music should be playing but is not (or is stuck), fix it.
  Future<void> _check() async {
    if (!_wanted || _inBackground || _busy || _checking || _unavailable) return;
    final player = _player;
    if (player == null || player.state != PlayerState.playing) {
      debugPrint('HUSS music: watchdog found it not playing, recovering');
      await _ensurePlaying();
      return;
    }
    _checking = true;
    try {
      final pos = await player.getCurrentPosition();
      // Much can happen while a busy phone thinks about it.
      if (player != _player || _busy || _inBackground) return;
      if (player.state != PlayerState.playing) return;
      final last = _lastWatchdogPosition;
      _lastWatchdogPosition = pos;
      // No position at all: the player broke down while it was playing.
      if (pos == null || pos == last) {
        debugPrint('HUSS music: watchdog found it stalled, rebuilding');
        await _disposePlayer();
        await _ensurePlaying();
      }
    } on MissingPluginException {
      _unavailable = true;
    } catch (e) {
      debugPrint('HUSS music: watchdog check failed: $e');
    } finally {
      _checking = false;
    }
  }

  /// Fades over to [song], which fits where they are now. After it the others
  /// take turns again.
  Future<void> suit(String song) async {
    if (_unavailable || disabledForTests || _queue.current == song) return;
    if (!SongQueue.songs.contains(song)) return;
    _queue.jump(song);
    final player = _player;
    // Still starting, or away: the next start picks it up.
    if (player == null || _busy || player.state != PlayerState.playing) return;
    _ending?.cancel();
    _rampTo(0, _fadeSwitch);
    await Future<void>.delayed(_fadeSwitch);
    // Somewhere else already, or something else came between.
    if (_queue.current != song) return;
    if (player != _player || _busy || _inBackground) return;
    try {
      await player.stop();
    } catch (_) {
      return; // the watchdog sees to it
    }
    await _ensurePlaying();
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
        _ending?.cancel();
        _player?.pause().catchError((Object _) {});
      case AppLifecycleState.resumed:
        _inBackground = false;
        _cameBack = _busy;
        if (_wanted) unawaited(_ensurePlaying());
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        // Transient (notification shade, dialogs). Keep playing.
        break;
    }
  }
}
