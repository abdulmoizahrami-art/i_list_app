enum WalletTransactionType { income, expense }

enum WalletTransactionSource { manual, shoppingItem }

enum WalletHistoryFilter { all, income, expense }

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.type,
    required this.amountPul,
    required this.title,
    required this.note,
    required this.occurredAt,
    required this.createdAt,
    required this.updatedAt,
    required this.source,
    required this.shoppingItemId,
    required this.shoppingListId,
  });

  final String id;
  final WalletTransactionType type;
  final int amountPul;
  final String title;
  final String? note;
  final DateTime occurredAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final WalletTransactionSource source;
  final String? shoppingItemId;
  final String? shoppingListId;

  bool get isIncome => type == WalletTransactionType.income;
  bool get isExpense => type == WalletTransactionType.expense;
  bool get isManual => source == WalletTransactionSource.manual;
  bool get isShopping => source == WalletTransactionSource.shoppingItem;
}

class WalletSnapshot {
  const WalletSnapshot({
    required this.balancePul,
    required this.incomePul,
    required this.expensePul,
    required this.transactions,
  });

  final int balancePul;
  final int incomePul;
  final int expensePul;
  final List<WalletTransaction> transactions;
}
