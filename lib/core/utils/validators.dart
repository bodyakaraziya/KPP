import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';

/// Регулярний вираз для перевірки формату електронної пошти.
final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Валідатор обов'язкового поля.
/// [fieldName] має бути вже локалізованою назвою поля (наприклад, 'Email', 'Пароль').
FormFieldValidator<String> requiredValidator(BuildContext context,
    {String fieldName = 'поле'}) {
  final l10n = AppLocalizations.of(context);
  return (value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.t('validation.required', {'field': fieldName});
    }
    return null;
  };
}

/// Валідатор електронної пошти.
FormFieldValidator<String> emailValidator(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return (value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.t('validation.email_required');
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return l10n.t('validation.email_invalid');
    }
    return null;
  };
}

/// Валідатор пароля.
/// Якщо задано [minLength], перевіряє також мінімальну довжину пароля.
FormFieldValidator<String> passwordValidator(BuildContext context,
    {int? minLength}) {
  final l10n = AppLocalizations.of(context);
  return (value) {
    if (value == null || value.isEmpty) {
      return l10n.t('validation.password_required');
    }
    if (minLength != null && value.length < minLength) {
      return l10n.t('validation.password_min', {'min': minLength.toString()});
    }
    return null;
  };
}

/// Валідатор поля "Підтвердження пароля".
/// [password] — функція, що повертає поточне значення поля пароля
/// (читайте його динамічно під час валідації).
FormFieldValidator<String> confirmPasswordValidator(
    BuildContext context, String Function() password) {
  final l10n = AppLocalizations.of(context);
  return (value) {
    final currentPassword = password();
    if (value == null || value.isEmpty) {
      return l10n.t('validation.confirm_required');
    }
    if (value != currentPassword) {
      return l10n.t('validation.password_mismatch');
    }
    return null;
  };
}

/// Валідатор номера телефону.
/// Телефон опціональний; якщо введено, очікує 9 цифр після коду +380.
FormFieldValidator<String> phoneValidator(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return (value) {
    final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
    if (digits.isNotEmpty && digits.length != 9) {
      return l10n.t('validation.phone_invalid');
    }
    return null;
  };
}

/// Мапить коди помилок Firebase Auth на ключі перекладів AppLocalizations.
final firebaseErrorKeys = {
  'user-not-found': 'auth.error.user_not_found',
  'wrong-password': 'auth.error.wrong_password',
  'email-already-in-use': 'auth.error.email_in_use',
  'invalid-email': 'auth.error.invalid_email',
  'weak-password': 'auth.error.weak_password',
  'requires-recent-login': 'auth.error.requires_recent_login',
  'user-disabled': 'auth.error.user_disabled',
  'too-many-requests': 'auth.error.too_many_requests',
  'invalid-credential': 'auth.error.invalid_credential',
  'account-exists-with-different-credential':
      'auth.error.account_exists_with_different_credential',
  'credential-already-in-use': 'auth.error.credential_already_in_use',
  'operation-not-allowed': 'auth.error.operation_not_allowed',
  'invalid-verification-code': 'auth.error.invalid_verification_code',
  'invalid-verification-id': 'auth.error.invalid_verification_id',
  'network-request-failed': 'snack.error.network',
};

/// Витягує текст помилки з Exception, кинутого [AuthRepository],
/// прибираючи службовий префікс 'Exception: ' та підставляючи
/// локалізоване повідомлення для відомих кодів помилок Firebase.
String authErrorMessage(BuildContext context, Object error) {
  final l10n = AppLocalizations.of(context);
  final message = error.toString();
  const prefix = 'Exception: ';
  final cleanMessage = message.startsWith(prefix)
      ? message.substring(prefix.length)
      : message;

  // Якщо повідомлення містить відомий код помилки Firebase, повертаємо локалізований текст
  for (final entry in firebaseErrorKeys.entries) {
    if (cleanMessage.contains(entry.key)) {
      return l10n.t(entry.value);
    }
  }

  return cleanMessage.isNotEmpty
      ? cleanMessage
      : l10n.t('auth.error.unknown');
}
