import 'package:ilist/core/config/theme/i_color_plat.dart';
import 'package:ilist/ilist.dart';

class IAppTheme {
  ThemeData get darkTheme {
    return ThemeData(
      fontFamily: 'Qs_Iranyekan',
      primaryColor: IColorPlat.primaryVariant,
      scaffoldBackgroundColor: IColorPlat.onSurface,
      colorScheme: ColorScheme(
        primary: IColorPlat.primaryVariant,
        secondary: IColorPlat.secondaryVariant,
        surface: IColorPlat.onSurface,
        error: IColorPlat.error,
        onPrimary: IColorPlat.textLight,
        onSecondary: IColorPlat.text,
        onSurface: IColorPlat.text,
        onError: Colors.redAccent,
        brightness: Brightness.light,
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          color: IColorPlat.text,
          fontWeight: FontWeight.w800,
        ),
        headlineMedium: TextStyle(
          color: IColorPlat.text,
          fontWeight: FontWeight.w600,
        ),
        headlineSmall: TextStyle(color: IColorPlat.text),
        displayLarge: TextStyle(
          color: IColorPlat.text,
          fontWeight: FontWeight.w800,
        ),
        displayMedium: TextStyle(
          color: IColorPlat.text,
          fontWeight: FontWeight.w600,
        ),
        displaySmall: TextStyle(color: IColorPlat.text),
        titleLarge: TextStyle(
          color: IColorPlat.text,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: IColorPlat.text,
          fontWeight: FontWeight.w500,
        ),
        titleSmall: TextStyle(color: IColorPlat.text),
        bodyLarge: TextStyle(
          color: IColorPlat.text,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: TextStyle(
          color: IColorPlat.text,
          fontWeight: FontWeight.w500,
        ),
        bodySmall: TextStyle(color: IColorPlat.text),
        labelLarge: TextStyle(
          color: IColorPlat.text,
          fontWeight: FontWeight.w600,
        ),
        labelMedium: TextStyle(
          color: IColorPlat.text,
          fontWeight: FontWeight.w500,
        ),
        labelSmall: TextStyle(color: IColorPlat.text),
      ),
    );
  }

  ThemeData get lightTheme => ThemeData(
    fontFamily: 'Qs_Iranyekan',
    primaryColor: IColorPlat.primary,
    scaffoldBackgroundColor: IColorPlat.surface,
    colorScheme: ColorScheme(
      primary: IColorPlat.primary,
      secondary: IColorPlat.secondary,
      surface: IColorPlat.surface,
      error: IColorPlat.error,
      onPrimary: IColorPlat.text,
      onSecondary: IColorPlat.textLight,
      onSurface: IColorPlat.text,
      onError: IColorPlat.error,
      brightness: Brightness.light,
    ),
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        color: IColorPlat.textLight,
        fontWeight: FontWeight.w800,
      ),
      headlineMedium: TextStyle(
        color: IColorPlat.textLight,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: TextStyle(color: IColorPlat.textLight),
      displayLarge: TextStyle(
        color: IColorPlat.textLight,
        fontWeight: FontWeight.w800,
      ),
      displayMedium: TextStyle(
        color: IColorPlat.textLight,
        fontWeight: FontWeight.w600,
      ),
      displaySmall: TextStyle(color: IColorPlat.textLight),
      titleLarge: TextStyle(
        color: IColorPlat.textLight,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        color: IColorPlat.textLight,
        fontWeight: FontWeight.w500,
      ),
      titleSmall: TextStyle(color: IColorPlat.textLight),
      bodyLarge: TextStyle(
        color: IColorPlat.textLight,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: TextStyle(
        color: IColorPlat.textLight,
        fontWeight: FontWeight.w500,
      ),
      bodySmall: TextStyle(color: IColorPlat.textLight),
      labelLarge: TextStyle(
        color: IColorPlat.textLight,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: TextStyle(
        color: IColorPlat.textLight,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: TextStyle(color: IColorPlat.textLight),
    ),
  );
}
