import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/aggregations/expense_aggregator.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/month_period.dart';
import '../../domain/entities/monthly_summary.dart';
import '../../domain/entities/report_filter.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/usecases/add_category_usecase.dart';
import '../../domain/usecases/add_expense_usecase.dart';
import '../../domain/usecases/delete_category_usecase.dart';
import '../../domain/usecases/delete_expense_usecase.dart';
import '../../domain/usecases/update_category_usecase.dart';
import '../../domain/usecases/update_expense_usecase.dart';
import 'expense_state.dart';

/// Drives the dashboard + CRUD flows. Subscribes to the repository streams and
/// keeps pre-aggregated month buckets so the UI can swipe instantly.
class ExpenseCubit extends Cubit<ExpenseState> {
  final ExpenseRepository _repository;

  late final AddExpense _addExpense;
  late final UpdateExpense _updateExpense;
  late final DeleteExpense _deleteExpense;
  late final AddCategory _addCategory;
  late final UpdateCategory _updateCategory;
  late final DeleteCategory _deleteCategory;

  List<Expense> _expenses = const [];
  List<ExpenseCategory> _categories = const [];

  StreamSubscription<List<Expense>>? _expenseSub;
  StreamSubscription<List<ExpenseCategory>>? _categorySub;

  ExpenseCubit(this._repository) : super(ExpenseState.initial()) {
    _addExpense = AddExpense(_repository);
    _updateExpense = UpdateExpense(_repository);
    _deleteExpense = DeleteExpense(_repository);
    _addCategory = AddCategory(_repository);
    _updateCategory = UpdateCategory(_repository);
    _deleteCategory = DeleteCategory(_repository);

    _expenseSub =
        _repository.watchAllExpenses().listen(_onExpenses, onError: _onError);
    _categorySub =
        _repository.watchCategories().listen(_onCategories, onError: _onError);
  }

  void _onExpenses(List<Expense> list) {
    _expenses = list;
    _recompute();
  }

  void _onCategories(List<ExpenseCategory> list) {
    _categories = list;
    _recompute();
  }

  void _onError(Object error, [StackTrace? stackTrace]) {
    if (!isClosed) {
      emit(state.copyWith(
          status: ExpenseStatus.failure, error: error.toString()));
    }
  }

  void _recompute() {
    final months = ExpenseAggregator.sortedMonths(_expenses);
    final byMonth = ExpenseAggregator.groupByMonth(_expenses);
    final summaries = <MonthPeriod, MonthlySummary>{
      for (final m in months)
        m: ExpenseAggregator.summarize(
          byMonth[m] ?? const [],
          _categories,
          m,
        ),
    };

    var selected = state.selectedMonth;
    if (!months.contains(selected)) {
      selected = months.isEmpty ? MonthPeriod.current() : months.first;
    }

    emit(state.copyWith(
      status: ExpenseStatus.loaded,
      expenses: _expenses,
      categories: _categories,
      months: months,
      expensesByMonth: byMonth,
      summaries: summaries,
      selectedMonth: selected,
    ));
  }

  // -- Month navigation -------------------------------------------------------

  void selectMonth(MonthPeriod month) {
    if (month == state.selectedMonth) return;
    emit(state.copyWith(selectedMonth: month));
  }

  void goToPreviousMonth() => selectMonth(state.selectedMonth.previous);

  void goToNextMonth() => selectMonth(state.selectedMonth.next);

  // -- Reports filters --------------------------------------------------------

  void setReportFilter(ReportFilter filter) {
    emit(state.copyWith(reportFilter: filter));
  }

  void resetReportFilters() {
    emit(state.copyWith(reportFilter: ReportFilter.currentMonth()));
  }

  // -- Expense mutations ------------------------------------------------------

  Future<void> addExpense({
    required double amount,
    required int categoryId,
    String? note,
    required DateTime date,
  }) async {
    await _addExpense(Expense(
      amount: amount,
      categoryId: categoryId,
      note: note,
      date: date,
      createdAt: DateTime.now(),
    ));
  }

  Future<void> updateExpense(Expense expense) => _updateExpense(expense);

  Future<void> deleteExpense(int id) => _deleteExpense(id);

  // -- Category mutations -----------------------------------------------------

  Future<void> addCategory({
    required String name,
    required int iconCodePoint,
    required int colorValue,
  }) async {
    await _addCategory(ExpenseCategory(
      name: name,
      iconCodePoint: iconCodePoint,
      colorValue: colorValue,
      isDefault: false,
      sortOrder: 99,
    ));
  }

  Future<void> updateCategory(ExpenseCategory category) =>
      _updateCategory(category);

  /// Returns `false` when the category still has expenses.
  Future<bool> deleteCategory(int id) => _deleteCategory(id);

  @override
  Future<void> close() {
    _expenseSub?.cancel();
    _categorySub?.cancel();
    return super.close();
  }
}
