/// Повертає відносну дату українською: "щойно", "5 хвилин тому", "2 години тому",
/// "3 дні тому", "6 місяців тому", "1 рік тому" тощо.
/// Якщо `date` у майбутньому або дорівнює зараз — повертає "щойно".
String formatRelativeTime(DateTime date) {
  final now = DateTime.now();
  final diff = now.difference(date);
  final absDiff = diff.abs();

  final seconds = absDiff.inSeconds;
  final minutes = absDiff.inMinutes;
  final hours = absDiff.inHours;
  final days = absDiff.inDays;
  final months = (days / 30).floor();
  final years = (days / 365).floor();

  if (seconds < 60) {
    return 'щойно';
  }

  if (minutes < 60) {
    return '$minutes ${_plural(minutes, 'хвилина', 'хвилини', 'хвилин')} тому';
  }

  if (hours < 24) {
    return '$hours ${_plural(hours, 'годину', 'години', 'годин')} тому';
  }

  if (days < 30) {
    return '$days ${_plural(days, 'день', 'дні', 'днів')} тому';
  }

  if (days < 365) {
    return '$months ${_plural(months, 'місяць', 'місяці', 'місяців')} тому';
  }

  return '$years ${_plural(years, 'рік', 'роки', 'років')} тому';
}

/// Українська множина: 1 → один, 2–4 → декілька, 0/5+ → багато.
String _plural(int count, String one, String few, String many) {
  final n = count.abs();
  if (n % 100 >= 11 && n % 100 <= 14) {
    return many;
  }
  switch (n % 10) {
    case 1:
      return one;
    case 2:
    case 3:
    case 4:
      return few;
    default:
      return many;
  }
}
