import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ilist/app/theme/app_colors.dart';
import 'package:ilist/app/theme/app_theme.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/utils/currency_formatter.dart';
import 'package:ilist/core/utils/date_formatter.dart';
import 'package:ilist/core/models/shopping_list_models.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/widgets/amount_currency_dropdown.dart';
import 'package:ilist/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:ilist/core/widgets/app_svg_icon.dart';
import 'package:ilist/features/shopping_lists/presentation/pages/create_edit_shopping_list_page.dart';
import 'package:ilist/features/shopping_lists/presentation/pages/shopping_lists_page.dart';
import 'package:ilist/features/shopping_lists/presentation/providers/shopping_list_providers.dart';
import 'package:ilist/features/shopping_items/presentation/providers/shopping_item_providers.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shoping_list_header.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shopping_list_card/shopping_list_card.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shopping_list_empty_state.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shopping_lists_shimmer.dart';
import 'package:ilist/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fa');
  });

  testWidgets('home page shows a shimmer while lists load', (tester) async {
    final lists = StreamController<List<ShoppingListSummary>>();
    addTearDown(lists.close);

    await tester.pumpWidget(
      pumpLocalized(
        const ShoppingListsPage(),
        overrides: [
          shoppingListSummariesProvider.overrideWith((ref) => lists.stream),
        ],
      ),
    );
    await tester.pump();

    expect(find.byType(ShoppingListsShimmer), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows empty state copy', (tester) async {
    await tester.pumpWidget(pumpLocalized(const ShoppingListEmptyState()));
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
    expect(find.text(l10n.emptyListsTitle), findsOneWidget);
    expect(find.text(l10n.emptyListsBody), findsOneWidget);
  });

  testWidgets('create list form requires a name', (tester) async {
    await tester.pumpWidget(pumpLocalized(const CreateEditShoppingListPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
    expect(find.text(l10n.nameRequired), findsOneWidget);
    expect(find.byType(AmountCurrencyDropdown), findsOneWidget);
    expect(find.text('؋'), findsWidgets);
    expect(find.text(l10n.walletCurrencyAfn), findsNothing);
  });

  testWidgets('currency dropdown shows name and symbol in menu items', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
    await tester.pumpWidget(
      pumpLocalized(
        const CreateEditShoppingListPage(),
        overrides: [
          walletCurrenciesProvider.overrideWith(
            (ref) =>
                Stream.value(const [WalletCurrency.afn, WalletCurrency.usd]),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('؋'), findsOneWidget);
    expect(find.text(l10n.walletCurrencyAfn), findsNothing);
    expect(find.text(l10n.walletCurrencyUsd), findsNothing);

    await tester.tap(find.byType(AmountCurrencyDropdown));
    await tester.pumpAndSettle();

    expect(find.text(l10n.walletCurrencyAfn), findsOneWidget);
    expect(find.text(l10n.walletCurrencyUsd), findsOneWidget);
    expect(find.text('؋'), findsWidgets);
    expect(find.text(r'$'), findsOneWidget);
  });

  testWidgets('create list form keeps space between title and fields', (
    tester,
  ) async {
    await tester.pumpWidget(pumpLocalized(const CreateEditShoppingListPage()));
    await tester.pumpAndSettle();

    final titleBottom = tester.getBottomLeft(
      find.text('لیست جدیدت را اضافه کن'),
    );
    final fieldTop = tester.getTopLeft(find.byType(TextFormField).first);
    expect(fieldTop.dy - titleBottom.dy, greaterThan(12));
  });

  testWidgets('inline search stays usable on a narrow, scaled header', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
    await tester.pumpWidget(
      pumpLocalized(
        const ShoppingListsPage(),
        overrides: [
          shoppingListSummariesProvider.overrideWith(
            (ref) => Stream.value(const <ShoppingListSummary>[]),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.listsTitle), findsOneWidget);
    expect(
      tester.widget<Text>(find.text(l10n.listsTitle)).style?.color,
      AppColors.lightText,
    );
    expect(find.text(l10n.listsSubtitle), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byTooltip(l10n.searchListsHint), findsOneWidget);
    expect(find.byTooltip(l10n.walletOpen), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is AppSvgIcon &&
            widget.assetPath == 'assets/icon/wallet.svg',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    final headerRect = tester.getRect(find.byType(ShoppingListHeader));
    await tester.tap(find.byTooltip(l10n.searchListsHint));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.text(l10n.listsTitle), findsNothing);
    expect(find.text(l10n.listsSubtitle), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).textDirection,
      TextDirection.rtl,
    );
    final fieldRect = tester.getRect(find.byType(TextField));
    final searchButtonRect = tester.getRect(find.byTooltip(l10n.cancel));
    final sortButtonRect = tester.getRect(find.byTooltip(l10n.filterLists));
    expect(fieldRect.left, greaterThanOrEqualTo(sortButtonRect.right));
    expect(fieldRect.right, lessThanOrEqualTo(headerRect.right));
    expect(fieldRect.width, greaterThan(100));
    expect(searchButtonRect.right, lessThanOrEqualTo(fieldRect.left));
    expect(fieldRect.center.dy, closeTo(headerRect.center.dy, 4));
    expect(
      tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
      isTrue,
    );
    await tester.enterText(find.byType(TextField), 'شیر');
    await tester.pump();
    expect(find.text('شیر'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.byTooltip(l10n.searchListsHint), findsOneWidget);
  });

  testWidgets('home AppBar stays within compact viewport widths', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(180, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      pumpLocalized(
        const ShoppingListsPage(),
        overrides: [
          shoppingListSummariesProvider.overrideWith(
            (ref) => Stream.value(const <ShoppingListSummary>[]),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    for (final width in [180.0, 220.0, 240.0, 320.0]) {
      tester.view.physicalSize = Size(width, 640);
      await tester.pump();
      expect(tester.takeException(), isNull);
    }

    await tester.tap(
      find.byTooltip(
        (await AppLocalizations.delegate.load(
          const Locale('fa'),
        )).searchListsHint,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('list cards stay within the home screen at common widths', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final summary = ShoppingListSummary(
      id: 'list-1',
      name: 'خرید خانه',
      details: 'موارد مورد نیاز خانه',
      type: 'خانه',
      budgetPul: 100000,
      date: DateTime(2026, 8, 14),
      createdAt: DateTime(2026, 8, 14),
      updatedAt: DateTime(2026, 8, 14),
      itemCount: 0,
      totalAmount: 0,
    );

    await tester.pumpWidget(
      pumpLocalized(
        const ShoppingListsPage(),
        overrides: [
          shoppingListSummariesProvider.overrideWith(
            (ref) => Stream.value([summary]),
          ),
          shoppingItemsProvider.overrideWith(
            (ref, listId) => Stream.value(const <ShoppingItem>[]),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(CurrencyFormatter.format(summary.budgetPul, symbol: '؋')),
      findsOneWidget,
    );
    expect(
      find.text(DateFormatter.formatAfghanDayMonth(summary.date)),
      findsOneWidget,
    );

    for (final size in [
      const Size(320, 640),
      const Size(500, 800),
      const Size(600, 800),
    ]) {
      tester.view.physicalSize = size;
      await tester.pump();

      final cardRect = tester.getRect(find.byType(ShoppingListCard).first);
      expect(cardRect.left, greaterThanOrEqualTo(0));
      expect(cardRect.right, lessThanOrEqualTo(size.width));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('home header title stays readable in dark theme', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
    await tester.pumpWidget(
      pumpLocalized(
        Theme(
          data: AppTheme.dark(),
          child: ShoppingListHeader(
            pickSort: () {},
            onSearch: (_) {},
            hideSearch: () {},
            toggleSearch: () {},
            openWallet: () {},
            walletBalanceLabel: '۰ ؋',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.text(l10n.listsTitle)).style?.color,
      AppColors.darkText,
    );
    expect(
      tester.widget<Text>(find.text(l10n.listsSubtitle)).style?.color,
      AppColors.darkMutedText,
    );
  });

  testWidgets('home header shows wallet icon beside the balance', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
    await tester.pumpWidget(
      pumpLocalized(
        const ShoppingListsPage(),
        overrides: [
          shoppingListSummariesProvider.overrideWith(
            (ref) => Stream.value(const <ShoppingListSummary>[]),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip(l10n.walletOpen), findsOneWidget);
    expect(find.text('۰ ؋'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byTooltip(l10n.walletOpen),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is AppSvgIcon &&
              widget.assetPath == 'assets/icon/wallet.svg',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('tapping the sheet barrier closes form sheets', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
    await tester.pumpWidget(
      pumpLocalized(
        const ShoppingListsPage(),
        overrides: [
          shoppingListSummariesProvider.overrideWith(
            (ref) => Stream.value(const <ShoppingListSummary>[]),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(l10n.filterLists));
    await tester.pumpAndSettle();
    expect(find.text(l10n.filterCurrency), findsOneWidget);
    expect(find.text(l10n.filterBuyType), findsOneWidget);
    expect(find.text(l10n.filterBiggestAmount), findsOneWidget);
    expect(find.text(l10n.filterSmallestAmount), findsOneWidget);
    expect(find.text(l10n.sortNewest), findsNothing);
    expect(find.text('خانه'), findsOneWidget);
    expect(find.text(l10n.confirm), findsOneWidget);

    await tester.tapAt(const Offset(20, 24));
    await tester.pumpAndSettle();
    expect(find.text(l10n.filterCurrency), findsNothing);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('لیست جدیدت را اضافه کن'), findsOneWidget);

    await tester.tapAt(const Offset(20, 24));
    await tester.pumpAndSettle();
    expect(find.text('لیست جدیدت را اضافه کن'), findsNothing);
  });

  testWidgets('home lists load the next page while scrolling', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final summaries = [
      for (var i = 0; i < 12; i++)
        ShoppingListSummary(
          id: 'list-$i',
          name: 'لیست $i',
          details: 'جزئیات',
          type: 'خانه',
          budgetPul: 100000,
          date: DateTime(2026, 8, 14),
          createdAt: DateTime(2026, 8, 14),
          updatedAt: DateTime(2026, 8, 14),
          itemCount: 0,
          totalAmount: 0,
        ),
    ];

    await tester.pumpWidget(
      pumpLocalized(
        const ShoppingListsPage(),
        overrides: [
          shoppingListSummariesProvider.overrideWith(
            (ref) => Stream.value(summaries),
          ),
          shoppingItemsProvider.overrideWith(
            (ref, listId) => Stream.value(const <ShoppingItem>[]),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final firstPage = tester.widget<GridView>(find.byType(GridView));
    expect(
      (firstPage.childrenDelegate as SliverChildBuilderDelegate).childCount,
      AppPagination.listsPageSize,
    );

    await tester.fling(find.byType(GridView), const Offset(0, -1600), 2400);
    await tester.pumpAndSettle();

    final nextPage = tester.widget<GridView>(find.byType(GridView));
    expect(
      (nextPage.childrenDelegate as SliverChildBuilderDelegate).childCount,
      summaries.length,
    );
  });
}
