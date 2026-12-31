import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/update/update_checker.dart';
import 'package:huss/core/update/whats_new.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'fakes/open_app.dart';

String _first(String path, RegExp what) =>
    what.firstMatch(File(path).readAsStringSync())![1]!;

void main() {
  test('every new version says what is new', () {
    final version = _first(
      'pubspec.yaml',
      RegExp(r'^version: *([\d.]+)', multiLine: true),
    );
    expect(releases.first.version, version, reason: 'add it to whats_new.dart');
    expect(
      _first('CHANGELOG.md', RegExp(r'^## ([\d.]+)', multiLine: true)),
      version,
    );
    for (final (i, r) in releases.indexed) {
      expect(r.title, isNotEmpty);
      expect(r.news, isNotEmpty, reason: r.version);
      if (i > 0) {
        expect(isNewerVersion(releases[i - 1].version, r.version), isTrue);
      }
    }
  });

  group('what there is to tell', () {
    const all = <Release>[
      (version: '2.1.0', title: 'c', news: ['c']),
      (version: '2.0.0', title: 'b', news: ['b']),
      (version: '1.9.0', title: 'a', news: ['a']),
    ];
    List<String> told(String seen, String installed, {bool fresh = false}) => [
      for (final r in newsSince(seen, installed, fresh: fresh, all: all))
        r.version,
    ];

    test('after an update, all that came since', () {
      expect(told('1.9.0', '2.1.0'), ['2.1.0', '2.0.0']);
    });

    test('only once', () => expect(told('2.1.0', '2.1.0'), isEmpty));

    test('nothing on a new install', () {
      expect(told('', '2.1.0', fresh: true), isEmpty);
    });

    test('after the first update that can tell, though nothing was seen', () {
      expect(told('', '2.0.0'), ['2.0.0', '1.9.0']);
    });

    test('a release the build numbered higher still counts as seen', () {
      expect(told('2.1.1', '2.1.1'), isEmpty);
      expect(told('2.0.0', '2.1.1'), ['2.1.0']);
    });
  });

  testWidgets('the window fits a small phone and closes', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 480);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showWhatsNew(context, releases),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text("What's new"), findsOneWidget);
    await tester.ensureVisible(find.text('Got it'));
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text("What's new"), findsNothing);
  });

  group('starting the app', () {
    setUpAll(loadFonts);

    Future<Huss> start(
      WidgetTester tester, {
      required bool updated,
      String seen = '',
    }) {
      final day = DateTime(2026, 12);
      PackageInfo.setMockInitialValues(
        appName: 'HUSS',
        packageName: 'com.huss.huss',
        version: releases.first.version,
        buildNumber: '1',
        buildSignature: '',
        installTime: day,
        updateTime: updated ? day.add(const Duration(days: 9)) : day,
      );
      return openApp(
        tester,
        '/home',
        const Size(400, 860),
        before: (h) async => h.settings.seenNews = seen,
      );
    }

    testWidgets('after an update it tells what is new, once', (tester) async {
      final h = await start(tester, updated: true);
      expect(find.text("What's new"), findsOneWidget);
      expect(find.text(releases.first.news.first), findsOneWidget);
      await tester.tap(find.text('Got it'));
      await wait(tester, 1);
      expect(find.text("What's new"), findsNothing);
      expect(h.settings.seenNews, releases.first.version);
    });

    testWidgets('it was told already', (tester) async {
      await start(tester, updated: true, seen: releases.first.version);
      expect(find.text("What's new"), findsNothing);
    });

    testWidgets('a new phone is not told about updates', (tester) async {
      final h = await start(tester, updated: false);
      expect(find.text("What's new"), findsNothing);
      expect(h.settings.seenNews, releases.first.version);
    });
  });
}
