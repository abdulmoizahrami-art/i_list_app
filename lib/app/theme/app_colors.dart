import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFFFF8800);
  static const Color primarySoft = Color(0xFFF6C38F);
  static const Color primaryMuted = Color(0xFFF6C38F);

  static const Color lightBackground = Color(0xFFFFF8F0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF111111);
  static const Color lightMutedText = Color(0xFF6B6B6B);

  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF111111);
  static const Color darkText = Color(0xFFFFFFFF);
  static const Color darkMutedText = Color(0xFFB3B3B3);

  static const Color error = Color(0xFFB00020);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color walletPrimary = Color(0xFF008894);
  static const Color walletDarkPrimary = Color(0xFF32B8C6);
  static const Color walletPrimarySoft = Color(0xFFB7E4E8);
  static const Color walletLightBackground = Color(0xFFF3FBFC);
  static const Color income = Color(0xFF1B8A5A);
  static const Color expense = Color(0xFFC2410C);
}
