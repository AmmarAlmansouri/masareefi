import 'package:flutter/material.dart';
import 'package:masareefi/core/constants/app_constants.dart';
import 'package:masareefi/features/expense/domain/entities/expense_category.dart';

/// Result of the category editor: a draft ready to be persisted.
typedef CategoryDraft = ({String name, int iconCodePoint, int colorValue});

/// Dialog to create or edit a category (name, color, icon).
class CategoryEditorDialog extends StatefulWidget {
  final ExpenseCategory? category;

  const CategoryEditorDialog({super.key, this.category});

  @override
  State<CategoryEditorDialog> createState() => _CategoryEditorDialogState();
}

class _CategoryEditorDialogState extends State<CategoryEditorDialog> {
  late final TextEditingController _nameController;
  late Color _selectedColor;
  late IconData _selectedIcon;

  @override
  void initState() {
    super.initState();
    final c = widget.category;
    _nameController = TextEditingController(text: c?.name ?? '');
    _selectedColor =
        c == null ? AppConstants.paletteColors.first : Color(c.colorValue);
    _selectedIcon = c == null
        ? AppConstants.paletteIcons.first
        : AppConstants.iconForCodePoint(c.iconCodePoint);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(
      context,
      (
        name: name,
        iconCodePoint: _selectedIcon.codePoint,
        colorValue: _selectedColor.value,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(widget.category == null ? 'إضافة فئة' : 'تعديل الفئة'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'اسم الفئة',
                prefixIcon: Icon(Icons.label_rounded),
              ),
            ),
            const SizedBox(height: 20),
            Text('اللون', style: theme.textTheme.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final color in AppConstants.paletteColors)
                  _colorChoice(color),
              ],
            ),
            const SizedBox(height: 20),
            Text('الأيقونة', style: theme.textTheme.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final icon in AppConstants.paletteIcons) _iconChoice(icon),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('حفظ'),
        ),
      ],
    );
  }

  Widget _colorChoice(Color color) {
    final selected = _selectedColor == color;
    return GestureDetector(
      onTap: () => setState(() => _selectedColor = color),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: selected ? Border.all(color: Colors.black, width: 3) : null,
        ),
        child: selected
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
            : null,
      ),
    );
  }

  Widget _iconChoice(IconData icon) {
    final selected = _selectedIcon == icon;
    return InkWell(
      onTap: () => setState(() => _selectedIcon = icon),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: selected
              ? _selectedColor.withOpacity(.2)
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: selected ? _selectedColor : null),
      ),
    );
  }
}
