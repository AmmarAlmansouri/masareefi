import 'package:flutter/material.dart';
import 'package:masareefi/core/constants/app_constants.dart';
import 'package:masareefi/features/expense/domain/entities/expense_category.dart';

/// Maps raw code point / ARGB values stored in the DB back to Flutter types.
extension CategoryUiX on ExpenseCategory {
  IconData get icon => AppConstants.iconForCodePoint(iconCodePoint);

  Color get color => Color(colorValue);
}

/// Circular avatar showing a category icon tinted with the category color.
class CategoryAvatar extends StatelessWidget {
  final ExpenseCategory? category;
  final IconData? fallbackIcon;
  final Color? fallbackColor;
  final double radius;

  const CategoryAvatar({
    super.key,
    this.category,
    this.fallbackIcon,
    this.fallbackColor,
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    final color = category?.color ??
        fallbackColor ??
        Theme.of(context).colorScheme.primary;
    final icon = category?.icon ?? fallbackIcon ?? Icons.category_rounded;

    return CircleAvatar(
      radius: radius,
      backgroundColor: color.withOpacity(.16),
      child: Icon(icon, color: color, size: radius),
    );
  }
}
