import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fishlog/core/l10n/app_localizations.dart';
import 'package:fishlog/core/utils/validators.dart';

Future<void> _withContext(WidgetTester tester, void Function(BuildContext) action) async {
  late BuildContext ctx;
  await tester.pumpWidget(
    Localizations(
      locale: const Locale('uk'),
      delegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      child: Builder(builder: (context) {
        ctx = context;
        return const SizedBox.shrink();
      }),
    ),
  );
  await tester.pumpAndSettle();
  action(ctx);
}

void main() {
  group('requiredValidator', () {
    testWidgets('returns error for null value', (tester) async {
      await _withContext(tester, (context) {
        final validator = requiredValidator(context, fieldName: "Ім'я");
        expect(validator(null), "Будь ласка, введіть Ім'я");
      });
    });

    testWidgets('returns error for empty string', (tester) async {
      await _withContext(tester, (context) {
        final validator = requiredValidator(context);
        expect(validator(''), 'Будь ласка, введіть поле');
      });
    });

    testWidgets('returns error for whitespace-only value', (tester) async {
      await _withContext(tester, (context) {
        final validator = requiredValidator(context);
        expect(validator('   '), 'Будь ласка, введіть поле');
      });
    });

    testWidgets('returns null for valid value', (tester) async {
      await _withContext(tester, (context) {
        final validator = requiredValidator(context);
        expect(validator('abc'), null);
      });
    });
  });

  group('emailValidator', () {
    testWidgets('returns error for null', (tester) async {
      await _withContext(tester, (context) {
        final validator = emailValidator(context);
        expect(validator(null), 'Будь ласка, введіть Email');
      });
    });

    testWidgets('returns error for empty', (tester) async {
      await _withContext(tester, (context) {
        final validator = emailValidator(context);
        expect(validator(''), 'Будь ласка, введіть Email');
      });
    });

    testWidgets('returns error for invalid email', (tester) async {
      await _withContext(tester, (context) {
        final validator = emailValidator(context);
        expect(
          validator('not-an-email'),
          'Введіть коректну адресу електронної пошти.',
        );
      });
    });

    testWidgets('returns null for valid email', (tester) async {
      await _withContext(tester, (context) {
        final validator = emailValidator(context);
        expect(validator('test@example.com'), null);
      });
    });
  });

  group('passwordValidator', () {
    testWidgets('returns error for empty', (tester) async {
      await _withContext(tester, (context) {
        final validator = passwordValidator(context);
        expect(validator(''), 'Будь ласка, введіть пароль');
      });
    });

    testWidgets('returns error when shorter than minLength', (tester) async {
      await _withContext(tester, (context) {
        final validator = passwordValidator(context, minLength: 8);
        expect(validator('12345'), 'Пароль має містити щонайменше 8 символів');
      });
    });

    testWidgets('returns null for valid password', (tester) async {
      await _withContext(tester, (context) {
        final validator = passwordValidator(context, minLength: 8);
        expect(validator('password123'), null);
      });
    });
  });

  group('phoneValidator', () {
    testWidgets('returns null for empty (optional field)', (tester) async {
      await _withContext(tester, (context) {
        final validator = phoneValidator(context);
        expect(validator(''), null);
      });
    });

    testWidgets('returns null for null', (tester) async {
      await _withContext(tester, (context) {
        final validator = phoneValidator(context);
        expect(validator(null), null);
      });
    });

    testWidgets('returns null for valid 9 digits', (tester) async {
      await _withContext(tester, (context) {
        final validator = phoneValidator(context);
        expect(validator('501234567'), null);
      });
    });

    testWidgets('returns error for wrong digit count', (tester) async {
      await _withContext(tester, (context) {
        final validator = phoneValidator(context);
        expect(
          validator('+380501234567'),
          'Номер телефону має містити 9 цифр після коду +380',
        );
      });
    });
  });

  group('authErrorMessage', () {
    testWidgets('maps known Firebase error code', (tester) async {
      await _withContext(tester, (context) {
        expect(
          authErrorMessage(context, Exception('user-not-found')),
          'Користувача не знайдено.',
        );
      });
    });

    testWidgets('returns clean message for unknown error', (tester) async {
      await _withContext(tester, (context) {
        expect(
          authErrorMessage(context, Exception('some random error')),
          'some random error',
        );
      });
    });

    testWidgets('strips Exception: prefix', (tester) async {
      await _withContext(tester, (context) {
        expect(
          authErrorMessage(context, Exception('Exception: invalid-email')),
          'Невірна адреса електронної пошти.',
        );
      });
    });
  });
}
