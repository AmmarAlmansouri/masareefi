import 'package:drift/drift.dart';
import 'package:masareefi/core/database/app_database.dart' as db;
import 'package:masareefi/features/expense/domain/entities/expense.dart';
import 'package:masareefi/features/expense/domain/entities/expense_category.dart';

/// Local (Drift/SQLite) implementation of the expense data source.
class ExpenseLocalDataSource {
  final db.AppDatabase _database;

  ExpenseLocalDataSource(this._database);

  // -- Expenses ---------------------------------------------------------------

  Stream<List<Expense>> watchAllExpenses() => _database.watchAllExpenses().map(
        (rows) => rows.map(_toExpense).toList(),
      );

  Future<void> addExpense(Expense expense) =>
      _database.insertExpense(_toExpenseInsertCompanion(expense));

  Future<void> updateExpense(Expense expense) => _database.updateExpense(
        db.ExpensesCompanion(
          amount: Value(expense.amount),
          categoryId: Value(expense.categoryId),
          note: Value(expense.note),
          date: Value(expense.date),
        ),
        expense.id!,
      );

  Future<void> deleteExpense(int id) => _database.deleteExpense(id);

  // -- Categories -------------------------------------------------------------

  Stream<List<ExpenseCategory>> watchCategories() =>
      _database.watchAllCategories().map(
            (rows) => rows.map(_toCategory).toList(),
          );

  Future<ExpenseCategory?> getCategory(int id) async {
    final row = await _database.getCategory(id);
    return row == null ? null : _toCategory(row);
  }

  Future<void> addCategory(ExpenseCategory category) =>
      _database.insertCategory(_toCategoryInsertCompanion(category));

  Future<void> updateCategory(ExpenseCategory category) =>
      _database.updateCategory(
        db.CategoriesCompanion(
          name: Value(category.name),
          icon: Value(category.iconCodePoint),
          color: Value(category.colorValue),
          sortOrder: Value(category.sortOrder),
        ),
        category.id!,
      );

  Future<int> countExpensesForCategory(int id) =>
      _database.countExpensesForCategory(id);

  Future<void> deleteCategory(int id) => _database.deleteCategory(id);

  // -- Mapping ----------------------------------------------------------------

  Expense _toExpense(db.Expense row) => Expense(
        id: row.id,
        amount: row.amount,
        categoryId: row.categoryId,
        note: row.note,
        date: row.date,
        createdAt: row.createdAt,
      );

  ExpenseCategory _toCategory(db.Category row) => ExpenseCategory(
        id: row.id,
        name: row.name,
        iconCodePoint: row.icon,
        colorValue: row.color,
        isDefault: row.isDefault,
        sortOrder: row.sortOrder,
      );

  db.ExpensesCompanion _toExpenseInsertCompanion(Expense expense) =>
      db.ExpensesCompanion.insert(
        amount: expense.amount,
        categoryId: expense.categoryId,
        note: Value(expense.note),
        date: expense.date,
        createdAt: expense.createdAt,
      );

  db.CategoriesCompanion _toCategoryInsertCompanion(ExpenseCategory category) =>
      db.CategoriesCompanion.insert(
        name: category.name,
        icon: category.iconCodePoint,
        color: category.colorValue,
        isDefault: Value(category.isDefault),
        sortOrder: Value(category.sortOrder),
      );
}
