import '../models/parsed_receipt.dart';

/// Pure-Dart heuristic & regex parser that extracts merchant, total, date,
/// and currency from raw on-device ML Kit OCR receipt text.
abstract final class ReceiptParser {
  static final RegExp _separatorOnlyRegex = RegExp(r'^[\s\-_=*~.•·|+/\\:]+$');
  static final RegExp _mostlyPunctuationOrDigitsRegex =
      RegExp(r'^[\d\s\W]+$');
  static final RegExp _phoneLikeRegex =
      RegExp(r'(?:\+?\d[\d\s\-().]{6,}\d|\bTEL\b|\bFAX\b|\bPHONE\b)', caseSensitive: false);
  static final RegExp _genericHeaderRegex = RegExp(
    r'^(?:RECEIPT|INVOICE|TICKET|TAX\s+INVOICE|SALES\s+RECEIPT|CUSTOMER\s+COPY|MERCHANT\s+COPY|DUPLICATE|WELCOME|THANK\s+YOU|MERCI|BONJOUR|CASH\s+RECEIPT)$',
    caseSensitive: false,
  );
  static final RegExp _dateLikeLineRegex = RegExp(
    r'^\d{1,4}[-/.]\d{1,2}[-/.]\d{1,4}(?:\s+\d{1,2}:\d{2}(?::\d{2})?)?$',
  );

  // Total keyword tiers (strongest to general)
  static final RegExp _strongTotalKeywordRegex = RegExp(
    r'\b(?:GRAND\s+TOTAL|NET\s+TOTAL|TOTAL\s+DUE|AMOUNT\s+DUE|BALANCE\s+DUE|TOTAL\s+TTC|TOTAL\s+[AÀ]\s+PAYER|NET\s+[AÀ]\s+PAYER|MONTANT\s+TOTAL)\b',
    caseSensitive: false,
  );
  static final RegExp _generalTotalKeywordRegex = RegExp(
    r'\b(?:TOTAL|SUM|TO\s+PAY|PAYABLE|AMOUNT\s+PAYABLE|MONTANT)\b',
    caseSensitive: false,
  );
  static final RegExp _excludedTotalLineRegex = RegExp(
    r'\b(?:SUB\s*-?\s*TOTAL|TOTAL\s+TAX|TOTAL\s+VAT|TOTAL\s+TVA|TOTAL\s+ITEMS|TOTAL\s+QTY|TOTAL\s+SAVINGS|TOTAL\s+DISCOUNT|DISCOUNT|SAVINGS|CHANGE|CASH\s+TENDERED|TENDERED|PAID\s+CASH|CARD\s+NUMBER)\b',
    caseSensitive: false,
  );

  // Date patterns
  static final RegExp _isoDateRegex =
      RegExp(r'\b(20\d{2})[-/.](\d{1,2})[-/.](\d{1,2})\b');
  static final RegExp _slashOrDotDateRegex =
      RegExp(r'\b(\d{1,2})[/.](\d{1,2})[/.](\d{2,4})\b');
  static final RegExp _dashDateRegex =
      RegExp(r'\b(\d{1,2})-(\d{1,2})-(\d{2,4})\b');
  static final RegExp _namedMonthDayFirstRegex = RegExp(
    r'\b(\d{1,2})\s+(jan|feb|mar|apr|may|jun|jul|aug|sep|sept|oct|nov|dec)[a-z]*[,\s]+(20\d{2})\b',
    caseSensitive: false,
  );
  static final RegExp _namedMonthMonthFirstRegex = RegExp(
    r'\b(jan|feb|mar|apr|may|jun|jul|aug|sep|sept|oct|nov|dec)[a-z]*\s+(\d{1,2})(?:st|nd|rd|th)?[,\s]+(20\d{2})\b',
    caseSensitive: false,
  );

