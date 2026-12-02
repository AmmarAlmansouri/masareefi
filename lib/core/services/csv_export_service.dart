import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:masareefi/features/expense/domain/entities/expense.dart';
import 'package:masareefi/features/expense/domain/entities/expense_category.dart';

/// Builds CSV exports for spreadsheets.
class CsvExportService {
  CsvExportService();

  String buildMonthlyCsv({
    required List<Expense> expenses,
    required List<ExpenseCategory> categories,
    required String currencyCode,
  }) {
    final rows = <List<String>>[
      ['التاريخ', 'الفئة', 'الملاحظة', 'المبلغ ($currencyCode)'],
      for (final e in expenses)
        [
          DateFormat('yyyy-MM-dd HH:mm').format(e.date),
          _categoryName(e.categoryId, categories),
          e.note ?? '',
          e.amount.toStringAsFixed(2),
        ],
    ];

    // Prepend the UTF-8 byte order mark so spreadsheets (especially Excel)
    // detect the file as UTF-8 and render Arabic text correctly instead of
    // showing mojibake / "strange symbols".
    return '\uFEFF${const ListToCsvConverter().convert(rows)}';
  }

  String _categoryName(int id, List<ExpenseCategory> categories) {
    for (final c in categories) {
      if (c.id == id) return c.name;
    }
    return '—';
  }
}
