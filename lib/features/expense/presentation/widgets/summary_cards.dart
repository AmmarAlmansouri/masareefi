import 'package:flutter/material.dart';
import 'package:masareefi/core/utils/formatters.dart';
import 'package:masareefi/features/expense/domain/entities/monthly_summary.dart';

import 'category_avatar.dart';

/// Row of summary cards: total spent, daily average and top category.
class SummaryCards extends StatelessWidget {
  final MonthlySummary summary;
  final String currencyCode;

  /// Label for the total card, e.g. "إجمالي الشهر" or "إجمالي الفترة".
  final String totalLabel;

  const SummaryCards({
    super.key,
    required this.summary,
    required this.currencyCode,
    this.totalLabel = 'إجمالي الشهر',
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _SummaryCard(
            label: totalLabel,
            value: Formatters.currency(summary.total, currencyCode),
            icon: Icons.wallet_rounded,
            color: scheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryCard(
            label: 'المعدل اليومي',
            value: Formatters.currency(summary.dailyAverage, currencyCode),
            icon: Icons.trending_up_rounded,
            color: scheme.tertiary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryCard(
            label: 'أعلى فئة',
            value: summary.topCategory?.name ?? '—',
            icon: summary.topCategory?.icon ?? Icons.category_rounded,
            color: summary.topCategory?.color ?? scheme.secondary,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
