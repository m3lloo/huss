import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/audio/huss_sound.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a sound that will not play leaves no player behind', () async {
    final calls = <String>[];
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.allMessagesHandler = (channel, handler, message) async {
      if (channel == 'plugins.flutter.io/path_provider') {
        return const StandardMethodCodec().encodeSuccessEnvelope(
          Directory.systemTemp.path,
        );
      }
      if (!channel.startsWith('xyz.luan/audioplayers')) {
        return handler?.call(message);
      }
      final c = const StandardMethodCodec().decodeMethodCall(message);
      if (!channel.contains('events')) calls.add(c.method);
      return c.method == 'setSourceUrl'
          ? const StandardMethodCodec().encodeErrorEnvelope(
              code: 'AndroidAudioError',
              message: 'MEDIA_ERROR_UNKNOWN {extra:-19}',
            )
          : const StandardMethodCodec().encodeSuccessEnvelope(null);
    };
    await Future.wait([for (var i = 0; i < 50; i++) HussSound.instance.play()]);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    int n(String what) => calls.where((c) => c == what).length;
    expect(n('create'), 1, reason: '$calls');
    expect(n('dispose'), 1, reason: '$calls');
  }, timeout: const Timeout(Duration(seconds: 20)));
}
