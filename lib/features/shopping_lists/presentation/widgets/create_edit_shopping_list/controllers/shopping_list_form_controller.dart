import 'package:flutter/material.dart';

class ShoppingListFormController {
  final formKey = GlobalKey<FormState>();

  final scrollController = ScrollController();

  final nameController = TextEditingController();
  final budgetController = TextEditingController();
  final detailsController = TextEditingController();
  final typeController = TextEditingController();

  final nameFocus = FocusNode();
  final budgetFocus = FocusNode();
  final detailsFocus = FocusNode();

  String? selectedCommonType;

  String currency = 'AFN';

  DateTime date = DateTime.now();

  void dispose() {
    scrollController.dispose();

    nameController.dispose();
    budgetController.dispose();
    detailsController.dispose();
    typeController.dispose();

    nameFocus.dispose();
    budgetFocus.dispose();
    detailsFocus.dispose();
  }
}
