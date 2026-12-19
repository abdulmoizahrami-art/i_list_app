import 'package:ilist/core/utils/money.dart';

enum ShoppingListSort {
  newest,
  oldest,
  nameAz,
  nameZa,
  highestTotal,
  lowestTotal,
}

class ShoppingListSummary {
  const ShoppingListSummary({
    required this.id,
    required this.name,
    required this.details,
    this.type = '',
    this.currency = 'AFN',
    required this.budgetPul,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
    required this.itemCount,
    required this.totalAmount,
  });

  final String id;

  final String name;

  final String? details;

  final String type;

  /// Currency code for this list's amounts.
  final String currency;

  /// Budget of the whole shopping list in pul.
  /// 1 AFN = 100 pul.
  final int budgetPul;

  final DateTime date;

  final DateTime createdAt;

  final DateTime updatedAt;

  final int itemCount;

  /// Total purchased amount in pul.
  final int totalAmount;

  /// Remaining budget in pul.
  ///
  /// This value is calculated and is NOT stored in the database.
  int get remainingPul =>
      Money.remainingBudget(budgetPul: budgetPul, totalSpentPul: totalAmount);
}
