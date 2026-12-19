import 'package:flutter/material.dart';
import 'package:ilist/app/theme/app_colors.dart';

class ShoppingListCardColors {
  const ShoppingListCardColors({
    required this.card,
    required this.text,
    required this.secondaryText,
  });

  final Color card;
  final Color text;
  final Color secondaryText;

  static const _lightCards = <Color>[
    Color(0xFFFF8800),
    Color(0xFFF6C38F),
    Color(0xFFFFB45C),
    Color(0xFFFFE0B8),
  ];

  static const _darkCards = <Color>[
    Color(0xFFFF8800),
    Color(0xFFC56B10),
    Color(0xFF8A4E12),
    Color(0xFF5C3A1C),
  ];

  factory ShoppingListCardColors.fromIndex(BuildContext context, int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? _darkCards : _lightCards;
    final cardColor = palette[index % palette.length];
    final useWhiteText =
        ThemeData.estimateBrightnessForColor(cardColor) == Brightness.dark ||
        cardColor == AppColors.primary;

    return ShoppingListCardColors(
      card: cardColor,
      text: useWhiteText ? Colors.white : const Color(0xFF2A1B0F),
      secondaryText: useWhiteText
          ? const Color(0xFFFFF0DE)
          : const Color(0xFF825735),
    );
  }
}
