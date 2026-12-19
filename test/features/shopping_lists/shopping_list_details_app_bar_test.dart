import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilist/core/utils/date_formatter.dart';
import 'package:ilist/core/widgets/app_svg_icon.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shopping_list_details_app_bar.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the list date and retains the edit/delete menu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      pumpLocalized(
        Scaffold(
          appBar: ShoppingListDetailsAppBar(
            listId: 'list-1',
            listDate: DateTime(2026, 8, 14),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(DateFormatter.formatAfghanDayMonth(DateTime.now())),
      findsOneWidget,
    );

    expect(find.byType(AppSvgIcon), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();

    expect(find.text('ویرایش'), findsOneWidget);
    expect(find.text('حذف'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
