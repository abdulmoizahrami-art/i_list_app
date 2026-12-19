import 'package:flutter/material.dart';
import 'package:ilist/app/theme/app_colors.dart';
import 'package:ilist/core/constants/app_constants.dart';

abstract final class AppTheme {
  static const String _fontFamily = 'Qs_Iranyekan';

  static ThemeData light() {
    return _theme(
      brightness: Brightness.light,
      scaffold: AppColors.lightBackground,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightText,
      muted: AppColors.lightMutedText,
    );
  }

  static ThemeData dark() {
    return _theme(
      brightness: Brightness.dark,
      scaffold: AppColors.darkBackground,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkText,
      muted: AppColors.darkMutedText,
    );
  }

  static ThemeData walletFrom(ThemeData base) {
    final isDark = base.brightness == Brightness.dark;
    final primary = isDark
        ? AppColors.walletDarkPrimary
        : AppColors.walletPrimary;
    final primarySoft = isDark
        ? AppColors.walletDarkPrimary
        : AppColors.walletPrimarySoft;
    final scaffold = isDark
        ? base.scaffoldBackgroundColor
        : AppColors.walletLightBackground;

    return base.copyWith(
      fontFamily: _fontFamily,
      textTheme: base.textTheme.apply(fontFamily: _fontFamily),
      primaryTextTheme: base.primaryTextTheme.apply(fontFamily: _fontFamily),
      colorScheme: base.colorScheme.copyWith(
        primary: primary,
        secondary: primarySoft,
        primaryContainer: primarySoft,
        onPrimary: AppColors.onPrimary,
      ),
      scaffoldBackgroundColor: scaffold,
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: scaffold,
        foregroundColor: base.colorScheme.onSurface,
        titleTextStyle: base.appBarTheme.titleTextStyle?.copyWith(
          fontFamily: _fontFamily,
          color: base.colorScheme.onSurface,
        ),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: primary.withValues(alpha: 0.08),
        labelStyle: base.inputDecorationTheme.labelStyle?.copyWith(
          fontFamily: _fontFamily,
        ),
        hintStyle: base.inputDecorationTheme.hintStyle?.copyWith(
          fontFamily: _fontFamily,
        ),
        floatingLabelStyle: base.inputDecorationTheme.floatingLabelStyle
            ?.copyWith(fontFamily: _fontFamily),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: AppColors.onPrimary,
          minimumSize: const Size.fromHeight(64),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          textStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 2,
      ),
      chipTheme: base.chipTheme.copyWith(
        selectedColor: primarySoft,
        checkmarkColor: primary,
        labelStyle: (base.chipTheme.labelStyle ?? base.textTheme.bodyMedium)
            ?.copyWith(fontFamily: _fontFamily),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      dialogTheme: base.dialogTheme.copyWith(
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          fontFamily: _fontFamily,
        ),
        contentTextStyle: base.textTheme.bodyLarge?.copyWith(
          fontFamily: _fontFamily,
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme({
    required Color color,
    required Color muted,
  }) {
    return TextTheme(
      displayLarge: TextStyle(
        color: color,
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w800,
        fontSize: 40,
        height: 1.2,
      ),
      displayMedium: TextStyle(
        color: color,
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w700,
        fontSize: 32,
        height: 1.25,
      ),
      headlineMedium: TextStyle(
        color: color,
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w700,
        fontSize: 24,
      ),
      titleLarge: TextStyle(
        color: color,
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w700,
        fontSize: 20,
      ),
      titleMedium: TextStyle(
        color: color,
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 16,
      ),
      bodyLarge: TextStyle(
        color: color,
        fontFamily: _fontFamily,
        fontSize: 16,
        height: 1.4,
      ),
      bodyMedium: TextStyle(
        color: muted,
        fontFamily: _fontFamily,
        fontSize: 14,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        color: AppColors.onPrimary,
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 18,
      ),
    );
  }

  static ThemeData _theme({
    required Brightness brightness,
    required Color scaffold,
    required Color surface,
    required Color onSurface,
    required Color muted,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.primarySoft,
      onSecondary: onSurface,
      surface: surface,
      onSurface: onSurface,
      error: AppColors.error,
      onError: AppColors.onPrimary,
    );

    final textTheme = _buildTextTheme(color: onSurface, muted: muted);

    return ThemeData(
      useMaterial3: true,
      fontFamily: _fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffold,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.primary.withValues(alpha: 0.08),
        labelStyle: textTheme.bodyLarge,
        hintStyle: textTheme.bodyMedium,
        floatingLabelStyle: textTheme.bodyMedium?.copyWith(color: onSurface),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: onSurface.withValues(alpha: 0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: onSurface.withValues(alpha: 0.18)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorStyle: TextStyle(
          color: brightness == Brightness.dark
              ? const Color(0xFFFF6B6B)
              : AppColors.error,
          fontFamily: _fontFamily,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          minimumSize: const Size.fromHeight(64),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          textStyle: TextStyle(
            fontFamily: _fontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(color: onSurface.withValues(alpha: 0.08)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 2,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: textTheme.titleMedium?.copyWith(
            fontFamily: _fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        labelStyle: textTheme.bodyMedium?.copyWith(color: onSurface),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(textStyle: textTheme.bodyLarge),
    );
  }
}
