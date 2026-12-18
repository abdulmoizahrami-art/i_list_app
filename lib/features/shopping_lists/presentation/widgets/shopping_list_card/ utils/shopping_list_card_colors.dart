import 'package:flutter/material.dart';

class ShoppingListCardColors {
  const ShoppingListCardColors({
    required this.card,
    required this.text,
    required this.secondaryText,
  });

  final Color card;
  final Color text;
  final Color secondaryText;

  factory ShoppingListCardColors.fromIndex(BuildContext context, int index) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final Color cardColor;

    if (index >= 4 && !isDark) {
      cardColor = Colors.white;
    } else if (index == 0) {
      cardColor = theme.colorScheme.primary;
    } else if (index == 1 || index == 2 || index == 3) {
      cardColor = theme.colorScheme.secondary;
    } else {
      cardColor = theme.colorScheme.background;
    }

    final useWhiteText =
        index < 2 ||
        ThemeData.estimateBrightnessForColor(cardColor) == Brightness.dark;

    return ShoppingListCardColors(
      card: cardColor,
      text: useWhiteText ? Colors.white : Colors.black,
      secondaryText: useWhiteText
          ? const Color(0xFFFFF0DE)
          : const Color(0xFF825735),
    );
  }
}
