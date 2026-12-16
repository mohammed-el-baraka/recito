import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/receipt.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';

/// Top summary card showing month navigation, Total Spent This Month,
/// and a stacked category breakdown bar without horizontal overflow.
class MonthlySummaryCard extends StatelessWidget {
  const MonthlySummaryCard({
    super.key,
    required this.selectedMonth,
    required this.receipts,
    required this.defaultCurrency,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onResetCurrentMonth,
  });

  final DateTime selectedMonth;
  final List<Receipt> receipts;
  final String defaultCurrency;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onResetCurrentMonth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final monthLabel =
        DateFormat.yMMMM(l10n.dateLocaleTag).format(selectedMonth);

    // Group totals by currency so multi-currency receipts never silently mis-sum.
    final totalsByCurrency = <String, double>{};
    final totalsByCategory = <ReceiptCategory, double>{};
    double grandMagnitude = 0;

    for (final receipt in receipts) {
      totalsByCurrency[receipt.currency] =
          (totalsByCurrency[receipt.currency] ?? 0) + receipt.total;
      totalsByCategory[receipt.category] =
          (totalsByCategory[receipt.category] ?? 0) + receipt.total;
      grandMagnitude += receipt.total;
    }

    final primaryCurrency = totalsByCurrency.containsKey(defaultCurrency) ||
            totalsByCurrency.isEmpty
        ? defaultCurrency
        : totalsByCurrency.keys.first;
    final primaryTotal = totalsByCurrency[primaryCurrency] ?? 0.0;
    final secondaryCurrencies = totalsByCurrency.entries
        .where((e) => e.key != primaryCurrency && e.value > 0)
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Dedicated full-width month switcher (prevents right overflow on narrow screens)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _MonthIconButton(
                    icon: Icons.chevron_left_rounded,
                    tooltip: l10n.previousMonthTooltip,
                    onTap: onPreviousMonth,
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: onResetCurrentMonth,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        child: Text(
                          monthLabel,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  _MonthIconButton(
                    icon: Icons.chevron_right_rounded,
                    tooltip: l10n.nextMonthTooltip,
                    onTap: onNextMonth,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Row 2: Total label
            Text(
              l10n.totalSpentThisMonth,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.9,
              ),
            ),
            const SizedBox(height: 6),

            // Row 3: Total amount (auto-scaled) & receipt count pill
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        CurrencyFormatter.format(primaryTotal, primaryCurrency),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.emerald.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    l10n.receiptCount(receipts.length),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.emerald,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            if (secondaryCurrencies.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                secondaryCurrencies
                    .map((e) => '+ ${CurrencyFormatter.format(e.value, e.key)}')
                    .join('  •  '),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Category Breakdown Bar
            if (grandMagnitude > 0) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  height: 8,
                  child: Row(
                    children: ReceiptCategory.values
                        .where((cat) => (totalsByCategory[cat] ?? 0) > 0)
                        .map((cat) {
                      final flex = ((totalsByCategory[cat]! / grandMagnitude) *
                              1000)
                          .round()
                          .clamp(1, 1000);
                      return Expanded(
                        flex: flex,
                        child: Container(color: cat.color),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: ReceiptCategory.values
                    .where((cat) => (totalsByCategory[cat] ?? 0) > 0)
                    .map((cat) {
                  final pct = ((totalsByCategory[cat]! / grandMagnitude) * 100)
                      .round();
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: cat.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${l10n.categoryLabel(cat)} $pct%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ] else
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  height: 8,
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.6),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MonthIconButton extends StatelessWidget {
  const _MonthIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(icon, size: 22),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
    );
  }
}
