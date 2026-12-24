import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/utils/text_limit.dart';
import 'package:huss/core/utils/validators.dart';

void main() {
  test('a full text gives way where it is typed, not at its end', () {
    TextEditingValue at(String t, int i) => TextEditingValue(
      text: t,
      selection: TextSelection.collapsed(offset: i),
    );
    const limit = TextLimit(5);
    final full = limit.formatEditUpdate(at('hello', 2), at('heXllo', 3));
    expect(full, at('hello', 2));
    // A long paste keeps what fits, and what stood behind it.
    expect(
      limit.formatEditUpdate(at('ab', 1), at('a12345b', 6)),
      at('a123b', 4),
    );
    expect(
      limit.formatEditUpdate(at('hell', 4), at('hell\u{1F600}', 6)).text,
      'hell',
    );
    expect(limit.formatEditUpdate(at('', 0), at('hi', 2)), at('hi', 2));
  });

  group('email', () {
    test('accepts normal addresses', () {
      expect(Validators.email('a@b.co'), isNull);
      expect(Validators.email('  first.last+tag@example.com '), isNull);
    });
    test('rejects bad ones', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('nope'), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
      expect(Validators.email('a b@c.com'), isNotNull);
    });
  });

  group('password', () {
    test('needs length, letters and digits', () {
      expect(Validators.password('abcdefg1'), isNull);
      expect(Validators.password('short1'), isNotNull);
      expect(Validators.password('onlyletters'), isNotNull);
      expect(Validators.password('12345678'), isNotNull);
      expect(Validators.password(''), isNotNull);
    });
    test('confirmation must match', () {
      expect(Validators.confirmPassword('abc12345', 'abc12345'), isNull);
      expect(Validators.confirmPassword('abc12346', 'abc12345'), isNotNull);
      expect(Validators.confirmPassword('', 'abc12345'), isNotNull);
    });
  });

  group('username', () {
    test('is normalised to lower case', () {
      expect(Validators.normalizeUsername('  MeLLo_1 '), 'mello_1');
    });
    test('accepts 3-20 of a-z 0-9 _', () {
      expect(Validators.username('mello'), isNull);
      expect(Validators.username('Mello_99'), isNull);
      expect(Validators.username('a' * 20), isNull);
    });
    test('rejects everything else', () {
      expect(Validators.username(''), isNotNull);
      expect(Validators.username('ab'), isNotNull);
      expect(Validators.username('a' * 21), isNotNull);
      expect(Validators.username('has space'), isNotNull);
      expect(Validators.username('dash-ed'), isNotNull);
      expect(Validators.username('émoji'), isNotNull);
    });
  });

  test('display name and status limits', () {
    expect(Validators.displayName('Mello'), isNull);
    expect(Validators.displayName('   '), isNotNull);
    expect(Validators.displayName('x' * 31), isNotNull);
    expect(Validators.status(''), isNull);
    expect(Validators.status('x' * 61), isNotNull);
  });
}
