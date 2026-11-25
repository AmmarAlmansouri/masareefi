import '../entities/expense_category.dart';
import '../repositories/expense_repository.dart';

class WatchCategories {
  final ExpenseRepository _repository;

  WatchCategories(this._repository);

  Stream<List<ExpenseCategory>> call() => _repository.watchCategories();
}
