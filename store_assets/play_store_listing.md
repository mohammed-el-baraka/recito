# Recito — Google Play Store Listing & Data Safety Guide

## 1. App Title
- **Requested Title (31 chars):** `Recito: Offline Receipt Scanner`
- **Play Console Note:** Google Play enforces a **30-character limit** on the App Name field. If Play Console rejects 31 characters, use this exact 28-character version:
  `Recito: Offline Receipt Scan` (28 chars)

---

## 2. Short Description (73 / 80 chars)
```text
Scan receipts & track expenses 100% offline. No accounts, no ads, private.
```
*(Character count: 74 characters — well within Google Play's 80-character limit.)*

---

## 3. Full Description (ASO-Optimized)
```text
Recito is a fast, minimal, 100% offline receipt scanner and expense tracker built for privacy.

Point your camera at any paper receipt—or pick an image from your gallery—and Recito reads the merchant, total amount, and date right on your device. No internet connection, no API keys, no sign-ups, and zero ads.

WHY RECITO?
• 100% Offline On-Device OCR: Powered by Google ML Kit text recognition running locally on your phone. Your receipts never leave your device.
• Zero Accounts & Zero Ads: Open the app and start scanning immediately. No onboarding walls, no subscriptions, no tracking.
• Instant Smart Review: Merchant, total, and date are pre-filled automatically. Adjust anything in 2 seconds and tap Save.
• Clear Monthly Overview: See your total spent this month and a clean category breakdown bar (Food, Transport, Shopping, Bills, Other).
• One-Tap PDF & CSV Export: Share clean monthly PDF expense reports or spreadsheet-ready CSV files anytime.
• Multi-Currency, Multi-Language & Dark Mode: Supports MAD, USD, EUR, GBP, CAD, CHF, AED, and SAR; localized in English, French, Arabic (RTL), and Spanish; with crisp Light & Dark Material 3 themes.

BUILT FOR SIMPLICITY
Recito replaces bloated finance apps with three clean screens:
1. Expenses: Monthly summary card, category bar, search, and chronological receipt history.
2. Scan & Review: Camera, gallery, or manual entry with quick photo preview.
3. Export & Settings: Monthly PDF/CSV export, currency selector, and theme toggle.

Your financial data belongs on your phone—nowhere else.
```

---

## 4. Google Play Data Safety Form Answers

Because Recito uses **zero analytics**, **zero ads**, **zero cloud servers**, and **no `INTERNET` permission** in `AndroidManifest.xml`, fill out the Play Console **Data Safety** questionnaire as follows:

1. **Overview — Does your app collect or share any of the required user data types?**
   - Answer: **No**
2. **Is all of the user data collected by your app encrypted in transit?**
   - *(Not applicable when "No" is selected above; if asked in general, Recito performs no network transmission.)*
3. **Do you provide a way for users to request that their data is deleted?**
   - *(Not applicable when no user data is collected, as all data lives locally on the user's device.)*
4. **Data types collected / shared:**
   - **None** (All categories unchecked).
5. **Privacy Policy URL:**
   - Deployed at:
     `https://mohammed-el-baraka.github.io/recito/privacy.html`
