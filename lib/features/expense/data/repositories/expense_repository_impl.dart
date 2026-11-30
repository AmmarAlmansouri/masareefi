import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/expense_local_datasource.dart';

/// Concrete repository that delegates to the local data source.
class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseLocalDataSource _dataSource;

  ExpenseRepositoryImpl(this._dataSource);

  @override
  Stream<List<Expense>> watchAllExpenses() => _dataSource.watchAllExpenses();

  @override
  Future<void> addExpense(Expense expense) => _dataSource.addExpense(expense);

  @override
  Future<void> updateExpense(Expense expense) =>
      _dataSource.updateExpense(expense);

  @override
  Future<void> deleteExpense(int id) => _dataSource.deleteExpense(id);

  @override
  Stream<List<ExpenseCategory>> watchCategories() =>
      _dataSource.watchCategories();

  @override
  Future<ExpenseCategory?> getCategory(int id) => _dataSource.getCategory(id);

  @override
  Future<void> addCategory(ExpenseCategory category) =>
      _dataSource.addCategory(category);

  @override
  Future<void> updateCategory(ExpenseCategory category) =>
      _dataSource.updateCategory(category);

  @override
  Future<bool> deleteCategory(int id) async {
    final count = await _dataSource.countExpensesForCategory(id);
    if (count > 0) return false;
    await _dataSource.deleteCategory(id);
    return true;
  }
}
