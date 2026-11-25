import 'package:flutter/material.dart';
import 'package:masareefi/core/utils/formatters.dart';
import 'package:masareefi/features/expense/domain/entities/month_period.dart';

/// Month navigation bar: title + arrows to move between months.
class MonthHeader extends StatelessWidget {
  final MonthPeriod month;
  final bool canGoNewer;
  final bool canGoOlder;
  final VoidCallback onNewer;
  final VoidCallback onOlder;

  const MonthHeader({
    super.key,
    required this.month,
    required this.canGoNewer,
    required this.canGoOlder,
    required this.onNewer,
    required this.onOlder,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      // RTL layout: the first child renders on the right, the last on the left.
      // Right arrow (>) = previous month, left arrow (<) = next month.
      child: Row(
        children: [
          IconButton(
            tooltip: 'الشهر السابق',
            onPressed: canGoOlder ? onOlder : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
          Expanded(
            child: Text(
              Formatters.monthYear(month.firstDay),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            tooltip: 'الشهر التالي',
            onPressed: canGoNewer ? onNewer : null,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
        ],
      ),
    );
  }
}
