import 'package:equatable/equatable.dart';

import '../../domain/aggregations/expense_aggregator.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/month_period.dart';
import '../../domain/entities/monthly_summary.dart';
import '../../domain/entities/report_filter.dart';

enum ExpenseStatus { initial, loading, loaded, failure }

class ExpenseState extends Equatable {
  final ExpenseStatus status;
  final List<Expense> expenses;
  final List<ExpenseCategory> categories;

  /// Months available for navigation (descending), always includes current.
  final List<MonthPeriod> months;
  final Map<MonthPeriod, List<Expense>> expensesByMonth;
  final Map<MonthPeriod, MonthlySummary> summaries;

  final MonthPeriod selectedMonth;

  /// Filters applied to the reports section.
  final ReportFilter reportFilter;
  final String? error;

  const ExpenseState({
    required this.status,
    required this.expenses,
    required this.categories,
    required this.months,
    required this.expensesByMonth,
    required this.summaries,
    required this.selectedMonth,
    required this.reportFilter,
    this.error,
  });

  factory ExpenseState.initial() => ExpenseState(
        status: ExpenseStatus.loading,
        expenses: const [],
        categories: const [],
        months: const [],
        expensesByMonth: const {},
        summaries: const {},
        selectedMonth: MonthPeriod.current(),
        reportFilter: ReportFilter.currentMonth(),
      );

  List<Expense> get selectedExpenses =>
      expensesByMonth[selectedMonth] ?? const [];

  MonthlySummary get selectedSummary =>
      summaries[selectedMonth] ?? MonthlySummary.empty;

  /// Expenses matching the current report filters, date descending.
  List<Expense> get reportExpenses =>
      ExpenseAggregator.filterExpenses(expenses, reportFilter);

  MonthlySummary get reportSummary => ExpenseAggregator.summarizeRange(
        reportExpenses,
        categories,
        reportFilter.from,
        reportFilter.to,
      );

  ExpenseCategory? categoryById(int id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  ExpenseState copyWith({
    ExpenseStatus? status,
    List<Expense>? expenses,
    List<ExpenseCategory>? categories,
    List<MonthPeriod>? months,
    Map<MonthPeriod, List<Expense>>? expensesByMonth,
    Map<MonthPeriod, MonthlySummary>? summaries,
    MonthPeriod? selectedMonth,
    ReportFilter? reportFilter,
    String? error,
  }) {
    return ExpenseState(
      status: status ?? this.status,
      expenses: expenses ?? this.expenses,
      categories: categories ?? this.categories,
      months: months ?? this.months,
      expensesByMonth: expensesByMonth ?? this.expensesByMonth,
      summaries: summaries ?? this.summaries,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      reportFilter: reportFilter ?? this.reportFilter,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
        status,
        expenses,
        categories,
        months,
        expensesByMonth,
        summaries,
        selectedMonth,
        reportFilter,
        error,
      ];
}