  // Number & currency patterns
  static final RegExp _currencyMarkerRegex = RegExp(
    r'(?:\$|€|£|\b(?:MAD|DHS?|USD|EUR|GBP|CAD|CHF|AED|SAR)\b)',
    caseSensitive: false,
  );
  static final RegExp _amountCandidateRegex = RegExp(
    r'(?:(?:\$|€|£)\s*)?\d{1,3}(?:[.,\s]\d{3})*(?:[.,]\d{1,2})?(?:\s*(?:\$|€|£|MAD|DHS?|USD|EUR|GBP|CAD|CHF|AED|SAR)\b)?',
    caseSensitive: false,
  );
  static final RegExp _timePatternRegex = RegExp(r'\b\d{1,2}:\d{2}(?::\d{2})?\b');

  static const Map<String, int> _monthMap = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'sept': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  /// Parses raw OCR [rawText] into a [ParsedReceipt].
  static ParsedReceipt parse(String rawText, {DateTime? fallbackDate}) {
    final now = fallbackDate ?? DateTime.now();
    final safeFallbackDate = DateTime(now.year, now.month, now.day);

    final lines = rawText
        .split(RegExp(r'\r?\n'))
        .map((line) => line.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final merchant = _extractMerchant(lines, rawText);
    final total = _extractTotal(lines);
    final date = _extractDate(lines) ?? safeFallbackDate;
    final detectedCurrency = _detectCurrency(rawText);

    return ParsedReceipt(
      merchant: merchant,
      total: total,
      date: date,
      detectedCurrency: detectedCurrency,
      rawText: rawText,
    );
  }

  static String _extractMerchant(List<String> lines, String rawText) {
    if (lines.isEmpty || rawText.trim().isEmpty) {
      return '';
    }

    final scanLimit = lines.length < 6 ? lines.length : 6;
    for (var i = 0; i < scanLimit; i++) {
      final line = lines[i];
      if (line.length < 2) continue;
      if (_separatorOnlyRegex.hasMatch(line)) continue;
      if (_genericHeaderRegex.hasMatch(line)) continue;
      if (_dateLikeLineRegex.hasMatch(line)) continue;
      if (_phoneLikeRegex.hasMatch(line)) continue;
      if (_mostlyPunctuationOrDigitsRegex.hasMatch(line)) continue;
      // Require at least 2 letters so stray OCR artifacts like "12 x" aren't picked
      if (RegExp(r'[A-Za-zÀ-ÖØ-öø-ÿ]').allMatches(line).length < 2) continue;

      return line.length > 60 ? line.substring(0, 60).trim() : line;
    }

    return 'Unknown Merchant';
  }

  static double? _extractTotal(List<String> lines) {
    if (lines.isEmpty) return null;

    double? bestStrongTotal;
    double? bestGeneralTotal;

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (_excludedTotalLineRegex.hasMatch(line)) continue;

      final isStrong = _strongTotalKeywordRegex.hasMatch(line);
      final isGeneral = !isStrong && _generalTotalKeywordRegex.hasMatch(line);
      if (!isStrong && !isGeneral) continue;

      var candidates = _extractAmountsFromLine(line);
      // Handle split-line totals where the label is on line i and amount on line i + 1
      if (candidates.isEmpty && i + 1 < lines.length) {
        final nextLine = lines[i + 1];
        if (!_excludedTotalLineRegex.hasMatch(nextLine)) {
          candidates = _extractAmountsFromLine(nextLine);
        }
      }

      if (candidates.isEmpty) continue;
      final amount = candidates.last.value;

      if (isStrong) {
        bestStrongTotal = amount;
      } else {
        bestGeneralTotal = amount;
      }
    }

    if (bestStrongTotal != null) return bestStrongTotal;
    if (bestGeneralTotal != null) return bestGeneralTotal;

    // Fallback: pick largest plausible currency-formatted or decimal amount
    final allCandidates = <_AmountCandidate>[];
    for (final line in lines) {
      if (_excludedTotalLineRegex.hasMatch(line)) continue;
      allCandidates.addAll(_extractAmountsFromLine(line));
    }

    if (allCandidates.isEmpty) return null;

    // Prefer candidates with explicit currency markers or 2 decimal places
    final strongFormatted = allCandidates
        .where((c) => c.hasCurrencyMarker || c.hasTwoDecimals)
        .toList();
    final pool = strongFormatted.isNotEmpty ? strongFormatted : allCandidates;

    pool.sort((a, b) => a.value.compareTo(b.value));
    return pool.last.value;
  }

