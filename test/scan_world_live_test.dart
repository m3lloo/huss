// What the scan of the living side of our little world found: food, seats,
// messages that come late or close after each other, and who says what.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/app/firebase_bootstrap.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/settings/app_settings.dart';
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/domain/world_life.dart';
import 'package:huss/features/together/room/room_choreo.dart';
import 'package:huss/features/together/together_providers.dart';
import 'package:huss/features/together/world/eating.dart';
import 'package:huss/features/together/world/music_transfer.dart';
import 'package:huss/features/together/world/snaps.dart';
import 'package:huss/features/together/world/uses.dart';
import 'package:huss/features/together/world/world_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/fakes.dart';
import 'fakes/open_app.dart';

const _wide = Size(851, 393);

Future<(Huss, WorldScreenState)> _both(
  WidgetTester tester,
  String level, {
  Offset? at,
  Map<String, int> pantry = const {},
}) async {
  final h = await openApp(
    tester,
    '/together/u2/home',
    _wide,
    online: true,
    before: (h) async {
      h.space.space = const Space(coins: 200);
      if (pantry.isNotEmpty) {
        await h.space.setLive('', 'life', WorldLife(pantry: pantry).encode());
      }
      await h.bobbyIn(level, at: at ?? Offset.zero);
    },
  );
  final s = screenOf(tester);
  if (level != 'home') await s.travelTo(tester, level);
  if (at == null) {
    await h.bobbyIn(level, at: s.scene.level.start + const Offset(1.4, 0));
  }
  await wait(tester, 1);
  return (h, s);
}

Future<void> _open(WidgetTester tester, WorldScreenState s, String id) async {
  final u = s.scene.uses.firstWhere((u) => u.$1.id == id);
  s.useForTest(u.$1, u.$2);
  await wait(tester, 1);
}

/// Skips whatever is said, until [then] is on the screen.
Future<void> _until(
  WidgetTester tester,
  WorldScreenState s,
  Finder then,
) async {
  for (var i = 0; i < 40 && then.evaluate().isEmpty; i++) {
    s.story.finish();
    await wait(tester, .5);
  }
  expect(then, findsWidgets);
}

Future<void> _order(
  WidgetTester tester,
  WorldScreenState s,
  String dish,
) async {
  await _open(tester, s, 'sushibar');
  await tester.enterMenu(dish);
  await wait(tester, .3);
}

