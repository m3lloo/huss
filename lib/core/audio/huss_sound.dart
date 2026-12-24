import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

import 'background_music.dart';

/// HUSS HUSS HUSS, out loud.
///
/// There is one player for the whole app. Android only has room for a few
/// dozen, and a player whose sound fails never says it is done, so one player
/// for each HUSS used them all up: every sound failed, the music with it.
class HussSound {
  HussSound._();

  static final HussSound instance = HussSound._();

  static const _asset = 'sounds/huss_huss_huss.mp3';

  /// How long it lasts. HUSSes that arrive during it are already being heard.
  static const length = Duration(seconds: 2);

  AudioPlayer? _player;
  bool _starting = false;
  final _since = Stopwatch();

  /// Plays it once, however many times this is called in a row.
  Future<void> play() async {
    if (BackgroundMusic.instance.disabledForTests || _starting) return;
    if (_since.isRunning && _since.elapsed < length) return;
    _starting = true;
    try {
      await _start().timeout(const Duration(seconds: 6));
      _since
        ..reset()
        ..start();
    } catch (e) {
      debugPrint('HUSS sound failed: $e');
      _drop();
    } finally {
      _starting = false;
    }
  }

  Future<void> _start() async {
    var player = _player;
    if (player == null) {
      // Kept before anything can fail, so that it is always let go again.
      player = _player = AudioPlayer(
        playerId: 'huss_sound_${DateTime.now().microsecondsSinceEpoch}',
      )..positionUpdater = null;
      player.onPlayerComplete.listen((_) {}, onError: (Object _) => _drop());
      await player.setReleaseMode(ReleaseMode.release);
      await player.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers)
            .build(),
      );
    } else {
      await player.stop();
    }
    if (player != _player) return; // given up on meanwhile
    await player.play(AssetSource(_asset));
  }

  void _drop() {
    final old = _player;
    _player = null;
    _since
      ..stop()
      ..reset();
    unawaited(old?.dispose().catchError((Object _) {}));
  }
}
