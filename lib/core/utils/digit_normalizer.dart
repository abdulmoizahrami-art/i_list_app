abstract final class DigitNormalizer {
  static const _easternArabic = {
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
  };

  static const _persian = {
    '۰': '0',
    '۱': '1',
    '۲': '2',
    '۳': '3',
    '۴': '4',
    '۵': '5',
    '۶': '6',
    '۷': '7',
    '۸': '8',
    '۹': '9',
  };

  static const _westernToPersian = {
    '0': '۰',
    '1': '۱',
    '2': '۲',
    '3': '۳',
    '4': '۴',
    '5': '۵',
    '6': '۶',
    '7': '۷',
    '8': '۸',
    '9': '۹',
  };

  static String toWestern(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(_persian[char] ?? _easternArabic[char] ?? char);
    }
    return buffer.toString();
  }

  static int? tryParseInt(String raw) {
    final western = toWestern(raw).trim();
    if (western.isEmpty) return null;
    return int.tryParse(western);
  }

  static String toPersian(String input) {
    final western = toWestern(input);
    final buffer = StringBuffer();
    for (final rune in western.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(_westernToPersian[char] ?? char);
    }
    return buffer.toString();
  }
}
