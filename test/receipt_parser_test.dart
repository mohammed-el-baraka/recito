import 'package:flutter_test/flutter_test.dart';
import 'package:recito/services/receipt_parser.dart';

void main() {
  final fallback = DateTime(2026, 12, 16);

  group('ReceiptParser', () {
    test('extracts merchant, TOTAL, currency, and DD/MM/YYYY date from Moroccan receipt', () {
      const ocrText = '''
========================
MARJANE SUPERMARCHE
Tel: +212 522-456789
Date: 14/12/2026 18:42
------------------------
Lait Frais        12,50
Pain Complet       8,00
Huile Olive      125,00
SOUS-TOTAL       145,50
TOTAL TTC:       145,50 MAD
ESPECES          200,00
MONNAIE           54,50
Merci de votre visite!
''';

      final parsed = ReceiptParser.parse(ocrText, fallbackDate: fallback);

      expect(parsed.merchant, 'MARJANE SUPERMARCHE');
      expect(parsed.total, closeTo(145.50, 0.001));
      expect(parsed.date, DateTime(2026, 12, 14));
      expect(parsed.detectedCurrency, 'MAD');
    });

    test('prioritizes GRAND TOTAL / AMOUNT DUE over SUBTOTAL, TAX, and CHANGE', () {
      const ocrText = '''
FRESH MARKET CO.
03-15-2026
Avocados           \$6.50
Sourdough Bread    \$5.00
SUBTOTAL          \$11.50
TOTAL TAX          \$1.04
AMOUNT DUE        \$12.54
CASH TENDERED     \$20.00
CHANGE             \$7.46
''';

      final parsed = ReceiptParser.parse(ocrText, fallbackDate: fallback);

      expect(parsed.merchant, 'FRESH MARKET CO.');
      expect(parsed.total, closeTo(12.54, 0.001));
      expect(parsed.date, DateTime(2026, 3, 15));
      expect(parsed.detectedCurrency, 'USD');
    });

    test('supports SUM keyword, split-line total, EUR symbol, and YYYY-MM-DD date', () {
      const ocrText = '''
RECEIPT
Boulangerie Lumiere
2026-11-09
Croissant x2       3,60 €
Espresso           2,50 €
SUM
6,10 €
''';

      final parsed = ReceiptParser.parse(ocrText, fallbackDate: fallback);

      expect(parsed.merchant, 'Boulangerie Lumiere');
      expect(parsed.total, closeTo(6.10, 0.001));
      expect(parsed.date, DateTime(2026, 11, 9));
      expect(parsed.detectedCurrency, 'EUR');
    });

    test('handles US and EU thousands separators cleanly', () {
      const usOcr = '''
APPLE STORE
2026-10-01
Mac Mini          \$1,299.00
TOTAL             \$1,299.00
''';
      final usParsed = ReceiptParser.parse(usOcr, fallbackDate: fallback);
      expect(usParsed.total, closeTo(1299.00, 0.001));

      const euOcr = '''
CARREFOUR
01.10.2026
TV LED            2.499,90 MAD
TOTAL A PAYER     2.499,90 MAD
''';
      final euParsed = ReceiptParser.parse(euOcr, fallbackDate: fallback);
      expect(euParsed.total, closeTo(2499.90, 0.001));
      expect(euParsed.date, DateTime(2026, 10, 1));
    });

    test('falls back to largest currency-formatted number when no TOTAL keyword exists', () {
      const ocrText = '''
CORNER CAFE
12/08/2026
Latte             £3.80
Sandwich          £7.50
Pastry            £2.90
''';

      final parsed = ReceiptParser.parse(ocrText, fallbackDate: fallback);

      expect(parsed.merchant, 'CORNER CAFE');
      expect(parsed.total, closeTo(7.50, 0.001));
      expect(parsed.detectedCurrency, 'GBP');
      expect(parsed.date, DateTime(2026, 8, 12));
    });

    test('returns null total and fallback date when OCR has no valid amounts or dates', () {
      const ocrText = '''
***
THANK YOU
LOCAL HARDWARE SHOP
Cashier: Ali
Ref 987654321
''';

      final parsed = ReceiptParser.parse(ocrText, fallbackDate: fallback);

      expect(parsed.merchant, 'LOCAL HARDWARE SHOP');
      expect(parsed.total, isNull);
      expect(parsed.date, fallback);
      expect(parsed.detectedCurrency, isNull);
    });

    test('ignores invalid dates like 99/99/2026 and falls back safely', () {
      const ocrText = '''
PHARMACIE CENTRALE
Date: 99/99/2026
TOTAL 42.00 DH
''';

      final parsed = ReceiptParser.parse(ocrText, fallbackDate: fallback);

      expect(parsed.merchant, 'PHARMACIE CENTRALE');
      expect(parsed.total, closeTo(42.00, 0.001));
      expect(parsed.date, fallback);
      expect(parsed.detectedCurrency, 'MAD');
    });

    test('handles empty OCR text gracefully', () {
      final parsed = ReceiptParser.parse('   \n  ', fallbackDate: fallback);

      expect(parsed.merchant, '');
      expect(parsed.total, isNull);
      expect(parsed.date, fallback);
      expect(parsed.detectedCurrency, isNull);
    });
  });
}
