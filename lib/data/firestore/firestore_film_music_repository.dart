import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/auth_user.dart';
import '../../domain/repositories/film_music_repository.dart';

class FirestoreFilmMusicRepository implements FilmMusicRepository {
  FirestoreFilmMusicRepository([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const _patience = Duration(seconds: 60);

  DocumentReference<Map<String, dynamic>> _doc(String pairId, String film) =>
      _db.collection('spaces').doc(pairId).collection('music').doc(film);

  DocumentReference<Map<String, dynamic>> _part(
    String pairId,
    String film,
    int i,
  ) => _doc(pairId, film).collection('parts').doc('$i');

  static SentMusic? _read(Map<String, dynamic>? d) => d == null
      ? null
      : SentMusic(
          by: d['by'] as String? ?? '',
          parts: (d['parts'] as num?)?.toInt() ?? 0,
          bytes: (d['bytes'] as num?)?.toInt() ?? 0,
          sha: d['sha'] as String? ?? '',
          state:
              MusicState.values.asNameMap()[d['state']] ?? MusicState.sending,
        );

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    } on TimeoutException {
      throw const AppFailure(
        'The connection is too slow right now. Please try again.',
      );
    }
  }

  // Transactions, because a plain write made offline would be kept on the phone
  // and sent much later. These just fail.
  Future<void> _write(Future<void> Function(Transaction) run) =>
      _guard(() => _db.runTransaction(run, timeout: _patience));

  @override
  Stream<SentMusic?> watch(String pairId, String film) =>
      _doc(pairId, film).snapshots().map((s) => _read(s.data()));

  @override
  Future<void> begin(String pairId, String film, SentMusic music) async {
    final old = await _look(pairId, film);
    if (old != null) {
      if (old.by != music.by && old.state != MusicState.got) {
        throw AppFailure(
          old.state == MusicState.ready
              ? 'There is music waiting for you. Get it first.'
              : 'Their music is still on its way to you. If it stopped, they '
                    'have to send it again.',
        );
      }
      await _clear(pairId, film, old);
    }
    await _write((tx) async {
      tx.set(_doc(pairId, film), {
        'by': music.by,
        'parts': music.parts,
        'bytes': music.bytes,
        'sha': music.sha,
        'state': MusicState.sending.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> putPart(String pairId, String film, int part, Uint8List data) =>
      _write(
        (tx) async => tx.set(_part(pairId, film, part), {'data': Blob(data)}),
      );

  @override
  Future<void> ready(String pairId, String film) => _write(
    (tx) async => tx.update(_doc(pairId, film), {
      'state': MusicState.ready.name,
      'createdAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<Uint8List> part(String pairId, String film, int part) =>
      _guard(() async {
        final snap = await _part(
          pairId,
          film,
          part,
        ).get(const GetOptions(source: Source.server)).timeout(_patience);
        final data = snap.data()?['data'];
        if (data is! Blob) {
          throw const AppFailure('The music is not there any more.');
        }
        return data.bytes;
      });

  // The pieces go before the word that they arrived. Cut off half way, it is
  // simply done again: the file is on this phone already.
  @override
  Future<void> got(String pairId, String film) async {
    final music = await _look(pairId, film);
    if (music == null || music.state != MusicState.ready) return;
    if (!await _clear(pairId, film, music)) return;
    await _write((tx) async {
      final ref = _doc(pairId, film);
      if (_read((await tx.get(ref)).data())?.state != MusicState.ready) return;
      tx.update(ref, {'state': MusicState.got.name});
    });
  }

  @override
  Future<void> takeBack(
    String pairId,
    String film, {
    required String myUid,
  }) async {
    final music = await _look(pairId, film);
    if (music == null || music.by != myUid) return;
    if (!await _clear(pairId, film, music)) return;
    await _write((tx) async => tx.delete(_doc(pairId, film)));
  }

  Future<SentMusic?> _look(String pairId, String film) => _guard(
    () => _db.runTransaction(
      (tx) async => _read((await tx.get(_doc(pairId, film))).data()),
      timeout: _patience,
    ),
  );

  /// Removes the pieces of [was], a few at a time: the server refuses more than
  /// 10 MB in one go, and what is deleted counts. False when something else was
  /// sent meanwhile, whose pieces must stay.
  Future<bool> _clear(String pairId, String film, SentMusic was) async {
    for (final some in musicSweeps(was.parts)) {
      final same = await _guard(
        () => _db.runTransaction((tx) async {
          final now = _read((await tx.get(_doc(pairId, film))).data());
          if (now == null ||
              now.by != was.by ||
              now.sha != was.sha ||
              now.state != was.state) {
            return false;
          }
          for (final i in some) {
            tx.delete(_part(pairId, film, i));
          }
          return true;
        }, timeout: _patience),
      );
      if (!same) return false;
    }
    return true;
  }

  static String _message(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
      case 'network-request-failed':
      case 'deadline-exceeded':
        return 'No connection. Check your internet and try again.';
      case 'permission-denied':
        return 'HUSS is not allowed to send music yet.';
      case 'resource-exhausted':
        return 'HUSS has sent enough for today. Try again tomorrow.';
      default:
        debugPrint('HUSS music: unmapped error ${e.code}');
        return 'Something went wrong. Please try again.';
    }
  }
}
