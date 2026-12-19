import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/providers/core_providers.dart';
import 'package:ilist/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_currency_sheet.dart';

abstract final class WalletCurrencyActions {
  static List<WalletCurrency> enabledOrAfn(WidgetRef ref) {
    return ref.read(walletCurrenciesProvider).valueOrNull ??
        const [WalletCurrency.afn];
  }

  static Future<WalletCurrency?> pickAndSave(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final enabled = enabledOrAfn(ref);
    final selected = await WalletCurrencySheet.show(
      context,
      available: WalletCurrency.unusedBuiltIns(enabled),
      existing: enabled,
    );
    if (selected == null) return null;
    await ref.read(walletRepositoryProvider).addCurrency(selected);
    return selected;
  }
}