  static List<_AmountCandidate> _extractAmountsFromLine(String line) {
    // Strip dates and times so they are never mistaken for prices
    var sanitized = line
        .replaceAll(_isoDateRegex, ' ')
        .replaceAll(_slashOrDotDateRegex, ' ')
        .replaceAll(_dashDateRegex, ' ')
        .replaceAll(_timePatternRegex, ' ');

    if (_phoneLikeRegex.hasMatch(sanitized) &&
        !_currencyMarkerRegex.hasMatch(sanitized)) {
      return const [];
    }

    final results = <_AmountCandidate>[];
    for (final match in _amountCandidateRegex.allMatches(sanitized)) {
      final raw = match.group(0) ?? '';
      final hasCurrency = _currencyMarkerRegex.hasMatch(raw) ||
          _currencyMarkerRegex.hasMatch(line);

      // Extract only numeric/separator portion
      final numericMatch = RegExp(r'\d[\d.,\s]*\d|\d').firstMatch(raw);
      if (numericMatch == null) continue;
      final numericToken = numericMatch.group(0)!.trim();

      // Reject bare long integers (>= 6 digits with no decimal) such as receipt/card IDs
      final hasSeparator =
          numericToken.contains('.') || numericToken.contains(',');
      if (!hasSeparator && numericToken.replaceAll(' ', '').length >= 6) {
        continue;
      }

      final parsed = _parseFlexibleNumber(numericToken);
      if (parsed == null || parsed <= 0 || parsed > 1000000) continue;

      final hasTwoDecimals = RegExp(r'[.,]\d{2}$').hasMatch(numericToken);
      // Without a currency marker or decimals, ignore numbers likely to be quantities/years
      if (!hasSeparator && !hasCurrency) continue;

      results.add(
        _AmountCandidate(
          value: parsed,
          hasCurrencyMarker: hasCurrency,
          hasTwoDecimals: hasTwoDecimals,
        ),
      );
    }
    return results;
  }

  static double? _parseFlexibleNumber(String raw) {
    var token = raw.replaceAll(RegExp(r'\s+'), '');
    if (token.isEmpty) return null;

    final lastDot = token.lastIndexOf('.');
    final lastComma = token.lastIndexOf(',');

    if (lastDot != -1 && lastComma != -1) {
      // Whichever separator comes last is the decimal separator
      if (lastComma > lastDot) {
        // e.g. 1.234,56
        token = token.replaceAll('.', '').replaceAll(',', '.');
      } else {
        // e.g. 1,234.56
        token = token.replaceAll(',', '');
      }
    } else if (lastComma != -1) {
      final afterComma = token.length - lastComma - 1;
      if (afterComma == 3 && token.indexOf(',') == lastComma && token.length > 4) {
        // Likely thousands separator like 1,250
        token = token.replaceAll(',', '');
      } else {
        // Decimal comma like 45,90
        token = token.replaceAll(',', '.');
      }
    } else if (lastDot != -1) {
      final dotCount = '.'.allMatches(token).length;
      if (dotCount > 1) {
        // Multiple dots used as thousands separators: 1.234.567
        final parts = token.split('.');
        final lastPart = parts.removeLast();
        if (lastPart.length <= 2) {
          token = '${parts.join()}.$lastPart';
        } else {
          token = '${parts.join()}$lastPart';
        }
      }
    }

    return double.tryParse(token);
  }

