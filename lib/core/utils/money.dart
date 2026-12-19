import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/utils/digit_normalizer.dart';

/// Integer money helpers. Values are always minor units (pul).
abstract final class Money {
  static int fromMajorUnits(int major) => major * MoneyConfig.scale;

  /// Formats minor units for amount text fields, without a currency symbol.
  static String toInput(int minorUnits) {
    final major = minorUnits ~/ MoneyConfig.scale;
    final minor = minorUnits % MoneyConfig.scale;
    if (minor == 0) return '$major';
    return '$major.${minor.toString().padLeft(2, '0')}';
  }

  /// Parses a user-entered amount such as `200`, `۲۰۰`, `1,250`, or `200.50`.
  /// Returns null when the input is not a valid non-negative amount.
  static int? tryParse(String raw) {
    final normalized = DigitNormalizer.toWestern(
      raw,
    ).trim().replaceAll(',', '').replaceAll('٬', '').replaceAll(' ', '');
    if (normalized.isEmpty) return null;

    final negative = normalized.startsWith('-');
    if (negative) return null;

    final parts = normalized.split('.');
    if (parts.length > 2) return null;

    final majorPart = parts[0];
    if (majorPart.isEmpty || int.tryParse(majorPart) == null) return null;

    var fraction = parts.length == 2 ? parts[1] : '';
    if (fraction.length > MoneyConfig.scale.toString().length - 1) {
      fraction = fraction.substring(0, 2);
    }
    while (fraction.length < 2) {
      fraction = '${fraction}0';
    }

    final major = int.parse(majorPart);
    final minor = int.parse(fraction);
    return major * MoneyConfig.scale + minor;
  }

  static int itemTotal({required int price, required int quantity}) {
    return price * quantity;
  }

  /// Calculates the remaining budget in pul without clamping overspending.
  static int remainingBudget({
    required int budgetPul,
    required int totalSpentPul,
  }) {
    return budgetPul - totalSpentPul;
  }
}
