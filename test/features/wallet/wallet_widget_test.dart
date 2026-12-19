import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ilist/app/theme/app_theme.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/models/shopping_list_models.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/models/wallet_models.dart';
import 'package:ilist/core/widgets/shamsi_date_picker.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_shimmer.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_transaction_tile.dart';
import 'package:ilist/features/shopping_lists/presentation/pages/shopping_lists_page.dart';
import 'package:ilist/features/shopping_lists/presentation/providers/shopping_list_providers.dart';
import 'package:ilist/features/wallet/presentation/pages/wallet_page.dart';
import 'package:ilist/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_form_sheet.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_theme.dart';
import 'package:ilist/l10n/app_localizations.dart';

void main() {
  testWidgets('wallet page shows a shimmer while snapshot loads', (
    tester,
  ) async {
    final snapshots = StreamController<WalletSnapshot>();
    addTearDown(snapshots.close);
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const WalletPage())],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          walletCurrenciesProvider.overrideWith(
            (ref) => Stream.value(const [WalletCurrency.afn]),
          ),
          walletSnapshotProvider.overrideWith((ref) => snapshots.stream),
        ],
        child: MaterialApp.router(
          locale: const Locale('fa'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(WalletPageShimmer), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('wallet page shows balance, filters, and history', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
    final now = DateTime(2026, 8, 26);
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const WalletPage())],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          walletCurrenciesProvider.overrideWith(
            (ref) => Stream.value(const [WalletCurrency.afn]),
          ),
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
    expect(find.text(l10n.walletAddCurrency), findsOneWidget);
    expect(find.byTooltip(l10n.themeDark), findsOneWidget);
  });

  testWidgets('wallet page can open add currency and create a custom one', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const WalletPage())],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          walletCurrenciesProvider.overrideWith(
            (ref) => Stream.value(const [WalletCurrency.afn]),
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

    await tester.tap(find.text(l10n.walletAddCurrency));
    await tester.pumpAndSettle();

    expect(find.text(l10n.walletChooseCurrency), findsOneWidget);
    expect(find.textContaining('USD'), findsOneWidget);
    expect(find.text(l10n.walletNewCurrency), findsOneWidget);

    await tester.tap(find.text(l10n.walletNewCurrency));
    await tester.pumpAndSettle();

    expect(find.text(l10n.walletCurrencyNameLabel), findsOneWidget);
    expect(find.text(l10n.walletCurrencyCodeLabel), findsOneWidget);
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
          shoppingListCatalogProvider.overrideWith(
            (ref) => Stream.value(const <ShoppingListSummary>[]),
          ),
          walletCurrenciesProvider.overrideWith(
            (ref) => Stream.value(const [WalletCurrency.afn]),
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

  testWidgets(
    'wallet form uses app font and opens date picker without overflow',
    (tester) async {
      final overflows = <String>[];
      final oldOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        final message = details.exceptionAsString();
        if (message.contains('overflowed')) {
          overflows.add(message);
        }
        oldOnError?.call(details);
      };
      addTearDown(() => FlutterError.onError = oldOnError);

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('fa'),
            theme: AppTheme.light(),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const WalletTheme(
              child: WalletFormSheet(type: WalletTransactionType.expense),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final titleContext = tester.element(find.text(l10n.walletAddExpense));
      expect(
        Theme.of(titleContext).textTheme.titleLarge?.fontFamily,
        'Qs_Iranyekan',
      );
      expect(
        DefaultTextStyle.of(titleContext).style.fontFamily,
        'Qs_Iranyekan',
      );

      await tester.tap(find.byIcon(Icons.calendar_today_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(ShamsiDatePickerDialog), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<int>), findsNWidgets(3));
      expect(overflows, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('wallet history loads the next page while scrolling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 8, 26);
    final transactions = [
      for (var i = 0; i < 25; i++)
        WalletTransaction(
          id: 'tx-$i',
          type: WalletTransactionType.income,
          amountPul: 1000,
          title: 'tx-$i',
          note: null,
          occurredAt: now.subtract(Duration(days: i)),
          createdAt: now,
          updatedAt: now,
          source: WalletTransactionSource.manual,
          shoppingItemId: null,
          shoppingListId: null,
        ),
    ];
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const WalletPage())],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          walletCurrenciesProvider.overrideWith(
            (ref) => Stream.value(const [WalletCurrency.afn]),
          ),
          walletSnapshotProvider.overrideWith(
            (ref) => Stream.value(
              WalletSnapshot(
                balancePul: 25000,
                incomePul: 25000,
                expensePul: 0,
                transactions: transactions,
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

    expect(
      find.byType(WalletTransactionTile, skipOffstage: false),
      findsNWidgets(AppPagination.walletPageSize),
    );

    await tester.fling(find.byType(ListView), const Offset(0, -4000), 4000);
    await tester.pumpAndSettle();

    expect(
      find.byType(WalletTransactionTile, skipOffstage: false),
      findsNWidgets(transactions.length),
    );
  });
}
