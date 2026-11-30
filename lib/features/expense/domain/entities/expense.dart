/// Domain entity representing a single expense transaction.
class Expense {
  final int? id;
  final double amount;
  final int categoryId;
  final String? note;
  final DateTime date;
  final DateTime createdAt;

  const Expense({
    this.id,
    required this.amount,
    required this.categoryId,
    this.note,
    required this.date,
    required this.createdAt,
  });

  Expense copyWith({
    int? id,
    double? amount,
    int? categoryId,
    String? note,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
