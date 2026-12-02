import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:masareefi/core/services/csv_export_service.dart';
import 'package:masareefi/core/services/pdf_report_service.dart';
import 'package:masareefi/features/expense/domain/entities/expense.dart';
import 'package:masareefi/features/expense/domain/entities/expense_category.dart';
import 'package:masareefi/features/expense/domain/entities/monthly_summary.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('ar');
  });

  const categories = [
    ExpenseCategory(
      id: 1,
      name: 'مأكولات',
      iconCodePoint: 0,
      colorValue: 0,
      isDefault: true,
      sortOrder: 0,
    ),
  ];

  final expenses = [
    Expense(
      amount: 12.5,
      categoryId: 1,
      note: 'غداء',
      date: DateTime(2026, 11, 12, 14, 30),
      createdAt: DateTime(2026, 11, 12, 14, 30),
    ),
  ];

  group('CsvExportService', () {
    test('prepends a UTF-8 BOM so Excel renders Arabic correctly', () {
      final csv = CsvExportService().buildMonthlyCsv(
        expenses: expenses,
        categories: categories,
        currencyCode: 'YER',
      );

      expect(csv.codeUnitAt(0), 0xFEFF);
      expect(csv, contains('التاريخ'));
      expect(csv, contains('مأكولات'));
      expect(csv, contains('غداء'));
    });

    test('encodes as UTF-8 with the BOM bytes at the start', () {
      final csv = CsvExportService().buildMonthlyCsv(
        expenses: expenses,
        categories: categories,
        currencyCode: 'YER',
      );

      final bytes = utf8.encode(csv);
      expect(bytes.sublist(0, 3), [0xEF, 0xBB, 0xBF]);
    });
  });

  group('PdfReportService', () {
    test('builds a valid PDF with the bundled Arabic fonts', () async {
      final bytes = await PdfReportService().buildMonthlyReport(
        monthTitle: 'نوفمبر 2026',
        summary: MonthlySummary(
          total: 12.5,
          dailyAverage: 12.5,
          count: 1,
          topCategory: categories.first,
          topCategoryAmount: 12.5,
          byCategory: const {1: 12.5},
        ),
        expenses: expenses,
        categories: categories,
        currencyCode: 'YER',
      );

      expect(String.fromCharCodes(bytes.sublist(0, 5)), '%PDF-');
      expect(bytes.length, greaterThan(1000));
    });
  });
}
