import 'package:flutter/material.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/l10n/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension WalletCurrencyL10n on WalletCurrency {
  String localizedName(AppLocalizations l10n) {
    return switch (code) {
      'AFN' => l10n.walletCurrencyAfn,
      'USD' => l10n.walletCurrencyUsd,
      'IRR' => l10n.walletCurrencyIrr,
      'EUR' => l10n.walletCurrencyEur,
      'PKR' => l10n.walletCurrencyPkr,
      _ => name,
    };
  }
}
