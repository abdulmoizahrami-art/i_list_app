import 'package:flutter_riverpod/flutter_riverpod.dart';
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

final walletSnapshotProvider = StreamProvider.autoDispose<WalletSnapshot>((
  ref,
) {
  final filter = ref.watch(walletFilterProvider);
  return ref.watch(walletRepositoryProvider).watchSnapshot(filter: filter);
});
