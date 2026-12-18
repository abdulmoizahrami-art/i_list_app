import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilist/core/widgets/keyboard_aware_bottom_sheet.dart';

void main() {
  testWidgets('bottom sheet fits its content when enabled', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(400, 800)),
          child: KeyboardAwareBottomSheet(
            fitContent: true,
            maxHeightFactor: 0.9,
            footer: const SizedBox(height: 50),
            child: const SizedBox(height: 100),
          ),
        ),
      ),
    );

    final sheet = find
        .descendant(
          of: find.byType(KeyboardAwareBottomSheet),
          matching: find.byType(Material),
        )
        .first;
    final sheetSize = tester.getSize(sheet);

    expect(sheetSize.height, greaterThan(150));
    expect(sheetSize.height, lessThan(400));
  });

  testWidgets('bottom sheet keeps footer above keyboard insets', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(400, 800),
            viewInsets: EdgeInsets.only(bottom: 320),
          ),
          child: KeyboardAwareBottomSheet(
            footer: SizedBox(
              height: 56,
              child: FilledButton(onPressed: null, child: Text('Submit')),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Field 1'),
                SizedBox(height: 120),
                Text('Field 2'),
              ],
            ),
          ),
        ),
      ),
    );

    final hasKeyboardPadding = tester
        .widgetList<Padding>(find.byType(Padding))
        .any((widget) {
          final padding = widget.padding;
          if (padding is EdgeInsets) {
            return padding.bottom >= 320;
          }
          return false;
        });

    expect(hasKeyboardPadding, isTrue);
    expect(find.text('Submit'), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });
}
