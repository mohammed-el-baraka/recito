import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/receipt.dart';
import '../services/database_service.dart';
import '../services/image_storage_service.dart';
import '../services/ocr_service.dart';
import '../services/receipt_parser.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';

enum _OcrBannerState { none, empty, success, error }

/// Screen 2: On-device OCR Scan & Review / Edit / Manual Entry form.
class ScanReviewScreen extends StatefulWidget {
  const ScanReviewScreen({
    super.key,
    required this.databaseService,
    required this.settingsService,
    this.initialImagePath,
    this.existingReceipt,
  });

  final DatabaseService databaseService;
  final SettingsService settingsService;
  final String? initialImagePath;
  final Receipt? existingReceipt;

  @override
  State<ScanReviewScreen> createState() => _ScanReviewScreenState();
}

class _ScanReviewScreenState extends State<ScanReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _merchantController = TextEditingController();
  final _totalController = TextEditingController();
  final _notesController = TextEditingController();

  final _ocrService = const OcrService();
  final _imageStorage = const ImageStorageService();
  final _imagePicker = ImagePicker();

  late DateTime _selectedDate;
  late ReceiptCategory _selectedCategory;
  late String _selectedCurrency;
  String? _imagePath;
  String? _rawOcrText;

  bool _isScanning = false;
  bool _isSaving = false;
  bool _ocrCompleted = false;
  _OcrBannerState _ocrBannerState = _OcrBannerState.none;
  Object? _ocrError;

  bool get _isEditMode => widget.existingReceipt != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingReceipt;
    if (existing != null) {
      _merchantController.text = existing.merchant;
      _totalController.text = existing.total.toStringAsFixed(2);
      _notesController.text = existing.notes ?? '';
      _selectedDate = existing.date;
      _selectedCategory = existing.category;
      _selectedCurrency = existing.currency;
      _imagePath = existing.imagePath;
    } else {
      final now = DateTime.now();
      _selectedDate = DateTime(now.year, now.month, now.day);
      _selectedCategory = ReceiptCategory.other;
      _selectedCurrency = widget.settingsService.currency;
      _imagePath = widget.initialImagePath;
      if (_imagePath != null) {
        _runOcr(_imagePath!);
      }
    }
  }

  @override
  void dispose() {
    _merchantController.dispose();
    _totalController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _runOcr(String path) async {
    setState(() {
      _isScanning = true;
      _ocrBannerState = _OcrBannerState.none;
      _ocrError = null;
    });

    try {
      final rawText = await _ocrService.recognizeTextFromFile(path);
      final parsed = ReceiptParser.parse(rawText);

      if (!mounted) return;
      setState(() {
        _rawOcrText = rawText;
        _ocrCompleted = true;
        if (parsed.merchant.isNotEmpty &&
            parsed.merchant != 'Unknown Merchant') {
          _merchantController.text = parsed.merchant;
        }
        if (parsed.total != null) {
          _totalController.text = parsed.total!.toStringAsFixed(2);
        }
        _selectedDate = parsed.date;
        if (parsed.detectedCurrency != null &&
            CurrencyFormatter.supportedCurrencies
                .any((c) => c.code == parsed.detectedCurrency)) {
          _selectedCurrency = parsed.detectedCurrency!;
        }
        _ocrBannerState = rawText.trim().isEmpty
            ? _OcrBannerState.empty
            : _OcrBannerState.success;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _ocrBannerState = _OcrBannerState.error;
        _ocrError = e;
      });
    } finally {
      if (mounted) {
        setState(() => _isScanning = false);
      }
    }
  }

  Future<void> _pickAndScanImage(ImageSource source) async {
    final l10n = AppLocalizations.of(context);
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2200,
      );
      if (picked == null || !mounted) return;
      setState(() => _imagePath = picked.path);
      await _runOcr(picked.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.couldNotPickImage(e))),
      );
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  double? _parseUserAmount(String raw) {
    final cleaned = raw.trim().replaceAll(' ', '').replaceAll(',', '.');
    return double.tryParse(cleaned);
  }

  Future<void> _saveReceipt() async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate() || _isSaving) return;
    final parsedTotal = _parseUserAmount(_totalController.text);
    if (parsedTotal == null || parsedTotal <= 0) return;

    setState(() => _isSaving = true);
    try {
      String? finalImagePath = _imagePath;
      if (finalImagePath != null && finalImagePath.isNotEmpty) {
        finalImagePath = await _imageStorage.persistImage(finalImagePath);
      }

      final notes = _notesController.text.trim();
      final receipt = Receipt(
        id: widget.existingReceipt?.id,
        merchant: _merchantController.text.trim(),
        total: parsedTotal,
        currency: _selectedCurrency,
        category: _selectedCategory,
        date: _selectedDate,
        imagePath: finalImagePath,
        notes: notes.isEmpty ? null : notes,
      );

      if (_isEditMode) {
        await widget.databaseService.updateReceipt(receipt);
      } else {
        await widget.databaseService.insertReceipt(receipt);
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.failedToSaveReceipt(e))),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final existing = widget.existingReceipt;
    if (existing?.id == null) return;
    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteReceiptTitle),
        content: Text(l10n.deleteReceiptConfirm(existing!.merchant)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await widget.databaseService.deleteReceipt(existing!.id!);
    await _imageStorage.deleteImage(existing.imagePath);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  void _showFullImagePreview() {
    if (_imagePath == null || !File(_imagePath!).existsSync()) return;
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: Image.file(
                File(_imagePath!),
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton.filled(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRawOcrDialog() {
    if (_rawOcrText == null || _rawOcrText!.trim().isEmpty) return;
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.detectedReceiptText),
        content: SingleChildScrollView(
          child: SelectableText(
            _rawOcrText!,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  String? _resolveBannerText(AppLocalizations l10n) => switch (_ocrBannerState) {
        _OcrBannerState.none => null,
        _OcrBannerState.empty => l10n.noTextDetected,
        _OcrBannerState.success => l10n.scannedOfflineReview,
        _OcrBannerState.error => l10n.ocrErrorMessage(_ocrError ?? ''),
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final hasImage = _imagePath != null && File(_imagePath!).existsSync();
    final title = _isEditMode
        ? l10n.editReceipt
        : (_imagePath != null ? l10n.reviewScan : l10n.manualEntry);
    final bannerText = _resolveBannerText(l10n);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (_ocrCompleted &&
              _rawOcrText != null &&
              _rawOcrText!.trim().isNotEmpty)
            IconButton(
              tooltip: l10n.viewRawOcrTooltip,
              onPressed: _showRawOcrDialog,
              icon: const Icon(Icons.text_snippet_outlined),
            ),
          if (_isEditMode)
            IconButton(
              tooltip: l10n.deleteReceiptTooltip,
              onPressed: _confirmDelete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            // Scanning indicator or status banner
            if (_isScanning)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.emerald,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          l10n.scanningWithMlKit,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (bannerText != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.emerald.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.document_scanner_rounded,
                      size: 18,
                      color: AppColors.emerald,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        bannerText,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Receipt image preview or quick attach row
            if (hasImage) ...[
              GestureDetector(
                onTap: _showFullImagePreview,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    alignment: AlignmentDirectional.bottomEnd,
                    children: [
                      SizedBox(
                        height: 170,
                        width: double.infinity,
                        child: Image.file(
                          File(_imagePath!),
                          fit: BoxFit.cover,
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.all(10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.slate.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.zoom_in_rounded,
                              size: 16,
                              color: AppColors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.tapToZoom,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ] else if (!_isEditMode) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickAndScanImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined, size: 18),
                      label: Text(
                        l10n.scanCamera,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickAndScanImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: Text(
                        l10n.pickPhoto,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // Merchant
            Text(
              l10n.merchantLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _merchantController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: l10n.merchantHint,
                prefixIcon: const Icon(Icons.storefront_rounded),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.merchantRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Total Amount & Currency
            Text(
              l10n.totalAmountLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _totalController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: '0.00',
                      prefixIcon: const Icon(Icons.payments_outlined),
                      suffixText: CurrencyFormatter.symbolFor(_selectedCurrency),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.enterTotalAmount;
                      }
                      final parsed = _parseUserAmount(value);
                      if (parsed == null || parsed <= 0) {
                        return l10n.enterValidAmount;
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedCurrency,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                    ),
                    items: CurrencyFormatter.supportedCurrencies
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c.code,
                            child: Text(
                              c.code,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedCurrency = value);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Date
            Text(
              l10n.dateLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.calendar_today_rounded),
                  suffixIcon: Icon(Icons.chevron_right_rounded),
                ),
                child: Text(
                  DateFormat.yMMMEd(l10n.dateLocaleTag).format(_selectedDate),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Category chips
            Text(
              l10n.categoryLabelTitle,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ReceiptCategory.values.map((category) {
                final isSelected = _selectedCategory == category;
                return ChoiceChip(
                  label: Text(l10n.categoryLabel(category)),
                  avatar: Icon(
                    category.icon,
                    size: 18,
                    color: isSelected ? AppColors.emerald : category.color,
                  ),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Optional Notes
            Text(
              l10n.notesOptionalLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _notesController,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.notesHint,
              ),
            ),
            const SizedBox(height: 24),

            // Save button
            FilledButton.icon(
              onPressed: _isScanning || _isSaving ? null : _saveReceipt,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.emerald,
                foregroundColor: AppColors.white,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(
                _isEditMode ? l10n.updateReceipt : l10n.saveReceipt,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
