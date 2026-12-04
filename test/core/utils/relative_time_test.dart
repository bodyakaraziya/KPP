import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fishlog/core/l10n/app_localizations.dart';
import 'package:fishlog/core/utils/relative_time.dart';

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
  final now = DateTime.now();

  group('formatRelativeTime', () {
    testWidgets('returns "щойно" for now', (tester) async {
      await _withContext(tester, (context) {
        expect(formatRelativeTime(context, now), 'щойно');
      });
    });

    testWidgets('returns "щойно" for future date', (tester) async {
      await _withContext(tester, (context) {
        expect(
          formatRelativeTime(context, now.add(const Duration(seconds: 30))),
          'щойно',
        );
      });
    });

    testWidgets('returns X хвилин тому for minutes ago', (tester) async {
      await _withContext(tester, (context) {
        final result = formatRelativeTime(
          context,
          now.subtract(const Duration(minutes: 5)),
        );
        expect(result, startsWith('5 '));
        expect(result, contains('тому'));
      });
    });

    testWidgets('returns X годин тому for hours ago', (tester) async {
      await _withContext(tester, (context) {
        final result = formatRelativeTime(
          context,
          now.subtract(const Duration(hours: 3)),
        );
        expect(result, startsWith('3 '));
      });
    });

    testWidgets('returns X днів тому for days ago', (tester) async {
      await _withContext(tester, (context) {
        final result = formatRelativeTime(
          context,
          now.subtract(const Duration(days: 2)),
        );
        expect(result, startsWith('2 '));
      });
    });
  });
}
