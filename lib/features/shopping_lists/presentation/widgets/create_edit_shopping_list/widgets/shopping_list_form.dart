import 'package:flutter/material.dart';

import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/models/wallet_currency.dart';

import 'shopping_list_budget_field.dart';
import 'shopping_list_details_field.dart';
import 'shopping_list_name_field.dart';
import 'shopping_list_type_field.dart';

class ShoppingListForm extends StatelessWidget {
  const ShoppingListForm({
    super.key,
    required this.formKey,
    required this.budgetController,
    required this.nameController,
    required this.detailsController,
    required this.typeController,
    required this.budgetFocus,
    required this.nameFocus,
    required this.detailsFocus,
    required this.enabled,
    required this.selectedType,
    required this.isEditing,
    required this.onTypeChanged,
    required this.onBudgetSubmitted,
    required this.onNameSubmitted,
    required this.currencies,
    required this.selectedCurrency,
    required this.onCurrencyChanged,
    this.onAddCurrency,
  });

  final GlobalKey<FormState> formKey;

  final TextEditingController budgetController;
  final TextEditingController nameController;
  final TextEditingController detailsController;
  final TextEditingController typeController;

  final FocusNode budgetFocus;
  final FocusNode nameFocus;
  final FocusNode detailsFocus;

  final bool enabled;
  final String? selectedType;
  final bool isEditing;

  final ShoppingListTypeChanged onTypeChanged;
  final ValueChanged<String> onBudgetSubmitted;
  final ValueChanged<String> onNameSubmitted;
  final List<WalletCurrency> currencies;
  final String selectedCurrency;
  final ValueChanged<String> onCurrencyChanged;
  final VoidCallback? onAddCurrency;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: AppSpacing.md),
          ShoppingListBudgetField(
            controller: budgetController,
            focusNode: budgetFocus,
            enabled: enabled,
            onFieldSubmitted: onBudgetSubmitted,
            currencies: currencies,
            selectedCurrency: selectedCurrency,
            onCurrencyChanged: onCurrencyChanged,
            onAddCurrency: onAddCurrency,
          ),
          SizedBox(height: AppSpacing.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: ShoppingListTypeField(
                  controller: typeController,
                  selectedType: selectedType,
                  enabled: enabled,
                  isEditing: isEditing,
                  onChanged: onTypeChanged,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 5,
                child: ShoppingListNameField(
                  controller: nameController,
                  focusNode: nameFocus,
                  enabled: enabled,
                  onFieldSubmitted: onNameSubmitted,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xl),
          ShoppingListDetailsField(
            controller: detailsController,
            focusNode: detailsFocus,
            enabled: enabled,
          ),
        ],
      ),
    );
  }
}
