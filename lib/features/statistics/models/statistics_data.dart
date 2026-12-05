/// Статистика, обчислена з реальних виїздів (замість жорстко закодованих даних).
/// Джерело даних — `TripsProvider` (список виїздів із уловом).
library;

import '../../../core/models/catch_item.dart';
import '../../../core/models/trip.dart';

/// Період, за який рахують статистику.
enum StatPeriod { week, month, year, allTime, custom, yearToDate }


/// Чисельне значення ваги з рядка типу '4,8 кг' або '5 кг'.
double _parseWeight(String w) {
  final cleaned = w.replaceAll(RegExp(r'[^0-9,\.]'), '').replaceAll(',', '.');
  return double.tryParse(cleaned) ?? 0.0;
}

String _formatKg(double kg, String Function(String, [Map<String, String>?]) t) {
  String formatted = kg.toStringAsFixed(3);
  if (formatted.contains('.')) {
    formatted = formatted.replaceAll(RegExp(r'0+$'), '');
    if (formatted.endsWith('.')) {
      formatted = formatted.substring(0, formatted.length - 1);
    }
  }
  return '${formatted.replaceAll('.', ',')}${t('unit.kg')}';
}

String _monthKey(int month) {
  const keys = [
    'jan', 'feb', 'mar', 'apr', 'may', 'jun',
    'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
  ];
  return keys[month - 1];
}

String _fmtDm(DateTime d) {
  return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}';
}

bool _isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// Кількість виїздів, чья дата потрапляє у включень інтервал [start, end].
int _countInRange(List<Trip> trips, DateTime start, DateTime end) {
  return trips.where((t) {
    return !t.date.isBefore(start) && !t.date.isAfter(end);
  }).length;
}

/// Стовпчики за останні 7 днів (по дню тижня).
List<Map<String, dynamic>> _weekBars(
  List<Trip> trips,
  DateTime now,
  String Function(String, [Map<String, String>?]) t,
) {
  final today = DateTime(now.year, now.month, now.day);
  final bars = <Map<String, dynamic>>[];
  final weekdayKeys = [
    'statistics.weekday.mon',
    'statistics.weekday.tue',
    'statistics.weekday.wed',
    'statistics.weekday.thu',
    'statistics.weekday.fri',
    'statistics.weekday.sat',
    'statistics.weekday.sun',
  ];
  for (var i = 6; i >= 0; i--) {
    final day = today.subtract(Duration(days: i));
    final value = trips.where((trip) => _isSameDay(trip.date, day)).length;
    bars.add({'label': t(weekdayKeys[day.weekday - 1]), 'value': value});
  }
  return bars;
}

/// Стовпчики за останні 4 тижня.
List<Map<String, dynamic>> _fourWeekBars(
  List<Trip> trips,
  DateTime now,
  String Function(String, [Map<String, String>?]) t,
) {
  final today = DateTime(now.year, now.month, now.day);
  final bars = <Map<String, dynamic>>[];
  for (var i = 3; i >= 0; i--) {
    final weekEnd = today.subtract(Duration(days: i * 7));
    final weekStart = weekEnd.subtract(const Duration(days: 6));
    final value = _countInRange(trips, weekStart, weekEnd);
    bars.add({'label': '${4 - i} ${t('statistics.week_abbr')}', 'value': value});
  }
  return bars;
}

/// Стовпчики: виїзди у датному інтервалі згруповані за календарними місяцями.
/// Повертає лише місяці, в яких є виїзди (хронологічно, до 12 останніх).
List<Map<String, dynamic>> _monthBarsInRange(
  List<Trip> trips,
  DateTime? start,
  DateTime? end,
  String Function(String, [Map<String, String>?]) t,
) {
  final relevant = trips.where((t) {
    if (start != null && t.date.isBefore(start)) return false;
    if (end != null && t.date.isAfter(end)) return false;
    return true;
  }).toList();

  if (relevant.isEmpty) return [];

  final byMonth = <String, int>{};
  for (final t in relevant) {
    final key = '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}';
    byMonth[key] = (byMonth[key] ?? 0) + 1;
  }

  final sortedKeys = byMonth.keys.toList()..sort();
  final takeKeys =
      sortedKeys.length > 12 ? sortedKeys.sublist(sortedKeys.length - 12) : sortedKeys;

  return takeKeys.map((key) {
    final parts = key.split('-');
    final month = int.parse(parts[1]);
    return {'label': t('trips.month.${_monthKey(month)}'), 'value': byMonth[key]!};
  }).toList();
}

