import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:recito/l10n/app_localizations.dart';
import 'package:recito/models/receipt.dart';
import 'package:recito/widgets/monthly_summary_card.dart';

void main() {
  group('AppLocalizations', () {
    test('supports English, French, Arabic, and Spanish', () async {
      final expectedTitles = <String, String>{
        'en': 'Expenses',
        'fr': 'Dépenses',
        'ar': 'المصاريف',
        'es': 'Gastos',
      };

      for (final entry in expectedTitles.entries) {
        final locale = Locale(entry.key);
        expect(AppLocalizations.delegate.isSupported(locale), isTrue);
        final l10n = await AppLocalizations.delegate.load(locale);
        expect(l10n.tabExpenses, entry.value);
        expect(l10n.totalSpentThisMonth, isNotEmpty);
        expect(l10n.receiptCount(0), isNotEmpty);
        expect(l10n.receiptCount(1), isNotEmpty);
        expect(l10n.receiptCount(5), isNotEmpty);
      }
    });
  });

  group('MonthlySummaryCard layout overflow protection', () {
    testWidgets('renders without overflow on narrow 360px screen across all 4 locales',
        (tester) async {
      final sampleReceipts = [
        Receipt(
          id: 1,
          merchant: 'Marjane Hypermarket Casablanca',
          total: 1245.50,
          currency: 'MAD',
          category: ReceiptCategory.food,
          date: DateTime(2026, 9, 16),
        ),
        Receipt(
          id: 2,
          merchant: 'Shell Station',
          total: 350.00,
          currency: 'MAD',
          category: ReceiptCategory.transport,
          date: DateTime(2026, 9, 12),
        ),
      ];

      for (final locale in AppLocalizations.supportedLocales) {
        await tester.binding.setSurfaceSize(const Size(360, 780));
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: MonthlySummaryCard(
                  selectedMonth: DateTime(2026, 9, 1),
                  receipts: sampleReceipts,
                  defaultCurrency: 'MAD',
                  onPreviousMonth: () {},
                  onNextMonth: () {},
                  onResetCurrentMonth: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Unexpected layout/overflow exception for locale ${locale.languageCode}',
        );
      }
      await tester.binding.setSurfaceSize(null);
    });
  });
}
