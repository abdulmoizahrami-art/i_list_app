import 'package:flutter/material.dart';

class ShoppingListSubmitButton extends StatelessWidget {
  const ShoppingListSubmitButton({
    super.key,
    required this.loading,
    required this.hydrating,
    required this.isEditing,
    required this.onPressed,
  });

  final bool loading;
  final bool hydrating;
  final bool isEditing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: double.infinity,
      height: 68,
      child: FilledButton(
        onPressed: loading || hydrating ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: loading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: theme.colorScheme.onPrimary,
                ),
              )
            : Text(
                isEditing ? 'ذخیره تغییرات' : 'افزودن',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
      ),
    );
  }
}
