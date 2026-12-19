import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/providers/core_providers.dart';
import 'package:ilist/core/utils/app_log.dart';
import 'package:ilist/core/utils/money.dart';
import 'package:ilist/core/widgets/app_back_button.dart';
import 'package:ilist/core/widgets/app_modal_bottom_sheet.dart';
import 'package:ilist/core/widgets/keyboard_aware_bottom_sheet.dart';
import 'package:ilist/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_currency_sheet.dart';

import 'controllers/shopping_list_form_controller.dart';
import 'widgets/shopping_list_form.dart';
import 'widgets/shopping_list_submit_button.dart';

class CreateEditShoppingListSheet extends ConsumerStatefulWidget {
  const CreateEditShoppingListSheet({super.key, this.listId});

  final String? listId;

  bool get isEditing => listId != null;

  static Future<String?> show(BuildContext context, {String? listId}) {
    return showAppModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) {
        return CreateEditShoppingListSheet(listId: listId);
      },
    );
  }

  @override
  ConsumerState<CreateEditShoppingListSheet> createState() =>
      _CreateEditShoppingListSheetState();
}

class _CreateEditShoppingListSheetState
    extends ConsumerState<CreateEditShoppingListSheet> {
  final _form = ShoppingListFormController();

  bool _loading = false;
  bool _hydrating = false;

  @override
  void initState() {
    super.initState();

    _form.nameFocus.addListener(
      () => _ensureFocusedFieldVisible(_form.nameFocus),
    );

    _form.budgetFocus.addListener(
      () => _ensureFocusedFieldVisible(_form.budgetFocus),
    );

    _form.detailsFocus.addListener(
      () => _ensureFocusedFieldVisible(_form.detailsFocus),
    );

    if (widget.isEditing) {
      Future.microtask(_hydrate);
    }
  }

  void _ensureFocusedFieldVisible(FocusNode focusNode) {
    if (!focusNode.hasFocus) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_form.scrollController.hasClients) return;

      final renderBox = focusNode.context?.findRenderObject() as RenderBox?;
      if (renderBox == null) return;

      final offset = renderBox.localToGlobal(Offset.zero).dy;
      final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
      final target = offset - 120 - keyboardInset;

      if (target < 0) {
        _form.scrollController.animateTo(
          (_form.scrollController.offset + target).clamp(
            0.0,
            _form.scrollController.position.maxScrollExtent,
          ),
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _hydrate() async {
    if (!mounted) return;

    setState(() {
      _hydrating = true;
    });

    try {
      final list = await ref
          .read(shoppingListRepositoryProvider)
          .getList(widget.listId!);

      if (!mounted) return;

      if (list == null) {
        AppLog.error(
          AppLog.listForm,
          'List not found while editing ${widget.listId}',
        );

        Navigator.of(context).pop();
        return;
      }

      _form.nameController.text = list.name;
      _form.budgetController.text = _formatBudgetForInput(list.budgetPul);
      _form.detailsController.text = list.details ?? '';
      _form.typeController.text = list.type;

      final savedType = list.type.trim();

      _form.selectedCommonType =
          const ['عید', 'خانه', 'دوکان', 'دلخواه'].contains(savedType)
          ? savedType
          : savedType.isEmpty
          ? null
          : 'دلخواه';

      _form.date = list.date;
      _form.currency = list.currency.trim().isEmpty
          ? WalletCurrency.afn.code
          : list.currency.trim().toUpperCase();

      AppLog.info(AppLog.listForm, 'Loaded list ${widget.listId} for edit');
    } catch (error, stack) {
      AppLog.error(
        AppLog.listForm,
        'Failed to load list ${widget.listId} for edit',
        error: error,
        stackTrace: stack,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.genericError)));
    } finally {
      if (mounted) {
        setState(() {
          _hydrating = false;
        });
      }
    }
  }

  Future<void> _addCurrency() async {
    final enabled =
        ref.read(walletCurrenciesProvider).valueOrNull ??
        const [WalletCurrency.afn];
    final available = WalletCurrency.addable
        .where((currency) => !enabled.contains(currency))
        .toList();
    final selected = await WalletCurrencySheet.show(
      context,
      available: available,
      existing: enabled,
    );
    if (selected == null) return;
    await ref.read(walletRepositoryProvider).addCurrency(selected);
    if (!mounted) return;
    setState(() {
      _form.currency = selected.code;
    });
  }

  String _formatBudgetForInput(int budgetPul) {
    final major = budgetPul ~/ 100;
    final minor = budgetPul % 100;

    if (minor == 0) {
      return major.toString();
    }

    return '$major.${minor.toString().padLeft(2, '0')}';
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_form.formKey.currentState!.validate()) {
      return;
    }

    final budgetPul = Money.tryParse(_form.budgetController.text);

    if (budgetPul == null) {
      return;
    }

    setState(() {
      _loading = true;
    });

    final repository = ref.read(shoppingListRepositoryProvider);

    try {
      if (widget.isEditing) {
        await repository.updateList(
          id: widget.listId!,
          name: _form.nameController.text.trim(),
          details: _form.detailsController.text.trim(),
          type: _form.typeController.text.trim(),
          currency: _form.currency,
          budgetPul: budgetPul,
          date: _form.date,
        );

        AppLog.info(AppLog.listForm, 'Updated list ${widget.listId}');

        if (!mounted) return;

        Navigator.of(context).pop(widget.listId);
      } else {
        final id = await repository.createList(
          name: _form.nameController.text.trim(),
          details: _form.detailsController.text.trim(),
          type: _form.typeController.text.trim(),
          currency: _form.currency,
          budgetPul: budgetPul,
          date: _form.date,
        );

        AppLog.info(AppLog.listForm, 'Created list $id');

        if (!mounted) return;

        Navigator.of(context).pop(id);
      }
    } catch (error, stack) {
      AppLog.error(
        AppLog.listForm,
        widget.isEditing
            ? 'Failed to update list ${widget.listId}'
            : 'Failed to create list',
        error: error,
        stackTrace: stack,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.genericError)));
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currencies =
        ref.watch(walletCurrenciesProvider).valueOrNull ??
        const [WalletCurrency.afn];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: KeyboardAwareBottomSheet(
        scrollController: _form.scrollController,
        maxHeightFactor: 0.70,
        backgroundColor: isDark
            ? theme.colorScheme.surface
            : theme.scaffoldBackgroundColor,
        title: Row(
          children: [
            AppBackButton(onPressed: () => Navigator.of(context).maybePop()),
            Expanded(
              child: Text(
                widget.isEditing ? 'ویرایش لیست' : 'لیست جدیدت را اضافه کن',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
        footer: ShoppingListSubmitButton(
          loading: _loading,
          hydrating: _hydrating,
          isEditing: widget.isEditing,
          onPressed: _submit,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        footerPadding: const EdgeInsets.fromLTRB(
          20,
          AppSpacing.md,
          20,
          AppSpacing.md,
        ),
        child: ShoppingListForm(
          formKey: _form.formKey,
          budgetController: _form.budgetController,
          nameController: _form.nameController,
          detailsController: _form.detailsController,
          typeController: _form.typeController,
          budgetFocus: _form.budgetFocus,
          nameFocus: _form.nameFocus,
          detailsFocus: _form.detailsFocus,
          enabled: !_loading && !_hydrating,
          selectedType: _form.selectedCommonType,
          isEditing: widget.isEditing,
          onTypeChanged: (selectedType, typeValue) {
            setState(() {
              _form.selectedCommonType = selectedType;
              _form.typeController.text = typeValue;
            });
          },
          onBudgetSubmitted: (_) {
            _form.nameFocus.requestFocus();
          },
          onNameSubmitted: (_) {
            _form.detailsFocus.requestFocus();
          },
          currencies: currencies,
          selectedCurrency: _form.currency,
          onCurrencyChanged: (code) {
            setState(() {
              _form.currency = code;
            });
          },
          onAddCurrency: _addCurrency,
        ),
      ),
    );
  }
}
