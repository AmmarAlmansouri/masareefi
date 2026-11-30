import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:masareefi/core/utils/formatters.dart';
import 'package:masareefi/features/expense/domain/entities/expense_category.dart';
import 'package:masareefi/features/expense/domain/entities/monthly_summary.dart';

import 'category_avatar.dart';

/// Interactive pie chart (fl_chart) showing the spending breakdown per category.
class ExpensePieChart extends StatelessWidget {
  final MonthlySummary summary;
  final List<ExpenseCategory> categories;
  final String currencyCode;

  /// Shown in the empty-state card.
  final String emptyMessage;

  const ExpensePieChart({
    super.key,
    required this.summary,
    required this.categories,
    required this.currencyCode,
    this.emptyMessage = 'لا توجد مصروفات هذا الشهر بعد',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (summary.byCategory.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.pie_chart_rounded,
                  size: 48, color: theme.colorScheme.outline),
              const SizedBox(height: 12),
              Text(emptyMessage, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('توزيع المصروفات',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 40,
                  startDegreeOffset: -90,
                  sections: _sections(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ..._legend(context),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _sections() {
    final entries = summary.byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return [
      for (final entry in entries)
        PieChartSectionData(
          value: entry.value,
          color: _colorFor(entry.key),
          title: '${(entry.value / summary.total * 100).round()}%',
          radius: 56,
          titleStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
    ];
  }

  List<Widget> _legend(BuildContext context) {
    final entries = summary.byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return [
      for (final entry in entries)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _colorFor(entry.key),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(_nameFor(entry.key),
                    style: Theme.of(context).textTheme.bodyMedium),
              ),
              Text(
                Formatters.currency(entry.value, currencyCode),
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
    ];
  }

  Color _colorFor(int categoryId) {
    for (final c in categories) {
      if (c.id == categoryId) return c.color;
    }
    return Colors.grey;
  }

  String _nameFor(int categoryId) {
    for (final c in categories) {
      if (c.id == categoryId) return c.name;
    }
    return 'أخرى';
  }
}
