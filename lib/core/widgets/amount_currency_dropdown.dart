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

  static String _currencyName(BuildContext context, WalletCurrency currency) {
    final l10n = context.l10n;
    return switch (currency.code) {
      'AFN' => l10n.walletCurrencyAfn,
      'USD' => l10n.walletCurrencyUsd,
      'IRR' => l10n.walletCurrencyIrr,
      'EUR' => l10n.walletCurrencyEur,
      'PKR' => l10n.walletCurrencyPkr,
      _ => currency.name,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final options = [
      for (final currency in currencies) currency,
      if (!currencies.any((currency) => currency.code == selectedCode))
        WalletCurrency.fromCode(selectedCode),
    ];
    final selected = options.firstWhere(
      (currency) => currency.code == selectedCode,
      orElse: () => WalletCurrency.afn,
    );
    final color = theme.colorScheme.primary;

    return PopupMenuButton<String>(
      enabled: enabled,
      tooltip: l10n.listCurrencyLabel,
      padding: EdgeInsets.zero,
      splashRadius: 18,
      offset: const Offset(0, 36),
      onSelected: (code) {
        if (code == addValue) {
          onAddCurrency?.call();
          return;
        }
        onChanged(code);
      },
      itemBuilder: (context) => [
        for (final currency in options)
          PopupMenuItem(
            value: currency.code,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _currencyName(context, currency),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  currency.symbol,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        if (onAddCurrency != null)
          PopupMenuItem(
            value: addValue,
            child: Text('+ ${l10n.walletAddCurrency}'),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              selected.symbol,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: color),
          ],
        ),
      ),
    );
  }
}
