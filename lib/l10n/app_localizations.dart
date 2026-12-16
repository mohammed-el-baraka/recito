import 'package:material_ui/material_ui.dart';

import '../models/receipt.dart';

/// Supported languages and typed localized strings for Recito (EN, FR, AR, ES).
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('fr'),
    Locale('ar'),
    Locale('es'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizations(Locale('en'));
  }

  String get languageCode {
    final code = locale.languageCode;
    return _translations.containsKey(code) ? code : 'en';
  }

  /// Locale tag suitable for `intl`'s `DateFormat`.
  String get dateLocaleTag => languageCode;

  String _t(String key) {
    final map = _translations[languageCode] ?? _translations['en']!;
    return map[key] ?? _translations['en']![key] ?? key;
  }

  // Navigation & App
  String get appName => 'Recito';
  String get tabExpenses => _t('tabExpenses');
  String get tabExportSettings => _t('tabExportSettings');

  // Home Screen & Summary Card
  String get totalSpentThisMonth => _t('totalSpentThisMonth');
  String get previousMonthTooltip => _t('previousMonthTooltip');
  String get nextMonthTooltip => _t('nextMonthTooltip');
  String get searchReceiptsTooltip => _t('searchReceiptsTooltip');
  String get closeSearchTooltip => _t('closeSearchTooltip');
  String get searchHint => _t('searchHint');
  String get scanReceiptFab => _t('scanReceiptFab');
  String get noMatchingReceipts => _t('noMatchingReceipts');
  String get noReceiptsThisMonth => _t('noReceiptsThisMonth');
  String get tryDifferentSearch => _t('tryDifferentSearch');
  String get emptyStateHint => _t('emptyStateHint');
  String get undo => _t('undo');
  String deletedMerchant(String merchant) =>
      _t('deletedMerchant').replaceAll('{merchant}', merchant);
  String couldNotOpenImageSource(Object error) =>
      _t('couldNotOpenImageSource').replaceAll('{error}', '$error');

  String receiptCount(int count) {
    final template = count == 1 ? _t('receiptSingular') : _t('receiptPlural');
    return template.replaceAll('{count}', '$count');
  }

  // Categories
  String categoryLabel(ReceiptCategory category) => switch (category) {
        ReceiptCategory.food => _t('catFood'),
        ReceiptCategory.transport => _t('catTransport'),
        ReceiptCategory.shopping => _t('catShopping'),
        ReceiptCategory.bills => _t('catBills'),
        ReceiptCategory.other => _t('catOther'),
      };

  // Scan Source Bottom Sheet
  String get addReceipt => _t('addReceipt');
  String get scannedOnDeviceNote => _t('scannedOnDeviceNote');
  String get takePhoto => _t('takePhoto');
  String get takePhotoSub => _t('takePhotoSub');
  String get chooseFromGallery => _t('chooseFromGallery');
  String get chooseFromGallerySub => _t('chooseFromGallerySub');
  String get manualEntry => _t('manualEntry');
  String get manualEntrySub => _t('manualEntrySub');

  // Scan & Review Screen
  String get editReceipt => _t('editReceipt');
  String get reviewScan => _t('reviewScan');
  String get viewRawOcrTooltip => _t('viewRawOcrTooltip');
  String get deleteReceiptTooltip => _t('deleteReceiptTooltip');
  String get scanningWithMlKit => _t('scanningWithMlKit');
  String get noTextDetected => _t('noTextDetected');
  String get scannedOfflineReview => _t('scannedOfflineReview');
  String ocrErrorMessage(Object error) =>
      _t('ocrErrorMessage').replaceAll('{error}', '$error');
  String couldNotPickImage(Object error) =>
      _t('couldNotPickImage').replaceAll('{error}', '$error');
  String failedToSaveReceipt(Object error) =>
      _t('failedToSaveReceipt').replaceAll('{error}', '$error');
  String get tapToZoom => _t('tapToZoom');
  String get scanCamera => _t('scanCamera');
  String get pickPhoto => _t('pickPhoto');
  String get merchantLabel => _t('merchantLabel');
  String get merchantHint => _t('merchantHint');
  String get merchantRequired => _t('merchantRequired');
  String get totalAmountLabel => _t('totalAmountLabel');
  String get enterTotalAmount => _t('enterTotalAmount');
  String get enterValidAmount => _t('enterValidAmount');
  String get dateLabel => _t('dateLabel');
  String get categoryLabelTitle => _t('categoryLabelTitle');
  String get notesOptionalLabel => _t('notesOptionalLabel');
  String get notesHint => _t('notesHint');
  String get updateReceipt => _t('updateReceipt');
  String get saveReceipt => _t('saveReceipt');
  String get deleteReceiptTitle => _t('deleteReceiptTitle');
  String deleteReceiptConfirm(String merchant) =>
      _t('deleteReceiptConfirm').replaceAll('{merchant}', merchant);
  String get cancel => _t('cancel');
  String get delete => _t('delete');
  String get detectedReceiptText => _t('detectedReceiptText');
  String get close => _t('close');

  // Export & Settings Screen
  String get monthlyExportSection => _t('monthlyExportSection');
  String get exportMonthToPdf => _t('exportMonthToPdf');
  String get exportToCsv => _t('exportToCsv');
  String pdfExportFailed(Object error) =>
      _t('pdfExportFailed').replaceAll('{error}', '$error');
  String csvExportFailed(Object error) =>
      _t('csvExportFailed').replaceAll('{error}', '$error');
  String noReceiptsForMonth(String month) =>
      _t('noReceiptsForMonth').replaceAll('{month}', month);
  String get preferencesSection => _t('preferencesSection');
  String get defaultCurrency => _t('defaultCurrency');
  String get languageTitle => _t('languageTitle');
  String get systemDefault => _t('systemDefault');
  String get appearance => _t('appearance');
  String get themeSystem => _t('themeSystem');
  String get themeLight => _t('themeLight');
  String get themeDark => _t('themeDark');
  String get privacyAboutSection => _t('privacyAboutSection');
  String get privacyPolicy => _t('privacyPolicy');
  String get privacyPolicySub => _t('privacyPolicySub');
  String get versionTitle => _t('versionTitle');
  String get versionSub => _t('versionSub');

  // Privacy Policy Sheet
  String get privacyPill => _t('privacyPill');
  String get privacyS1Title => _t('privacyS1Title');
  String get privacyS1Body => _t('privacyS1Body');
  String get privacyS2Title => _t('privacyS2Title');
  String get privacyS2Body => _t('privacyS2Body');
  String get privacyS3Title => _t('privacyS3Title');
  String get privacyS3Body => _t('privacyS3Body');
  String get privacyS4Title => _t('privacyS4Title');
  String get privacyS4Body => _t('privacyS4Body');
  String get privacyS5Title => _t('privacyS5Title');
  String get privacyS5Body => _t('privacyS5Body');
  String get openHostedPolicy => _t('openHostedPolicy');

  static String languageDisplayName(String? code, AppLocalizations l10n) {
    return switch (code) {
      'en' => 'English',
      'fr' => 'Français',
      'ar' => 'العربية',
      'es' => 'Español',
      _ => l10n.systemDefault,
    };
  }

  static const Map<String, Map<String, String>> _translations = {
    'en': {
      'tabExpenses': 'Expenses',
      'tabExportSettings': 'Export & Settings',
      'totalSpentThisMonth': 'TOTAL SPENT THIS MONTH',
      'previousMonthTooltip': 'Previous month',
      'nextMonthTooltip': 'Next month',
      'searchReceiptsTooltip': 'Search receipts',
      'closeSearchTooltip': 'Close search',
      'searchHint': 'Search merchant, category, notes...',
      'scanReceiptFab': 'Scan Receipt',
      'noMatchingReceipts': 'No matching receipts',
      'noReceiptsThisMonth': 'No receipts this month',
      'tryDifferentSearch': 'Try a different merchant name or category.',
      'emptyStateHint':
          'Tap + Scan Receipt to scan a paper receipt offline or enter an expense manually.',
      'undo': 'Undo',
      'deletedMerchant': 'Deleted "{merchant}"',
      'couldNotOpenImageSource': 'Could not open image source: {error}',
      'receiptSingular': '{count} receipt',
      'receiptPlural': '{count} receipts',
      'catFood': 'Food',
      'catTransport': 'Transport',
      'catShopping': 'Shopping',
      'catBills': 'Bills',
      'catOther': 'Other',
      'addReceipt': 'Add Receipt',
      'scannedOnDeviceNote':
          'Scanned 100% on-device. Nothing leaves your phone.',
      'takePhoto': 'Take Photo',
      'takePhotoSub': 'Capture a paper receipt with your camera',
      'chooseFromGallery': 'Choose from Gallery',
      'chooseFromGallerySub': 'Pick an existing receipt photo or screenshot',
      'manualEntry': 'Manual Entry',
      'manualEntrySub': 'Type an expense without a receipt photo',
      'editReceipt': 'Edit Receipt',
      'reviewScan': 'Review Scan',
      'viewRawOcrTooltip': 'View raw OCR text',
      'deleteReceiptTooltip': 'Delete receipt',
      'scanningWithMlKit': 'Reading receipt on-device with ML Kit...',
      'noTextDetected': 'No text detected — fill in the details below.',
      'scannedOfflineReview': 'Scanned offline — review and tap Save.',
      'ocrErrorMessage':
          'OCR could not read image ({error}). Enter details manually.',
      'couldNotPickImage': 'Could not pick image: {error}',
      'failedToSaveReceipt': 'Failed to save receipt: {error}',
      'tapToZoom': 'Tap to zoom',
      'scanCamera': 'Scan Camera',
      'pickPhoto': 'Pick Photo',
      'merchantLabel': 'Merchant',
      'merchantHint': 'e.g. Marjane, Starbucks, Shell',
      'merchantRequired': 'Please enter a merchant name',
      'totalAmountLabel': 'Total Amount',
      'enterTotalAmount': 'Enter total amount',
      'enterValidAmount': 'Enter a valid amount > 0',
      'dateLabel': 'Date',
      'categoryLabelTitle': 'Category',
      'notesOptionalLabel': 'Notes (Optional)',
      'notesHint': 'Add a quick note, project, or payment method...',
      'updateReceipt': 'Update Receipt',
      'saveReceipt': 'Save Receipt',
      'deleteReceiptTitle': 'Delete receipt?',
      'deleteReceiptConfirm':
          'Remove "{merchant}" from your local history?',
      'cancel': 'Cancel',
      'delete': 'Delete',
      'detectedReceiptText': 'Detected Receipt Text',
      'close': 'Close',
      'monthlyExportSection': 'MONTHLY EXPORT',
      'exportMonthToPdf': 'Export Month to PDF',
      'exportToCsv': 'Export to CSV',
      'pdfExportFailed': 'PDF export failed: {error}',
      'csvExportFailed': 'CSV export failed: {error}',
      'noReceiptsForMonth': 'No receipts recorded for {month} yet.',
      'preferencesSection': 'PREFERENCES',
      'defaultCurrency': 'Default Currency',
      'languageTitle': 'Language',
      'systemDefault': 'System Default',
      'appearance': 'Appearance',
      'themeSystem': 'System',
      'themeLight': 'Light',
      'themeDark': 'Dark',
      'privacyAboutSection': 'PRIVACY & ABOUT',
      'privacyPolicy': 'Privacy Policy',
      'privacyPolicySub': '100% on-device OCR • Zero data collected',
      'versionTitle': 'Recito v1.0.0',
      'versionSub': 'Offline receipt scanner • No ads, no accounts',
      'privacyPill': '100% On-Device • Zero Data Collection',
      'privacyS1Title': '1. On-Device Processing Only',
      'privacyS1Body':
          'Recito processes all receipt photos strictly on your device using Google ML Kit on-device text recognition. Images and extracted text are never uploaded to external servers.',
      'privacyS2Title': '2. Zero Data Collected or Shared',
      'privacyS2Body':
          'Recito does not collect, track, sell, or share any personal information, usage analytics, crash telemetry, or financial records. There are no accounts, no cloud sync, and no ads.',
      'privacyS3Title': '3. Local Storage',
      'privacyS3Body':
          'Your receipts, amounts, notes, and saved receipt photos are stored solely inside your device\'s private local SQLite database and app storage. Uninstalling Recito removes all local app data.',
      'privacyS4Title': '4. Permissions Used',
      'privacyS4Body':
          'Camera and Photo Gallery permissions are requested exclusively when you choose to photograph or select a receipt image for scanning.',
      'privacyS5Title': '5. User-Initiated Exports',
      'privacyS5Body':
          'When you tap Export to PDF or CSV, Recito generates the file locally and opens Android\'s system share sheet so you control where it goes.',
      'openHostedPolicy': 'Open Hosted Privacy Policy',
    },
    'fr': {
      'tabExpenses': 'Dépenses',
      'tabExportSettings': 'Export & Paramètres',
      'totalSpentThisMonth': 'TOTAL DÉPENSÉ CE MOIS',
      'previousMonthTooltip': 'Mois précédent',
      'nextMonthTooltip': 'Mois suivant',
      'searchReceiptsTooltip': 'Rechercher des reçus',
      'closeSearchTooltip': 'Fermer la recherche',
      'searchHint': 'Rechercher commerçant, catégorie, notes...',
      'scanReceiptFab': 'Scanner un reçu',
      'noMatchingReceipts': 'Aucun reçu correspondant',
      'noReceiptsThisMonth': 'Aucun reçu ce mois-ci',
      'tryDifferentSearch': 'Essayez un autre commerçant ou catégorie.',
      'emptyStateHint':
          'Appuyez sur + Scanner un reçu pour numériser hors ligne ou saisir manuellement.',
      'undo': 'Annuler',
      'deletedMerchant': '« {merchant} » supprimé',
      'couldNotOpenImageSource': 'Impossible d\'ouvrir la source : {error}',
      'receiptSingular': '{count} reçu',
      'receiptPlural': '{count} reçus',
      'catFood': 'Alimentation',
      'catTransport': 'Transport',
      'catShopping': 'Achats',
      'catBills': 'Factures',
      'catOther': 'Autre',
      'addReceipt': 'Ajouter un reçu',
      'scannedOnDeviceNote':
          'Analysé 100 % sur l\'appareil. Rien ne quitte votre téléphone.',
      'takePhoto': 'Prendre une photo',
      'takePhotoSub': 'Photographier un reçu papier avec l\'appareil photo',
      'chooseFromGallery': 'Choisir dans la galerie',
      'chooseFromGallerySub': 'Sélectionner une photo ou capture existante',
      'manualEntry': 'Saisie manuelle',
      'manualEntrySub': 'Saisir une dépense sans photo de reçu',
      'editReceipt': 'Modifier le reçu',
      'reviewScan': 'Vérifier le scan',
      'viewRawOcrTooltip': 'Voir le texte OCR brut',
      'deleteReceiptTooltip': 'Supprimer le reçu',
      'scanningWithMlKit': 'Lecture du reçu hors ligne via ML Kit...',
      'noTextDetected': 'Aucun texte détecté — remplissez ci-dessous.',
      'scannedOfflineReview': 'Scanné hors ligne — vérifiez et enregistrez.',
      'ocrErrorMessage':
          'OCR impossible ({error}). Saisissez les détails manuellement.',
      'couldNotPickImage': 'Impossible de sélectionner l\'image : {error}',
      'failedToSaveReceipt': 'Échec de l\'enregistrement : {error}',
      'tapToZoom': 'Appuyer pour zoomer',
      'scanCamera': 'Caméra',
      'pickPhoto': 'Galerie',
      'merchantLabel': 'Commerçant',
      'merchantHint': 'ex. Marjane, Carrefour, Shell',
      'merchantRequired': 'Veuillez saisir un nom de commerçant',
      'totalAmountLabel': 'Montant total',
      'enterTotalAmount': 'Saisir le montant',
      'enterValidAmount': 'Saisir un montant > 0',
      'dateLabel': 'Date',
      'categoryLabelTitle': 'Catégorie',
      'notesOptionalLabel': 'Notes (Optionnel)',
      'notesHint': 'Ajouter une note ou un moyen de paiement...',
      'updateReceipt': 'Mettre à jour',
      'saveReceipt': 'Enregistrer',
      'deleteReceiptTitle': 'Supprimer le reçu ?',
      'deleteReceiptConfirm':
          'Supprimer « {merchant} » de votre historique local ?',
      'cancel': 'Annuler',
      'delete': 'Supprimer',
      'detectedReceiptText': 'Texte détecté sur le reçu',
      'close': 'Fermer',
      'monthlyExportSection': 'EXPORT MENSUEL',
      'exportMonthToPdf': 'Exporter le mois en PDF',
      'exportToCsv': 'Exporter en CSV',
      'pdfExportFailed': 'Échec de l\'export PDF : {error}',
      'csvExportFailed': 'Échec de l\'export CSV : {error}',
      'noReceiptsForMonth': 'Aucun reçu enregistré pour {month}.',
      'preferencesSection': 'PRÉFÉRENCES',
      'defaultCurrency': 'Devise par défaut',
      'languageTitle': 'Langue',
      'systemDefault': 'Langue du système',
      'appearance': 'Apparence',
      'themeSystem': 'Système',
      'themeLight': 'Clair',
      'themeDark': 'Sombre',
      'privacyAboutSection': 'CONFIDENTIALITÉ & À PROPOS',
      'privacyPolicy': 'Politique de confidentialité',
      'privacyPolicySub': 'OCR 100 % local • Zéro donnée collectée',
      'versionTitle': 'Recito v1.0.0',
      'versionSub': 'Scanner hors ligne • Sans pub, sans compte',
      'privacyPill': '100 % sur l\'appareil • Zéro collecte',
      'privacyS1Title': '1. Traitement 100 % local',
      'privacyS1Body':
          'Recito traite toutes les photos de reçus uniquement sur votre appareil avec Google ML Kit. Aucune image ni aucun texte n\'est envoyé à des serveurs externes.',
      'privacyS2Title': '2. Zéro donnée collectée ou partagée',
      'privacyS2Body':
          'Recito ne collecte, ne suit, ne vend et ne partage aucune donnée personnelle, analytique ou financière. Il n\'y a aucun compte, aucune synchronisation cloud et aucune publicité.',
      'privacyS3Title': '3. Stockage local',
      'privacyS3Body':
          'Vos reçus, montants, notes et photos sont stockés exclusivement dans la base SQLite privée de votre appareil. Désinstaller Recito supprime toutes les données locales.',
      'privacyS4Title': '4. Autorisations utilisées',
      'privacyS4Body':
          'L\'accès à la caméra et à la galerie est demandé uniquement lorsque vous choisissez de photographier ou d\'importer un reçu.',
      'privacyS5Title': '5. Exports initiés par l\'utilisateur',
      'privacyS5Body':
          'Lorsque vous exportez en PDF ou CSV, Recito génère le fichier localement et ouvre la feuille de partage Android pour que vous gardiez le contrôle.',
      'openHostedPolicy': 'Ouvrir la politique en ligne',
    },
    'ar': {
      'tabExpenses': 'المصاريف',
      'tabExportSettings': 'التصدير والإعدادات',
      'totalSpentThisMonth': 'إجمالي الإنفاق هذا الشهر',
      'previousMonthTooltip': 'الشهر السابق',
      'nextMonthTooltip': 'الشهر التالي',
      'searchReceiptsTooltip': 'البحث في الفواتير',
      'closeSearchTooltip': 'إغلاق البحث',
      'searchHint': 'ابحث بالمتجر أو الفئة أو الملاحظات...',
      'scanReceiptFab': 'مسح فاتورة',
      'noMatchingReceipts': 'لا توجد فواتير مطابقة',
      'noReceiptsThisMonth': 'لا توجد فواتير لهذا الشهر',
      'tryDifferentSearch': 'جرّب اسم متجر أو فئة أخرى.',
      'emptyStateHint':
          'اضغط على + مسح فاتورة لمسح إيصال ورقي بدون إنترنت أو لإدخال مصروف يدوياً.',
      'undo': 'تراجع',
      'deletedMerchant': 'تم حذف "{merchant}"',
      'couldNotOpenImageSource': 'تعذّر فتح مصدر الصورة: {error}',
      'receiptSingular': 'فاتورة واحدة',
      'receiptPlural': '{count} فواتير',
      'catFood': 'طعام',
      'catTransport': 'نقل',
      'catShopping': 'تسوق',
      'catBills': 'فواتير',
      'catOther': 'أخرى',
      'addReceipt': 'إضافة فاتورة',
      'scannedOnDeviceNote': 'يتم المسح 100% على جهازك. لا يغادر هاتفك أي شيء.',
      'takePhoto': 'التقاط صورة',
      'takePhotoSub': 'صوّر الفاتورة الورقية بالكاميرا',
      'chooseFromGallery': 'اختيار من المعرض',
      'chooseFromGallerySub': 'اختر صورة فاتورة أو لقطة شاشة محفوظة',
      'manualEntry': 'إدخال يدوي',
      'manualEntrySub': 'سجّل مصروفاً بدون صورة فاتورة',
      'editReceipt': 'تعديل الفاتورة',
      'reviewScan': 'مراجعة المسح',
      'viewRawOcrTooltip': 'عرض النص المستخرج',
      'deleteReceiptTooltip': 'حذف الفاتورة',
      'scanningWithMlKit': 'جاري قراءة الفاتورة محلياً عبر ML Kit...',
      'noTextDetected': 'لم يتم اكتشاف نص — أدخل البيانات أدناه.',
      'scannedOfflineReview': 'تم المسح دون اتصال — راجع ثم اضغط حفظ.',
      'ocrErrorMessage':
          'تعذرت قراءة الصورة ({error}). أدخل التفاصيل يدوياً.',
      'couldNotPickImage': 'تعذر اختيار الصورة: {error}',
      'failedToSaveReceipt': 'فشل حفظ الفاتورة: {error}',
      'tapToZoom': 'اضغط للتكبير',
      'scanCamera': 'الكاميرا',
      'pickPhoto': 'المعرض',
      'merchantLabel': 'المتجر',
      'merchantHint': 'مثال: مرجان، مقهى، محطة وقود',
      'merchantRequired': 'يرجى إدخال اسم المتجر',
      'totalAmountLabel': 'المبلغ الإجمالي',
      'enterTotalAmount': 'أدخل المبلغ الإجمالي',
      'enterValidAmount': 'أدخل مبلغاً أكبر من 0',
      'dateLabel': 'التاريخ',
      'categoryLabelTitle': 'الفئة',
      'notesOptionalLabel': 'ملاحظات (اختياري)',
      'notesHint': 'أضف ملاحظة أو طريقة الدفع...',
      'updateReceipt': 'تحديث الفاتورة',
      'saveReceipt': 'حفظ الفاتورة',
      'deleteReceiptTitle': 'حذف الفاتورة؟',
      'deleteReceiptConfirm': 'هل تريد إزالة "{merchant}" من السجل المحلي؟',
      'cancel': 'إلغاء',
      'delete': 'حذف',
      'detectedReceiptText': 'النص المستخرج من الفاتورة',
      'close': 'إغلاق',
      'monthlyExportSection': 'التصدير الشهري',
      'exportMonthToPdf': 'تصدير الشهر إلى PDF',
      'exportToCsv': 'تصدير إلى CSV',
      'pdfExportFailed': 'فشل تصدير PDF: {error}',
      'csvExportFailed': 'فشل تصدير CSV: {error}',
      'noReceiptsForMonth': 'لا توجد فواتير مسجلة لشهر {month} بعد.',
      'preferencesSection': 'التفضيلات',
      'defaultCurrency': 'العملة الافتراضية',
      'languageTitle': 'اللغة',
      'systemDefault': 'لغة النظام',
      'appearance': 'المظهر',
      'themeSystem': 'النظام',
      'themeLight': 'فاتح',
      'themeDark': 'داكن',
      'privacyAboutSection': 'الخصوصية وحول التطبيق',
      'privacyPolicy': 'سياسة الخصوصية',
      'privacyPolicySub': 'قراءة نصية محلية 100% • دون جمع بيانات',
      'versionTitle': 'Recito v1.0.0',
      'versionSub': 'ماسح فواتير بدون إنترنت • بدون إعلانات أو حسابات',
      'privacyPill': '100% على جهازك • صفر جمع بيانات',
      'privacyS1Title': '1. المعالجة على الجهاز فقط',
      'privacyS1Body':
          'يعالج Recito جميع صور الفواتير محلياً على جهازك باستخدام Google ML Kit. لا يتم رفع الصور أو النصوص إلى أي خوادم خارجية.',
      'privacyS2Title': '2. عدم جمع أو مشاركة أي بيانات',
      'privacyS2Body':
          'لا يجمع التطبيق ولا يتتبع ولا يبيع ولا يشارك أي معلومات شخصية أو تحليلات أو سجلات مالية. لا توجد حسابات أو مزامنة سحابية أو إعلانات.',
      'privacyS3Title': '3. التخزين المحلي',
      'privacyS3Body':
          'تُحفظ فواتيرك ومبالغك وملاحظاتك والصور حصرياً داخل قاعدة بيانات SQLite الخاصة بالتطبيق على جهازك. يؤدي حذف التطبيق إلى مسح كل البيانات المحلية.',
      'privacyS4Title': '4. الأذونات المستخدمة',
      'privacyS4Body':
          'يُطلب إذن الكاميرا والمعرض فقط عندما تختار تصوير فاتورة أو اختيار صورة لمسحها.',
      'privacyS5Title': '5. التصدير باختيارك',
      'privacyS5Body':
          'عند الضغط على التصدير إلى PDF أو CSV، ينشئ Recito الملف محلياً ويفتح نافذة المشاركة في أندرويد لتتحكم أين يُحفظ.',
      'openHostedPolicy': 'فتح سياسة الخصوصية على الويب',
    },
    'es': {
      'tabExpenses': 'Gastos',
      'tabExportSettings': 'Exportar y Ajustes',
      'totalSpentThisMonth': 'TOTAL GASTADO ESTE MES',
      'previousMonthTooltip': 'Mes anterior',
      'nextMonthTooltip': 'Mes siguiente',
      'searchReceiptsTooltip': 'Buscar recibos',
      'closeSearchTooltip': 'Cerrar búsqueda',
      'searchHint': 'Buscar comercio, categoría, notas...',
      'scanReceiptFab': 'Escanear recibo',
      'noMatchingReceipts': 'Sin recibos coincidentes',
      'noReceiptsThisMonth': 'No hay recibos este mes',
      'tryDifferentSearch': 'Prueba con otro comercio o categoría.',
      'emptyStateHint':
          'Toca + Escanear recibo para digitalizar sin conexión o anotar un gasto manualmente.',
      'undo': 'Deshacer',
      'deletedMerchant': '"{merchant}" eliminado',
      'couldNotOpenImageSource': 'No se pudo abrir la fuente: {error}',
      'receiptSingular': '{count} recibo',
      'receiptPlural': '{count} recibos',
      'catFood': 'Comida',
      'catTransport': 'Transporte',
      'catShopping': 'Compras',
      'catBills': 'Facturas',
      'catOther': 'Otros',
      'addReceipt': 'Añadir recibo',
      'scannedOnDeviceNote':
          'Escaneado 100 % en el dispositivo. Nada sale de tu teléfono.',
      'takePhoto': 'Tomar foto',
      'takePhotoSub': 'Fotografía un ticket en papel con tu cámara',
      'chooseFromGallery': 'Elegir de la galería',
      'chooseFromGallerySub': 'Selecciona una foto o captura existente',
      'manualEntry': 'Entrada manual',
      'manualEntrySub': 'Anota un gasto sin foto del recibo',
      'editReceipt': 'Editar recibo',
      'reviewScan': 'Revisar escaneo',
      'viewRawOcrTooltip': 'Ver texto OCR bruto',
      'deleteReceiptTooltip': 'Eliminar recibo',
      'scanningWithMlKit': 'Leyendo recibo sin conexión con ML Kit...',
      'noTextDetected': 'No se detectó texto — completa los datos abajo.',
      'scannedOfflineReview': 'Escaneado sin conexión — revisa y guarda.',
      'ocrErrorMessage':
          'OCR no pudo leer la imagen ({error}). Introduce los datos manualmente.',
      'couldNotPickImage': 'No se pudo elegir la imagen: {error}',
      'failedToSaveReceipt': 'Error al guardar: {error}',
      'tapToZoom': 'Toca para ampliar',
      'scanCamera': 'Cámara',
      'pickPhoto': 'Galería',
      'merchantLabel': 'Comercio',
      'merchantHint': 'ej. Mercadona, Café, Shell',
      'merchantRequired': 'Introduce un nombre de comercio',
      'totalAmountLabel': 'Importe total',
      'enterTotalAmount': 'Introduce el importe',
      'enterValidAmount': 'Introduce un importe > 0',
      'dateLabel': 'Fecha',
      'categoryLabelTitle': 'Categoría',
      'notesOptionalLabel': 'Notas (Opcional)',
      'notesHint': 'Añade una nota o método de pago...',
      'updateReceipt': 'Actualizar recibo',
      'saveReceipt': 'Guardar recibo',
      'deleteReceiptTitle': '¿Eliminar recibo?',
      'deleteReceiptConfirm':
          '¿Eliminar "{merchant}" de tu historial local?',
      'cancel': 'Cancelar',
      'delete': 'Eliminar',
      'detectedReceiptText': 'Texto detectado del recibo',
      'close': 'Cerrar',
      'monthlyExportSection': 'EXPORTACIÓN MENSUAL',
      'exportMonthToPdf': 'Exportar mes a PDF',
      'exportToCsv': 'Exportar a CSV',
      'pdfExportFailed': 'Error al exportar PDF: {error}',
      'csvExportFailed': 'Error al exportar CSV: {error}',
      'noReceiptsForMonth': 'No hay recibos registrados en {month}.',
      'preferencesSection': 'PREFERENCIAS',
      'defaultCurrency': 'Moneda predeterminada',
      'languageTitle': 'Idioma',
      'systemDefault': 'Idioma del sistema',
      'appearance': 'Apariencia',
      'themeSystem': 'Sistema',
      'themeLight': 'Claro',
      'themeDark': 'Oscuro',
      'privacyAboutSection': 'PRIVACIDAD Y ACERCA DE',
      'privacyPolicy': 'Política de privacidad',
      'privacyPolicySub': 'OCR 100 % local • Cero datos recopilados',
      'versionTitle': 'Recito v1.0.0',
      'versionSub': 'Escáner sin conexión • Sin anuncios ni cuentas',
      'privacyPill': '100 % en tu dispositivo • Cero recopilación',
      'privacyS1Title': '1. Solo procesamiento local',
      'privacyS1Body':
          'Recito procesa todas las fotos de recibos en tu dispositivo con Google ML Kit. Las imágenes y textos nunca se suben a servidores externos.',
      'privacyS2Title': '2. Cero datos recopilados o compartidos',
      'privacyS2Body':
          'Recito no recopila, rastrea, vende ni comparte información personal, analíticas ni registros financieros. No hay cuentas, nube ni anuncios.',
      'privacyS3Title': '3. Almacenamiento local',
      'privacyS3Body':
          'Tus recibos, importes, notas y fotos se guardan exclusivamente en la base SQLite privada de tu dispositivo. Desinstalar Recito elimina todos los datos.',
      'privacyS4Title': '4. Permisos utilizados',
      'privacyS4Body':
          'Los permisos de Cámara y Galería se solicitan únicamente cuando eliges fotografiar o seleccionar un recibo.',
      'privacyS5Title': '5. Exportaciones iniciadas por ti',
      'privacyS5Body':
          'Al exportar a PDF o CSV, Recito crea el archivo localmente y abre la hoja de compartir de Android para que tú decidas dónde guardarlo.',
      'openHostedPolicy': 'Abrir política de privacidad web',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales
        .any((supported) => supported.languageCode == locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
