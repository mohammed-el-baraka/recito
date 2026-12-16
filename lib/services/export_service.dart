import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../models/receipt.dart';
import '../utils/currency_formatter.dart';

/// Generates offline CSV and PDF monthly expense reports and triggers system share.
class ExportService {
  const ExportService();

  /// Builds RFC-4180 compliant CSV content for [receipts].
  String buildCsv(List<Receipt> receipts) {
    final buffer = StringBuffer();
    buffer.writeln('Date,Merchant,Category,Total,Currency,Notes');

    for (final receipt in receipts) {
      final dateStr = Receipt.formatIsoDate(receipt.date);
      final totalStr = receipt.total.toStringAsFixed(2);
      final fields = [
        _escapeCsv(dateStr),
        _escapeCsv(receipt.merchant),
        _escapeCsv(receipt.category.label),
        _escapeCsv(totalStr),
        _escapeCsv(receipt.currency),
        _escapeCsv(receipt.notes ?? ''),
      ];
      buffer.writeln(fields.join(','));
    }

    return buffer.toString();
  }

  String _escapeCsv(String value) {
    final needsQuotes =
        value.contains(',') || value.contains('"') || value.contains('\n') || value.contains('\r');
    if (!needsQuotes) return value;
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  /// Generates a clean A4 PDF monthly expense report as raw bytes.
  Future<Uint8List> buildPdfBytes(
    List<Receipt> receipts,
    int year,
    int month,
    String defaultCurrency,
  ) async {
    final doc = pw.Document(
      title: 'Recito Expense Report',
      author: 'Recito (100% Offline)',
    );

    final monthLabel = DateFormat('MMMM yyyy').format(DateTime(year, month));
    final generatedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    // Group totals by currency
    final totalsByCurrency = <String, double>{};
    final totalsByCategory = <ReceiptCategory, double>{};
    for (final r in receipts) {
      totalsByCurrency[r.currency] = (totalsByCurrency[r.currency] ?? 0) + r.total;
      totalsByCategory[r.category] = (totalsByCategory[r.category] ?? 0) + r.total;
    }

    final primaryCurrency = totalsByCurrency.containsKey(defaultCurrency) || totalsByCurrency.isEmpty
        ? defaultCurrency
        : totalsByCurrency.keys.first;
    final primaryTotal = totalsByCurrency[primaryCurrency] ?? 0.0;

    final slate = PdfColor.fromHex('#0F172A');
    final emerald = PdfColor.fromHex('#10B981');
    final muted = PdfColor.fromHex('#64748B');
    final border = PdfColor.fromHex('#E2E8F0');
    final softBg = PdfColor.fromHex('#F8FAFC');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        footer: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 12),
          decoration: pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: border, width: 0.8)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Generated offline by Recito on $generatedDate',
                style: pw.TextStyle(fontSize: 9, color: muted),
              ),
              pw.Text(
                'Page ${context.pageNumber} of ${context.pagesCount}',
                style: pw.TextStyle(fontSize: 9, color: muted),
              ),
            ],
          ),
        ),
        build: (context) => [
          // Header
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'RECITO',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: emerald,
                      letterSpacing: 1.5,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Monthly Expense Report',
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: slate,
                    ),
                  ),
                ],
              ),
              pw.Text(
                monthLabel,
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: muted,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 20),

          // Summary Box
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: softBg,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: border, width: 1),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'TOTAL SPENT',
                      style: pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                        color: muted,
                        letterSpacing: 1.0,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      CurrencyFormatter.format(primaryTotal, primaryCurrency),
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                        color: slate,
                      ),
                    ),
                    if (totalsByCurrency.length > 1)
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(top: 4),
                        child: pw.Text(
                          totalsByCurrency.entries
                              .where((e) => e.key != primaryCurrency)
                              .map((e) => '+ ${CurrencyFormatter.format(e.value, e.key)}')
                              .join('   '),
                          style: pw.TextStyle(fontSize: 9, color: muted),
                        ),
                      ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'RECEIPTS',
                      style: pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                        color: muted,
                        letterSpacing: 1.0,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '${receipts.length}',
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                        color: slate,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 18),

          // Category Breakdown
          if (totalsByCategory.isNotEmpty) ...[
            pw.Text(
              'Category Breakdown',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: slate,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Wrap(
              spacing: 10,
              runSpacing: 8,
              children: ReceiptCategory.values
                  .where((cat) => (totalsByCategory[cat] ?? 0) > 0)
                  .map((cat) {
                final amount = totalsByCategory[cat] ?? 0;
                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: border),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Text(
                    '${cat.label}: ${CurrencyFormatter.format(amount, primaryCurrency)}',
                    style: pw.TextStyle(fontSize: 10, color: slate),
                  ),
                );
              }).toList(),
            ),
            pw.SizedBox(height: 20),
          ],

          // Itemized Table
          pw.Text(
            'Receipts',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: slate,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: pw.BoxDecoration(color: slate),
            cellStyle: pw.TextStyle(fontSize: 10, color: slate),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            border: pw.TableBorder.all(color: border, width: 0.6),
            columnWidths: {
              0: const pw.FlexColumnWidth(1.5),
              1: const pw.FlexColumnWidth(3.0),
              2: const pw.FlexColumnWidth(1.6),
              3: const pw.FlexColumnWidth(1.8),
            },
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.centerLeft,
              3: pw.Alignment.centerRight,
            },
            headers: ['Date', 'Merchant', 'Category', 'Amount'],
            data: receipts
                .map(
                  (r) => [
                    Receipt.formatIsoDate(r.date),
                    r.merchant,
                    r.category.label,
                    CurrencyFormatter.format(r.total, r.currency),
                  ],
                )
                .toList(),
          ),
        ],
      ),
    );

    return doc.save();
  }

  /// Writes the CSV report to temp storage and opens the native share sheet.
  Future<void> exportMonthToCsv(
    List<Receipt> receipts,
    int year,
    int month,
  ) async {
    final csv = buildCsv(receipts);
    final monthTag = '$year-${month.toString().padLeft(2, '0')}';
    final tempDir = await getTemporaryDirectory();
    final filePath = p.join(tempDir.path, 'recito_expenses_$monthTag.csv');
    await File(filePath).writeAsString(csv);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath, mimeType: 'text/csv')],
        subject: 'Recito Expenses ($monthTag)',
        text: 'Monthly receipt expenses exported from Recito.',
      ),
    );
  }

  /// Writes the PDF report to temp storage and opens the native share sheet.
  Future<void> exportMonthToPdf(
    List<Receipt> receipts,
    int year,
    int month,
    String defaultCurrency,
  ) async {
    final bytes = await buildPdfBytes(receipts, year, month, defaultCurrency);
    final monthTag = '$year-${month.toString().padLeft(2, '0')}';
    final tempDir = await getTemporaryDirectory();
    final filePath = p.join(tempDir.path, 'recito_report_$monthTag.pdf');
    await File(filePath).writeAsBytes(bytes);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath, mimeType: 'application/pdf')],
        subject: 'Recito Expense Report ($monthTag)',
        text: 'Monthly expense report exported from Recito.',
      ),
    );
  }
}
