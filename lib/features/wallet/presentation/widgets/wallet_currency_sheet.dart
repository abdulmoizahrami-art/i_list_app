import 'package:flutter/material.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/widgets/app_back_button.dart';
import 'package:ilist/core/widgets/app_modal_bottom_sheet.dart';
import 'package:ilist/core/widgets/app_svg_icon.dart';
import 'package:ilist/core/widgets/keyboard_aware_bottom_sheet.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_theme.dart';
import 'package:ilist/l10n/app_localizations.dart';

class WalletCurrencySheet extends StatelessWidget {
  const WalletCurrencySheet({super.key, required this.available});

  final List<WalletCurrency> available;

  static Future<WalletCurrency?> show(
    BuildContext context, {
    required List<WalletCurrency> available,
  }) {
    return showAppModalBottomSheet<WalletCurrency>(
      context: context,
      builder: (_) =>
          WalletTheme(child: WalletCurrencySheet(available: available)),
    );
  }

  String _label(AppLocalizations l10n, WalletCurrency currency) {
    return switch (currency) {
      WalletCurrency.afn => l10n.walletCurrencyAfn,
      WalletCurrency.usd => l10n.walletCurrencyUsd,
      WalletCurrency.irr => l10n.walletCurrencyIrr,
    };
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
              l10n.walletChooseCurrency,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
      child: Column(
        children: [
          for (final currency in available)
            ListTile(
              leading: AppSvgIcon(
                l10n.walletAddCurrency,
                assetPath: 'assets/icon/add.svg',
                size: 28,
                tint: false,
              ),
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
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
