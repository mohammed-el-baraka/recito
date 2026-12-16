/// Structured fields extracted from raw on-device OCR receipt text.
class ParsedReceipt {
  const ParsedReceipt({
    required this.merchant,
    required this.total,
    required this.date,
    required this.detectedCurrency,
    required this.rawText,
  });

  final String merchant;
  final double? total;
  final DateTime date;
  final String? detectedCurrency;
  final String rawText;
}