  static DateTime? _extractDate(List<String> lines) {
    for (final line in lines) {
      // 1. YYYY-MM-DD / YYYY/MM/DD / YYYY.MM.DD
      final isoMatch = _isoDateRegex.firstMatch(line);
      if (isoMatch != null) {
        final dt = _buildValidDate(
          int.parse(isoMatch.group(1)!),
          int.parse(isoMatch.group(2)!),
          int.parse(isoMatch.group(3)!),
        );
        if (dt != null) return dt;
      }

      // 2. DD/MM/YYYY or DD.MM.YYYY (defaults to DMY unless 2nd > 12)
      final slashMatch = _slashOrDotDateRegex.firstMatch(line);
      if (slashMatch != null) {
        final p1 = int.parse(slashMatch.group(1)!);
        final p2 = int.parse(slashMatch.group(2)!);
        final year = _normalizeYear(int.parse(slashMatch.group(3)!));
        final dt = p2 > 12
            ? _buildValidDate(year, p1, p2)
            : _buildValidDate(year, p2, p1);
        if (dt != null) return dt;
      }

      // 3. MM-DD-YYYY or DD-MM-YYYY (defaults to MDY unless 1st > 12)
      final dashMatch = _dashDateRegex.firstMatch(line);
      if (dashMatch != null) {
        final p1 = int.parse(dashMatch.group(1)!);
        final p2 = int.parse(dashMatch.group(2)!);
        final year = _normalizeYear(int.parse(dashMatch.group(3)!));
        final dt = p1 > 12
            ? _buildValidDate(year, p2, p1)
            : _buildValidDate(year, p1, p2);
        if (dt != null) return dt;
      }

      // 4. Named months: "15 Jan 2026" or "Jan 15, 2026"
      final namedDayFirst = _namedMonthDayFirstRegex.firstMatch(line);
      if (namedDayFirst != null) {
        final day = int.parse(namedDayFirst.group(1)!);
        final month = _monthMap[namedDayFirst.group(2)!.toLowerCase()];
        final year = int.parse(namedDayFirst.group(3)!);
        if (month != null) {
          final dt = _buildValidDate(year, month, day);
          if (dt != null) return dt;
        }
      }

      final namedMonthFirst = _namedMonthMonthFirstRegex.firstMatch(line);
      if (namedMonthFirst != null) {
        final month = _monthMap[namedMonthFirst.group(1)!.toLowerCase()];
        final day = int.parse(namedMonthFirst.group(2)!);
        final year = int.parse(namedMonthFirst.group(3)!);
        if (month != null) {
          final dt = _buildValidDate(year, month, day);
          if (dt != null) return dt;
        }
      }
    }
    return null;
  }

  static int _normalizeYear(int rawYear) {
    if (rawYear < 100) {
      return 2000 + rawYear;
    }
    return rawYear;
  }

  static DateTime? _buildValidDate(int year, int month, int day) {
    if (year < 2000 || year > 2100) return null;
    if (month < 1 || month > 12) return null;
    if (day < 1 || day > 31) return null;

    final candidate = DateTime(year, month, day);
    if (candidate.year != year ||
        candidate.month != month ||
        candidate.day != day) {
      return null;
    }
    return candidate;
  }

  static String? _detectCurrency(String rawText) {
    if (RegExp(r'\b(?:MAD|DHS?)\b', caseSensitive: false).hasMatch(rawText)) {
      return 'MAD';
    }
    if (rawText.contains('€') ||
        RegExp(r'\bEUR\b', caseSensitive: false).hasMatch(rawText)) {
      return 'EUR';
    }
    if (rawText.contains('£') ||
        RegExp(r'\bGBP\b', caseSensitive: false).hasMatch(rawText)) {
      return 'GBP';
    }
    if (rawText.contains(r'$') ||
        RegExp(r'\bUSD\b', caseSensitive: false).hasMatch(rawText)) {
      return 'USD';
    }
    if (RegExp(r'\bAED\b', caseSensitive: false).hasMatch(rawText)) {
      return 'AED';
    }
    if (RegExp(r'\bSAR\b', caseSensitive: false).hasMatch(rawText)) {
      return 'SAR';
    }
    if (RegExp(r'\bCHF\b', caseSensitive: false).hasMatch(rawText)) {
      return 'CHF';
    }
    if (RegExp(r'\bCAD\b', caseSensitive: false).hasMatch(rawText)) {
      return 'CAD';
    }
    return null;
  }
}

class _AmountCandidate {
  const _AmountCandidate({
    required this.value,
    required this.hasCurrencyMarker,
    required this.hasTwoDecimals,
  });

  final double value;
  final bool hasCurrencyMarker;
  final bool hasTwoDecimals;
}
