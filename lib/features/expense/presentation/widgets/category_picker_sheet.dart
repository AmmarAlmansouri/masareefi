import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:masareefi/features/expense/domain/entities/expense_category.dart';
import 'package:masareefi/features/expense/presentation/cubit/expense_cubit.dart';
import 'package:masareefi/features/expense/presentation/cubit/expense_state.dart';

import 'category_avatar.dart';
import 'category_editor_dialog.dart';

/// Bottom sheet that lets the user pick a category (and add a new one inline).
Future<ExpenseCategory?> showCategoryPickerSheet(BuildContext context) {
  return showModalBottomSheet<ExpenseCategory>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      return BlocBuilder<ExpenseCubit, ExpenseState>(
        builder: (context, state) {
          final categories = state.categories;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'اختر الفئة',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: GridView.builder(
                      shrinkWrap: true,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                      ),
                      itemCount: categories.length + 1,
                      itemBuilder: (context, index) {
                        if (index == categories.length) {
                          return _AddCategoryTile(
                            onTap: () async {
                              final result = await showDialog<CategoryDraft>(
                                context: context,
                                builder: (_) => const CategoryEditorDialog(),
                              );
                              if (result != null && context.mounted) {
                                await context.read<ExpenseCubit>().addCategory(
                                      name: result.name,
                                      iconCodePoint: result.iconCodePoint,
                                      colorValue: result.colorValue,
                                    );
                              }
                            },
                          );
                        }

                        final category = categories[index];
                        return _CategoryTile(
                          category: category,
                          onTap: () => Navigator.pop(sheetContext, category),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _CategoryTile extends StatelessWidget {
  final ExpenseCategory category;
  final VoidCallback onTap;

  const _CategoryTile({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CategoryAvatar(category: category, radius: 26),
          const SizedBox(height: 6),
          Text(
            category.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _AddCategoryTile extends StatelessWidget {
  final VoidCallback onTap;

  const _AddCategoryTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: scheme.surfaceContainerHighest,
            child: Icon(Icons.add_rounded, color: scheme.primary),
          ),
          const SizedBox(height: 6),
          Text('إضافة فئة',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
