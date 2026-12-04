import 'package:flutter_test/flutter_test.dart';

import 'package:fishlog/core/utils/validators.dart';

void main() {
  group('requiredValidator', () {
    test('returns error for null value', () {
      final validator = requiredValidator(fieldName: "Ім'я");
      expect(validator(null), "Будь ласка, введіть Ім'я");
    });

    test('returns error for empty string', () {
      final validator = requiredValidator();
      expect(validator(''), 'Будь ласка, введіть поле');
    });

    test('returns error for whitespace-only value', () {
      final validator = requiredValidator();
      expect(validator('   '), 'Будь ласка, введіть поле');
    });

    test('returns null for valid value', () {
      final validator = requiredValidator();
      expect(validator('abc'), null);
    });
  });

  group('emailValidator', () {
    test('returns error for null', () {
      final validator = emailValidator();
      expect(validator(null), 'Будь ласка, введіть Email');
    });

    test('returns error for empty', () {
      final validator = emailValidator();
      expect(validator(''), 'Будь ласка, введіть Email');
    });

    test('returns error for invalid email', () {
      final validator = emailValidator();
      expect(
        validator('not-an-email'),
        'Введіть коректну адресу електронної пошти.',
      );
    });

    test('returns null for valid email', () {
      final validator = emailValidator();
      expect(validator('test@example.com'), null);
    });
  });

  group('passwordValidator', () {
    test('returns error for empty', () {
      final validator = passwordValidator();
      expect(validator(''), 'Будь ласка, введіть пароль');
    });

    test('returns error when shorter than minLength', () {
      final validator = passwordValidator(minLength: 8);
      expect(validator('12345'), 'Пароль має містити щонайменше 8 символів');
    });

    test('returns null for valid password', () {
      final validator = passwordValidator(minLength: 8);
      expect(validator('password123'), null);
    });
  });

  group('phoneValidator', () {
    test('returns null for empty (optional field)', () {
      final validator = phoneValidator();
      expect(validator(''), null);
    });

    test('returns null for null', () {
      final validator = phoneValidator();
      expect(validator(null), null);
    });

    test('returns null for valid 9 digits', () {
      final validator = phoneValidator();
      expect(validator('501234567'), null);
    });

    test('returns error for wrong digit count', () {
      final validator = phoneValidator();
      expect(
        validator('+380501234567'),
        'Номер телефону має містити 9 цифр після коду +380',
      );
    });
  });

  group('authErrorMessage', () {
    test('maps known Firebase error code', () {
      expect(
        authErrorMessage(Exception('user-not-found')),
        'Користувача з таким Email не знайдено.',
      );
    });

    test('returns clean message for unknown error', () {
      expect(
        authErrorMessage(Exception('some random error')),
        'some random error',
      );
    });

    test('strips Exception: prefix', () {
      expect(
        authErrorMessage(Exception('Exception: invalid-email')),
        'Введіть коректну адресу електронної пошти.',
      );
    });
  });
}
