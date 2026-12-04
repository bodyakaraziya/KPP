import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// Повертає відносну дату: "щойно", "5 хвилин тому", "2 години тому" тощо.
/// Підтримує українську та англійську мови залежно від локалі контексту.
String formatRelativeTime(BuildContext context, DateTime date) {
  final l10n = AppLocalizations.of(context);
  final now = DateTime.now();
  final diff = now.difference(date);
  final absDiff = diff.abs();

  final seconds = absDiff.inSeconds;
  final minutes = absDiff.inMinutes;
  final hours = absDiff.inHours;
  final days = absDiff.inDays;
  final months = (days / 30).floor();
  final years = (days / 365).floor();

  final locale = l10n.locale.languageCode;

  if (seconds < 60) {
    return l10n.t('relative.just_now');
  }

  int count;
  String keyOne, keyFew, keyMany;

  if (minutes < 60) {
    count = minutes;
    keyOne = 'relative.minute_one';
    keyFew = 'relative.minute_few';
    keyMany = 'relative.minute_many';
  } else if (hours < 24) {
    count = hours;
    keyOne = 'relative.hour_one';
    keyFew = 'relative.hour_few';
    keyMany = 'relative.hour_many';
  } else if (days < 30) {
    count = days;
    keyOne = 'relative.day_one';
    keyFew = 'relative.day_few';
    keyMany = 'relative.day_many';
  } else if (days < 365) {
    count = months;
    keyOne = 'relative.month_one';
    keyFew = 'relative.month_few';
    keyMany = 'relative.month_many';
  } else {
    count = years;
    keyOne = 'relative.year_one';
    keyFew = 'relative.year_few';
    keyMany = 'relative.year_many';
  }

  final unit = _pluralLocalized(count, l10n, keyOne, keyFew, keyMany, locale);
  final ago = l10n.t('relative.ago');

  return '$count $unit $ago';
}

/// Множина з урахуванням локалі: українська (1/2–4/5+) та англійська (1/інше).
String _pluralLocalized(int count, AppLocalizations l10n, String keyOne,
    String keyFew, String keyMany, String locale) {
  final n = count.abs();
  if (locale == 'uk') {
    if (n % 100 >= 11 && n % 100 <= 14) {
      return l10n.t(keyMany);
    }
    switch (n % 10) {
      case 1:
        return l10n.t(keyOne);
      case 2:
      case 3:
      case 4:
        return l10n.t(keyFew);
      default:
        return l10n.t(keyMany);
    }
  } else {
    if (n == 1) {
      return l10n.t(keyOne);
    } else {
      return l10n.t(keyMany);
    }
  }
}
