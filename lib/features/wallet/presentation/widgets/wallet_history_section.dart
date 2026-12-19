import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_models.dart';
import 'package:ilist/core/utils/date_formatter.dart';
import 'package:ilist/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_transaction_tile.dart';

class WalletHistorySection extends ConsumerWidget {
  const WalletHistorySection({
    super.key,
    required this.transactions,
    required this.onOpenTransaction,
  });

  final List<WalletTransaction> transactions;
  final ValueChanged<WalletTransaction> onOpenTransaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(walletFilterProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.walletHistory, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            _HistoryFilterChip(
              label: l10n.walletAll,
              selected: filter == WalletHistoryFilter.all,
              onTap: () => ref
                  .read(walletFilterProvider.notifier)
                  .setFilter(WalletHistoryFilter.all),
            ),
            _HistoryFilterChip(
              label: l10n.walletIncome,
              selected: filter == WalletHistoryFilter.income,
              onTap: () => ref
                  .read(walletFilterProvider.notifier)
                  .setFilter(WalletHistoryFilter.income),
            ),
            _HistoryFilterChip(
              label: l10n.walletExpense,
              selected: filter == WalletHistoryFilter.expense,
              onTap: () => ref
                  .read(walletFilterProvider.notifier)
                  .setFilter(WalletHistoryFilter.expense),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (transactions.isEmpty)
          _EmptyHistory(filter: filter)
        else
          ..._groupedTiles(context),
      ],
    );
  }

  List<Widget> _groupedTiles(BuildContext context) {
    final widgets = <Widget>[];
    String? lastDay;
    for (final transaction in transactions) {
      final day = DateFormatter.formatAfghanDayMonth(transaction.occurredAt);
      if (day != lastDay) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.md,
              bottom: AppSpacing.sm,
            ),
            child: Text(day, style: Theme.of(context).textTheme.bodyMedium),
          ),
        );
        lastDay = day;
      }
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: WalletTransactionTile(
            transaction: transaction,
            onTap: () => onOpenTransaction(transaction),
          ),
        ),
      );
    }
    return widgets;
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.filter});

  final WalletHistoryFilter filter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: Column(
        children: [
          Text(
            filter == WalletHistoryFilter.all
                ? l10n.walletEmptyTitle
                : l10n.walletEmptyFiltered,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (filter == WalletHistoryFilter.all) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.walletEmptyBody,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class _HistoryFilterChip extends StatelessWidget {
  const _HistoryFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
