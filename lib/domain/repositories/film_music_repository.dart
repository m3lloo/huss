import 'dart:typed_data';

/// The films that can be watched with music of one's own.
const musicFilms = ['moon'];

/// Music travels in pieces: a document holds at most 1 MiB. The rules know
/// these numbers too.
const musicPiece = 900000, musicPieces = 60;

/// Which pieces to delete together, so no request comes near the server's limit
/// of 10 MiB.
List<List<int>> musicSweeps(int parts) {
  const atOnce = 6;
  final n = parts.clamp(0, musicPieces);
  return [
    for (var i = 0; i < n; i += atOnce)
      [for (var j = i; j < i + atOnce && j < n; j++) j],
  ];
}

enum MusicState { sending, ready, got }

/// Music for a film that one of the two sent to the other.
class SentMusic {
  const SentMusic({
    required this.by,
    required this.parts,
    required this.bytes,
    required this.sha,
    required this.state,
  });

  final String by, sha;
  final int parts, bytes;
  final MusicState state;

  int get megabytes => (bytes / 1000000).ceil();
}

/// Carries a sound file from one phone to the other through the space of the
/// two of them. The pieces are gone as soon as it has arrived.
/// Implementations throw [AppFailure].
abstract class FilmMusicRepository {
  Stream<SentMusic?> watch(String pairId, String film);

  /// Announces [music] and clears what an earlier one left behind.
  Future<void> begin(String pairId, String film, SentMusic music);

  Future<void> putPart(String pairId, String film, int part, Uint8List data);

  /// All pieces are up.
  Future<void> ready(String pairId, String film);

  Future<Uint8List> part(String pairId, String film, int part);

  /// It arrived: removes the pieces and tells the one who sent it.
  Future<void> got(String pairId, String film);

  /// Removes what [myUid] sent, if it is still there.
  Future<void> takeBack(String pairId, String film, {required String myUid});
}

/// Where nothing can be sent.
class NoFilmMusic implements FilmMusicRepository {
  const NoFilmMusic();

  @override
  Stream<SentMusic?> watch(String pairId, String film) => Stream.value(null);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Never>.error(UnsupportedError('No connection to send music'));
}