extension on WidgetTester {
  Future<void> enterMenu(String dish) async {
    final line = find.bySemanticsLabel(RegExp('^Order $dish'));
    await scrollUntilVisible(
      line,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(line);
  }
}

String _tableAt(WorldScreenState s, String id) =>
    s.scene.areas.expand((a) => a.all).firstWhere((t) => t.id == id).key;

void main() {
  setUp(fakePhone);
  setUpAll(loadFonts);

  group('food is never lost', () {
    testWidgets('a gift comes in while I order two', (tester) async {
      final (h, s) = await _both(tester, 'fair');
      await _open(tester, s, 'icecart');
      await h.bobbyDoes({
        'k': 'give',
        'd': 'lemonade',
        'h': 0,
        'mx': s.me.pos.dx + 1.2,
        'mz': s.me.pos.dy,
        'l': 'fair',
      });
      await wait(tester, .2);
      expect(s.me.hands.empty, isTrue, reason: 'still on its way');
      await tester.tap(find.bySemanticsLabel(RegExp('^Order Double scoop x2')));
      await wait(tester, 3);
      expect(s.me.hands.code, 'icecream,icecream');
      s.me.hands.drop(0);
      await wait(tester, .5);
      expect(s.me.hands.code, 'lemonade,icecream');
    });

    testWidgets('I order again before I ate the first one', (tester) async {
      final (_, s) = await _both(tester, 'hiromitsu', at: const Offset(0, 4));
      await _order(tester, s, 'Sushi for two');
      await _until(tester, s, find.text('Eat together'));
      await tester.tap(find.text('Get up'));
      await wait(tester, .5);
      await _order(tester, s, 'Salmon nigiri');
      expect(s.dinnerForTest, 'nsalmon');
      expect(s.me.hands.code, 'sushi,');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('they treat me after I got up from mine', (tester) async {
      final (h, s) = await _both(tester, 'hiromitsu', at: const Offset(0, 4));
      await _order(tester, s, 'Sushi for two');
      await _until(tester, s, find.text('Eat together'));
      await tester.tap(find.text('Get up'));
      await wait(tester, .5);
      await h.bobbyDoes({
        'k': 'meal',
        'd': 'dango',
        'l': 'hiromitsu',
        't': _tableAt(s, 'chabudai'),
      });
      await wait(tester, .5);
      expect(s.dinnerForTest, 'dango');
      expect(s.me.hands.code, 'sushi,');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('I cook again, and then go out', (tester) async {
      final (h, s) = await _both(
        tester,
        'home',
        at: const Offset(6.4, -5),
        pantry: {'egg': 2, 'milk': 2, 'rice': 1, 'fish': 1},
      );
      await _open(tester, s, 'stove');
      await tester.tap(find.bySemanticsLabel(RegExp('^Cook Heart omelette')));
      await _until(tester, s, find.text('Eat together'));
      await tester.tap(find.text('Get up'));
      await wait(tester, .5);
      await _open(tester, s, 'stove');
      await tester.tap(find.bySemanticsLabel(RegExp('^Cook Onigiri')));
      await wait(tester, .3);
      expect(s.me.hands.code, 'omelette,');
      await _until(tester, s, find.text('Eat together'));
      await tester.tap(find.text('Get up'));
      await h.bobbyIn('home', at: const Offset(6.4, -5));
      await wait(tester, .5);
      await s.travelTo(tester, 'town');
      expect(s.me.hands.code, 'omelette,onigiri');
    });

    testWidgets('they ate it without me: then it is gone', (tester) async {
      final (h, s) = await _both(tester, 'hiromitsu', at: const Offset(0, 4));
      await _order(tester, s, 'Sushi for two');
      await _until(tester, s, find.text('Eat together'));
      await tester.tap(find.text('Get up'));
      await wait(tester, .5);
      await h.bobbyDoes({
        'k': 'eat',
        'l': 'hiromitsu',
        't': jsonDecode(h.space.live['room']!.data)['t'],
      });
      await wait(tester, 1);
      await s.travelTo(tester, 'town');
      expect(s.me.hands.empty, isTrue);
    });

    testWidgets('two messages at once: only the last is heard', (tester) async {
      final (h, s) = await _both(tester, 'fair');
      // My hug goes out before my phone has heard of the gift.
      unawaited(h.bobbyDoes({'k': 'give', 'd': 'churro', 'h': 0, 'l': 'fair'}));
      s.perform(Interaction.hug);
      await wait(tester, .3);
      expect(jsonDecode(h.space.live['room']!.data)['k'], 'hug');
      expect(s.me.hands.code, 'churro,');
      // And one that a later message of theirs brings along, once.
      final n = SharedClock.ms + 5;
      for (final k in ['wish', 'game']) {
        await h.bobbyDoes({
          'k': k,
          'l': 'fair',
          'gifts': [
            ['u2', n, 'pretzel'],
          ],
        });
        await wait(tester, .3);
        expect(s.me.hands.code, 'churro,pretzel');
      }
      s.me.hands.clear();
      await wait(tester, 1);
      expect(s.me.hands.empty, isTrue);
    });

    testWidgets('gifts from before I came in are not given again', (
      tester,
    ) async {
      final h = await openApp(
        tester,
        '/together/u2/home',
        _wide,
        online: true,
        before: (h) async {
          await h.bobbyDoes({
            'k': 'wish',
            'n': 9,
            'l': 'home',
            'gifts': [
              ['u2', 5, 'pretzel'],
            ],
          });
          await h.bobbyIn('home', at: const Offset(6.4, -5));
        },
      );
      final s = screenOf(tester);
      await h.bobbyDoes({
        'k': 'wish',
        'l': 'home',
        'gifts': [
          ['u2', 5, 'pretzel'],
        ],
      });
      await wait(tester, 1);
      expect(s.me.hands.empty, isTrue);
    });

    testWidgets('on a slow connection it is not given twice', (tester) async {
      final (h, s) = await _slowly(tester);
      s.me.hands.take('churro');
      await wait(tester, .5);
      final slow = h.space.hold = Completer<void>();
      await tester.tap(find.text('Give one to Bobby'));
      await wait(tester, 7);
      expect(s.me.hands.code, 'churro,', reason: 'back in my hand');
      await tester.tap(find.text('Give one to Bobby'));
      await wait(tester, 7);
      slow.complete();
      await wait(tester, 2);
      expect(h.space.gave, 1);
      expect(s.me.hands.empty, isTrue);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('at the table', () {
    testWidgets('the empty plate goes when they get up last', (tester) async {
      final (h, s) = await _both(tester, 'hiromitsu', at: const Offset(0, 4));
      await _order(tester, s, 'Sushi for two');
      await _until(tester, s, find.text('Eat together'));
      final seat = s.you.busy!.code;
      await h.bobbyIn('hiromitsu', at: s.you.pos, doing: seat);
      await tester.tap(find.text('Eat together'));
      await wait(tester, Eating.secondsOf('sushi') + 1);
      s.story.finish();
      await wait(tester, .5);
      await tester.tap(find.text('Get up'));
      await wait(tester, .5);
      expect(s.dinnerForTest, 'sushi', reason: 'they still sit there');
      await h.bobbyIn('hiromitsu', at: const Offset(0, 4));
      await wait(tester, .5);
      expect(s.dinnerForTest, isNull);
    });

    testWidgets('the camera lets go of the chef when I am called away', (
      tester,
    ) async {
      final (h, s) = await _both(tester, 'hiromitsu', at: const Offset(0, 4));
      await _order(tester, s, 'Sushi for two');
      await wait(tester, 1);
      await h.bobbyDoes({'k': 'hug', 'l': 'hiromitsu'});
      await wait(tester, Interaction.hug.seconds + 3);
      s.story.finish();
      final to = s.scene.walk.nearest(const Offset(3, 5));
      s.standForTest(to);
      await wait(tester, 3);
      final at = s.camera.target;
      expect((Offset(at.x, at.z) - to).distance, lessThan(2));
    });

    testWidgets('who did not cook does not say so', (tester) async {
      final (h, s) = await _both(tester, 'home', at: const Offset(6.4, -5));
      await h.bobbyDoes({
        'k': 'meal',
        'd': 'omelette',
        'l': 'home',
        't': _tableAt(s, 'longtable'),
      });
      await wait(tester, .3);
      expect(s.story.playing, isTrue);
      final said = <String>[];
      while (s.story.playing) {
        said.add('${s.story.beat!.who}: ${s.story.text}');
        s.story
          ..tap()
          ..tap();
        await wait(tester, .1);
      }
      expect(said.length, greaterThan(1));
      expect(said, isNot(contains(startsWith('me: I made this'))));
      expect(said, isNot(contains(contains('You put'))));
    });

    test('tea and cocoa are drunk, not eaten with sticks', () {
      for (final d in ['greentea', 'ramune', 'homecocoa', 'smoothies']) {
        expect(Eating.isDrink(d), isTrue, reason: d);
      }
      for (final d in ['miso', 'ramen', 'dango', 'omelette']) {
        expect(Eating.isDrink(d), isFalse, reason: d);
      }
    });
  });

  testWidgets('they sat down while my phone was still at the hug', (
    tester,
  ) async {
    final (h, s) = await _both(tester, 'fair');
    final bench = s.scene.uses.firstWhere((u) => u.$1.id == 'parkbench').$1;
    await h.bobbyDoes({'k': 'hug', 'l': 'fair'});
    await wait(tester, 1);
    expect(s.actFor, greaterThan(0));
    await h.bobbyIn(
      'fair',
      at: Offset(bench.pos.x, bench.pos.z),
      doing: '${bench.key}|0',
      later: 20000,
    );
    await wait(tester, Interaction.hug.seconds + 1);
    expect(s.actFor, -1);
    expect(s.you.busy?.on.key, bench.key);
  });

  testWidgets('they got on a ride while I walked over for a hug', (
    tester,
  ) async {
    final (h, s) = await _both(tester, 'fair');
    s.standForTest(s.you.pos + const Offset(9, 0));
    await wait(tester, .3);
    s.perform(Interaction.hug);
    await wait(tester, .3);
    expect(s.actFor, -1, reason: 'on my way');
    final wheel = s.scene.uses.firstWhere((u) => u.$1.id == 'wheelbase').$1;
    await h.bobbyIn('fair', at: s.you.pos, doing: '${wheel.key}|0');
    await wait(tester, 6);
    expect(s.actFor, -1);
    expect(s.you.busy?.use.doing, Doing.ride);
  });

  test('a note that came in while I read another one stays', () {
    var w = Life.leaveNote(const WorldLife(), 'd', 'a', 'tucked', 1).life;
    w = Life.leaveNote(w, 'd', 'a', 'kissed', 2).life;
    final left = Life.readNotes(w, 'd', 'b', told: {1}).life.notes;
    expect([for (final n in left) n.kind], ['kissed']);
    expect(Life.readNotes(w, 'd', 'b', told: {1, 2}).life.notes, isEmpty);
  });
}

/// Everything I tell takes until [hold] is done.
class _SlowSpace extends FakeSpaceRepository {
  Completer<void>? hold;
  int gave = 0;

  @override
  Future<void> editLive(
    String pairId,
    String game,
    String Function(String? current) change,
  ) async {
    await hold?.future;
    await super.editLive(pairId, game, change);
    if (live[game]!.data.contains('"k":"give"')) gave++;
  }
}

class _SlowHuss extends Huss {
  @override
  // ignore: overridden_fields
  final _SlowSpace space = _SlowSpace();
}

/// The world by itself, with Bobby next to me and a [_SlowSpace].
Future<(_SlowHuss, WorldScreenState)> _slowly(WidgetTester tester) async {
  tester.view
    ..physicalSize = _wide
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final h = _SlowHuss();
  h.settings.seenScenes = {'welcome'};
  final auth = FakeAuthRepository(
    signedIn: const AuthUser(uid: 'u1', email: 'm@x.co', emailVerified: true),
  );
  await h.conns.sendRequest(myUid: 'u2', target: mello);
  await h.conns.accept(myUid: 'u1', connectionId: 'u1_u2');
  await h.bobbyIn('home', at: const Offset(6.4, -5));
  final session = SessionController(auth: auth, profiles: h.profiles);
  addTearDown(session.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        firebaseStatusProvider.overrideWithValue(FirebaseStatus.ready),
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(h.profiles),
        connectionRepositoryProvider.overrideWithValue(h.conns),
        presenceRepositoryProvider.overrideWithValue(Online()),
        spaceRepositoryProvider.overrideWithValue(h.space),
        filmMusicRepositoryProvider.overrideWithValue(h.music),
        snapStoreProvider.overrideWithValue(h.snaps),
        sessionProvider.overrideWithValue(session),
        appSettingsProvider.overrideWithValue(h.settings),
      ],
      child: Consumer(
        builder: (context, ref, _) => ref.watch(sessionProvider).user == null
            ? const SizedBox()
            : const MaterialApp(home: WorldScreen(uid: 'u2')),
      ),
    ),
  );
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
  tester.takeException();
  final s = screenOf(tester);
  s.story.finish();
  await wait(tester, 4);
  s.standForTest(s.you.pos + const Offset(1.2, 0));
  await wait(tester, 1);
  return (h, s);
}
