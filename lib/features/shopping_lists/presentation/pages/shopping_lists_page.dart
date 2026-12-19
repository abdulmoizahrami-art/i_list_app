import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/shopping_list_models.dart';
import 'package:ilist/core/utils/app_log.dart';
import 'package:ilist/core/utils/currency_formatter.dart';
import 'package:ilist/core/widgets/app_modal_bottom_sheet.dart';
import 'package:ilist/core/widgets/error_view.dart';
import 'package:ilist/core/widgets/keyboard_aware_bottom_sheet.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shoping_list_header.dart';
import 'package:ilist/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:ilist/l10n/app_localizations.dart';
import 'package:ilist/features/shopping_lists/presentation/pages/create_edit_shopping_list_page.dart';
import 'package:ilist/features/shopping_lists/presentation/providers/shopping_list_providers.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shopping_list_card/shopping_list_card.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shopping_list_empty_state.dart';

class ShoppingListsPage extends ConsumerStatefulWidget {
  const ShoppingListsPage({super.key});

  @override
  ConsumerState<ShoppingListsPage> createState() => _ShoppingListsPageState();
}

class _ShoppingListsPageState extends ConsumerState<ShoppingListsPage> {
  String _sortLabel(AppLocalizations l10n, ShoppingListSort sort) {
    return switch (sort) {
      ShoppingListSort.newest => l10n.sortNewest,
      ShoppingListSort.oldest => l10n.sortOldest,
      ShoppingListSort.nameAz => l10n.sortNameAz,
      ShoppingListSort.nameZa => l10n.sortNameZa,
      ShoppingListSort.highestTotal => l10n.sortHighestTotal,
      ShoppingListSort.lowestTotal => l10n.sortLowestTotal,
    };
  }

  //
  // Sort shopping lists
  Future<void> _pickSort() async {
    final l10n = context.l10n;
    final current = ref.read(listSortProvider);

    final selected = await showAppModalBottomSheet<ShoppingListSort>(
      context: context,
      useRootNavigator: true,
      builder: (sheetContext) {
        return Directionality(
          textDirection: Directionality.of(context),
          child: KeyboardAwareBottomSheet(
            maxHeightFactor: 0.6,
            showHandle: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final sort in ShoppingListSort.values)
                  ListTile(
                    title: Text(_sortLabel(l10n, sort)),
                    trailing: sort == current
                        ? Icon(
                            Icons.check,
                            color: Theme.of(sheetContext).colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.pop(sheetContext, sort),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null) {
      ref.read(listSortProvider.notifier).setSort(selected);
    }
  }

  // Hide search
  void _hideSearch() {
    ref.read(listSearchQueryProvider.notifier).setQuery('');
  }

  void _toggleSearch() {
    ref.read(listSearchQueryProvider.notifier).setQuery('');
  }

  void _onSearchChanged(String query) {
    ref.read(listSearchQueryProvider.notifier).setQuery(query);
  }

  Future<void> _createList() async {
    await CreateEditShoppingListPage.show(context);
  }

  void _openList(String listId) {
    context.push('/lists/$listId');
  }

  // Custom header

  // Shopping lists grid
  Widget _buildListsGrid(List<dynamic> items) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        96,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width >= 600
            ? 4
            : MediaQuery.of(context).size.width >= 500
            ? 3
            : 2,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.80,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final summary = items[index];

        return ShoppingListCard(
          index: index,
          summary: summary,
          onTap: () => _openList(summary.id),
        );
      },
    );
  }

  // Page body
  Widget _buildBody(AsyncValue<List<dynamic>> lists, AppLocalizations l10n) {
    return lists.when(
      loading: () => const LoadingView(),
      error: (error, stack) {
        AppLog.error(
          AppLog.lists,
          'Failed to load shopping lists',
          error: error,
          stackTrace: stack,
        );

        return ErrorView(
          onRetry: () {
            ref.invalidate(shoppingListSummariesProvider);
          },
        );
      },
      data: (items) {
        if (items.isEmpty) {
          return const ShoppingListEmptyState();
        }

        return _buildListsGrid(items);
      },
    );
  }

  // Floating action button
  Widget _buildFloatingActionButton(AppLocalizations l10n) {
    return Semantics(
      button: true,
      label: l10n.addList,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 10,
              spreadRadius: 1,
              offset: Offset.zero,
            ),
          ],
        ),
        child: FloatingActionButton(
          elevation: 7,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          onPressed: _createList,
          child: const Icon(Icons.add, size: 32),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lists = ref.watch(shoppingListSummariesProvider);
    final wallet = ref.watch(walletSnapshotProvider);
    final visible = ref.watch(walletBalanceVisibleProvider);
    final balanceLabel = wallet.maybeWhen(
      data: (snapshot) => visible
          ? CurrencyFormatter.format(
              snapshot.balancePul,
              symbol: snapshot.currency.symbol,
            )
          : '••••',
      orElse: () => CurrencyFormatter.format(0),
    );

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(76),
        child: ShoppingListHeader(
          pickSort: _pickSort,
          onSearch: (q) {
            _onSearchChanged(q);
          },
          toggleSearch: _toggleSearch,
          hideSearch: _hideSearch,
          openWallet: () => context.push('/wallet'),
          walletBalanceLabel: balanceLabel,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: _buildFloatingActionButton(l10n),
      body: _buildBody(lists, l10n),
    );
  }
}
