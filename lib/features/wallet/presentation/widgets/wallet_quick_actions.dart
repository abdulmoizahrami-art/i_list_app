import 'package:flutter/material.dart';
import 'package:ilist/app/theme/app_colors.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/models/wallet_models.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_form_sheet.dart';

class WalletQuickActions extends StatelessWidget {
  const WalletQuickActions({super.key, required this.currency});

  final WalletCurrency currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: l10n.walletIncome,
            icon: Icons.south_west,
            foreground: theme.colorScheme.primary,
            onPressed: () => WalletFormSheet.show(
              context,
              type: WalletTransactionType.income,
              currency: currency,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _ActionButton(
            label: l10n.walletExpense,
            icon: Icons.north_east,
            foreground: AppColors.expense,
            onPressed: () => WalletFormSheet.show(
              context,
              type: WalletTransactionType.expense,
              currency: currency,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.foreground,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      style: FilledButton.styleFrom(
        foregroundColor: foreground,
        backgroundColor: foreground.withValues(alpha: 0.12),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
