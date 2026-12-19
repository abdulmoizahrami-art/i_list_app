import 'package:flutter/material.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/widgets/app_back_button.dart';
import 'package:ilist/core/widgets/app_modal_bottom_sheet.dart';
import 'package:ilist/core/widgets/keyboard_aware_bottom_sheet.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_theme.dart';
import 'package:ilist/l10n/app_localizations.dart';

class WalletCurrencySheet extends StatefulWidget {
  const WalletCurrencySheet({
    super.key,
    required this.available,
    required this.existing,
  });

  final List<WalletCurrency> available;
  final List<WalletCurrency> existing;

  static Future<WalletCurrency?> show(
    BuildContext context, {
    required List<WalletCurrency> available,
    required List<WalletCurrency> existing,
  }) {
    return showAppModalBottomSheet<WalletCurrency>(
      context: context,
      builder: (_) => WalletTheme(
        child: WalletCurrencySheet(available: available, existing: existing),
      ),
    );
  }

  @override
  State<WalletCurrencySheet> createState() => _WalletCurrencySheetState();
}

class _WalletCurrencySheetState extends State<WalletCurrencySheet> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _symbol = TextEditingController();
  bool _creating = false;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _symbol.dispose();
    super.dispose();
  }

  String _label(AppLocalizations l10n, WalletCurrency currency) {
    return switch (currency.code) {
      'AFN' => l10n.walletCurrencyAfn,
      'USD' => l10n.walletCurrencyUsd,
      'IRR' => l10n.walletCurrencyIrr,
      'EUR' => l10n.walletCurrencyEur,
      'PKR' => l10n.walletCurrencyPkr,
      _ => currency.name,
    };
  }

  void _submitCustom() {
    if (!_formKey.currentState!.validate()) return;
    final code = WalletCurrency.validateCode(_code.text);
    if (code == null) return;
    Navigator.of(context).pop(
      WalletCurrency.fromCode(code, name: _name.text, symbol: _symbol.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return KeyboardAwareBottomSheet(
      fitContent: true,
      title: Row(
        children: [
          AppBackButton(onPressed: () => Navigator.of(context).maybePop()),
          Expanded(
            child: Text(
              _creating ? l10n.walletNewCurrency : l10n.walletChooseCurrency,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
      footer: _creating
          ? FilledButton(
              onPressed: _submitCustom,
              child: Text(l10n.walletAddCurrency),
            )
          : null,
      child: _creating
          ? _buildCustomForm(l10n, theme)
          : _buildChoices(l10n, theme),
    );
  }

  Widget _buildChoices(AppLocalizations l10n, ThemeData theme) {
    return Column(
      children: [
        for (final currency in widget.available)
          ListTile(
            title: Text(
              '${_label(l10n, currency)} · ${currency.code}',
              style: theme.textTheme.bodyLarge,
            ),
            subtitle: Text(currency.symbol),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            onTap: () => Navigator.of(context).pop(currency),
          ),
        ListTile(
          title: Text(l10n.walletNewCurrency, style: theme.textTheme.bodyLarge),
          trailing: const Icon(Icons.add),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          onTap: () => setState(() => _creating = true),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  Widget _buildCustomForm(AppLocalizations l10n, ThemeData theme) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _name,
            style: theme.textTheme.bodyLarge,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.walletCurrencyNameLabel,
            ),
            validator: (value) {
              if ((value ?? '').trim().isEmpty) {
                return l10n.walletCurrencyNameRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _code,
            style: theme.textTheme.bodyLarge,
            textCapitalization: TextCapitalization.characters,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.walletCurrencyCodeLabel,
            ),
            validator: (value) {
              final code = WalletCurrency.validateCode(value);
              if (code == null) return l10n.walletCurrencyCodeInvalid;
              if (widget.existing.any((currency) => currency.code == code)) {
                return l10n.walletCurrencyExists;
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _symbol,
            style: theme.textTheme.bodyLarge,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.walletCurrencySymbolLabel,
            ),
            validator: (value) {
              if ((value ?? '').trim().isEmpty) {
                return l10n.walletCurrencySymbolRequired;
              }
              return null;
            },
            onFieldSubmitted: (_) => _submitCustom(),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
