// The cinema and its music: a film that stops at the right place when somebody
// is gone, music that comes back with the app, and actors who do what they say.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/audio/background_music.dart';
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/world_life.dart';
import 'package:huss/features/together/world/cinema.dart';
import 'package:huss/features/together/world/films.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/open_app.dart';

const _a = AvatarConfig(skin: 2, hairColor: 1, shirt: 2, accessory: 3, body: 2);
const _b = AvatarConfig(skin: 1, hair: 5, hairColor: 6, shirt: 10, body: 1);

/// The shot of film [id] in which [line] is said, and when.
(Film, FilmShot, double) _line(String id, String line) {
  final f = films.firstWhere((f) => f.id == id);
  for (final s in f.shots) {
    for (final l in s.lines) {
      if (l.text == line) return (f, s, l.at);
    }
  }
  throw StateError('nobody says "$line"');
}

/// The cinema with the other one in or out of sight, and what it asks for.
class _Hall {
  var ticket = const Ticket('star');
  var beside = true;
  final holds = <int>[];

  Future<void> show(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: CinemaView(
        film: films.firstWhere((f) => f.id == 'star'),
        ticket: ticket,
        me: (id: 'u1', look: _a),
        them: (id: 'u2', look: _b, name: 'Bobby'),
        a: _a,
        b: _b,
        nameA: 'Ann',
        nameB: 'Bobby',
        company: null,
        beside: () => beside,
        onReady: (_) async {},
        onGo: () {},
        onHold: holds.add,
        onSkip: (_) {},
        onEnd: () {},
        onLeave: () {},
      ),
    ),
  );

  /// A ticket for a film that runs and is at [ms] now.
  void runs(int ms) => ticket = Ticket('star', start: SharedClock.ms - ms);
}

void main() {
  group('the other one is out of sight', () {
    setUp(fakePhone);
    setUpAll(loadFonts);
    tearDown(() => SharedClock.skew = Duration.zero);

    testWidgets('another chapter is chosen: it does not jump back', (
      tester,
    ) async {
      final hall = _Hall()..runs(300000);
      await hall.show(tester);
      await pass(tester, 1);
      hall.beside = false;
      await pass(tester, 4);
      hall.runs(60000);
      await hall.show(tester);
      await pass(tester, 6);
      expect(hall.holds, isEmpty, reason: 'eight seconds from the jump on');
      await pass(tester, 4);
      expect(hall.holds, isNotEmpty);
      expect(hall.holds.first, inInclusiveRange(59000, 62000));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('it goes on before they are seen again: it does not stop', (
      tester,
    ) async {
      final hall = _Hall()
        ..ticket = const Ticket('star', start: 1, held: 90000);
      hall.beside = false;
      await hall.show(tester);
      await pass(tester, 30);
      // Their phone began it, and only then says where they are.
      hall.runs(90000);
      await hall.show(tester);
      await pass(tester, 1);
      expect(hall.holds, isEmpty);
      hall.beside = true;
      await pass(tester, 12);
      expect(hall.holds, isEmpty);
      // Gone for good: that still stops it.
      hall.beside = false;
      await pass(tester, 9);
      expect(hall.holds, hasLength(1));
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('the films', () {
    test('whoever says something moves the lips', () {
      final still = <String>[];
      for (final (id, who, text) in const [
        ('sea', _a, 'Strange. How does my friend know that?'),
        ('bolt', _a, 'He is almost done. Give me the heart.'),
        ('bolt', _a, 'Hearts made of metal do not beat.'),
        ('bolt', _b, 'Me? Why me?'),
        ('bolt', _b, 'Thank you for my heart.'),
      ]) {
        final (f, s, at) = _line(id, text);
        var most = 0.0;
        for (var t = at + .1; t < at + 2; t += .05) {
          final p = shownIn(f, s, t, _a, _b).actors.firstWhere(
            (p) => p.config.skin == who.skin && p.config.hair == who.hair,
          );
          most = math.max(most, p.mouth);
        }
        if (most < .2) still.add(text);
      }
      expect(still, isEmpty);
    });

    test('"Lean left!" and the bathtub goes to the left', () {
      final (f, s, at) = _line('star', 'Lean left! NOW!');
      double z(double t) {
        final all = shownIn(f, s, t, _a, _b).actors;
        // They look to the right of the picture, so their left is behind.
        expect(math.sin(all.first.facing), closeTo(1, .01));
        return all.first.pos.z;
      }

      expect(z(at + 1.3), lessThan(z(at - 1) - .8));
    });
  });

  test('the app comes back while the music gives way: it plays', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const codec = StandardMethodCodec();
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final music = BackgroundMusic.instance;
    final was = music.disabledForTests;
    music.disabledForTests = false;
    addTearDown(() {
      music.didChangeAppLifecycleState(AppLifecycleState.paused);
      music.disabledForTests = was;
    });
    final calls = <String>[];
    var at = 0;
    m.allMessagesHandler = (channel, handler, message) async {
      if (channel == 'plugins.flutter.io/path_provider') {
        return codec.encodeSuccessEnvelope(Directory.systemTemp.path);
      }
      if (!channel.startsWith('xyz.luan/audioplayers')) {
        return handler?.call(message);
      }
      final c = codec.decodeMethodCall(message);
      if (channel.contains('events')) return codec.encodeSuccessEnvelope(null);
      Object? answer;
      switch (c.method) {
        case 'setSourceUrl':
          final id = (c.arguments as Map)['playerId'];
          Timer.run(
            () => m.handlePlatformMessage(
              'xyz.luan/audioplayers/events/$id',
              codec.encodeSuccessEnvelope({
                'event': 'audio.onPrepared',
                'value': true,
              }),
              (_) {},
            ),
          );
        case 'getCurrentPosition':
          answer = at += 300;
        case 'getDuration':
          answer = 60000;
        case 'resume':
          calls.add('resume');
          // Left at the very moment it starts...
          if (calls.length == 1) {
            music.didChangeAppLifecycleState(AppLifecycleState.paused);
          }
        case 'pause':
          calls.add('pause');
          // ...and back while it is being told to be quiet.
          if (calls.where((c) => c == 'pause').length == 2) {
            music.didChangeAppLifecycleState(AppLifecycleState.resumed);
          }
      }
      return codec.encodeSuccessEnvelope(answer);
    };
    addTearDown(() => m.allMessagesHandler = null);
    await music.start();
    await Future<void>.delayed(const Duration(seconds: 1));
    expect(calls, ['resume', 'pause', 'pause', 'resume']);
  }, timeout: const Timeout(Duration(seconds: 30)));
}
