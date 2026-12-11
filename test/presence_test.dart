import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/widgets/presence.dart';
import 'package:huss/domain/repositories/presence_repository.dart';
import 'package:huss/domain/models/presence.dart';

void main() {
  final now = DateTime(2026, 1, 1, 12);
  Presence p(Duration ago, {bool online = true, bool hidden = false}) =>
      Presence(online: online, lastSeen: now.subtract(ago), hidden: hidden);

  test('a fresh report means online', () {
    expect(p(const Duration(seconds: 30)).isOnline(now), isTrue);
    expect(p(const Duration(seconds: 30)).label(now), 'Online');
  });

  test('a stale report means offline, even if it said online', () {
    expect(p(const Duration(minutes: 5)).isOnline(now), isFalse);
    expect(p(const Duration(minutes: 5)).label(now), 'Offline for 5m');
  });

  test('closing the app reads as offline straight away', () {
    final q = p(const Duration(seconds: 5), online: false);
    expect(q.isOnline(now), isFalse);
    expect(q.label(now), 'Offline for under a minute');
  });

  test('offline time uses minutes, hours and days', () {
    expect(
      p(const Duration(hours: 3, minutes: 20), online: false).label(now),
      'Offline for 3h',
    );
    expect(
      p(const Duration(days: 2, hours: 5), online: false).label(now),
      'Offline for 2d',
    );
    expect(
      p(const Duration(days: 45), online: false).label(now),
      'Offline for over a month',
    );
  });

  test('hidden people show nothing', () {
    expect(p(const Duration(seconds: 1), hidden: true).label(now), isNull);
    expect(p(const Duration(seconds: 1), hidden: true).isOnline(now), isFalse);
  });

  testWidgets(
    'the label shows who is online and how long the others have been away',
    (tester) async {
      final repo = _Fake({
        'on': Presence(online: true, lastSeen: DateTime.now()),
        'off': Presence(
          online: false,
          lastSeen: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        'hid': Presence(online: false, lastSeen: DateTime.now(), hidden: true),
      });
      await tester.pumpWidget(
        ProviderScope(
          overrides: [presenceRepositoryProvider.overrideWithValue(repo)],
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              children: [
                PresenceText(uid: 'on'),
                PresenceText(uid: 'off'),
                PresenceText(uid: 'hid'),
                PresenceText(uid: 'none'),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Online'), findsOneWidget);
      expect(find.text('Offline for 2h'), findsOneWidget);
      expect(find.textContaining('Offline'), findsOneWidget);
    },
  );
}

class _Fake extends NoPresenceRepository {
  _Fake(this.data);
  final Map<String, Presence> data;
  @override
  Stream<Presence?> watch(String uid) => Stream.value(data[uid]);
}
