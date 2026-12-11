import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/utils/validators.dart';

void main() {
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
