import 'expense_category.dart';

/// Aggregated statistics for a single month.
class MonthlySummary {
  final double total;

  /// Average spent per elapsed day of the month.
  final double dailyAverage;
  final int count;
  final ExpenseCategory? topCategory;
  final double topCategoryAmount;

  /// categoryId -> total amount (used by the pie chart).
  final Map<int, double> byCategory;

  const MonthlySummary({
    required this.total,
    required this.dailyAverage,
    required this.count,
    required this.topCategory,
    required this.topCategoryAmount,
    required this.byCategory,
  });

  static const MonthlySummary empty = MonthlySummary(
    total: 0,
    dailyAverage: 0,
    count: 0,
    topCategory: null,
    topCategoryAmount: 0,
    byCategory: {},
  );

  MonthlySummary copyWith({
    double? total,
    double? dailyAverage,
    int? count,
    ExpenseCategory? topCategory,
    double? topCategoryAmount,
    Map<int, double>? byCategory,
  }) {
    return MonthlySummary(
      total: total ?? this.total,
      dailyAverage: dailyAverage ?? this.dailyAverage,
      count: count ?? this.count,
      topCategory: topCategory ?? this.topCategory,
      topCategoryAmount: topCategoryAmount ?? this.topCategoryAmount,
      byCategory: byCategory ?? this.byCategory,
    );
  }
}
