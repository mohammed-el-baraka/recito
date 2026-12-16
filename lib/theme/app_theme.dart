import 'package:material_ui/material_ui.dart';

/// Brand palette for Recito: Deep Slate, Crisp White, and Emerald Accent.
abstract final class AppColors {
  static const Color slate = Color(0xFF0F172A);
  static const Color slateSurface = Color(0xFF1E293B);
  static const Color slateBorder = Color(0xFF334155);

  static const Color white = Color(0xFFFFFFFF);
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSoftSurface = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);

  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldDark = Color(0xFF059669);

  static const Color mutedTextLight = Color(0xFF64748B);
  static const Color mutedTextDark = Color(0xFF94A3B8);

  static const Color danger = Color(0xFFEF4444);
}

/// Material 3 Light and Dark theme definitions for Recito.
abstract final class AppTheme {
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.emerald,
      onPrimary: AppColors.white,
      primaryContainer: Color(0xFFD1FAE5),
      onPrimaryContainer: Color(0xFF064E3B),
      secondary: AppColors.slate,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.lightSoftSurface,
      onSecondaryContainer: AppColors.slate,
      tertiary: Color(0xFF3B82F6),
      onTertiary: AppColors.white,
      error: AppColors.danger,
      onError: AppColors.white,
      surface: AppColors.lightBackground,
      onSurface: AppColors.slate,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: AppColors.lightBackground,
      surfaceContainer: AppColors.lightSoftSurface,
      surfaceContainerHigh: Color(0xFFE2E8F0),
      surfaceContainerHighest: Color(0xFFCBD5E1),
      onSurfaceVariant: AppColors.mutedTextLight,
      outline: AppColors.lightBorder,
      outlineVariant: Color(0xFFE2E8F0),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: AppColors.lightBackground,
      cardColor: AppColors.lightCard,
      borderColor: AppColors.lightBorder,
      inputFillColor: AppColors.lightSoftSurface,
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.emerald,
      onPrimary: Color(0xFF022C22),
      primaryContainer: Color(0xFF064E3B),
      onPrimaryContainer: Color(0xFFA7F3D0),
      secondary: Color(0xFF94A3B8),
      onSecondary: AppColors.slate,
      secondaryContainer: AppColors.slateSurface,
      onSecondaryContainer: AppColors.white,
      tertiary: Color(0xFF60A5FA),
      onTertiary: AppColors.slate,
      error: Color(0xFFF87171),
      onError: AppColors.slate,
      surface: AppColors.slate,
      onSurface: Color(0xFFF8FAFC),
      surfaceContainerLowest: Color(0xFF0B1120),
      surfaceContainerLow: AppColors.slate,
      surfaceContainer: AppColors.slateSurface,
      surfaceContainerHigh: Color(0xFF283548),
      surfaceContainerHighest: AppColors.slateBorder,
      onSurfaceVariant: AppColors.mutedTextDark,
      outline: AppColors.slateBorder,
      outlineVariant: Color(0xFF1E293B),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: AppColors.slate,
      cardColor: AppColors.slateSurface,
      borderColor: AppColors.slateBorder,
      inputFillColor: Color(0xFF0B1120),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color cardColor,
    required Color borderColor,
    required Color inputFillColor,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.emerald, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.emerald,
        foregroundColor: AppColors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        elevation: 0,
        height: 68,
        indicatorColor: AppColors.emerald.withValues(alpha: 0.16),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? AppColors.emerald : colorScheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        side: BorderSide(color: borderColor),
        selectedColor: AppColors.emerald.withValues(alpha: 0.16),
        checkmarkColor: AppColors.emerald,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