/// Стовпчики для кастомного діапазону дат.
List<Map<String, dynamic>> _customRangeBars(
  List<Trip> trips,
  DateTime start,
  DateTime end,
  String Function(String, [Map<String, String>?]) t,
) {
  final startDay = DateTime(start.year, start.month, start.day);
  final endDay = DateTime(end.year, end.month, end.day);
  final days = endDay.difference(startDay).inDays + 1;
  final bars = <Map<String, dynamic>>[];

  if (days <= 31) {
    for (var i = 0; i < days; i++) {
      final day = startDay.add(Duration(days: i));
      final value = trips.where((trip) => _isSameDay(trip.date, day)).length;
      bars.add({'label': _fmtDm(day), 'value': value});
    }
  } else {
    // Довший проміжок — розбиваємо на тиждені (до 8 стовпчиків).
    final count = (days / 7).ceil().clamp(1, 8);
    final step = days / count;
    for (var j = 0; j < count; j++) {
      final chunkStart = startDay.add(Duration(days: (j * step).round()));
      final chunkEnd = j == count - 1
          ? endDay
          : startDay.add(Duration(days: ((j + 1) * step).round() - 1));
      final value = _countInRange(trips, chunkStart, chunkEnd);
      bars.add({'label': '${j + 1} ${t('statistics.week_abbr')}', 'value': value});
    }
  }
  return bars;
}

int _maxBarValue(List<Map<String, dynamic>> bars) {
  return bars.fold<int>(0, (max, b) {
    final v = b['value'] as int;
    return v > max ? v : max;
  });
}

List<int> _yLabels(int maxVal) {
  if (maxVal == 0) return [0];
  final step = (maxVal / 4).ceil();
  final labels = <int>[];
  var v = maxVal;
  while (v >= 0) {
    labels.add(v);
    v -= step;
  }
  if (labels.last != 0) labels.add(0);
  return labels;
}

