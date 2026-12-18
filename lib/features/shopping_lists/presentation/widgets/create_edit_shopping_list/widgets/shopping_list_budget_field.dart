import 'package:flutter/material.dart';

import 'package:ilist/core/utils/money.dart';

import '../utils/shopping_list_form_decoration.dart';

class ShoppingListBudgetField extends StatelessWidget {
  const ShoppingListBudgetField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final ValueChanged<String> onFieldSubmitted;

  String? _validateBudget(String? value) {
    final raw = value?.trim() ?? '';

    if (raw.isEmpty) {
      return 'مبلغ مورد نظر را وارد کنید';
    }

    final parsed = Money.tryParse(raw);

    if (parsed == null) {
      return 'مبلغ واردشده معتبر نیست';
    }

    if (parsed < 0) {
      return 'مبلغ نمی‌تواند منفی باشد';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.right,
      onFieldSubmitted: onFieldSubmitted,
      style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 18),
      decoration: ShoppingListFormDecoration.build(
        context,
        labelText: 'مبلغ مورد نظر',
        hintText: 'مثلاً 5000',
        suffixText: 'AFN',
      ),
      validator: _validateBudget,
    );
  }
}
