/// Domain entity representing an expense category.
///
/// Icon and color are kept as raw values (code point / ARGB int) so the domain
/// layer stays independent from Flutter's `IconData` and `Color` types.
class ExpenseCategory {
  final int? id;
  final String name;
  final int iconCodePoint;
  final int colorValue;
  final bool isDefault;
  final int sortOrder;

  const ExpenseCategory({
    this.id,
    required this.name,
    required this.iconCodePoint,
    required this.colorValue,
    required this.isDefault,
    required this.sortOrder,
  });

  ExpenseCategory copyWith({
    int? id,
    String? name,
    int? iconCodePoint,
    int? colorValue,
    bool? isDefault,
    int? sortOrder,
  }) {
    return ExpenseCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault ?? this.isDefault,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
