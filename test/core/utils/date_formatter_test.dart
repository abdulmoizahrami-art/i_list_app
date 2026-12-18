import 'package:flutter_test/flutter_test.dart';
import 'package:ilist/core/utils/date_formatter.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('fa');
  });

  test('formats a date in English', () {
    final formatted = DateFormatter.format(DateTime(2026, 8, 26), locale: 'en');
    expect(formatted, contains('2026'));
    expect(formatted.toLowerCase(), contains('aug'));
  });

  test('formats a date in Persian locale', () {
    final formatted = DateFormatter.format(DateTime(2026, 8, 26));
    expect(formatted, isNotEmpty);
  });

  test('formats Afghan Solar Hijri day and month', () {
    expect(DateFormatter.formatAfghanDayMonth(DateTime(2026, 8, 14)), '۲۳ اسد');
  });
}
