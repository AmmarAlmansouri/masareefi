import '../entities/expense.dart';
import '../entities/expense_category.dart';

/// Contract for expense persistence (implemented by the data layer).
abstract class ExpenseRepository {
  Stream<List<Expense>> watchAllExpenses();

  Future<void> addExpense(Expense expense);

  Future<void> updateExpense(Expense expense);

  Future<void> deleteExpense(int id);

  Stream<List<ExpenseCategory>> watchCategories();

  Future<ExpenseCategory?> getCategory(int id);

  Future<void> addCategory(ExpenseCategory category);

  Future<void> updateCategory(ExpenseCategory category);

  /// Deletes a category only if it has no linked expenses.
  /// Returns `false` when deletion is blocked.
  Future<bool> deleteCategory(int id);
}
