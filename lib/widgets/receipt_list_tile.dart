import 'dart:io';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/receipt.dart';
import '../utils/currency_formatter.dart';

/// Clean, single-row receipt card for the chronological history list.
class ReceiptListTile extends StatelessWidget {
  const ReceiptListTile({
    super.key,
    required this.receipt,
    required this.onTap,
  });

  final Receipt receipt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final dateLabel = DateFormat.yMMMd(l10n.dateLocaleTag).format(receipt.date);
    final hasPhoto = receipt.imagePath != null &&
        receipt.imagePath!.isNotEmpty &&
        File(receipt.imagePath!).existsSync();

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // Category badge
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: receipt.category.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  receipt.category.icon,
                  color: receipt.category.color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),

              // Merchant & Date/Category subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      receipt.merchant,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '$dateLabel • ${l10n.categoryLabel(receipt.category)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (hasPhoto) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.image_outlined,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // Formatted Total
              Text(
                CurrencyFormatter.format(receipt.total, receipt.currency),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
