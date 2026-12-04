import 'package:flutter_test/flutter_test.dart';

import 'package:fishlog/core/utils/relative_time.dart';

void main() {
  final now = DateTime.now();

  group('formatRelativeTime', () {
    test('returns "щойно" for now', () {
      expect(formatRelativeTime(now), 'щойно');
    });

    test('returns "щойно" for future date', () {
      expect(formatRelativeTime(now.add(const Duration(seconds: 30))), 'щойно');
    });

    test('returns X хвилин тому for minutes ago', () {
      final result = formatRelativeTime(now.subtract(const Duration(minutes: 5)));
      expect(result, startsWith('5 '));
      expect(result, contains('тому'));
    });

    test('returns X годин тому for hours ago', () {
      final result = formatRelativeTime(now.subtract(const Duration(hours: 3)));
      expect(result, startsWith('3 '));
    });

    test('returns X днів тому for days ago', () {
      final result = formatRelativeTime(now.subtract(const Duration(days: 2)));
      expect(result, startsWith('2 '));
    });
  });
}
