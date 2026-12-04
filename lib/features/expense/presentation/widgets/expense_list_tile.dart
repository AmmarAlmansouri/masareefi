import 'package:flutter/material.dart';
import 'package:masareefi/core/utils/formatters.dart';
import 'package:masareefi/features/expense/domain/entities/expense.dart';
import 'package:masareefi/features/expense/domain/entities/expense_category.dart';

import 'category_avatar.dart';

/// A single transaction row. Supports swipe-to-delete and a popup menu.
class ExpenseListTile extends StatelessWidget {
  final Expense expense;
  final ExpenseCategory? category;
  final String currencyCode;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final Future<bool> Function() onConfirmDismiss;
  final VoidCallback onDismissed;

  const ExpenseListTile({
    super.key,
    required this.expense,
    required this.category,
    required this.currencyCode,
    required this.onTap,
    required this.onDelete,
    required this.onConfirmDismiss,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final note = expense.note;
    final subtitle = note == null || note.isEmpty
        ? Formatters.dateTime(expense.date)
        : '$note • ${Formatters.shortDate(expense.date)}';

    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => onConfirmDismiss(),
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(Icons.delete_rounded, color: theme.colorScheme.error),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          leading: CategoryAvatar(category: category),
          title: Text(category?.name ?? 'فئة',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle:
              Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formatters.currency(expense.amount, currencyCode),
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    Formatters.time(expense.date),
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert_rounded,
                    color: theme.colorScheme.onSurfaceVariant),
                onSelected: (value) {
                  if (value == 'edit') onTap();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('تعديل')),
                  PopupMenuItem(value: 'delete', child: Text('حذف')),
                ],
              ),
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
