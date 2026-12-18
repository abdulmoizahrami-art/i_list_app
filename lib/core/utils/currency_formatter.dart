import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/utils/digit_normalizer.dart';
import 'package:ilist/core/utils/money.dart';

abstract final class CurrencyFormatter {
  static String format(
    int minorUnits, {
    String symbol = MoneyConfig.defaultSymbol,
    bool persianDigits = true,
  }) {
    final negative = minorUnits < 0;
    final absoluteAmount = minorUnits.abs();
    final major = absoluteAmount ~/ MoneyConfig.scale;
    final remainder = absoluteAmount % MoneyConfig.scale;
    final formattedAmount = remainder == 0
        ? '$major'
        : '$major.${remainder.toString().padLeft(2, '0')}';
    final western = negative ? '-$formattedAmount' : formattedAmount;
    final amount = persianDigits ? DigitNormalizer.toPersian(western) : western;
    return '$amount $symbol';
  }

  static String formatMajor(
    int majorUnits, {
    String symbol = MoneyConfig.defaultSymbol,
    bool persianDigits = true,
  }) {
    return format(
      Money.fromMajorUnits(majorUnits),
      symbol: symbol,
      persianDigits: persianDigits,
    );
  }
}
