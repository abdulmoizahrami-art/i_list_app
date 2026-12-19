import 'package:flutter/material.dart';
import 'package:ilist/app/theme/app_colors.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_models.dart';
import 'package:ilist/core/widgets/app_back_button.dart';
import 'package:ilist/core/widgets/keyboard_aware_bottom_sheet.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_theme.dart';

class WalletTypeSheet extends StatelessWidget {
  const WalletTypeSheet({super.key});

  static Future<WalletTransactionType?> show(BuildContext context) {
    return showModalBottomSheet<WalletTransactionType>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const WalletTheme(child: WalletTypeSheet()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final incomeColor = Theme.of(context).colorScheme.primary;

    return KeyboardAwareBottomSheet(
      fitContent: true,
      title: Row(
        children: [
          AppBackButton(onPressed: () => Navigator.of(context).maybePop()),
          Expanded(
            child: Text(
              l10n.walletChooseType,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.xl,
          bottom: AppSpacing.xl,
        ),
        child: Row(
          children: [
            Expanded(
              child: _TypeButton(
                label: l10n.walletIncome,
                icon: Icons.south_west,
                color: incomeColor,
                onTap: () =>
                    Navigator.of(context).pop(WalletTransactionType.income),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _TypeButton(
                label: l10n.walletExpense,
                icon: Icons.north_east,
                color: AppColors.expense,
                onTap: () =>
                    Navigator.of(context).pop(WalletTransactionType.expense),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: Column(
            children: [
              CircleAvatar(
                backgroundColor: color,
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
