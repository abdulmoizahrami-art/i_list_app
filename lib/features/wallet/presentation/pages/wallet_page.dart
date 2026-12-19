import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilist/app/theme/theme_mode_provider.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/providers/core_providers.dart';
import 'package:ilist/core/widgets/app_back_button.dart';
import 'package:ilist/core/widgets/error_view.dart';
import 'package:ilist/core/widgets/load_more_scope.dart';
import 'package:ilist/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:ilist/features/wallet/presentation/wallet_currency_actions.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_balance_card.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_form_sheet.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_history_section.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_quick_actions.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_shimmer.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_theme.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_transaction_actions_sheet.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_type_sheet.dart';

class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  Future<void> _add(BuildContext context, WalletCurrency currency) async {
    final type = await WalletTypeSheet.show(context);
    if (type == null || !context.mounted) return;
    await WalletFormSheet.show(context, type: type, currency: currency);
  }

  Future<void> _addCurrency(BuildContext context, WidgetRef ref) async {
    final selected = await WalletCurrencyActions.pickAndSave(context, ref);
    if (selected == null) return;
    await ref.read(walletSelectedCurrencyProvider.notifier).select(selected);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return WalletTheme(
      child: Builder(
        builder: (context) {
          final l10n = context.l10n;
          final theme = Theme.of(context);
          final snapshot = ref.watch(walletSnapshotProvider);
          final visible = ref.watch(walletBalanceVisibleProvider);
          final selectedCurrency = ref.watch(walletSelectedCurrencyProvider);
          final currencies =
              ref.watch(walletCurrenciesProvider).valueOrNull ??
              const [WalletCurrency.afn];

          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.walletTitle),
              leading: AppBackButton(onPressed: () => context.pop()),
              actions: [
                IconButton(
                  tooltip: theme.brightness == Brightness.dark
                      ? l10n.themeLight
                      : l10n.themeDark,
                  onPressed: () => ref
                      .read(themeModeProvider.notifier)
                      .toggle(theme.brightness),
                  icon: Icon(
                    theme.brightness == Brightness.dark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton(
              tooltip: l10n.walletAdd,
              onPressed: () => _add(context, selectedCurrency),
              child: const Icon(Icons.add),
            ),
            body: snapshot.when(
              loading: () => const WalletPageShimmer(),
              error: (error, _) => ErrorView(
                message: l10n.genericError,
                onRetry: () => ref.invalidate(walletSnapshotProvider),
              ),
              data: (data) {
                final visibleCount = ref.watch(walletVisibleCountProvider);
                final visibleTransactions = takeVisibleItems(
                  data.transactions,
                  visibleCount,
                );
                return LoadMoreScope(
                  hasMore:
                      visibleTransactions.length < data.transactions.length,
                  onLoadMore: () => ref
                      .read(walletVisibleCountProvider.notifier)
                      .loadMore(data.transactions.length),
                  builder: (controller) {
                    return ListView(
                      controller: controller,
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
                          currency: data.currency,
                          currencies: currencies,
                          onToggleVisibility: () => ref
                              .read(walletBalanceVisibleProvider.notifier)
                              .toggle(),
                          onSelectCurrency: (currency) => ref
                              .read(walletSelectedCurrencyProvider.notifier)
                              .select(currency),
                          onAddCurrency: () => _addCurrency(context, ref),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        WalletQuickActions(currency: selectedCurrency),
                        const SizedBox(height: AppSpacing.xl),
                        WalletHistorySection(
                          transactions: visibleTransactions,
                          onOpenTransaction: (transaction) {
                            WalletTransactionActions.open(
                              context: context,
                              repository: ref.read(walletRepositoryProvider),
                              transaction: transaction,
                            );
                          },
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
