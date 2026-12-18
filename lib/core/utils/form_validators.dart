import 'package:ilist/core/utils/app_log.dart';
import 'package:ilist/core/utils/digit_normalizer.dart';
import 'package:ilist/core/utils/money.dart';
import 'package:ilist/l10n/app_localizations.dart';

abstract final class FormValidators {
  static String? requiredName(
    String? value,
    AppLocalizations l10n, {
    required String section,
    String field = 'name',
  }) {
    if (value == null || value.trim().isEmpty) {
      AppLog.warn(section, 'Validation failed: $field is required');
      return l10n.nameRequired;
    }
    return null;
  }

  static String? price(
    String? value,
    AppLocalizations l10n, {
    required String section,
    String field = 'price',
  }) {
    if (value == null || value.trim().isEmpty) {
      AppLog.warn(section, 'Validation failed: $field is empty');
      return l10n.priceRequired;
    }
    final parsed = Money.tryParse(value);
    if (parsed == null) {
      AppLog.warn(
        section,
        'Validation failed: $field is not a valid amount ($value)',
      );
      return l10n.priceRequired;
    }
    if (parsed < 0) {
      AppLog.warn(section, 'Validation failed: $field is negative ($value)');
      return l10n.priceNegative;
    }
    return null;
  }

  static String? quantity(
    String? value,
    AppLocalizations l10n, {
    required String section,
    String field = 'quantity',
  }) {
    if (value == null || value.trim().isEmpty) {
      AppLog.warn(section, 'Validation failed: $field is empty');
      return l10n.quantityRequired;
    }
    final parsed = DigitNormalizer.tryParseInt(value);
    if (parsed == null) {
      AppLog.warn(
        section,
        'Validation failed: $field is not an integer ($value)',
      );
      return l10n.quantityRequired;
    }
    if (parsed < 1) {
      AppLog.warn(section, 'Validation failed: $field must be > 0 ($value)');
      return l10n.quantityTooSmall;
    }
    return null;
  }
}
