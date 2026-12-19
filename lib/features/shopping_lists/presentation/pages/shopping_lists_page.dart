import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/utils/app_log.dart';
import 'package:ilist/core/utils/currency_formatter.dart';
import 'package:ilist/core/models/shopping_list_models.dart';
import 'package:ilist/core/widgets/app_modal_bottom_sheet.dart';
import 'package:ilist/core/widgets/error_view.dart';
import 'package:ilist/core/widgets/load_more_scope.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shopping_lists_shimmer.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shoping_list_header.dart';
import 'package:ilist/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:ilist/l10n/app_localizations.dart';
import 'package:ilist/features/shopping_lists/presentation/pages/create_edit_shopping_list_page.dart';
import 'package:ilist/features/shopping_lists/presentation/providers/shopping_list_providers.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shopping_list_card/shopping_list_card.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shopping_list_empty_state.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shopping_list_filter_sheet.dart';

class ShoppingListsPage extends ConsumerStatefulWidget {
  const ShoppingListsPage({super.key});

  @override
  ConsumerState<ShoppingListsPage> createState() => _ShoppingListsPageState();
}

class _ShoppingListsPageState extends ConsumerState<ShoppingListsPage> {
  Future<void> _pickFilter() async {
    await showAppModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (sheetContext) => const ShoppingListFilterSheet(),
    );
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

  Widget _buildListsGrid(
    List<ShoppingListSummary> items,
    ScrollController controller,
  ) {
    return GridView.builder(
      controller: controller,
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
  Widget _buildBody(
    AsyncValue<List<ShoppingListSummary>> lists,
    AppLocalizations l10n,
  ) {
    final hasFilter =
        ref.watch(listSearchQueryProvider).trim().isNotEmpty ||
        ref.watch(listTypeFilterProvider) != null ||
        ref.watch(listCurrencyFilterProvider) != null;

    return lists.when(
      loading: () => const ShoppingListsShimmer(),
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
          return ShoppingListEmptyState(filtered: hasFilter);
        }

        final visibleCount = ref.watch(listVisibleCountProvider);
        final visibleItems = takeVisibleItems(items, visibleCount);
        return LoadMoreScope(
          hasMore: visibleItems.length < items.length,
          onLoadMore: () => ref
              .read(listVisibleCountProvider.notifier)
              .loadMore(items.length),
          builder: (controller) => _buildListsGrid(visibleItems, controller),
        );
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
    final walletLoading = wallet.isLoading && !wallet.hasValue;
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
          pickSort: _pickFilter,
          onSearch: (q) {
            _onSearchChanged(q);
          },
          toggleSearch: _toggleSearch,
          hideSearch: _hideSearch,
          openWallet: () => context.push('/wallet'),
          walletBalanceLabel: balanceLabel,
          walletBalanceLoading: walletLoading,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: _buildFloatingActionButton(l10n),
      body: _buildBody(lists, l10n),
    );
  }
}
