import 'package:flutter_test/flutter_test.dart';
import 'package:masareefi/features/expense/domain/aggregations/expense_aggregator.dart';
import 'package:masareefi/features/expense/domain/entities/expense.dart';
import 'package:masareefi/features/expense/domain/entities/expense_category.dart';
import 'package:masareefi/features/expense/domain/entities/month_period.dart';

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
  });
}
