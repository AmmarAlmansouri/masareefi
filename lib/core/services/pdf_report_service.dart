import 'package:flutter/services.dart';
import 'package:masareefi/core/utils/formatters.dart';
import 'package:masareefi/features/expense/domain/entities/expense.dart';
import 'package:masareefi/features/expense/domain/entities/expense_category.dart';
import 'package:masareefi/features/expense/domain/entities/monthly_summary.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Builds a clean, Arabic/RTL monthly report as a PDF.
///
/// Note: an Arabic-capable TrueType font must be bundled under
/// `assets/fonts/` (see `assets/fonts/README.md`). The `pdf` package renders
/// Arabic correctly right-to-left when given such a font.
class PdfReportService {
  PdfReportService();

  Future<Uint8List> buildMonthlyReport({
    required String monthTitle,
    required MonthlySummary summary,
    required List<Expense> expenses,
    required List<ExpenseCategory> categories,
    required String currencyCode,
    String title = 'تقرير مصاريفي الشهري',
  }) async {
    final regular = await _font('assets/fonts/Cairo-Regular.ttf');
    final bold = await _font('assets/fonts/Cairo-Bold.ttf');

    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageTheme: const pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.all(32),
          textDirection: pw.TextDirection.rtl,
        ),
        build: (context) => [
          // -- Header ---------------------------------------------------------
          pw.Text(
            title,
            style: pw.TextStyle(
                font: bold, fontSize: 22, color: PdfColors.teal900),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            monthTitle,
            style: pw.TextStyle(
                font: regular, fontSize: 14, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 8),
          pw.Divider(color: PdfColors.grey400),
          pw.SizedBox(height: 16),

          // -- Summary cards --------------------------------------------------
          pw.Row(
            children: [
              _statCard(
                  'إجمالي المصروفات',
                  Formatters.currency(summary.total, currencyCode),
                  regular,
                  bold),
              _statCard(
                  'المعدل اليومي',
                  Formatters.currency(summary.dailyAverage, currencyCode),
                  regular,
                  bold),
              _statCard('عدد العمليات', '${summary.count}', regular, bold),
            ],
          ),
          pw.SizedBox(height: 16),

          // -- Top category ---------------------------------------------------
          if (summary.topCategory != null) ...[
            pw.Text(
              'أعلى فئة إنفاقًا: ${summary.topCategory!.name}',
              style: pw.TextStyle(font: bold, fontSize: 13),
            ),
            pw.SizedBox(height: 16),
          ],

          // -- Transactions table ---------------------------------------------
          pw.Text('تفاصيل المعاملات',
              style: pw.TextStyle(font: bold, fontSize: 16)),
          pw.SizedBox(height: 8),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey400, width: .5),
            columnWidths: const {
              0: pw.FlexColumnWidth(2),
              1: pw.FlexColumnWidth(2),
              2: pw.FlexColumnWidth(3),
              3: pw.FlexColumnWidth(2),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _cell('التاريخ', bold, bold: true),
                  _cell('الفئة', bold, bold: true),
                  _cell('الملاحظة', bold, bold: true),
                  _cell('المبلغ', bold, bold: true),
                ],
              ),
              for (final e in expenses)
                pw.TableRow(
                  children: [
                    _cell(Formatters.shortDate(e.date), regular),
                    _cell(_categoryName(e.categoryId, categories), regular),
                    _cell(e.note ?? '', regular),
                    _cell(Formatters.currency(e.amount, currencyCode), regular),
                  ],
                ),
            ],
          ),
          pw.SizedBox(height: 16),

          // -- Footer total ----------------------------------------------------
          pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: pw.Text(
              'الإجمالي: ${Formatters.currency(summary.total, currencyCode)}',
              style: pw.TextStyle(font: bold, fontSize: 14),
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }

  pw.Widget _statCard(
    String label,
    String value,
    pw.Font regular,
    pw.Font bold,
  ) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(10),
        margin: const pw.EdgeInsets.symmetric(horizontal: 4),
        decoration: pw.BoxDecoration(
          color: PdfColors.grey100,
          borderRadius: pw.BorderRadius.circular(8),
          border: pw.Border.all(color: PdfColors.grey300, width: .5),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              label,
              style: pw.TextStyle(
                  font: regular, fontSize: 10, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 6),
            pw.Text(value, style: pw.TextStyle(font: bold, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  pw.Widget _cell(String text, pw.Font font, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          font: bold ? font : font,
          fontSize: 10,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  String _categoryName(int id, List<ExpenseCategory> categories) {
    for (final c in categories) {
      if (c.id == id) return c.name;
    }
    return '—';
  }

  Future<pw.Font> _font(String path) async {
    try {
      final data = await rootBundle.load(path);
      return pw.Font.ttf(data);
    } catch (_) {
      throw StateError(
        'Arabic font not found at "$path". Add Cairo-Regular.ttf and '
        'Cairo-Bold.ttf to the assets/fonts/ folder.',
      );
    }
  }
}
