import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/world_life.dart';
import 'package:huss/domain/repositories/film_music_repository.dart';
import 'package:huss/features/together/world/music_transfer.dart';
import 'package:huss/features/together/world/panels.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/fake_film_music.dart';

void main() {
  testWidgets('a film can play with music from this phone', (tester) async {
    String? kept;
    var next = 'wrongLength';
    Object? asked;
    const channel = MethodChannel('huss/film');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      switch (call.method) {
        case 'path':
          return kept;
        case 'pick':
          asked = call.arguments;
          if (next == 'saved') kept = '/film_moon';
          return next;
        case 'remove':
          kept = null;
      }
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    final space = FakeFilmMusic();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [filmMusicRepositoryProvider.overrideWithValue(space)],
        child: MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.centerRight,
              child: TicketPanel(
                life: const WorldLife(),
                coins: 100,
                busy: false,
                leads: (const AvatarConfig(), const AvatarConfig()),
                pair: (id: 'p', me: 'u1', theirName: 'Bobby'),
                onBuy: (_) {},
                onClose: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    // Only the film that is made of songs has the button.
    expect(find.text('Use my own music'), findsOneWidget);
    await tester.tap(find.text('Use my own music'));
    await tester.pump();
    await tester.pump();
    expect((asked! as Map)['id'], 'moon');
    expect(find.textContaining('not as long as the movie'), findsOneWidget);

    next = 'saved';
    await tester.tap(find.text('Use my own music'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('not as long'), findsNothing);

    // What it says while music is on its way, from both sides.
    expect(find.text('Send it to Bobby'), findsOneWidget);
    SentMusic sent(String by, MusicState state) =>
        SentMusic(by: by, parts: 46, bytes: 40551241, sha: '', state: state);
    Future<void> see(SentMusic music) async {
      await space.begin('p', 'moon', music);
      await tester.pump();
      await tester.pump();
    }

    await see(sent('u1', MusicState.ready));
    expect(find.textContaining('until Bobby gets it'), findsOneWidget);
    expect(find.text('Send it to Bobby'), findsNothing);
    await tester.tap(find.text('Take it back'));
    await tester.pump();
    await tester.pump();
    expect(space.note, isNull);
    await see(sent('u1', MusicState.got));
    expect(find.text('Bobby has your music.'), findsOneWidget);
    await see(sent('u2', MusicState.ready));
    expect(find.text('Get it (41 MB)'), findsOneWidget);
    expect(find.text('Bobby sent you music for this movie.'), findsOneWidget);

    await tester.tap(find.text('Remove my own music'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Use my own music'), findsOneWidget);
    expect(kept, isNull);
  });
}
