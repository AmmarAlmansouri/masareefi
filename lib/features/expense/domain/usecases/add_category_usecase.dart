import '../entities/expense_category.dart';
import '../repositories/expense_repository.dart';

class AddCategory {
  final ExpenseRepository _repository;

  AddCategory(this._repository);

  Future<void> call(ExpenseCategory category) =>
      _repository.addCategory(category);
}
