import '../repositories/expense_repository.dart';

class DeleteCategory {
  final ExpenseRepository _repository;

  DeleteCategory(this._repository);

  /// Returns `false` if the category still has expenses and cannot be deleted.
  Future<bool> call(int id) => _repository.deleteCategory(id);
}
