import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/receipt.dart';
import '../services/database_service.dart';
import '../services/image_storage_service.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';
import '../widgets/monthly_summary_card.dart';
import '../widgets/receipt_list_tile.dart';
import '../widgets/scan_source_sheet.dart';
import 'scan_review_screen.dart';

/// Screen 1: Monthly summary dashboard + chronological receipt history.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.databaseService,
    required this.settingsService,
    required this.selectedMonth,
    required this.onMonthChanged,
    required this.onReceiptsMutated,
    required this.refreshSignal,
  });

  final DatabaseService databaseService;
  final SettingsService settingsService;
  final DateTime selectedMonth;
  final ValueChanged<DateTime> onMonthChanged;
  final VoidCallback onReceiptsMutated;
  final int refreshSignal;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  final ImageStorageService _imageStorage = const ImageStorageService();
  final TextEditingController _searchController = TextEditingController();

  List<Receipt> _monthReceipts = const [];
  bool _isLoading = true;
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadReceipts();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedMonth != widget.selectedMonth ||
        oldWidget.refreshSignal != widget.refreshSignal) {
      _loadReceipts();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadReceipts() async {
    final receipts = await widget.databaseService.getReceiptsForMonth(
      widget.selectedMonth.year,
      widget.selectedMonth.month,
    );
    if (!mounted) return;
    setState(() {
      _monthReceipts = receipts;
      _isLoading = false;
    });
  }

  List<Receipt> _filteredReceipts(AppLocalizations l10n) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _monthReceipts;
    return _monthReceipts.where((r) {
      return r.merchant.toLowerCase().contains(q) ||
          r.category.label.toLowerCase().contains(q) ||
          l10n.categoryLabel(r.category).toLowerCase().contains(q) ||
          (r.notes?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  void _shiftMonth(int delta) {
    final next = DateTime(
      widget.selectedMonth.year,
      widget.selectedMonth.month + delta,
    );
    widget.onMonthChanged(next);
  }

  void _resetToCurrentMonth() {
    final now = DateTime.now();
    widget.onMonthChanged(DateTime(now.year, now.month));
  }

  Future<void> _handleScanFab() async {
    final l10n = AppLocalizations.of(context);
    final choice = await ScanSourceSheet.show(context);
    if (choice == null || !mounted) return;

    String? imagePath;
    if (choice == ScanSourceChoice.camera ||
        choice == ScanSourceChoice.gallery) {
      final source = choice == ScanSourceChoice.camera
          ? ImageSource.camera
          : ImageSource.gallery;
      try {
        final picked = await _imagePicker.pickImage(
          source: source,
          imageQuality: 90,
          maxWidth: 2200,
        );
        if (picked == null) return;
        imagePath = picked.path;
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.couldNotOpenImageSource(e))),
        );
        return;
      }
    }

    if (!mounted) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ScanReviewScreen(
          databaseService: widget.databaseService,
          settingsService: widget.settingsService,
          initialImagePath: imagePath,
        ),
      ),
    );

    if (saved == true) {
      await _loadReceipts();
      widget.onReceiptsMutated();
    }
  }

  Future<void> _openReceiptForEdit(Receipt receipt) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ScanReviewScreen(
          databaseService: widget.databaseService,
          settingsService: widget.settingsService,
          existingReceipt: receipt,
        ),
      ),
    );

    if (changed == true) {
      await _loadReceipts();
      widget.onReceiptsMutated();
    }
  }

  Future<void> _deleteWithUndo(Receipt receipt) async {
    final id = receipt.id;
    if (id == null) return;
    final l10n = AppLocalizations.of(context);

    await widget.databaseService.deleteReceipt(id);
    if (!mounted) return;
    await _loadReceipts();
    widget.onReceiptsMutated();

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();

    var undone = false;
    final controller = messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.deletedMerchant(receipt.merchant)),
        action: SnackBarAction(
          label: l10n.undo,
          textColor: AppColors.emerald,
          onPressed: () async {
            undone = true;
            await widget.databaseService.insertReceipt(
              receipt.copyWith(id: null),
            );
            await _loadReceipts();
            widget.onReceiptsMutated();
          },
        ),
      ),
    );

    controller.closed.then((_) async {
      if (!undone) {
        await _imageStorage.deleteImage(receipt.imagePath);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final visibleReceipts = _filteredReceipts(l10n);

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
              )
            : Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.slate,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.receipt_long_rounded,
                      color: AppColors.emerald,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(l10n.appName),
                ],
              ),
        actions: [
          IconButton(
            tooltip:
                _isSearching ? l10n.closeSearchTooltip : l10n.searchReceiptsTooltip,
            icon: Icon(
              _isSearching ? Icons.close_rounded : Icons.search_rounded,
            ),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchQuery = '';
                  _searchController.clear();
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.emerald,
        onRefresh: _loadReceipts,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          itemCount: _isLoading
              ? 2
              : (visibleReceipts.isEmpty ? 2 : visibleReceipts.length + 1),
          separatorBuilder: (_, index) =>
              SizedBox(height: index == 0 ? 16 : 10),
          itemBuilder: (context, index) {
            if (index == 0) {
              return ListenableBuilder(
                listenable: widget.settingsService,
                builder: (context, _) => MonthlySummaryCard(
                  selectedMonth: widget.selectedMonth,
                  receipts: _monthReceipts,
                  defaultCurrency: widget.settingsService.currency,
                  onPreviousMonth: () => _shiftMonth(-1),
                  onNextMonth: () => _shiftMonth(1),
                  onResetCurrentMonth: _resetToCurrentMonth,
                ),
              );
            }

            if (_isLoading) {
              return const Padding(
                padding: EdgeInsets.only(top: 48),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (visibleReceipts.isEmpty) {
              return _EmptyReceiptsState(
                isSearchFilter: _searchQuery.trim().isNotEmpty,
                theme: theme,
                l10n: l10n,
              );
            }

            final receipt = visibleReceipts[index - 1];
            return Dismissible(
              key: ValueKey('receipt_${receipt.id}_${receipt.date.toIso8601String()}'),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.white,
                ),
              ),
              onDismissed: (_) => _deleteWithUndo(receipt),
              child: ReceiptListTile(
                receipt: receipt,
                onTap: () => _openReceiptForEdit(receipt),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _handleScanFab,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          l10n.scanReceiptFab,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _EmptyReceiptsState extends StatelessWidget {
  const _EmptyReceiptsState({
    required this.isSearchFilter,
    required this.theme,
    required this.l10n,
  });

  final bool isSearchFilter;
  final ThemeData theme;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.emerald.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              isSearchFilter
                  ? Icons.search_off_rounded
                  : Icons.receipt_long_outlined,
              size: 30,
              color: AppColors.emerald,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isSearchFilter
                ? l10n.noMatchingReceipts
                : l10n.noReceiptsThisMonth,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isSearchFilter ? l10n.tryDifferentSearch : l10n.emptyStateHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
