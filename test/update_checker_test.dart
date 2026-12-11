import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:huss/core/update/update_checker.dart';

String _release({String tag = 'v1.2.0', bool apk = true}) => jsonEncode({
  'tag_name': tag,
  'body': 'Fresh look.',
  'html_url': 'https://github.com/o/r/releases/tag/$tag',
  'assets': [
    {'name': 'notes.txt', 'browser_download_url': 'https://x/notes.txt'},
    if (apk)
      {
        'name': 'huss-$tag.apk',
        'browser_download_url': 'https://x/huss-$tag.apk',
      },
  ],
});

void main() {
  test('version comparison ignores v and build numbers', () {
    expect(isNewerVersion('v1.0.1', '1.0.0'), isTrue);
    expect(isNewerVersion('1.10.0', '1.9.9'), isTrue);
    expect(isNewerVersion('2.0.0', '1.99.99'), isTrue);
    expect(isNewerVersion('1.0.0', '1.0.0+7'), isFalse);
    expect(isNewerVersion('1.0.0', '1.0.1'), isFalse);
    expect(isNewerVersion('v1.0', '1.0.0'), isFalse);
  });

  test('reads the APK and notes from the latest release', () async {
    final c = UpdateChecker(
      repo: 'o/r',
      client: MockClient((_) async => http.Response(_release(), 200)),
    );
    final u = (await c.latest())!;
    expect(u.version, '1.2.0');
    expect(u.apkUrl, 'https://x/huss-v1.2.0.apk');
    expect(u.notes, 'Fresh look.');
  });

  test('no release, no APK or a private repo means nothing to offer', () async {
    Future<UpdateInfo?> run(http.Response r) =>
        UpdateChecker(repo: 'o/r', client: MockClient((_) async => r)).latest();
    expect(await run(http.Response('{}', 404)), isNull);
    expect(await run(http.Response(_release(apk: false), 200)), isNull);
  });

  test('network and server problems are reported, not swallowed', () async {
    final down = UpdateChecker(
      repo: 'o/r',
      client: MockClient((_) async => throw Exception('offline')),
    );
    expect(down.latest(), throwsA(isA<UpdateCheckFailed>()));
    final bad = UpdateChecker(
      repo: 'o/r',
      client: MockClient((_) async => http.Response('oops', 500)),
    );
    expect(bad.latest(), throwsA(isA<UpdateCheckFailed>()));
    final junk = UpdateChecker(
      repo: 'o/r',
      client: MockClient((_) async => http.Response('not json', 200)),
    );
    expect(junk.latest(), throwsA(isA<UpdateCheckFailed>()));
  });

  test('without a repository nothing is checked', () async {
    final c = UpdateChecker(
      repo: '',
      client: MockClient((_) async => throw StateError('should not be called')),
    );
    expect(c.enabled, isFalse);
    expect(await c.latest(), isNull);
  });
}
