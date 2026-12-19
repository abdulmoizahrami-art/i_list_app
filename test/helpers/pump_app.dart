import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/models/shopping_list_models.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/models/wallet_models.dart';
import 'package:ilist/features/shopping_lists/presentation/providers/shopping_list_providers.dart';
import 'package:ilist/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:ilist/l10n/app_localizations.dart';

Widget pumpLocalized(Widget child, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: [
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
      walletCurrenciesProvider.overrideWith(
        (ref) => Stream.value(const [WalletCurrency.afn]),
      ),
      shoppingListCatalogProvider.overrideWith(
        (ref) => Stream.value(const <ShoppingListSummary>[]),
      ),
      shoppingListProvider.overrideWith(
        (ref, id) => Stream<ShoppingList?>.value(null),
      ),
      ...overrides,
    ],
    child: MaterialApp(
      locale: const Locale('fa'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    ),
  );
}
