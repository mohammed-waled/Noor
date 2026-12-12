import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// الثيم الفاتح والغامق من نفس الهوية: أخضر غامق + كريمي + ذهبي.
class AppTheme {
  const AppTheme._();

  static const String uiFont = 'Tajawal';
  static const String displayFont = 'ArefRuqaa';
  static const String quranFont = 'Amiri';

  static TextStyle quranStyle({
    required double fontScale,
    Color? color,
    double baseSize = 24,
  }) {
    return TextStyle(
      fontFamily: quranFont,
      fontSize: baseSize * fontScale,
      height: 2.05,
      color: color,
    );
  }

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isLight = brightness == Brightness.light;
    final ColorScheme scheme = isLight
        ? const ColorScheme(
            brightness: Brightness.light,
            primary: AppColors.greenDeep,
            onPrimary: AppColors.cream,
            primaryContainer: AppColors.greenSoft,
            onPrimaryContainer: AppColors.greenDeep,
            secondary: AppColors.gold,
            onSecondary: AppColors.greenDeep,
            secondaryContainer: Color(0xFFF3E4BF),
            onSecondaryContainer: AppColors.greenDeep,
            surface: AppColors.creamCard,
            onSurface: AppColors.ink,
            surfaceContainerHighest: AppColors.cream,
            onSurfaceVariant: AppColors.inkSoft,
            outline: AppColors.line,
            outlineVariant: AppColors.line,
            error: Color(0xFFB3261E),
            onError: Colors.white,
          )
        : const ColorScheme(
            brightness: Brightness.dark,
            primary: AppColors.greenSoft,
            onPrimary: AppColors.greenDeep,
            primaryContainer: AppColors.green,
            onPrimaryContainer: AppColors.darkInk,
            secondary: AppColors.goldSoft,
            onSecondary: AppColors.greenDeep,
            secondaryContainer: AppColors.green,
            onSecondaryContainer: AppColors.darkInk,
            surface: AppColors.darkSurface,
            onSurface: AppColors.darkInk,
            surfaceContainerHighest: AppColors.darkSurface,
            onSurfaceVariant: AppColors.darkInkSoft,
            outline: AppColors.darkLine,
            outlineVariant: AppColors.darkLine,
            error: Color(0xFFFFB4AB),
            onError: Color(0xFF690005),
          );

    final Color background =
        isLight ? AppColors.cream : AppColors.darkBackground;
    final ThemeData base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: uiFont,
    );

    final TextTheme text = base.textTheme.apply(
      fontFamily: uiFont,
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    return base.copyWith(
      textTheme: text.copyWith(
        displayLarge: text.displayLarge?.copyWith(fontFamily: displayFont),
        displayMedium: text.displayMedium?.copyWith(fontFamily: displayFont),
        displaySmall: text.displaySmall?.copyWith(fontFamily: displayFont),
        headlineMedium: text.headlineMedium?.copyWith(fontFamily: displayFont),
        headlineSmall: text.headlineSmall?.copyWith(fontFamily: displayFont),
        titleLarge: text.titleLarge?.copyWith(
          fontFamily: displayFont,
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isLight ? AppColors.greenDeep : AppColors.darkSurface,
        foregroundColor: AppColors.cream,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontFamily: uiFont,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: AppColors.cream,
        ),
        iconTheme: const IconThemeData(color: AppColors.cream),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outline.withValues(alpha: 0.9)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? AppColors.creamCard : AppColors.darkSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(
          fontFamily: uiFont,
          fontSize: 15,
          color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
        ),
        prefixIconColor: AppColors.gold,
        suffixIconColor: scheme.onSurfaceVariant,
        border: _border(scheme.outline),
        enabledBorder: _border(scheme.outline),
        focusedBorder: _border(AppColors.gold, width: 1.8),
        errorBorder: _border(scheme.error),
        focusedErrorBorder: _border(scheme.error, width: 1.8),
        errorStyle: TextStyle(
          fontFamily: uiFont,
          fontSize: 12.5,
          color: scheme.error,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isLight ? AppColors.greenDeep : AppColors.gold,
          foregroundColor: isLight ? AppColors.cream : AppColors.greenDeep,
          minimumSize: const Size.fromHeight(52),
          textStyle: const TextStyle(
            fontFamily: uiFont,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isLight ? AppColors.greenDeep : AppColors.goldSoft,
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: uiFont,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isLight ? AppColors.green : AppColors.goldSoft,
          textStyle: const TextStyle(
            fontFamily: uiFont,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isLight ? AppColors.creamCard : AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.gold.withValues(alpha: 0.22),
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStatePropertyAll<TextStyle>(
          TextStyle(
            fontFamily: uiFont,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outline.withValues(alpha: 0.7),
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isLight ? AppColors.greenDeep : AppColors.cream,
        contentTextStyle: TextStyle(
          fontFamily: uiFont,
          color: isLight ? AppColors.cream : AppColors.greenDeep,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
