import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class AddExpense {
  final ExpenseRepository _repository;

  AddExpense(this._repository);

  Future<void> call(Expense expense) => _repository.addExpense(expense);
}
