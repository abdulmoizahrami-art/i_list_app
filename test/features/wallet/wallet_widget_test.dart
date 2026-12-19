import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilist/core/models/shopping_list_models.dart';
import 'package:ilist/core/models/wallet_models.dart';
import 'package:ilist/features/shopping_lists/presentation/pages/shopping_lists_page.dart';
import 'package:ilist/features/shopping_lists/presentation/providers/shopping_list_providers.dart';
import 'package:ilist/features/wallet/presentation/pages/wallet_page.dart';
import 'package:ilist/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:ilist/l10n/app_localizations.dart';


void main() {
  testWidgets('wallet page shows balance, filters, and history', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
    final now = DateTime(2026, 8, 26);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const WalletPage()),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          walletSnapshotProvider.overrideWith(
            (ref) => Stream.value(
              WalletSnapshot(
                balancePul: 150000,
                incomePul: 200000,
                expensePul: 50000,
                transactions: [
                  WalletTransaction(
                    id: 'tx-1',
                    type: WalletTransactionType.income,
                    amountPul: 200000,
                    title: 'معاش',
                    note: null,
                    occurredAt: now,
                    createdAt: now,
                    updatedAt: now,
                    source: WalletTransactionSource.manual,
                    shoppingItemId: null,
                    shoppingListId: null,
                  ),
                ],
              ),
            ),
          ),
        ],
        child: MaterialApp.router(
          locale: const Locale('fa'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.walletTitle), findsOneWidget);
    expect(find.text(l10n.walletIncome), findsWidgets);
    expect(find.text(l10n.walletExpense), findsWidgets);
    expect(find.text('معاش'), findsOneWidget);
    expect(find.text(l10n.walletAll), findsOneWidget);
  });

  testWidgets('shopping header wallet button navigates to wallet', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const ShoppingListsPage()),
        GoRoute(path: '/wallet', builder: (_, _) => const WalletPage()),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          shoppingListSummariesProvider.overrideWith(
            (ref) => Stream.value(const <ShoppingListSummary>[]),
          ),
          walletSnapshotProvider.overrideWith(
            (ref) => Stream.value(
              const WalletSnapshot(
                balancePul: 0,
                incomePul: 0,
                expensePul: 0,
                transactions: [],
              ),
            ),
          ),
        ],
        child: MaterialApp.router(
          locale: const Locale('fa'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(l10n.walletOpen));
    await tester.pumpAndSettle();

    expect(find.text(l10n.walletTitle), findsOneWidget);
    expect(find.text(l10n.walletEmptyTitle), findsOneWidget);
  });
}
