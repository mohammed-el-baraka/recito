# AGENTS.md — Recito

Recito is a clean, minimal, **100% offline** Android receipt and expense scanner built with Flutter, Material 3, on-device Google ML Kit OCR, and local SQLite storage.

## Folder Structure

```text
lib/
  main.dart                     # App entry point, ThemeMode & Locale listener, direct launch to AppShell
  l10n/
    app_localizations.dart      # Multi-language localization (English, French, Arabic RTL, Spanish)
  models/
    parsed_receipt.dart         # Output model from receipt_parser.dart
    receipt.dart                # Receipt entity & ReceiptCategory enum
  screens/
    app_shell.dart              # 2-tab Material 3 NavigationBar shell (Expenses, Export & Settings)
    export_settings_screen.dart # Monthly PDF/CSV export, currency, theme, privacy policy
    home_screen.dart            # Monthly summary card, category bar, search, receipt list, + FAB
    scan_review_screen.dart     # Camera/Gallery OCR review, edit, and manual entry form
  services/
    database_service.dart       # Local SQLite CRUD via sqflite
    export_service.dart         # RFC-4180 CSV & A4 monthly PDF export + share_plus
    image_storage_service.dart  # Persists receipt photos inside app documents directory
    ocr_service.dart            # On-device text recognition via google_mlkit_text_recognition
    receipt_parser.dart         # Pure Dart regex/heuristic OCR text parser
    settings_service.dart       # SharedPreferences persistence for currency & ThemeMode
  theme/
    app_theme.dart              # Light & Dark Material 3 themes (Slate #0F172A, White #FFFFFF, Emerald #10B981)
  utils/
    currency_formatter.dart     # Currency metadata & amount formatting helpers
  widgets/
    monthly_summary_card.dart   # Total spent card + stacked category breakdown bar
    privacy_policy_sheet.dart   # In-app Privacy Policy viewer + hosted link
    receipt_list_tile.dart      # Minimal receipt card row
    scan_source_sheet.dart      # Camera / Gallery / Manual Entry bottom sheet
assets/
  icon/
    recito_icon.svg             # Master vector app icon
    recito_icon.png             # 1024x1024 app icon
    recito_icon_foreground.png  # 1024x1024 adaptive icon foreground
store_assets/
  feature_graphic.png           # 1024x500 Google Play Store feature graphic
  play_store_listing.md         # ASO title, descriptions, Data Safety answers
  website/
    index.html                  # GitHub Pages landing page
    privacy.html                # Play Store compliant Privacy Policy
test/
  database_service_test.dart    # SQLite CRUD & search tests via sqflite_common_ffi
  export_service_test.dart      # CSV & PDF generation tests
  receipt_parser_test.dart      # Receipt OCR parser unit tests
```

## Core Commands

```bash
# Install dependencies
flutter pub get

# Generate Android adaptive & legacy launcher icons
dart run flutter_launcher_icons

# Static analysis (must pass with 0 issues)
flutter analyze

# Run unit tests
flutter test

# Build debug APK
flutter build apk --debug

# Build signed release App Bundle (.aab) for Google Play
flutter build appbundle --release
```

## Coding & Product Rules

1. **100% Offline & Privacy-First:**
   - **NEVER** add ads, AdMob SDKs, Firebase, analytics, crash reporting, user accounts, login walls, or external API keys.
   - Do **not** add `android.permission.INTERNET` to `android/app/src/main/AndroidManifest.xml`.
   - All OCR must stay strictly on-device via `google_mlkit_text_recognition`.
2. **Simplicity & Material 3:**
   - Keep every screen fast, clean, and uncluttered (Deep Slate `#0F172A`, Crisp White `#FFFFFF`, Emerald `#10B981`).
   - Support both Light and Dark mode seamlessly.
3. **Flutter 3.50+ API Conventions:**
   - Import `package:material_ui/material_ui.dart` (since `package:flutter/material.dart` is deprecated in Flutter 3.50+).
   - Use `CardThemeData` (not `CardTheme`) inside `ThemeData.cardTheme`.
   - Use `.withValues(alpha: ...)` instead of deprecated `.withOpacity(...)`.
   - Use `SharePlus.instance.share(ShareParams(...))` instead of deprecated static `Share.shareXFiles`.
   - Keep `receipt_parser.dart` pure Dart with zero Flutter UI imports so it remains fast and trivially unit-testable.
