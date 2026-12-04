import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:masareefi/core/services/csv_export_service.dart';
import 'package:masareefi/core/services/export_service.dart';
import 'package:masareefi/core/services/pdf_report_service.dart';
import 'package:masareefi/core/utils/formatters.dart';
import 'package:masareefi/features/expense/domain/entities/expense.dart';
import 'package:masareefi/features/expense/domain/entities/expense_category.dart';
import 'package:masareefi/features/expense/domain/entities/report_filter.dart';
import 'package:masareefi/features/expense/presentation/cubit/expense_cubit.dart';
import 'package:masareefi/features/expense/presentation/cubit/expense_state.dart';
import 'package:masareefi/features/settings/presentation/cubit/settings_cubit.dart';

import '../widgets/category_avatar.dart';
import '../widgets/empty_state.dart';
import '../widgets/expense_pie_chart.dart';
import '../widgets/summary_cards.dart';

/// Reports section: filter expenses by date range and categories, view the
/// summary + breakdown, and export the filtered result to PDF/CSV.
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التقارير'),
        actions: [
          IconButton(
            tooltip: 'إعادة تعيين الفلاتر',
            icon: const Icon(Icons.filter_alt_off_rounded),
            onPressed: () => context.read<ExpenseCubit>().resetReportFilters(),
          ),
        ],
      ),
      body: BlocBuilder<ExpenseCubit, ExpenseState>(
        builder: (context, state) {
          final currencyCode =
              context.watch<SettingsCubit>().state.currencyCode;
          final cubit = context.read<ExpenseCubit>();
          final filter = state.reportFilter;
          final summary = state.reportSummary;
          final expenses = state.reportExpenses;
          final theme = Theme.of(context);

          return Column(
            children: [
              _FilterPanel(
                filter: filter,
                categories: state.categories,
                expenses: state.expenses,
                onDateRange: (range) => cubit.setReportFilter(filter.copyWith(
                  from: range.start,
                  to: range.end,
                )),
                onPreset: (preset) => cubit.setReportFilter(filter.copyWith(
                  from: preset.from,
                  to: preset.to,
                )),
                onToggleCategory: (categoryId) {
                  final ids = {...filter.categoryIds};
                  if (categoryId == null) {
                    ids.clear();
                  } else if (ids.contains(categoryId)) {
                    ids.remove(categoryId);
                  } else {
                    ids.add(categoryId);
                  }
                  cubit.setReportFilter(filter.copyWith(categoryIds: ids));
                },
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      _periodLabel(filter),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    SummaryCards(
                      summary: summary,
                      currencyCode: currencyCode,
                      totalLabel: 'إجمالي الفترة',
                    ),
                    const SizedBox(height: 16),
                    ExpensePieChart(
                      summary: summary,
                      categories: state.categories,
                      currencyCode: currencyCode,
                      emptyMessage: 'لا توجد مصروفات ضمن هذه الفلاتر',
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'المعاملات',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (expenses.isEmpty)
                      const EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'لا توجد مصروفات',
                        subtitle: 'جرّب تغيير الفترة أو الفئات',
                      )
                    else
                      for (final expense in expenses)
                        _ExpenseRow(
                          expense: expense,
                          category: state.categoryById(expense.categoryId),
                          currencyCode: currencyCode,
                        ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      icon: const Icon(Icons.picture_as_pdf_rounded),
                      label: const Text('تصدير تقرير PDF'),
                      onPressed: expenses.isEmpty
                          ? null
                          : () => _exportPdf(context, state, currencyCode),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.table_chart_rounded),
                      label: const Text('تصدير CSV'),
                      onPressed: expenses.isEmpty
                          ? null
                          : () => _exportCsv(context, state, currencyCode),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _periodLabel(ReportFilter filter) {
    if (filter.from.year == filter.to.year &&
        filter.from.month == filter.to.month) {
      return Formatters.monthYear(filter.from);
    }
    return '${Formatters.shortDate(filter.from)} — ${Formatters.shortDate(filter.to)}';
  }

  Future<void> _exportPdf(
    BuildContext context,
    ExpenseState state,
    String currencyCode,
  ) async {
    try {
      final bytes = await PdfReportService().buildMonthlyReport(
        title: 'تقرير مصاريفي',
        monthTitle: _periodLabel(state.reportFilter),
        summary: state.reportSummary,
        expenses: state.reportExpenses,
        categories: state.categories,
        currencyCode: currencyCode,
      );
      await ExportService().sharePdf(bytes, 'masareefi_report.pdf');
    } catch (e) {
      if (!context.mounted) return;
      _showError(context, e);
    }
  }

  Future<void> _exportCsv(
    BuildContext context,
    ExpenseState state,
    String currencyCode,
  ) async {
    try {
      final csv = CsvExportService().buildMonthlyCsv(
        expenses: state.reportExpenses,
        categories: state.categories,
        currencyCode: currencyCode,
      );
      await ExportService().shareCsv(csv, 'masareefi_report.csv');
    } catch (e) {
      if (!context.mounted) return;
      _showError(context, e);
    }
  }

  void _showError(BuildContext context, Object error) {
    final message = error is StateError ? error.message : error.toString();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _DatePreset {
  final String label;
  final DateTime from;
  final DateTime to;

  const _DatePreset(this.label, this.from, this.to);
}

class _FilterPanel extends StatelessWidget {
  final ReportFilter filter;
  final List<ExpenseCategory> categories;
  final List<Expense> expenses;
  final ValueChanged<DateTimeRange> onDateRange;
  final ValueChanged<_DatePreset> onPreset;
  final ValueChanged<int?> onToggleCategory;

  const _FilterPanel({
    required this.filter,
    required this.categories,
    required this.expenses,
    required this.onDateRange,
    required this.onPreset,
    required this.onToggleCategory,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _PeriodSelect(
              filter: filter,
              expenses: expenses,
              onPreset: onPreset,
              onDateRange: onDateRange,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _CategoryMultiSelect(
              filter: filter,
              categories: categories,
              onToggleCategory: onToggleCategory,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact single-select for the report date range. Shows the current period
/// in a dropdown-style button with quick presets plus a custom range option.
class _PeriodSelect extends StatelessWidget {
  final ReportFilter filter;
  final List<Expense> expenses;
  final ValueChanged<_DatePreset> onPreset;
  final ValueChanged<DateTimeRange> onDateRange;

  const _PeriodSelect({
    required this.filter,
    required this.expenses,
    required this.onPreset,
    required this.onDateRange,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final presets = _presets();
    _DatePreset? selectedPreset;
    for (final preset in presets) {
      if (_matches(preset)) {
        selectedPreset = preset;
        break;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'الفترة',
          style: theme.textTheme.labelLarge
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 6),
        MenuAnchor(
          menuChildren: [
            for (final preset in presets)
              MenuItemButton(
                onPressed: () => onPreset(preset),
                trailingIcon:
                    _matches(preset) ? const Icon(Icons.check_rounded) : null,
                child: Text(preset.label),
              ),
            MenuItemButton(
              onPressed: () => _pickDateRange(context),
              trailingIcon: selectedPreset == null
                  ? const Icon(Icons.check_rounded)
                  : null,
              child: const Text('مخصص'),
            ),
          ],
          builder: (context, controller, child) {
            return OutlinedButton.icon(
              onPressed: () {
                if (controller.isOpen) {
                  controller.close();
                } else {
                  controller.open();
                }
              },
              icon: const Icon(Icons.date_range_rounded),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      selectedPreset?.label ?? _rangeLabel(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  String _rangeLabel() =>
      '${Formatters.shortDate(filter.from)} — ${Formatters.shortDate(filter.to)}';

  bool _matches(_DatePreset preset) =>
      _sameDay(filter.from, preset.from) && _sameDay(filter.to, preset.to);

  Future<void> _pickDateRange(BuildContext context) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(
        start: filter.from,
        end: filter.to,
      ),
    );
    if (range != null) onDateRange(range);
  }

  List<_DatePreset> _presets() {
    final now = DateTime.now();
    final thisMonthStart = DateTime(now.year, now.month, 1);
    final thisMonthEnd = DateTime(now.year, now.month + 1, 0);
    final lastMonthStart = DateTime(now.year, now.month - 1, 1);
    final lastMonthEnd = DateTime(now.year, now.month, 0);
    final threeMonthsStart = DateTime(now.year, now.month - 2, 1);
    final yearStart = DateTime(now.year, 1, 1);
    final yearEnd = DateTime(now.year, 12, 31);

    // "All time" spans from the earliest recorded expense to today.
    DateTime earliest = now;
    for (final expense in expenses) {
      if (expense.date.isBefore(earliest)) earliest = expense.date;
    }
    final allStart = DateTime(earliest.year, earliest.month, earliest.day);
    final allEnd = DateTime(now.year, now.month, now.day);

    return [
      _DatePreset('هذا الشهر', thisMonthStart, thisMonthEnd),
      _DatePreset('الشهر الماضي', lastMonthStart, lastMonthEnd),
      _DatePreset('آخر 3 أشهر', threeMonthsStart, thisMonthEnd),
      _DatePreset('هذه السنة', yearStart, yearEnd),
      _DatePreset('الكل', allStart, allEnd),
    ];
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

/// Compact multi-select for the report category filter. Keeps the filter panel
/// small by showing the current selection in a dropdown-style button instead of
/// a wrapping list of chips.
class _CategoryMultiSelect extends StatelessWidget {
  final ReportFilter filter;
  final List<ExpenseCategory> categories;
  final ValueChanged<int?> onToggleCategory;

  const _CategoryMultiSelect({
    required this.filter,
    required this.categories,
    required this.onToggleCategory,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'الفئات',
          style: theme.textTheme.labelLarge
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 6),
        MenuAnchor(
          menuChildren: [
            CheckboxMenuButton(
              value: !filter.hasCategoryFilter,
              closeOnActivate: false,
              onChanged: (_) => onToggleCategory(null),
              child: const Text('الكل'),
            ),
            for (final category in categories)
              CheckboxMenuButton(
                value: filter.includesCategory(category.id ?? -1),
                closeOnActivate: false,
                onChanged: (_) => onToggleCategory(category.id),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CategoryAvatar(category: category, radius: 10),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          builder: (context, controller, child) {
            return OutlinedButton.icon(
              onPressed: () {
                if (controller.isOpen) {
                  controller.close();
                } else {
                  controller.open();
                }
              },
              icon: const Icon(Icons.category_rounded),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      _label(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  String _label() {
    if (filter.categoryIds.isEmpty) return 'الكل';
    if (filter.categoryIds.length == 1) {
      final id = filter.categoryIds.first;
      for (final category in categories) {
        if (category.id == id) return category.name;
      }
    }
    return '${filter.categoryIds.length} فئات';
  }
}

class _ExpenseRow extends StatelessWidget {
  final Expense expense;
  final ExpenseCategory? category;
  final String currencyCode;

  const _ExpenseRow({
    required this.expense,
    required this.category,
    required this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CategoryAvatar(category: category),
        title: Text(category?.name ?? 'فئة',
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(Formatters.dateTime(expense.date)),
        trailing: Text(
          Formatters.currency(expense.amount, currencyCode),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
