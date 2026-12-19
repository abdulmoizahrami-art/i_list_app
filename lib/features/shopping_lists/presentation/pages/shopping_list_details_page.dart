import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/utils/app_log.dart';
import 'package:ilist/core/widgets/app_back_button.dart';
import 'package:ilist/core/widgets/app_modal_bottom_sheet.dart';
import 'package:ilist/core/widgets/error_view.dart';
import 'package:ilist/features/shopping_items/presentation/pages/create_edit_item_page.dart';
import 'package:ilist/features/shopping_items/presentation/providers/shopping_item_providers.dart';
import 'package:ilist/features/shopping_lists/presentation/providers/shopping_list_providers.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shopping_list_details_app_bar.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shopping_list_details_header.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shopping_list_details_items.dart';

class ShoppingListDetailsPage extends ConsumerWidget {
  const ShoppingListDetailsPage({super.key, required this.listId});

  final String listId;

  /// Opens the item form as a mobile-friendly bottom sheet.
  void _showItemSheet(BuildContext context, {String? itemId}) {
    showAppModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return CreateEditItemPage(listId: listId, itemId: itemId);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    final listAsync = ref.watch(shoppingListProvider(listId));
    final totalAsync = ref.watch(listTotalProvider(listId));

    return listAsync.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (error, stack) {
        AppLog.error(
          AppLog.listDetails,
          'Failed to load list $listId',
          error: error,
          stackTrace: stack,
        );

        return Scaffold(
          appBar: AppBar(
            leading: AppBackButton(onPressed: () => context.go('/')),
          ),
          body: ErrorView(
            onRetry: () {
              ref.invalidate(shoppingListProvider(listId));
            },
          ),
        );
      },
      data: (list) {
        if (list == null) {
          AppLog.error(AppLog.listDetails, 'List $listId was not found');

          return Scaffold(
            appBar: AppBar(
              leading: AppBackButton(onPressed: () => context.go('/')),
            ),
            body: ErrorView(
              message: l10n.genericError,
              onRetry: () => context.go('/'),
            ),
          );
        }

        return Scaffold(
          appBar: ShoppingListDetailsAppBar(
            listId: listId,
            listDate: list.date,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              totalAsync.when(
                loading: () => const SizedBox(
                  height: 56,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, stack) {
                  AppLog.error(
                    AppLog.listDetails,
                    'Failed to calculate total for list $listId',
                    error: error,
                    stackTrace: stack,
                  );

                  return ErrorView(
                    message: l10n.genericError,
                    onRetry: () => ref.invalidate(listTotalProvider(listId)),
                  );
                },
                data: (totalSpentPul) => ShoppingListDetailsHeader(
                  listName: list.name,
                  budgetPul: list.budgetPul,
                  totalSpentPul: totalSpentPul,
                  details: list.details,
                  currencySymbol: WalletCurrency.fromCode(list.currency).symbol,
                ),
                skipLoadingOnRefresh: false,
                skipLoadingOnReload: false,
              ),
              Expanded(child: ShoppingListDetailsItems(listId: listId)),
            ],
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showItemSheet(context),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
