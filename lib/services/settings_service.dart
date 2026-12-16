import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local-only settings store backed by SharedPreferences.
class SettingsService extends ChangeNotifier {
  static const String _currencyKey = 'recito_currency';
  static const String _themeModeKey = 'recito_theme_mode';
  static const String _languageCodeKey = 'recito_language';

  /// Hosted GitHub Pages Privacy Policy URL.
  static const String privacyPolicyUrl =
      'https://mohammed-el-baraka.github.io/recito/privacy.html';

  SharedPreferences? _prefs;
  String _currency = 'MAD';
  ThemeMode _themeMode = ThemeMode.system;
  String? _languageCode;

  String get currency => _currency;
  ThemeMode get themeMode => _themeMode;
  String? get languageCode => _languageCode;

  /// Explicit locale override, or `null` to follow the device's system language.
  Locale? get locale =>
      _languageCode == null ? null : Locale(_languageCode!);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _currency = _prefs?.getString(_currencyKey) ?? 'MAD';
    final storedTheme = _prefs?.getString(_themeModeKey);
    _themeMode = switch (storedTheme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final storedLang = _prefs?.getString(_languageCodeKey);
    _languageCode = (storedLang == null || storedLang.isEmpty) ? null : storedLang;
  }

  Future<void> setCurrency(String currencyCode) async {
    if (_currency == currencyCode) return;
    _currency = currencyCode;
    notifyListeners();
    await _prefs?.setString(_currencyKey, currencyCode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs?.setString(_themeModeKey, value);
  }

  Future<void> setLanguageCode(String? code) async {
    final normalized = (code == null || code.isEmpty) ? null : code;
    if (_languageCode == normalized) return;
    _languageCode = normalized;
    notifyListeners();
    if (normalized == null) {
      await _prefs?.remove(_languageCodeKey);
    } else {
      await _prefs?.setString(_languageCodeKey, normalized);
    }
  }
}
