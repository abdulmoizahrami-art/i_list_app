import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/models/wallet_models.dart';
import 'package:ilist/core/providers/core_providers.dart';

class WalletFilterController extends Notifier<WalletHistoryFilter> {
  @override
  WalletHistoryFilter build() => WalletHistoryFilter.all;

  void setFilter(WalletHistoryFilter value) => state = value;
}

final walletFilterProvider =
    NotifierProvider<WalletFilterController, WalletHistoryFilter>(
      WalletFilterController.new,
    );

class WalletBalanceVisible extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}

final walletBalanceVisibleProvider =
    NotifierProvider<WalletBalanceVisible, bool>(WalletBalanceVisible.new);

class WalletSelectedCurrency extends Notifier<WalletCurrency> {
  @override
  WalletCurrency build() {
    try {
      final prefs = ref.watch(sharedPreferencesProvider);
      final code = prefs.getString(PrefKeys.walletCurrency);
      final currencies = ref.watch(walletCurrenciesProvider).valueOrNull;
      if (currencies != null) {
        for (final currency in currencies) {
          if (currency.code == code) return currency;
        }
      }
      return WalletCurrency.fromCode(code);
    } catch (_) {
      return WalletCurrency.afn;
    }
  }

  Future<void> select(WalletCurrency currency) async {
    state = currency;
    try {
      await ref
          .read(sharedPreferencesProvider)
          .setString(PrefKeys.walletCurrency, currency.code);
    } catch (_) {}
  }
}

final walletSelectedCurrencyProvider =
    NotifierProvider<WalletSelectedCurrency, WalletCurrency>(
      WalletSelectedCurrency.new,
    );

final walletCurrenciesProvider =
    StreamProvider.autoDispose<List<WalletCurrency>>((ref) {
      return ref.watch(walletRepositoryProvider).watchCurrencies();
    });

final walletSnapshotProvider = StreamProvider.autoDispose<WalletSnapshot>((
  ref,
) {
  final filter = ref.watch(walletFilterProvider);
  final currency = ref.watch(walletSelectedCurrencyProvider);
  return ref
      .watch(walletRepositoryProvider)
      .watchSnapshot(filter: filter, currency: currency);
});

class WalletVisibleCount extends Notifier<int> {
  @override
  int build() {
    ref.watch(walletFilterProvider);
    ref.watch(walletSelectedCurrencyProvider);
    return AppPagination.walletPageSize;
  }

  void loadMore(int total) {
    if (state >= total) return;
    final next = state + AppPagination.walletPageSize;
    state = next > total ? total : next;
  }
}

final walletVisibleCountProvider = NotifierProvider<WalletVisibleCount, int>(
  WalletVisibleCount.new,
);
