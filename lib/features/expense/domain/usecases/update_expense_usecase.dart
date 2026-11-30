import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class UpdateExpense {
  final ExpenseRepository _repository;

  UpdateExpense(this._repository);

  Future<void> call(Expense expense) => _repository.updateExpense(expense);
}
