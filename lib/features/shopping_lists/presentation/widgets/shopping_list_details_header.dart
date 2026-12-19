import 'package:flutter/material.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/utils/currency_formatter.dart';
import 'package:ilist/core/utils/money.dart';

class ShoppingListDetailsHeader extends StatelessWidget {
  const ShoppingListDetailsHeader({
    super.key,
    required this.listName,
    required this.budgetPul,
    required this.totalSpentPul,
    this.details,
    this.currencySymbol,
  });

  final String listName;
  final int budgetPul;
  final int totalSpentPul;
  final String? details;
  final String? currencySymbol;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // نام لیست
          Text(
            listName,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontSize: 17),
          ),

          const SizedBox(height: AppSpacing.md),

          // مبلغ و توضیحات
          Row(
            textDirection: TextDirection.rtl,
            crossAxisAlignment: CrossAxisAlignment.center,

            children: [
              Expanded(
                child: Text(
                  CurrencyFormatter.format(
                    Money.remainingBudget(
                      budgetPul: budgetPul,
                      totalSpentPul: totalSpentPul,
                    ),
                    symbol: currencySymbol ?? MoneyConfig.defaultSymbol,
                  ),
                  textAlign: TextAlign.right,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 20),
                ),
              ),

              if (details != null && details!.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.xxl),
                Expanded(
                  child: Text(
                    details!,
                    textAlign: TextAlign.right,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(fontSize: 13),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
