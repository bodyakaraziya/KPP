import 'package:flutter_test/flutter_test.dart';

import 'package:fishlog/core/utils/ukrainian_plural.dart';

void main() {
  group('pluralize', () {
    test('returns one-form for 1, 21, 31', () {
      expect(pluralize(1, 'виїзд', 'виїзди', 'виїздів'), 'виїзд');
      expect(pluralize(21, 'виїзд', 'виїзди', 'виїздів'), 'виїзд');
      expect(pluralize(31, 'виїзд', 'виїзди', 'виїздів'), 'виїзд');
    });

    test('returns few-form for 2, 3, 4, 22, 23, 24', () {
      expect(pluralize(2, 'виїзд', 'виїзди', 'виїздів'), 'виїзди');
      expect(pluralize(4, 'виїзд', 'виїзди', 'виїздів'), 'виїзди');
      expect(pluralize(22, 'виїзд', 'виїзди', 'виїздів'), 'виїзди');
    });

    test('returns many-form for 0, 5-20, 25', () {
      expect(pluralize(0, 'виїзд', 'виїзди', 'виїздів'), 'виїздів');
      expect(pluralize(5, 'виїзд', 'виїзди', 'виїздів'), 'виїздів');
      expect(pluralize(20, 'виїзд', 'виїзди', 'виїздів'), 'виїздів');
    });

    test('treats 11-14 as many-form', () {
      expect(pluralize(11, 'виїзд', 'виїзди', 'виїздів'), 'виїздів');
      expect(pluralize(14, 'виїзд', 'виїзди', 'виїздів'), 'виїздів');
    });
  });
}
