import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:masareefi/features/expense/domain/entities/expense_category.dart';
import 'package:masareefi/features/expense/presentation/cubit/expense_cubit.dart';
import 'package:masareefi/features/expense/presentation/cubit/expense_state.dart';

import '../widgets/category_avatar.dart';
import '../widgets/category_editor_dialog.dart';

/// Manage categories: add custom ones, edit or delete them.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الفئات')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _create(context),
        tooltip: 'إضافة فئة',
        child: const Icon(Icons.add_rounded),
      ),
      body: BlocBuilder<ExpenseCubit, ExpenseState>(
        builder: (context, state) {
          final categories = state.categories;

          if (categories.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final category = categories[index];
              return Card(
                child: ListTile(
                  leading: CategoryAvatar(category: category),
                  title: Text(category.name),
                  subtitle: Text(
                    category.isDefault ? 'فئة أساسية' : 'فئة مخصصة',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') _edit(context, category);
                      if (value == 'delete') _delete(context, category);
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(category.isDefault ? 'تعديل' : 'تعديل'),
                      ),
                      if (!category.isDefault)
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('حذف'),
                        ),
                    ],
                  ),
                  onTap: () => _edit(context, category),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _create(BuildContext context) async {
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
  }

  Future<void> _edit(BuildContext context, ExpenseCategory category) async {
    final result = await showDialog<CategoryDraft>(
      context: context,
      builder: (_) => CategoryEditorDialog(category: category),
    );
    if (result != null && context.mounted) {
      await context.read<ExpenseCubit>().updateCategory(category.copyWith(
            name: result.name,
            iconCodePoint: result.iconCodePoint,
            colorValue: result.colorValue,
          ));
    }
  }

  Future<void> _delete(BuildContext context, ExpenseCategory category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الفئة'),
        content: const Text('هل أنت متأكد من حذف هذه الفئة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed != true || category.id == null || !context.mounted) return;

    final deleted =
        await context.read<ExpenseCubit>().deleteCategory(category.id!);

    if (!deleted && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا يمكن حذف فئة تحتوي على مصروفات'),
        ),
      );
    }
  }
}
