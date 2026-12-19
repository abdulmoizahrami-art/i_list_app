import 'package:flutter/material.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/utils/currency_formatter.dart';

class WalletBalanceCard extends StatelessWidget {
  const WalletBalanceCard({
    super.key,
    required this.balancePul,
    required this.incomePul,
    required this.expensePul,
    required this.visible,
    required this.currency,
    required this.currencies,
    required this.onToggleVisibility,
    required this.onSelectCurrency,
    required this.onAddCurrency,
  });

  final int balancePul;
  final int incomePul;
  final int expensePul;
  final bool visible;
  final WalletCurrency currency;
  final List<WalletCurrency> currencies;
  final VoidCallback onToggleVisibility;
  final ValueChanged<WalletCurrency> onSelectCurrency;
  final VoidCallback? onAddCurrency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final onCard = theme.colorScheme.onPrimary;
    final symbol = currency.symbol;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            theme.colorScheme.primary,
            Color.lerp(theme.colorScheme.primary, Colors.black, 0.18)!,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final item in currencies)
                      _CurrencyChip(
                        label: item.code,
                        selected: item == currency,
                        onTap: () => onSelectCurrency(item),
                      ),
                    if (onAddCurrency != null)
                      Tooltip(
                        message: l10n.walletAddCurrency,
                        child: Material(
                          color: onCard.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          child: InkWell(
                            onTap: onAddCurrency,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.xs,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '+',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: onCard,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    l10n.walletAddCurrency,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: onCard,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: visible
                    ? l10n.walletHideBalance
                    : l10n.walletShowBalance,
                onPressed: onToggleVisibility,
                icon: Icon(
                  visible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: onCard,
                ),
              ),
            ],
          ),
          Text(
            l10n.walletBalance,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: onCard.withValues(alpha: 0.86),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            visible
                ? CurrencyFormatter.format(balancePul, symbol: symbol)
                : '••••••',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: onCard,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _SummaryChip(
                  label: l10n.walletIncome,
                  value: visible
                      ? CurrencyFormatter.format(incomePul, symbol: symbol)
                      : '••••',
                  accent: Colors.white,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _SummaryChip(
                  label: l10n.walletExpense,
                  value: visible
                      ? CurrencyFormatter.format(expensePul, symbol: symbol)
                      : '••••',
                  accent: const Color(0xFFFFCDD2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  const _CurrencyChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final onCard = Theme.of(context).colorScheme.onPrimary;
    return Material(
      color: selected
          ? onCard.withValues(alpha: 0.28)
          : onCard.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: onCard,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.86),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
