import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:recito/models/receipt.dart';
import 'package:recito/services/export_service.dart';

void main() {
  const exportService = ExportService();

  group('ExportService', () {
    test('buildCsv formats header and escapes commas and quotes per RFC-4180', () {
      final receipts = [
        Receipt(
          id: 1,
          merchant: 'Cafe "Atlas", Rabat',
          total: 42.5,
          currency: 'MAD',
          category: ReceiptCategory.food,
          date: DateTime(2026, 12, 16),
          notes: 'Coffee, croissant',
        ),
      ];

      final csv = exportService.buildCsv(receipts);
      final lines = csv.trim().split('\n');

      expect(lines.length, 2);
      expect(lines[0], 'Date,Merchant,Category,Total,Currency,Notes');
      expect(
        lines[1],
        '2026-12-16,"Cafe ""Atlas"", Rabat",Food,42.50,MAD,"Coffee, croissant"',
      );
    });

    test('buildPdfBytes generates a valid non-empty PDF document', () async {
      final receipts = [
        Receipt(
          id: 1,
          merchant: 'Marjane',
          total: 185.75,
          currency: 'MAD',
          category: ReceiptCategory.food,
          date: DateTime(2026, 12, 14),
        ),
        Receipt(
          id: 2,
          merchant: 'Shell',
          total: 200.00,
          currency: 'MAD',
          category: ReceiptCategory.transport,
          date: DateTime(2026, 12, 12),
        ),
      ];

      final bytes = await exportService.buildPdfBytes(receipts, 2026, 12, 'MAD');

      expect(bytes, isNotEmpty);
      final header = ascii.decode(bytes.sublist(0, 5));
      expect(header, '%PDF-');
    });
  });
}
