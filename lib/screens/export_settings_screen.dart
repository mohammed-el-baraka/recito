import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/receipt.dart';
import '../services/database_service.dart';
import '../services/export_service.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/privacy_policy_sheet.dart';

/// Screen 3: One-tap monthly PDF/CSV export, currency, language, theme, and privacy policy.
class ExportSettingsScreen extends StatefulWidget {
  const ExportSettingsScreen({
    super.key,
    required this.databaseService,
    required this.settingsService,
    required this.selectedMonth,
    required this.onMonthChanged,
    required this.refreshSignal,
  });

  final DatabaseService databaseService;
  final SettingsService settingsService;
  final DateTime selectedMonth;
  final ValueChanged<DateTime> onMonthChanged;
  final int refreshSignal;

  @override
  State<ExportSettingsScreen> createState() => _ExportSettingsScreenState();
}

class _ExportSettingsScreenState extends State<ExportSettingsScreen> {
  final ExportService _exportService = const ExportService();

  List<Receipt> _monthReceipts = const [];
  bool _isExportingPdf = false;
  bool _isExportingCsv = false;

  @override
  void initState() {
    super.initState();
    _loadMonthSummary();
  }

  @override
  void didUpdateWidget(covariant ExportSettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedMonth != widget.selectedMonth ||
        oldWidget.refreshSignal != widget.refreshSignal) {
      _loadMonthSummary();
    }
  }

  Future<void> _loadMonthSummary() async {
    final items = await widget.databaseService.getReceiptsForMonth(
      widget.selectedMonth.year,
      widget.selectedMonth.month,
    );
    if (!mounted) return;
    setState(() => _monthReceipts = items);
  }

  void _shiftMonth(int delta) {
    widget.onMonthChanged(
      DateTime(widget.selectedMonth.year, widget.selectedMonth.month + delta),
    );
  }

  Future<void> _exportPdf() async {
    final l10n = AppLocalizations.of(context);
    if (_monthReceipts.isEmpty) {
      _showEmptyMonthToast(l10n);
      return;
    }
    setState(() => _isExportingPdf = true);
    try {
      await _exportService.exportMonthToPdf(
        _monthReceipts,
        widget.selectedMonth.year,
        widget.selectedMonth.month,
        widget.settingsService.currency,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pdfExportFailed(e))),
      );
    } finally {
      if (mounted) setState(() => _isExportingPdf = false);
    }
  }

  Future<void> _exportCsv() async {
    final l10n = AppLocalizations.of(context);
    if (_monthReceipts.isEmpty) {
      _showEmptyMonthToast(l10n);
      return;
    }
    setState(() => _isExportingCsv = true);
    try {
      await _exportService.exportMonthToCsv(
        _monthReceipts,
        widget.selectedMonth.year,
        widget.selectedMonth.month,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.csvExportFailed(e))),
      );
    } finally {
      if (mounted) setState(() => _isExportingCsv = false);
    }
  }

  void _showEmptyMonthToast(AppLocalizations l10n) {
    final label =
        DateFormat.yMMMM(l10n.dateLocaleTag).format(widget.selectedMonth);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.noReceiptsForMonth(label))),
    );
  }

  Future<void> _showCurrencyPicker() async {
    final l10n = AppLocalizations.of(context);
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final current = widget.settingsService.currency;
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                child: Text(
                  l10n.defaultCurrency,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              ...CurrencyFormatter.supportedCurrencies.map((option) {
                final isSelected = option.code == current;
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  title: Text(
                    '${option.code} — ${option.name}',
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.emerald,
                        )
                      : Text(
                          option.symbol,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                  onTap: () => Navigator.of(context).pop(option.code),
                );
              }),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      await widget.settingsService.setCurrency(selected);
    }
  }

  Future<void> _showLanguagePicker() async {
    final l10n = AppLocalizations.of(context);
    const sentinelSystem = '__system__';
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final current = widget.settingsService.languageCode;
        final options = <(String?, String)>[
          (null, l10n.systemDefault),
          ('en', 'English'),
          ('fr', 'Français'),
          ('ar', 'العربية'),
          ('es', 'Español'),
        ];

        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                child: Text(
                  l10n.languageTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              ...options.map((entry) {
                final code = entry.$1;
                final label = entry.$2;
                final isSelected = current == code;
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  title: Text(
                    label,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.emerald,
                        )
                      : null,
                  onTap: () =>
                      Navigator.of(context).pop(code ?? sentinelSystem),
                );
              }),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      await widget.settingsService
          .setLanguageCode(selected == sentinelSystem ? null : selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final monthLabel =
        DateFormat.yMMMM(l10n.dateLocaleTag).format(widget.selectedMonth);
    final total = _monthReceipts.fold<double>(0, (sum, r) => sum + r.total);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabExportSettings),
      ),
      body: ListenableBuilder(
        listenable: widget.settingsService,
        builder: (context, _) {
          final currentCurrency = widget.settingsService.currency;
          final currentThemeMode = widget.settingsService.themeMode;
          final currentLanguageLabel = AppLocalizations.languageDisplayName(
            widget.settingsService.languageCode,
            l10n,
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // Section 1: Export
              _SectionTitle(label: l10n.monthlyExportSection),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => _shiftMonth(-1),
                            icon: const Icon(Icons.chevron_left_rounded),
                            visualDensity: VisualDensity.compact,
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  monthLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${l10n.receiptCount(_monthReceipts.length)} • ${CurrencyFormatter.format(total, currentCurrency)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _shiftMonth(1),
                            icon: const Icon(Icons.chevron_right_rounded),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: _isExportingPdf ? null : _exportPdf,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.emerald,
                          foregroundColor: AppColors.white,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: _isExportingPdf
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              )
                            : const Icon(Icons.picture_as_pdf_rounded),
                        label: Text(
                          l10n.exportMonthToPdf,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _isExportingCsv ? null : _exportCsv,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: _isExportingCsv
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.table_chart_outlined),
                        label: Text(
                          l10n.exportToCsv,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Section 2: Preferences
              _SectionTitle(label: l10n.preferencesSection),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      onTap: _showCurrencyPicker,
                      leading: const Icon(Icons.currency_exchange_rounded),
                      title: Text(
                        l10n.defaultCurrency,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        CurrencyFormatter.optionFor(currentCurrency).name,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.emerald.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              currentCurrency,
                              style: const TextStyle(
                                color: AppColors.emerald,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                    const Divider(indent: 16, endIndent: 16),
                    ListTile(
                      onTap: _showLanguagePicker,
                      leading: const Icon(Icons.translate_rounded),
                      title: Text(
                        l10n.languageTitle,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(currentLanguageLabel),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                    const Divider(indent: 16, endIndent: 16),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.brightness_6_outlined, size: 22),
                              const SizedBox(width: 14),
                              Text(
                                l10n.appearance,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<ThemeMode>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment(
                                  value: ThemeMode.system,
                                  label: Text(
                                    l10n.themeSystem,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  icon: const Icon(
                                    Icons.phone_android_rounded,
                                    size: 16,
                                  ),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.light,
                                  label: Text(
                                    l10n.themeLight,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  icon: const Icon(
                                    Icons.light_mode_rounded,
                                    size: 16,
                                  ),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.dark,
                                  label: Text(
                                    l10n.themeDark,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  icon: const Icon(
                                    Icons.dark_mode_rounded,
                                    size: 16,
                                  ),
                                ),
                              ],
                              selected: {currentThemeMode},
                              onSelectionChanged: (selection) {
                                widget.settingsService
                                    .setThemeMode(selection.first);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Section 3: Privacy & About
              _SectionTitle(label: l10n.privacyAboutSection),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      onTap: () => PrivacyPolicySheet.show(context),
                      leading: const Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.emerald,
                      ),
                      title: Text(
                        l10n.privacyPolicy,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(l10n.privacyPolicySub),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                    const Divider(indent: 16, endIndent: 16),
                    ListTile(
                      leading: const Icon(Icons.offline_bolt_outlined),
                      title: Text(
                        l10n.versionTitle,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(l10n.versionSub),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
      ),
    );
  }
}
