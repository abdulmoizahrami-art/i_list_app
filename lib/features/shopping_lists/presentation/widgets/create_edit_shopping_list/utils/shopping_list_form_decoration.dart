import 'package:flutter/material.dart';

class ShoppingListFormDecoration {
  ShoppingListFormDecoration._();

  static InputDecoration build(
    BuildContext context, {
    String? hintText,
    String? labelText,
    String? suffixText,
    Widget? suffixIcon,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final fillColor = isDark
        ? const Color(0xFF2A2117)
        : theme.colorScheme.surface;

    final borderColor = isDark
        ? const Color(0xFFD49A4A)
        : theme.colorScheme.outline.withValues(alpha: 0.45);

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: borderColor, width: 1.2),
    );

    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      suffixText: suffixText,
      suffixIcon: suffixIcon,
      suffixIconConstraints: suffixIcon == null
          ? null
          : const BoxConstraints(minWidth: 88, minHeight: 40),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      floatingLabelStyle: TextStyle(
        color: isDark ? const Color(0xFFBDB2A5) : theme.hintColor,
        fontSize: 14,
      ),
      hintStyle: TextStyle(
        color: theme.hintColor,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 19),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5),
      ),
    );
  }
}
