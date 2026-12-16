import 'package:intl/intl.dart';

/// Metadata for a currency supported in Recito.
class CurrencyOption {
  const CurrencyOption({
    required this.code,
    required this.name,
    required this.symbol,
    required this.prefixSymbol,
  });

  final String code;
  final String name;
  final String symbol;
  final bool prefixSymbol;
}

/// Currency metadata and consistent formatting utilities.
abstract final class CurrencyFormatter {
  static const List<CurrencyOption> supportedCurrencies = [
    CurrencyOption(
      code: 'MAD',
      name: 'Moroccan Dirham',
      symbol: 'MAD',
      prefixSymbol: false,
    ),
    CurrencyOption(
      code: 'USD',
      name: 'US Dollar',
      symbol: r'$',
      prefixSymbol: true,
    ),
    CurrencyOption(
      code: 'EUR',
      name: 'Euro',
      symbol: '€',
      prefixSymbol: true,
    ),
    CurrencyOption(
      code: 'GBP',
      name: 'British Pound',
      symbol: '£',
      prefixSymbol: true,
    ),
    CurrencyOption(
      code: 'CAD',
      name: 'Canadian Dollar',
      symbol: r'CA$',
      prefixSymbol: true,
    ),
    CurrencyOption(
      code: 'CHF',
      name: 'Swiss Franc',
      symbol: 'CHF',
      prefixSymbol: false,
    ),
    CurrencyOption(
      code: 'AED',
      name: 'UAE Dirham',
      symbol: 'AED',
      prefixSymbol: false,
    ),
    CurrencyOption(
      code: 'SAR',
      name: 'Saudi Riyal',
      symbol: 'SAR',
      prefixSymbol: false,
    ),
  ];

  static CurrencyOption optionFor(String code) {
    final upper = code.trim().toUpperCase();
    for (final option in supportedCurrencies) {
      if (option.code == upper) return option;
    }
    return CurrencyOption(
      code: upper.isEmpty ? 'MAD' : upper,
      name: upper.isEmpty ? 'Moroccan Dirham' : upper,
      symbol: upper.isEmpty ? 'MAD' : upper,
      prefixSymbol: false,
    );
  }

  /// Formats [amount] cleanly with its currency symbol or code.
  static String format(double amount, String currencyCode) {
    final option = optionFor(currencyCode);
    final numberText = NumberFormat('#,##0.00', 'en_US').format(amount);
    if (option.prefixSymbol) {
      return '${option.symbol}$numberText';
    }
    return '$numberText ${option.symbol}';
  }

  /// Short symbol or code for input prefixes/suffixes.
  static String symbolFor(String currencyCode) => optionFor(currencyCode).symbol;
}
