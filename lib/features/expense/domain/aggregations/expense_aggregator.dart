import '../entities/expense.dart';
import '../entities/expense_category.dart';
import '../entities/month_period.dart';
import '../entities/monthly_summary.dart';
import '../entities/report_filter.dart';

/// Pure functions that aggregate raw expenses into month buckets and
/// per-month statistics. Kept free of Flutter / state-management dependencies.
class ExpenseAggregator {
  ExpenseAggregator._();

  /// Distinct months (descending), always including the current month.
  static List<MonthPeriod> sortedMonths(List<Expense> expenses) {
    final set = <MonthPeriod>{};
    for (final e in expenses) {
      set.add(MonthPeriod.fromDate(e.date));
    }
    set.add(MonthPeriod.current());
    final list = set.toList()..sort((a, b) => b.compareTo(a));
    return list;
  }

  /// Groups expenses by month (descending by date within each bucket) and
  /// guarantees the current month is present even when empty.
  static Map<MonthPeriod, List<Expense>> groupByMonth(List<Expense> expenses) {
    final map = <MonthPeriod, List<Expense>>{};
    for (final e in expenses) {
      final month = MonthPeriod.fromDate(e.date);
      map.putIfAbsent(month, () => []).add(e);
    }
    for (final list in map.values) {
      list.sort((a, b) => b.date.compareTo(a.date));
    }
    map.putIfAbsent(MonthPeriod.current(), () => []);
    return map;
  }

  static MonthlySummary summarize(
    List<Expense> expenses,
    List<ExpenseCategory> categories,
    MonthPeriod month,
  ) {
    final elapsed =
        month.isCurrentMonth ? DateTime.now().day : month.daysInMonth;
    return _summarize(expenses, categories, elapsed);
  }

  /// Filters [expenses] by an inclusive date range and optional categories,
  /// sorted by date descending.
  static List<Expense> filterExpenses(
    List<Expense> expenses,
    ReportFilter filter,
  ) {
    final from = DateTime(filter.from.year, filter.from.month, filter.from.day);
    final to = DateTime(
        filter.to.year, filter.to.month, filter.to.day, 23, 59, 59, 999);

    return expenses.where((e) {
      if (e.date.isBefore(from) || e.date.isAfter(to)) return false;
      return filter.includesCategory(e.categoryId);
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Summarizes an arbitrary (already filtered) list of expenses. The daily
  /// average is spread over the inclusive number of days in [from]..[to].
  static MonthlySummary summarizeRange(
    List<Expense> expenses,
    List<ExpenseCategory> categories,
    DateTime from,
    DateTime to,
  ) {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    final days = end.difference(start).inDays + 1;
    return _summarize(expenses, categories, days);
  }

  static MonthlySummary _summarize(
    List<Expense> expenses,
    List<ExpenseCategory> categories,
    int elapsedDays,
  ) {
    if (expenses.isEmpty) return MonthlySummary.empty;

    var total = 0.0;
    final byCategory = <int, double>{};
    for (final e in expenses) {
      total += e.amount;
      byCategory[e.categoryId] = (byCategory[e.categoryId] ?? 0) + e.amount;
    }

    int? topId;
    var topAmount = 0.0;
    byCategory.forEach((id, amount) {
      if (amount > topAmount) {
        topAmount = amount;
        topId = id;
      }
    });

    ExpenseCategory? topCategory;
    if (topId != null) {
      for (final c in categories) {
        if (c.id == topId) {
          topCategory = c;
          break;
        }
      }
    }

    final dailyAverage = elapsedDays <= 0 ? 0.0 : total / elapsedDays;

    return MonthlySummary(
      total: total,
      dailyAverage: dailyAverage,
      count: expenses.length,
      topCategory: topCategory,
      topCategoryAmount: topAmount,
      byCategory: byCategory,
    );
  }
}
