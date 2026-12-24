import 'dart:async';
import 'dart:typed_data';

import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/repositories/film_music_repository.dart';

/// The space of two people, as far as music is concerned.
class FakeFilmMusic implements FilmMusicRepository {
  SentMusic? note;
  final parts = <int, Uint8List>{};
  final _changes = StreamController<void>.broadcast();

  /// How many of the next pieces do not make it.
  int failing = 0;
  bool spoil = false;

  void _set(SentMusic? n) {
    note = n;
    _changes.add(null);
  }

  SentMusic _as(MusicState s) => SentMusic(
    by: note!.by,
    parts: note!.parts,
    bytes: note!.bytes,
    sha: note!.sha,
    state: s,
  );

  @override
  Stream<SentMusic?> watch(String pairId, String film) async* {
    yield note;
    yield* _changes.stream.map((_) => note);
  }

  @override
  Future<void> begin(String pairId, String film, SentMusic music) async {
    parts.clear();
    _set(music);
  }

  @override
  Future<void> putPart(
    String pairId,
    String film,
    int part,
    Uint8List data,
  ) async {
    if (failing > 0) {
      failing--;
      throw const AppFailure('No connection.');
    }
    if (data.length > musicPiece) throw const AppFailure('Too big.');
    parts[part] = data;
  }

  @override
  Future<void> ready(String pairId, String film) async =>
      _set(_as(MusicState.ready));

  @override
  Future<Uint8List> part(String pairId, String film, int part) async =>
      spoil ? Uint8List(3) : parts[part]!;

  @override
  Future<void> got(String pairId, String film) async {
    parts.clear();
    _set(_as(MusicState.got));
  }

  @override
  Future<void> takeBack(
    String pairId,
    String film, {
    required String myUid,
  }) async {
    if (note?.by != myUid) return;
    parts.clear();
    _set(null);
  }
}
