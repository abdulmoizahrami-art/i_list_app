import 'package:intl/intl.dart';
import 'package:shamsi_date/shamsi_date.dart';

abstract final class DateFormatter {
  /// Format date using the selected locale.
  static String format(DateTime date, {String locale = 'fa'}) {
    return DateFormat.yMMMd(locale).format(date);
  }

  /// Format full date using the selected locale.
  static String formatFull(DateTime date, {String locale = 'fa'}) {
    return DateFormat.yMMMEd(locale).format(date);
  }

  /// Afghan Solar Hijri date.
  /// Example: ۲۳ اسد
  static String formatAfghanDayMonth(DateTime date) {
    final jalaliDate = Jalali.fromDateTime(date);
    final formatter = jalaliDate.formatter;

    final day = _toPersianDigits(formatter.d);
    final month = formatter.mNAf;

    return '$day $month';
  }

  /// Convert English digits to Persian digits.
  static String _toPersianDigits(String value) {
    const english = '0123456789';
    const persian = '۰۱۲۳۴۵۶۷۸۹';

    return value.split('').map((character) {
      final index = english.indexOf(character);

      if (index == -1) return character;

      return persian[index];
    }).join();
  }
}
