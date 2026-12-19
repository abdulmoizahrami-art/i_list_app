import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilist/app/theme/app_colors.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_models.dart';
import 'package:ilist/core/providers/core_providers.dart';
import 'package:ilist/core/utils/date_formatter.dart';
import 'package:ilist/core/widgets/app_back_button.dart';
import 'package:ilist/core/widgets/confirm_dialog.dart';
import 'package:ilist/core/widgets/error_view.dart';
import 'package:ilist/core/widgets/keyboard_aware_bottom_sheet.dart';
import 'package:ilist/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_balance_card.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_form_sheet.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_theme.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_transaction_tile.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_type_sheet.dart';

class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  Future<void> _add(BuildContext context) async {
    final type = await WalletTypeSheet.show(context);
    if (type == null || !context.mounted) return;
    await WalletFormSheet.show(context, type: type);
  }

  Future<void> _openTransaction(
    BuildContext context,
    WidgetRef ref,
    WalletTransaction transaction,
  ) async {
    if (transaction.isShopping && transaction.shoppingListId != null) {
      context.push('/lists/${transaction.shoppingListId}');
      return;
    }

    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return WalletTheme(
          child: Builder(
            builder: (themedContext) {
              final l10n = themedContext.l10n;
              final theme = Theme.of(themedContext);
              return KeyboardAwareBottomSheet(
                fitContent: true,
                title: Text(
                  transaction.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.edit_outlined),
                      title: Text(l10n.edit, style: theme.textTheme.bodyLarge),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      onTap: () => Navigator.pop(sheetContext, 'edit'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ListTile(
                      leading: Icon(
                        Icons.delete_outline,
                        color: theme.colorScheme.error,
                      ),
                      title: Text(
                        l10n.delete,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      onTap: () => Navigator.pop(sheetContext, 'delete'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              );
            },
          ),
        );
      },
    );

    if (!context.mounted || action == null) return;
    if (action == 'edit') {
      await WalletFormSheet.show(
        context,
        type: transaction.type,
        transaction: transaction,
      );
      return;
    }

    final confirmed = await showConfirmDialog(
      context,
      title: context.l10n.walletDeleteTitle,
      message: context.l10n.walletDeleteBody,
    );
    if (confirmed) {
      await ref.read(walletRepositoryProvider).deleteManual(transaction.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return WalletTheme(
      child: Builder(
        builder: (context) {
          final l10n = context.l10n;
          final theme = Theme.of(context);
          final snapshot = ref.watch(walletSnapshotProvider);
          final filter = ref.watch(walletFilterProvider);
          final visible = ref.watch(walletBalanceVisibleProvider);

          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.walletTitle),
              leading: AppBackButton(onPressed: () => context.pop()),
            ),
            floatingActionButton: FloatingActionButton(
              tooltip: l10n.walletAdd,
              onPressed: () => _add(context),
              child: const Icon(Icons.add),
            ),
            body: snapshot.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ErrorView(
                message: l10n.genericError,
                onRetry: () => ref.invalidate(walletSnapshotProvider),
              ),
              data: (data) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    120,
                  ),
                  children: [
                    WalletBalanceCard(
                      balancePul: data.balancePul,
                      incomePul: data.incomePul,
                      expensePul: data.expensePul,
                      visible: visible,
                      onToggleVisibility: () => ref
                          .read(walletBalanceVisibleProvider.notifier)
                          .toggle(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.tonalIcon(
                            style: FilledButton.styleFrom(
                              foregroundColor: theme.colorScheme.primary,
                              backgroundColor: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                            ),
                            onPressed: () => WalletFormSheet.show(
                              context,
                              type: WalletTransactionType.income,
                            ),
                            icon: const Icon(Icons.south_west),
                            label: Text(l10n.walletIncome),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton.tonalIcon(
                            style: FilledButton.styleFrom(
                              foregroundColor: AppColors.expense,
                              backgroundColor: AppColors.expense.withValues(
                                alpha: 0.12,
                              ),
                            ),
                            onPressed: () => WalletFormSheet.show(
                              context,
                              type: WalletTransactionType.expense,
                            ),
                            icon: const Icon(Icons.north_east),
                            label: Text(l10n.walletExpense),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      l10n.walletHistory,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        _FilterChip(
                          label: l10n.walletAll,
                          selected: filter == WalletHistoryFilter.all,
                          onTap: () => ref
                              .read(walletFilterProvider.notifier)
                              .setFilter(WalletHistoryFilter.all),
                        ),
                        _FilterChip(
                          label: l10n.walletIncome,
                          selected: filter == WalletHistoryFilter.income,
                          onTap: () => ref
                              .read(walletFilterProvider.notifier)
                              .setFilter(WalletHistoryFilter.income),
                        ),
                        _FilterChip(
                          label: l10n.walletExpense,
                          selected: filter == WalletHistoryFilter.expense,
                          onTap: () => ref
                              .read(walletFilterProvider.notifier)
                              .setFilter(WalletHistoryFilter.expense),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (data.transactions.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xxl,
                        ),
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
                      )
                    else
                      ..._groupedTiles(context, ref, data.transactions),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  List<Widget> _groupedTiles(
    BuildContext context,
    WidgetRef ref,
    List<WalletTransaction> transactions,
  ) {
    final widgets = <Widget>[];
    String? lastDay;
    for (final tx in transactions) {
      final day = DateFormatter.formatAfghanDayMonth(tx.occurredAt);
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
            transaction: tx,
            onTap: () => _openTransaction(context, ref, tx),
          ),
        ),
      );
    }
    return widgets;
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
