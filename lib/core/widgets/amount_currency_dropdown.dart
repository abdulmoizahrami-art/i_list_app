import 'package:flutter/material.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_currency.dart';

class AmountCurrencyDropdown extends StatelessWidget {
  const AmountCurrencyDropdown({
    super.key,
    required this.currencies,
    required this.selectedCode,
    required this.enabled,
    required this.onChanged,
    this.onAddCurrency,
  });

  static const addValue = '__add_currency__';

  final List<WalletCurrency> currencies;
  final String selectedCode;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final VoidCallback? onAddCurrency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final options = [
      for (final currency in currencies) currency,
      if (!currencies.any((currency) => currency.code == selectedCode))
        WalletCurrency.fromCode(selectedCode),
    ];
    final value = options.any((currency) => currency.code == selectedCode)
        ? selectedCode
        : WalletCurrency.afn.code;

    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        isDense: true,
        borderRadius: BorderRadius.circular(12),
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: theme.colorScheme.primary,
        ),
        selectedItemBuilder: (context) {
          return [
            for (final currency in options)
              Align(alignment: Alignment.center, child: Text(currency.symbol)),
            if (onAddCurrency != null)
              Align(
                alignment: Alignment.center,
                child: Text('+ ${l10n.walletAddCurrency}'),
              ),
          ];
        },
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w800,
        ),
        items: [
          for (final currency in options)
            DropdownMenuItem(
              value: currency.code,
              child: Text(currency.symbol),
            ),
          if (onAddCurrency != null)
            DropdownMenuItem(
              value: addValue,
              child: Text('+ ${l10n.walletAddCurrency}'),
            ),
        ],
        onChanged: enabled
            ? (code) {
                if (code == null) return;
                if (code == addValue) {
                  onAddCurrency?.call();
                  return;
                }
                onChanged(code);
              }
            : null,
      ),
    );
  }
}
