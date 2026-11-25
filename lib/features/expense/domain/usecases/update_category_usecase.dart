import '../entities/expense_category.dart';
import '../repositories/expense_repository.dart';

class UpdateCategory {
  final ExpenseRepository _repository;

  UpdateCategory(this._repository);

  Future<void> call(ExpenseCategory category) =>
      _repository.updateCategory(category);
}
