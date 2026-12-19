class WalletCurrency {
  const WalletCurrency({
    required this.code,
    required this.symbol,
    required this.name,
  });

  final String code;
  final String symbol;
  final String name;

  static const WalletCurrency afn = WalletCurrency(
    code: 'AFN',
    symbol: '؋',
    name: 'Afghani',
  );
  static const WalletCurrency usd = WalletCurrency(
    code: 'USD',
    symbol: '\$',
    name: 'US Dollar',
  );
  static const WalletCurrency irr = WalletCurrency(
    code: 'IRR',
    symbol: 'ریال',
    name: 'Iranian Rial',
  );
  static const WalletCurrency eur = WalletCurrency(
    code: 'EUR',
    symbol: '€',
    name: 'Euro',
  );
  static const WalletCurrency pkr = WalletCurrency(
    code: 'PKR',
    symbol: '₨',
    name: 'Pakistani Rupee',
  );

  static const WalletCurrency fallback = afn;

  static const List<WalletCurrency> builtIn = [afn, usd, irr, eur, pkr];

  static const List<WalletCurrency> addable = [usd, irr, eur, pkr];

  static String normalizeCode(String? code) {
    final normalized = (code ?? fallback.code).trim().toUpperCase();
    return normalized.isEmpty ? fallback.code : normalized;
  }

  static List<WalletCurrency> unusedBuiltIns(Iterable<WalletCurrency> enabled) {
    return [
      for (final currency in addable)
        if (!enabled.contains(currency)) currency,
    ];
  }

  static WalletCurrency fromCode(String? code, {String? symbol, String? name}) {
    final normalized = normalizeCode(code);
    for (final currency in builtIn) {
      if (currency.code == normalized) {
        return currency;
      }
    }
    final resolvedSymbol = symbol?.trim();
    final resolvedName = name?.trim();
    return WalletCurrency(
      code: normalized,
      symbol: (resolvedSymbol == null || resolvedSymbol.isEmpty)
          ? normalized
          : resolvedSymbol,
      name: (resolvedName == null || resolvedName.isEmpty)
          ? normalized
          : resolvedName,
    );
  }

  static String? validateCode(String? value) {
    final code = value?.trim().toUpperCase() ?? '';
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(code)) {
      return null;
    }
    return code;
  }

  @override
  bool operator ==(Object other) {
    return other is WalletCurrency && other.code == code;
  }

  @override
  int get hashCode => code.hashCode;
}
