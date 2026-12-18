import 'package:flutter/material.dart';

import '../utils/shopping_list_form_decoration.dart';

class ShoppingListDetailsField extends StatelessWidget {
  const ShoppingListDetailsField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.enabled,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      minLines: 5,
      maxLines: 5,
      textInputAction: TextInputAction.newline,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
      textAlignVertical: TextAlignVertical.top,
      style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 18),
      decoration: ShoppingListFormDecoration.build(
        context,
        labelText: 'توضیحات',
        hintText: 'توضیحات مربوط به این لیست',
      ),
    );
  }
}
