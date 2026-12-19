import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/shopping_list_models.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/widgets/keyboard_aware_bottom_sheet.dart';
import 'package:ilist/features/shopping_lists/presentation/providers/shopping_list_providers.dart';
import 'package:ilist/features/wallet/presentation/providers/wallet_providers.dart';

class ShoppingListFilterSheet extends ConsumerStatefulWidget {
  const ShoppingListFilterSheet({super.key});

  @override
  ConsumerState<ShoppingListFilterSheet> createState() =>
      _ShoppingListFilterSheetState();
}

class _ShoppingListFilterSheetState
    extends ConsumerState<ShoppingListFilterSheet> {
  late String? _currencyFilter;
  late String? _typeFilter;
  late ShoppingListSort _sort;

  @override
  void initState() {
    super.initState();
    _currencyFilter = ref.read(listCurrencyFilterProvider);
    _typeFilter = ref.read(listTypeFilterProvider);
    _sort = ref.read(listSortProvider);
  }

  bool get _hasFilters =>
      _typeFilter != null ||
      _currencyFilter != null ||
      _sort == ShoppingListSort.highestTotal ||
      _sort == ShoppingListSort.lowestTotal;

  void _confirm() {
    ref.read(listCurrencyFilterProvider.notifier).setCurrency(_currencyFilter);
    ref.read(listTypeFilterProvider.notifier).setType(_typeFilter);
    ref.read(listSortProvider.notifier).setSort(_sort);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final types = ref.watch(shoppingListTypesProvider);
    final walletCurrencies =
        ref.watch(walletCurrenciesProvider).valueOrNull ??
        const [WalletCurrency.afn];
    final catalog =
        ref.watch(shoppingListCatalogProvider).valueOrNull ?? const [];
    final seenCodes = <String>{};
    final currencies = <WalletCurrency>[];
    void addCurrency(WalletCurrency currency) {
      if (seenCodes.add(currency.code)) {
        currencies.add(currency);
      }
    }

    for (final currency in walletCurrencies) {
      addCurrency(currency);
    }
    for (final list in catalog) {
      addCurrency(WalletCurrency.fromCode(list.currency));
    }
    if (currencies.isEmpty) {
      addCurrency(WalletCurrency.afn);
    }

    return Directionality(
      textDirection: Directionality.of(context),
      child: KeyboardAwareBottomSheet(
        maxHeightFactor: 0.78,
        showHandle: true,
        fitContent: true,
        title: Text(l10n.filterLists),
        footer: SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton(
            onPressed: _confirm,
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              l10n.confirm,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _FilterSection(
              title: l10n.filterCurrency,
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _FilterChip(
                    label: l10n.filterAll,
                    selected: _currencyFilter == null,
                    onTap: () => setState(() => _currencyFilter = null),
                  ),
                  for (final currency in currencies)
                    _FilterChip(
                      label: currency.code,
                      selected: _currencyFilter == currency.code,
                      onTap: () =>
                          setState(() => _currencyFilter = currency.code),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _FilterSection(
              title: l10n.filterBuyType,
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _FilterChip(
                    label: l10n.filterAll,
                    selected: _typeFilter == null,
                    onTap: () => setState(() => _typeFilter = null),
                  ),
                  for (final type in types)
                    _FilterChip(
                      label: type,
                      selected: _typeFilter == type,
                      onTap: () => setState(() => _typeFilter = type),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _FilterSection(
              title: l10n.filterAmount,
              child: Column(
                children: [
                  _SortTile(
                    label: l10n.filterBiggestAmount,
                    selected: _sort == ShoppingListSort.highestTotal,
                    onTap: () =>
                        setState(() => _sort = ShoppingListSort.highestTotal),
                  ),
                  _SortTile(
                    label: l10n.filterSmallestAmount,
                    selected: _sort == ShoppingListSort.lowestTotal,
                    onTap: () =>
                        setState(() => _sort = ShoppingListSort.lowestTotal),
                  ),
                ],
              ),
            ),
            if (_hasFilters) ...[
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: () {
                  setState(() {
                    _currencyFilter = null;
                    _typeFilter = null;
                    _sort = ShoppingListSort.newest;
                  });
                },
                child: Text(l10n.filterClear),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return Material(
      color: selected
          ? color.withValues(alpha: 0.18)
          : theme.colorScheme.onSurface.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: selected ? color : theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _SortTile extends StatelessWidget {
  const _SortTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: selected
          ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
          : null,
      onTap: onTap,
    );
  }
}
