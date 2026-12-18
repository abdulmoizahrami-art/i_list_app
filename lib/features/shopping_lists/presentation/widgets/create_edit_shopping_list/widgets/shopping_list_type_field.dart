import 'package:flutter/material.dart';

import '../utils/shopping_list_form_decoration.dart';

typedef ShoppingListTypeChanged =
    void Function(String? selectedType, String typeValue);

class ShoppingListTypeField extends StatelessWidget {
  const ShoppingListTypeField({
    super.key,
    required this.controller,
    required this.selectedType,
    required this.enabled,
    required this.isEditing,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String? selectedType;
  final bool enabled;
  final bool isEditing;
  final ShoppingListTypeChanged onChanged;

  static const _customTypeValue = '__custom_list_type__';

  static const _commonTypes = ['عید', 'خانه', 'دوکان', 'دلخواه'];

  Future<String?> _showCustomTypeDialog(BuildContext context) async {
    final dialogController = TextEditingController(text: controller.text);
    final theme = Theme.of(context);

    try {
      return await showDialog<String>(
        context: context,
        builder: (dialogContext) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: theme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            title: const Text('نوع دلخواه'),
            content: TextField(
              controller: dialogController,
              autofocus: true,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 18,
              ),
              decoration: ShoppingListFormDecoration.build(
                dialogContext,
                hintText: 'نوع خرید را بنویسید',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  'لغو',
                  style: TextStyle(color: theme.colorScheme.primary),
                ),
              ),
              TextButton(
                onPressed: () {
                  final value = dialogController.text.trim();

                  if (value.isNotEmpty) {
                    Navigator.pop(dialogContext, value);
                  }
                },
                child: Text(
                  'ثبت',
                  style: TextStyle(color: theme.colorScheme.primary),
                ),
              ),
            ],
          ),
        ),
      );
    } finally {
      dialogController.dispose();
    }
  }

  Future<void> _handleChanged(BuildContext context, String? value) async {
    if (value == null) return;

    if (value == 'دلخواه' || value == _customTypeValue) {
      final customType = await _showCustomTypeDialog(context);

      if (customType == null || customType.trim().isEmpty) {
        if (!isEditing && controller.text.isEmpty) {
          onChanged(null, controller.text);
        }
        return;
      }

      onChanged('دلخواه', customType.trim());
      return;
    }

    onChanged(value, value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final dropdownValue = selectedType == 'دلخواه'
        ? _customTypeValue
        : selectedType;

    return DropdownButtonFormField<String>(
      key: ValueKey(dropdownValue),
      initialValue: dropdownValue,
      isExpanded: true,
      dropdownColor: theme.brightness == Brightness.dark
          ? const Color(0xFF2A2117)
          : theme.colorScheme.surface,
      style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 18),
      decoration: ShoppingListFormDecoration.build(
        context,
        labelText: 'نوع خرید',
      ),
      items: [
        ..._commonTypes.map(
          (type) => DropdownMenuItem(value: type, child: Text(type)),
        ),
        if (selectedType == 'دلخواه' && controller.text.trim().isNotEmpty)
          DropdownMenuItem(
            value: _customTypeValue,
            child: Text(controller.text.trim()),
          ),
      ],
      onChanged: enabled ? (value) => _handleChanged(context, value) : null,
    );
  }
}
