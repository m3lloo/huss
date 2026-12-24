import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/platform/keep_awake.dart';
import 'package:huss/domain/repositories/film_music_repository.dart';
import 'package:huss/features/together/world/films.dart';
import 'package:huss/features/together/world/music_transfer.dart';

import 'fakes/fake_film_music.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late FakeFilmMusic space;
  late ProviderContainer app;
  // Whose phone it is right now.
  var phone = 'a';
  final film = filmById('moon');
  File on(String who) => File('${dir.path}/$who');
  MusicTransfer transfer() => app.read(musicTransferProvider.notifier);

  setUp(() {
    dir = Directory.systemTemp.createTempSync('huss_music');
    space = FakeFilmMusic();
    phone = 'a';
    app = ProviderContainer(
      overrides: [filmMusicRepositoryProvider.overrideWithValue(space)],
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('huss/film'), (c) async {
          final f = on(phone);
          return c.method == 'place' || f.existsSync() ? f.path : null;
        });
  });
  tearDown(() {
    app.dispose();
    dir.deleteSync(recursive: true);
  });

  test('music arrives exactly as it was, and nothing stays behind', () async {
    // As big as a real one, and not a whole number of pieces.
    final r = Random(4);
    final song = Uint8List.fromList(
      List.generate(40551241, (_) => r.nextInt(256)),
    );
    on('a').writeAsBytesSync(song);
    space.failing = 2;
    expect(await transfer().send('p', film, myUid: 'u1'), isTrue);
    expect(space.note!.state, MusicState.ready);
    expect(space.parts, hasLength(46));

    phone = 'b';
    on('b').writeAsStringSync('older music');
    expect(await transfer().get('p', film, space.note!), isTrue);
    expect(listEquals(on('b').readAsBytesSync(), song), isTrue);
    expect(space.parts, isEmpty);
    expect(space.note!.state, MusicState.got);
    expect(dir.listSync(), hasLength(2));
  });

  test('music that arrives broken does not replace what is there', () async {
    on('a').writeAsBytesSync(Uint8List(1000000));
    await transfer().send('p', film, myUid: 'u1');
    phone = 'b';
    on('b').writeAsStringSync('older music');
    space.spoil = true;
    expect(await transfer().get('p', film, space.note!), isFalse);
    expect(app.read(musicTransferProvider).problem, contains('one piece'));
    expect(on('b').readAsStringSync(), 'older music');
    expect(space.note!.state, MusicState.ready);
    expect(dir.listSync(), hasLength(2));
  });

  test('what cannot be sent leaves nothing behind', () async {
    expect(await transfer().send('p', film, myUid: 'u1'), isFalse);
    expect(app.read(musicTransferProvider).problem, 'Pick the music first.');
    on('a').writeAsBytesSync(Uint8List(musicPiece * musicPieces + 1));
    expect(await transfer().send('p', film, myUid: 'u1'), isFalse);
    expect(app.read(musicTransferProvider).problem, contains('too big'));
    on('a').writeAsBytesSync(Uint8List(2000000));
    space.failing = 99;
    expect(await transfer().send('p', film, myUid: 'u1'), isFalse);
    expect(space.note, isNull);
    expect(app.read(musicTransferProvider).move, MusicMove.none);
  });

  test('pieces are deleted in goes the server accepts', () {
    for (final n in [1, 6, 7, 46, musicPieces]) {
      final goes = musicSweeps(n);
      expect(goes.expand((g) => g), List.generate(n, (i) => i));
      for (final g in goes) {
        expect(g.length * musicPiece, lessThan(8 << 20));
      }
    }
    expect(musicSweeps(9999).expand((g) => g), hasLength(musicPieces));
  });

  test('the screen stays on until nobody needs it', () async {
    final told = <Object?>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('huss/screen'), (
          c,
        ) async {
          told.add(c.arguments);
          return null;
        });
    KeepAwake.set('film', true);
    KeepAwake.set('music', true);
    KeepAwake.set('music', false);
    expect(told, [true]);
    KeepAwake.set('film', false);
    expect(told, [true, false]);
  });

  test('the films that can take music are the ones made of songs', () {
    expect(musicFilms, [
      for (final f in films)
        if (f.cues.isNotEmpty) f.id,
    ]);
  });
}
