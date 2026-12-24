import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/keep_awake.dart';
import '../../../domain/models/auth_user.dart';
import '../../../domain/repositories/film_music_repository.dart';
import 'film_music.dart';
import 'films.dart';

/// Overridden in `main()` with the real thing.
final filmMusicRepositoryProvider = Provider<FilmMusicRepository>(
  (ref) => const NoFilmMusic(),
);

/// Music for a film on its way between the two of a pair.
final sentMusicProvider = StreamProvider.autoDispose
    .family<SentMusic?, ({String pair, String film})>(
      (ref, k) => ref.watch(filmMusicRepositoryProvider).watch(k.pair, k.film),
    );

enum MusicMove { none, sending, getting }

typedef MusicProgress = ({
  MusicMove move,
  int done,
  int total,
  String? problem,
});

/// Goes on while the world is closed, as long as the app is open.
final musicTransferProvider = NotifierProvider<MusicTransfer, MusicProgress>(
  MusicTransfer.new,
);

class MusicTransfer extends Notifier<MusicProgress> {
  static const _atOnce = 3;

  @override
  MusicProgress build() =>
      (move: MusicMove.none, done: 0, total: 0, problem: null);

  void _show(MusicMove move, int done, int total) =>
      state = (move: move, done: done, total: total, problem: null);

  /// Runs one transfer at a time and turns what goes wrong into words.
  Future<bool> _run(MusicMove move, Future<void> Function() work) async {
    if (state.move != MusicMove.none) return false;
    _show(move, 0, 0);
    KeepAwake.set(this, true);
    String? problem;
    try {
      await work();
    } on AppFailure catch (e) {
      problem = e.message;
    } catch (_) {
      problem = 'Something went wrong. Please try again.';
    }
    KeepAwake.set(this, false);
    state = (move: MusicMove.none, done: 0, total: 0, problem: problem);
    return problem == null;
  }

  /// A piece may fail a few times before the whole thing does.
  Future<T> _again<T>(Future<T> Function() run) async {
    for (var tries = 1; ; tries++) {
      try {
        return await run();
      } on AppFailure {
        if (tries == 4) rethrow;
        await Future<void>.delayed(Duration(seconds: tries));
      }
    }
  }

  static Future<String> _sha(File f) async =>
      (await sha256.bind(f.openRead()).first).toString();

  Future<bool> send(String pair, Film film, {required String myUid}) => _run(
    MusicMove.sending,
    () async {
      final repo = ref.read(filmMusicRepositoryProvider);
      final path = await OwnMusic.path(film);
      if (path == null) throw const AppFailure('Pick the music first.');
      final file = File(path);
      final bytes = await file.length();
      final parts = (bytes / musicPiece).ceil();
      if (parts == 0 || parts > musicPieces) {
        throw const AppFailure('That file is too big to send (54 MB at most).');
      }
      final music = SentMusic(
        by: myUid,
        parts: parts,
        bytes: bytes,
        sha: await _sha(file),
        state: MusicState.sending,
      );
      try {
        await _again(() => repo.begin(pair, film.id, music));
        var next = 0, done = 0;
        _show(MusicMove.sending, 0, parts);
        Future<void> carry() async {
          final from = await file.open();
          try {
            while (next < parts) {
              final i = next++;
              await from.setPosition(i * musicPiece);
              final data = await from.read(musicPiece);
              await _again(() => repo.putPart(pair, film.id, i, data));
              _show(MusicMove.sending, ++done, parts);
            }
          } catch (_) {
            next = parts; // The others need not go on.
            rethrow;
          } finally {
            await from.close();
          }
        }

        await Future.wait([for (var i = 0; i < _atOnce; i++) carry()]);
        await _again(() => repo.ready(pair, film.id));
      } catch (_) {
        // Half a song is of no use to anyone.
        try {
          await repo.takeBack(pair, film.id, myUid: myUid);
        } catch (_) {}
        rethrow;
      }
    },
  );

  Future<bool> get(String pair, Film film, SentMusic music) =>
      _run(MusicMove.getting, () async {
        final repo = ref.read(filmMusicRepositoryProvider);
        final place = await OwnMusic.place(film);
        if (place == null) {
          throw const AppFailure('This phone cannot keep music for a film.');
        }
        final file = File(place), coming = File('$place.in');
        final have = await file.exists() && await _sha(file) == music.sha;
        if (!have) {
          final to = await coming.open(mode: FileMode.write);
          try {
            for (var i = 0; i < music.parts; i += _atOnce) {
              _show(MusicMove.getting, i, music.parts);
              final some = await Future.wait<Uint8List>([
                for (var j = i; j < i + _atOnce && j < music.parts; j++)
                  _again(() => repo.part(pair, film.id, j)),
              ]);
              for (final data in some) {
                await to.writeFrom(data);
              }
            }
          } catch (_) {
            await to.close();
            await coming.delete();
            rethrow;
          }
          await to.close();
          if (await _sha(coming) != music.sha) {
            await coming.delete();
            throw const AppFailure(
              'The music did not arrive in one piece. Please try again.',
            );
          }
          await coming.rename(place);
        }
        await _again(() => repo.got(pair, film.id));
      });

  Future<void> takeBack(String pair, Film film, {required String myUid}) async {
    if (state.move != MusicMove.none) return;
    String? problem;
    try {
      await ref
          .read(filmMusicRepositoryProvider)
          .takeBack(pair, film.id, myUid: myUid);
    } on AppFailure catch (e) {
      problem = e.message;
    }
    state = (move: MusicMove.none, done: 0, total: 0, problem: problem);
  }
}
