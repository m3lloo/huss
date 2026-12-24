import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/audio/background_music.dart';
import 'package:huss/core/settings/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every song is in the app', () {
    expect(SongQueue.songs.toSet(), hasLength(12));
    for (final s in SongQueue.songs) {
      expect(File('assets/sounds/$s.ogg').existsSync(), isTrue, reason: s);
    }
  });

  test('all songs are heard before one comes back, none twice in a row', () {
    for (var seed = 0; seed < 50; seed++) {
      final q = SongQueue(math.Random(seed));
      expect(q.current, 'huss_loop');
      final heard = [q.current];
      for (var i = 1; i < 60; i++) {
        q.next();
        expect(q.current, isNot(heard.last));
        heard.add(q.current);
      }
      expect(heard.take(12).toSet(), SongQueue.songs.toSet());
      for (var i = 12; i + 11 <= heard.length; i += 11) {
        expect(heard.sublist(i, i + 11).toSet(), hasLength(11));
      }
    }
  });

  test('silence is remembered the next time the app opens', () async {
    SharedPreferences.setMockInitialValues({});
    final music = BackgroundMusic.instance;
    music.toggleMute();
    await Future<void>.delayed(Duration.zero);
    music.muted.value = false; // a fresh start
    await music.load();
    expect(music.muted.value, isTrue);
    music.toggleMute();
    await Future<void>.delayed(Duration.zero);
    await music.load();
    expect(music.muted.value, isFalse);
  });

  test('the next person on this phone does not share their location', () async {
    SharedPreferences.setMockInitialValues({'shareLocation': true});
    final s = await AppSettings.load();
    s.bindAccount('anna');
    expect(s.shareLocation, isTrue, reason: 'still the same person');
    s.bindAccount(null);
    s.bindAccount('anna');
    expect(s.shareLocation, isTrue);
    s.bindAccount('ben');
    expect(s.shareLocation, isFalse);
    expect((await AppSettings.load()).shareLocation, isFalse);
  });
}
