import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:masareefi/core/utils/formatters.dart';
import 'package:masareefi/features/expense/domain/entities/expense.dart';
import 'package:masareefi/features/expense/domain/entities/expense_category.dart';
import 'package:masareefi/features/expense/presentation/cubit/expense_cubit.dart';

import '../widgets/category_avatar.dart';
import '../widgets/category_picker_sheet.dart';

/// Screen to quickly add (or edit) an expense.
class AddEditExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddEditExpenseScreen({super.key, this.expense});

  @override
  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  ExpenseCategory? _category;
  late DateTime _date;
  bool _initialized = false;

  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    _amountController =
        TextEditingController(text: e == null ? '' : _trimAmount(e.amount));
    _noteController = TextEditingController(text: e?.note ?? '');
    _date = e?.date ?? DateTime.now();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final e = widget.expense;
      if (e != null) {
        _category =
            context.read<ExpenseCubit>().state.categoryById(e.categoryId);
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _trimAmount(double amount) {
    return amount == amount.roundToDouble()
        ? amount.toInt().toString()
        : amount.toString();
  }

  Future<void> _pickCategory() async {
    final category = await showCategoryPickerSheet(context);
    if (category != null) {
      setState(() => _category = category);
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null) return;
    if (!mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
    );

    if (!mounted) return;
    setState(() {
      _date = time == null
          ? DateTime(date.year, date.month, date.day, _date.hour, _date.minute)
          : DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      _showMessage('أدخل مبلغًا صحيحًا');
      return;
    }

    final category = _category;
    if (category == null || category.id == null) {
      _showMessage('اختر فئة المصروف');
      return;
    }

    final note = _noteController.text.trim();
    final cubit = context.read<ExpenseCubit>();

    if (_isEditing) {
      await cubit.updateExpense(widget.expense!.copyWith(
        amount: amount,
        categoryId: category.id!,
        note: note.isEmpty ? null : note,
        date: _date,
      ));
    } else {
      await cubit.addExpense(
        amount: amount,
        categoryId: category.id!,
        note: note.isEmpty ? null : note,
        date: _date,
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'تعديل المصروف' : 'إضافة مصروف'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _amountController,
              autofocus: !_isEditing,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'المبلغ',
                prefixIcon: Icon(Icons.payments_rounded),
              ),
            ),
            const SizedBox(height: 16),

            // Category selector
            InkWell(
              onTap: _pickCategory,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'الفئة',
                  prefixIcon: Icon(Icons.category_rounded),
                ),
                child: Row(
                  children: [
                    if (_category != null) ...[
                      CategoryAvatar(category: _category, radius: 18),
                      const SizedBox(width: 12),
                      Text(_category!.name, style: theme.textTheme.bodyLarge),
                    ] else
                      Text('اختر الفئة',
                          style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                    const Spacer(),
                    const Icon(Icons.chevron_left_rounded),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _noteController,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'ملاحظة (اختياري)',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 16),

            // Date & time
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month_rounded),
                    label: Text(Formatters.shortDate(_date)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.access_time_rounded),
                    label: Text(Formatters.time(_date)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(_isEditing ? 'حفظ التعديلات' : 'حفظ المصروف'),
            ),
          ],
        ),
      ),
    );
  }
}
