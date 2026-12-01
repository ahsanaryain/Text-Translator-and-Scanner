import 'package:flutter_test/flutter_test.dart';
import 'package:text_translator_and_scanner/utils/auth_validators.dart';

void main() {
  group('AuthValidators', () {
    test('rejects empty required fields', () {
      expect(AuthValidators.fullName('  '), 'Full name is required.');
      expect(AuthValidators.email(''), 'Email is required.');
      expect(AuthValidators.password(null), 'Password is required.');
    });

    test('validates email format', () {
      expect(
        AuthValidators.email('not-an-email'),
        'Enter a valid email address.',
      );
      expect(AuthValidators.email('student@example.com'), isNull);
    });

    test('requires at least six password characters for Signup', () {
      expect(
        AuthValidators.password('12345'),
        'Password must be at least 6 characters.',
      );
      expect(AuthValidators.password('123456'), isNull);
    });

    test('requires matching confirmation', () {
      expect(
        AuthValidators.confirmPassword('different', 'secret123'),
        'Passwords do not match.',
      );
      expect(AuthValidators.confirmPassword('secret123', 'secret123'), isNull);
    });
  });
}