/// Обчислює реальну статистику по виїздам за обраний період.
///
/// Параметри:
/// - [trips] — усі виїзди з `TripsProvider`;
/// - [period] — тип періоду (тиждень/місяць/рік/весь час/кастомний);
/// - [customStart], [customEnd] — межі кастомного діапазону дат;
/// - [fishType] — вид риби для фільтра (null або 'Усі види' — без фільтра).
Map<String, dynamic> computeStats({
  required List<Trip> trips,
  required StatPeriod period,
  DateTime? customStart,
  DateTime? customEnd,
  String? fishType,
  required Map<String, List<CatchItem>> catchesByTripId,
  required String Function(String, [Map<String, String>?]) t,
}) {
  final now = DateTime.now();
  late final String periodLabel;
  late final String chartSubtitle;
  late final List<Map<String, dynamic>> bars;
  DateTime? rangeStart;
  DateTime? rangeEnd;

  // Виїзди після фільтра за видом риби (види беруться з денормалізованого поля fishNames).
  final filtered = List<Trip>.from(trips);
  if (fishType != null && fishType.isNotEmpty && fishType != 'Усі види') {
    filtered.retainWhere((t) => t.fishNames.contains(fishType));
  }

  switch (period) {
    case StatPeriod.week:
      rangeStart = DateTime(now.year, now.month, now.day)
          .subtract(const Duration(days: 6));
      rangeEnd = now;
      bars = _weekBars(filtered, now, t);
      periodLabel = t('statistics.period_week_label');
      chartSubtitle = t('statistics.period_week_subtitle');
      break;
    case StatPeriod.month:
      rangeStart = DateTime(now.year, now.month, now.day)
          .subtract(const Duration(days: 27));
      rangeEnd = now;
      bars = _fourWeekBars(filtered, now, t);
      periodLabel = t('statistics.period_month_label');
      chartSubtitle = t('statistics.period_month_subtitle');
      break;
    case StatPeriod.year:
      rangeStart = now.subtract(const Duration(days: 365));
      rangeEnd = now;
      bars = _monthBarsInRange(filtered, rangeStart, rangeEnd, t);
      periodLabel = t('statistics.period_year_label');
      chartSubtitle = t('statistics.period_year_subtitle');
      break;
    case StatPeriod.yearToDate:
      rangeStart = DateTime(now.year, 1, 1);
      rangeEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
      bars = _monthBarsInRange(filtered, rangeStart, rangeEnd, t);
      periodLabel = t('statistics.period_year_to_date_label');
      chartSubtitle = t('statistics.period_year_to_date_subtitle');
      break;
    case StatPeriod.allTime:
      bars = _monthBarsInRange(filtered, null, null, t);
      periodLabel = t('statistics.period_all_label');
      chartSubtitle = t('statistics.period_all_subtitle');
      break;
    case StatPeriod.custom:
      final start = customStart ?? DateTime.now();
      final end = customEnd ?? DateTime.now();
      rangeStart = start;
      rangeEnd = end;
      bars = _customRangeBars(filtered, start, end, t);
      periodLabel = t('statistics.period_custom_label',
          {'start': _fmtDm(start), 'end': _fmtDm(end)});
      chartSubtitle = t('statistics.period_custom_subtitle',
          {'start': _fmtDm(start), 'end': _fmtDm(end)});
      break;
  }

  // Виїзди, що входять у обрану дату (для 'весь час' дати не обмежують).
  final counted = period == StatPeriod.allTime
      ? filtered
      : filtered.where((t) {
          if (rangeStart != null && t.date.isBefore(rangeStart)) return false;
          if (rangeEnd != null && t.date.isAfter(rangeEnd)) return false;
          return true;
        }).toList();

  final tripsCount = counted.length;

  double totalKg = 0;
  double bestKg = 0;
  String bestWaterBody = t('statistics.no_trips');

  // Особистий рекорд за кожним видом (найвагоміша окрема риба).
  final bestBySpecies = <String, double>{};
  final speciesSpot = <String, String>{};

  for (final t in counted) {
    for (final c in catchesByTripId[t.id] ?? const []) {
      final w = _parseWeight(c.weight);
      totalKg += w;

      final cur = bestBySpecies[c.fishName] ?? 0;
      if (w > cur) {
        bestBySpecies[c.fishName] = w;
        speciesSpot[c.fishName] = t.waterBodyName;
      }

      if (w > bestKg) {
        bestKg = w;
        bestWaterBody = t.waterBodyName;
      }
    }
  }

  final topRecords = bestBySpecies.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final topFive = topRecords.take(5).toList();
  final maxRecord = topFive.isEmpty ? 0.0 : topFive.first.value;

  final records = topFive.map((e) => {
    'name': e.key,
    'spot': speciesSpot[e.key] ?? '',
    'weight': _formatKg(e.value, t),
    'share': maxRecord > 0 ? e.value / maxRecord : 0.0,
  }).toList();

  final totalWeight = _formatKg(totalKg, t);
  final bestCatch = bestKg > 0 ? _formatKg(bestKg, t) : '—';
  if (counted.isNotEmpty && bestKg == 0) {
    bestWaterBody = t('statistics.no_catch');
  }

  final maxVal = _maxBarValue(bars);

  return {
    'periodLabel': periodLabel,
    'tripsCount': tripsCount.toString(),
    'bestCatch': bestCatch,
    'bestWaterBody': bestWaterBody,
    'totalWeight': totalWeight,
    'chartSubtitle': chartSubtitle,
    'bars': bars,
    'maxVal': maxVal,
    'yLabels': _yLabels(maxVal),
    'records': records,
  };
}
