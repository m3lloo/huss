import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/utils/newest.dart';

void main() {
  // The Activity list went back to how it was when the names for an older list
  // took longer to load than those for the newer one.
  test('an older answer that comes in late is not used', () async {
    final newest = Newest(), got = <String>[];
    final slow = Completer<String>(), quick = Completer<String>();
    final first = newest.run(() => slow.future, got.add);
    final second = newest.run(() => quick.future, got.add);
    quick.complete('new list');
    await second;
    slow.complete('old list');
    await first;
    expect(got, ['new list']);
  });
}
