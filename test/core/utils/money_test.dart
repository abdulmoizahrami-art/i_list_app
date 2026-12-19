import 'package:flutter_test/flutter_test.dart';
import 'package:ilist/core/utils/currency_formatter.dart';
import 'package:ilist/core/utils/money.dart';

void main() {
  group('Money.tryParse', () {
    test('parses western whole amounts as minor units', () {
      expect(Money.tryParse('10'), 1000);
      expect(Money.tryParse('10.50'), 1050);
      expect(Money.tryParse('0.05'), 5);
    });

    test('parses Persian digits', () {
      expect(Money.tryParse('۲۰۰'), 20000);
      expect(Money.tryParse('۱۰.۵'), 1050);
    });

    test('parses comma-separated thousands', () {
      expect(Money.tryParse('1,250'), 125000);
      expect(Money.tryParse('۱,۲۵۰.۵۰'), 125050);
    });

    test('rejects empty, negative, and invalid values', () {
      expect(Money.tryParse(''), isNull);
      expect(Money.tryParse('   '), isNull);
      expect(Money.tryParse('-12'), isNull);
      expect(Money.tryParse('abc'), isNull);
    });
  });

  group('Money.toInput', () {
    test('formats whole and fractional minor units for text fields', () {
      expect(Money.toInput(1000), '10');
      expect(Money.toInput(1050), '10.50');
      expect(Money.toInput(5), '0.05');
    });
  });

  group('Money arithmetic', () {
    test('uses integer multiplication for line totals', () {
      expect(Money.itemTotal(price: 350, quantity: 1), 350);
      expect(Money.itemTotal(price: 1500, quantity: 2), 3000);
    });

    test('keeps remaining budget exact, including zero and overspending', () {
      expect(
        Money.remainingBudget(budgetPul: 500000, totalSpentPul: 200000),
        300000,
      );
      expect(Money.remainingBudget(budgetPul: 0, totalSpentPul: 0), 0);
      expect(
        Money.remainingBudget(budgetPul: 500000, totalSpentPul: 600000),
        -100000,
      );
    });
  });

  group('CurrencyFormatter', () {
    test('formats whole afghanis without a decimal', () {
      expect(CurrencyFormatter.format(20000), '۲۰۰ ؋');
    });

    test('formats thousands with comma separators', () {
      expect(CurrencyFormatter.format(4652300), '۴۶,۵۲۳ ؋');
      expect(
        CurrencyFormatter.format(125050, persianDigits: false, symbol: 'AFN'),
        '1,250.50 AFN',
      );
    });

    test('formats fractional amounts', () {
      expect(
        CurrencyFormatter.format(1050, persianDigits: false, symbol: 'AFN'),
        '10.50 AFN',
      );
    });

    test('formats negative remaining balances without corrupting decimals', () {
      expect(
        CurrencyFormatter.format(-5, persianDigits: false, symbol: 'AFN'),
        '-0.05 AFN',
      );
      expect(CurrencyFormatter.format(-100000), '-۱,۰۰۰ ؋');
    });
  });
}
