import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class WatchExpenses {
  final ExpenseRepository _repository;

  WatchExpenses(this._repository);

  Stream<List<Expense>> call() => _repository.watchAllExpenses();
}
