import 'package:flutter/material.dart';

import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/utils/form_validators.dart';
import 'package:ilist/core/utils/app_log.dart';

import '../utils/shopping_list_form_decoration.dart';

class ShoppingListNameField extends StatelessWidget {
  const ShoppingListNameField({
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      textInputAction: TextInputAction.next,
      textDirection: TextDirection.rtl,
      style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 18),
      onFieldSubmitted: onFieldSubmitted,
      decoration: ShoppingListFormDecoration.build(
        context,
        labelText: 'نام لیست',
        hintText: 'مثلاً خرید خانه',
      ),
      validator: (value) {
        return FormValidators.requiredName(
          value,
          context.l10n,
          section: AppLog.listForm,
        );
      },
    );
  }
}
