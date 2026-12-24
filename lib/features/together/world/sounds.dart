import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import '../../../core/audio/background_music.dart';
import 'film_music.dart';
import 'films.dart';

/// The little sounds of the world. They never fail loudly: no sound is better
/// than no game.
class WorldSounds {
  WorldSounds(this.allowed);

  /// Asked before every sound, so the switch in Settings works at once.
  final bool Function() allowed;

  final _players = <String, AudioPlayer>{};
  bool _gone = false;

  static final _quietly = AudioContextConfig(
    focus: AudioContextConfigFocus.mixWithOthers,
  ).build();

  Future<void> play(String name, {double volume = .6}) async {
    if (_gone || BackgroundMusic.instance.disabledForTests || !allowed()) {
      return;
    }
    try {
      final p = _players[name] ??= AudioPlayer();
      await p.stop();
      await p.play(
        AssetSource('sounds/$name.ogg'),
        volume: volume,
        ctx: _quietly,
      );
    } catch (_) {}
  }

  void dispose() {
    _gone = true;
    for (final p in _players.values) {
      unawaited(p.dispose().catchError((Object _) {}));
    }
  }
}

/// The score of the film that is on, kept in step with the picture. A film with
/// songs of its own gets each one at its chapter, round and round until the next.
class FilmSound {
  static const _full = .8, _fade = 1.6;

  Film? _film;
  AudioPlayer? _player;
  int _cue = -1;
  double _volume = _full;
  bool _gone = false, _paused = false;

  /// Whether the film is sung song by song instead of from one file.
  bool _songs = false;

  double get _loud => BackgroundMusic.instance.muted.value ? 0 : _volume;

  Future<void> start(Film film, Duration at) async {
    if (BackgroundMusic.instance.disabledForTests) return;
    BackgroundMusic.instance.hush(true);
    _film = film;
    // One's own music goes before the songs of the film.
    final own = film.cues.isEmpty ? null : await OwnMusic.path(film);
    final score = own != null
        ? DeviceFileSource(own)
        : film.cues.isEmpty
        ? AssetSource('sounds/film_${film.id}.ogg')
        : null;
    if (_gone) return;
    if (score == null) {
      _songs = true;
      return tick(at.inMilliseconds / 1000);
    }
    try {
      final p = _player = AudioPlayer();
      await p.play(
        score,
        volume: _loud,
        ctx: WorldSounds._quietly,
        position: at,
      );
      if (_gone) return await p.dispose();
      if (_paused) await p.pause();
    } catch (_) {
      // One's own file cannot be played: the film has songs of its own.
      if (own == null || _gone) return;
      unawaited(_player?.dispose().catchError((Object _) {}));
      _player = null;
      _songs = true;
    }
  }

  /// Which song is on at [t], and how loud: a song goes softly before the next
  /// one, but stops dead when silence follows.
  static ({int cue, double volume}) mix(List<FilmCue> cues, double t) {
    final i = cues.lastIndexWhere((c) => c.at <= t);
    if (i < 0 || cues[i].song == null) return (cue: i, volume: 0);
    var k = ((t - cues[i].at) / _fade).clamp(.0, 1.0);
    if (i + 1 < cues.length && cues[i + 1].song != null) {
      k *= ((cues[i + 1].at - t) / _fade).clamp(.0, 1.0);
    }
    return (cue: i, volume: _full * k);
  }

  /// Called with every picture; does something only when the song changes.
  void tick(double t) {
    final film = _film;
    if (film == null || !_songs || _gone) return;
    final (:cue, :volume) = mix(film.cues, t);
    if (cue != _cue) {
      _cue = cue;
      _volume = volume;
      final old = _player;
      _player = null;
      unawaited(old?.dispose().catchError((Object _) {}));
      final song = film.cues[cue].song;
      if (song != null) unawaited(_sing(song, t - film.cues[cue].at));
    } else if ((volume - _volume).abs() > .04 ||
        (volume != _volume && (volume == 0 || volume == _full))) {
      _volume = volume;
      unawaited(_player?.setVolume(_loud).catchError((Object _) {}));
    }
  }

  Future<void> _sing(String song, double into) async {
    final p = _player = AudioPlayer();
    try {
      await p.setReleaseMode(ReleaseMode.loop);
      await p.play(
        AssetSource('film/$song'),
        volume: _loud,
        ctx: WorldSounds._quietly,
      );
      if (_gone || !identical(p, _player)) return await p.dispose();
      if (_paused) return await p.pause();
      // Coming in halfway: the song is halfway too.
      if (into > 3) {
        final long = (await p.getDuration())?.inMilliseconds ?? 0;
        if (long > 0) {
          await p.seek(Duration(milliseconds: (into * 1000).round() % long));
        }
      }
      await p.setVolume(_loud);
    } catch (_) {}
  }

  /// Catches up when the music has drifted from the picture. Songs that go
  /// round have nothing to be late for.
  Future<void> follow(Duration at) async {
    final p = _player;
    if (p == null || _gone || _songs) return;
    try {
      final now = await p.getCurrentPosition();
      if (now == null || _gone) return;
      if ((now - at).inMilliseconds.abs() > 900) await p.seek(at);
    } catch (_) {}
  }

  void mute(bool on) {
    unawaited(_player?.setVolume(_loud).catchError((Object _) {}));
  }

  void pause(bool on) {
    _paused = on;
    final p = _player;
    if (p == null) return;
    unawaited((on ? p.pause() : p.resume()).catchError((Object _) {}));
  }

  void dispose() {
    _gone = true;
    if (_film != null) BackgroundMusic.instance.hush(false);
    unawaited(_player?.dispose().catchError((Object _) {}));
  }
}
