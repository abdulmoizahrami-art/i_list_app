enum WalletCurrency {
  afn,
  usd,
  irr;

  String get code => switch (this) {
    WalletCurrency.afn => 'AFN',
    WalletCurrency.usd => 'USD',
    WalletCurrency.irr => 'IRR',
  };

  String get symbol => switch (this) {
    WalletCurrency.afn => '؋',
    WalletCurrency.usd => '\$',
    WalletCurrency.irr => 'ریال',
  };

  static const WalletCurrency fallback = WalletCurrency.afn;

  static const List<WalletCurrency> addable = [
    WalletCurrency.usd,
    WalletCurrency.irr,
  ];

  static WalletCurrency fromCode(String? code) {
    return WalletCurrency.values.firstWhere(
      (currency) => currency.code == code,
      orElse: () => WalletCurrency.fallback,
    );
  }
}
