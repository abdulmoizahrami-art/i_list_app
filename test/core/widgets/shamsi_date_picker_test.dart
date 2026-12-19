import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilist/app/theme/app_theme.dart';
import 'package:ilist/core/widgets/shamsi_date_picker.dart';
import 'package:ilist/l10n/app_localizations.dart';

void main() {
  testWidgets('shamsi date picker fits on a phone-sized dialog', (
    tester,
  ) async {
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

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fa'),
        theme: AppTheme.light(),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: ShamsiDatePickerDialog(
            initialDate: DateTime(2026, 12, 19),
            firstDate: DateTime(2000),
            lastDate: DateTime(2027, 12, 19),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(overflows, isEmpty);
    expect(find.byType(DropdownButtonFormField<int>), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });
}
