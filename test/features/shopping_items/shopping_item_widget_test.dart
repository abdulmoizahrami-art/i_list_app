import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilist/core/widgets/amount_currency_dropdown.dart';
import 'package:ilist/core/utils/currency_formatter.dart';
import 'package:ilist/core/utils/money.dart';
import 'package:ilist/features/shopping_items/presentation/pages/create_edit_item_page.dart';
import 'package:ilist/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('item form validates name, price, and quantity', (tester) async {
    await tester.pumpWidget(
      pumpLocalized(const CreateEditItemPage(listId: 'list-1')),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(2), '0');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('fa'));
    expect(find.text(l10n.nameRequired), findsOneWidget);
    expect(find.text(l10n.priceNegative), findsNothing);
    expect(find.text(l10n.priceRequired), findsOneWidget);
    expect(find.text(l10n.quantityTooSmall), findsOneWidget);
    expect(find.byType(AmountCurrencyDropdown), findsOneWidget);
    expect(find.text('AFN'), findsWidgets);
  });

  test('list total display uses integer math', () {
    final total =
        Money.itemTotal(price: 350, quantity: 1) +
        Money.itemTotal(price: 1500, quantity: 2);
    expect(total, 3350);
    expect(
      CurrencyFormatter.format(total, persianDigits: false, symbol: 'AFN'),
      '33.50 AFN',
    );
  });
}
