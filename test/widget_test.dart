import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masareefi/features/expense/domain/aggregations/expense_aggregator.dart';
import 'package:masareefi/features/expense/domain/entities/expense.dart';
import 'package:masareefi/features/expense/domain/entities/expense_category.dart';
import 'package:masareefi/features/expense/domain/entities/month_period.dart';
import 'package:masareefi/features/expense/domain/entities/report_filter.dart';
import 'package:masareefi/features/expense/presentation/widgets/month_header.dart';

void main() {
  group('MonthPeriod', () {
    test('computes previous and next correctly', () {
      expect(const MonthPeriod(2026, 1).previous, const MonthPeriod(2025, 12));
      expect(const MonthPeriod(2026, 12).next, const MonthPeriod(2027, 1));
      expect(const MonthPeriod(2026, 11).next, const MonthPeriod(2026, 12));
    });

    test('lastDay returns the correct day', () {
      expect(const MonthPeriod(2026, 11).lastDay, DateTime(2026, 11, 30));
      expect(const MonthPeriod(2024, 2).lastDay, DateTime(2024, 2, 29));
    });
  });

  group('ExpenseAggregator', () {
    final categories = [
      const ExpenseCategory(
        id: 1,
        name: 'مأكولات',
        iconCodePoint: 0,
        colorValue: 0,
        isDefault: true,
        sortOrder: 0,
      ),
    ];

    Expense expense(double amount, int categoryId, DateTime date) => Expense(
          amount: amount,
          categoryId: categoryId,
          date: date,
          createdAt: date,
        );

    test('groups expenses by month and sorts descending', () {
      final expenses = [
        expense(10, 1, DateTime(2026, 11, 5)),
        expense(20, 1, DateTime(2026, 10, 1)),
        expense(5, 1, DateTime(2026, 11, 20)),
      ];

      final buckets = ExpenseAggregator.groupByMonth(expenses);
      final november = buckets[const MonthPeriod(2026, 11)]!;

      expect(november.length, 2);
      // Most recent date first.
      expect(november.first.date.day, 20);
    });

    test('summarizes total, count and daily average', () {
      // summarize() expects the already month-filtered bucket (as the Cubit
      // passes `expensesByMonth[month]`).
      final summary = ExpenseAggregator.summarize(
        [expense(10, 1, DateTime(2026, 11, 5))],
        categories,
        const MonthPeriod(2026, 11),
      );

      expect(summary.count, 1);
      expect(summary.total, 10);
      expect(summary.byCategory[1], 10);
      expect(summary.topCategory?.id, 1);
    });

    test('filterExpenses applies date range and category filters', () {
      final expenses = [
        expense(10, 1, DateTime(2026, 11, 5)),
        expense(20, 2, DateTime(2026, 11, 20)),
        expense(30, 1, DateTime(2026, 10, 15)),
      ];

      final filtered = ExpenseAggregator.filterExpenses(
        expenses,
        ReportFilter(
          from: DateTime(2026, 11, 1),
          to: DateTime(2026, 11, 30),
          categoryIds: const {1},
        ),
      );

      expect(filtered.length, 1);
      expect(filtered.first.categoryId, 1);
      expect(filtered.first.date.day, 5);
    });

    test('filterExpenses with empty category set includes all categories', () {
      final expenses = [
        expense(10, 1, DateTime(2026, 11, 5)),
        expense(20, 2, DateTime(2026, 11, 20)),
      ];

      final filtered = ExpenseAggregator.filterExpenses(
        expenses,
        ReportFilter(
          from: DateTime(2026, 11, 1),
          to: DateTime(2026, 11, 30),
        ),
      );

      expect(filtered.length, 2);
    });

    test('summarizeRange spreads daily average over inclusive days', () {
      final summary = ExpenseAggregator.summarizeRange(
        [expense(20, 1, DateTime(2026, 11, 5))],
        categories,
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 10),
      );

      expect(summary.total, 20);
      expect(summary.count, 1);
      expect(summary.dailyAverage, 2); // 20 / 10 days
      expect(summary.topCategory?.id, 1);
    });
  });

  group('MonthHeader RTL navigation', () {
    testWidgets('right arrow navigates to previous month', (tester) async {
      String? olderAction;
      String? newerAction;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: MonthHeader(
              month: const MonthPeriod(2026, 11),
              canGoNewer: true,
              canGoOlder: true,
              onNewer: () => newerAction = 'newer',
              onOlder: () => olderAction = 'older',
            ),
          ),
        ),
      );

      // In RTL, the previous-month button renders on the right of the title.
      final previousX = tester.getTopLeft(find.byTooltip('الشهر السابق')).dx;
      final nextX = tester.getTopLeft(find.byTooltip('الشهر التالي')).dx;
      expect(previousX, greaterThan(nextX));

      expect(
        tester
            .widget<Icon>(find.descendant(
              of: find.byTooltip('الشهر السابق'),
              matching: find.byType(Icon),
            ))
            .icon,
        Icons.chevron_right_rounded,
      );
      expect(
        tester
            .widget<Icon>(find.descendant(
              of: find.byTooltip('الشهر التالي'),
              matching: find.byType(Icon),
            ))
            .icon,
        Icons.chevron_left_rounded,
      );

      await tester.tap(find.byTooltip('الشهر السابق'));
      expect(olderAction, 'older');

      await tester.tap(find.byTooltip('الشهر التالي'));
      expect(newerAction, 'newer');
    });
  });
}
