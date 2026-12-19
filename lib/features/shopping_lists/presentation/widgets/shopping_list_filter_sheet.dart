import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/shopping_list_models.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/widgets/keyboard_aware_bottom_sheet.dart';
import 'package:ilist/features/shopping_lists/presentation/providers/shopping_list_providers.dart';
import 'package:ilist/features/wallet/presentation/providers/wallet_providers.dart';
import 'package:ilist/l10n/app_localizations.dart';

class ShoppingListFilterSheet extends ConsumerWidget {
  const ShoppingListFilterSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sort = ref.watch(listSortProvider);
    final typeFilter = ref.watch(listTypeFilterProvider);
    final currencyFilter = ref.watch(listCurrencyFilterProvider);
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
    final hasFilters =
        typeFilter != null ||
        currencyFilter != null ||
        sort == ShoppingListSort.highestTotal ||
        sort == ShoppingListSort.lowestTotal;

    return Directionality(
      textDirection: Directionality.of(context),
      child: KeyboardAwareBottomSheet(
        maxHeightFactor: 0.78,
        showHandle: true,
        fitContent: true,
        title: Text(l10n.filterLists),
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
                    selected: currencyFilter == null,
                    onTap: () => ref
                        .read(listCurrencyFilterProvider.notifier)
                        .setCurrency(null),
                  ),
                  for (final currency in currencies)
                    _FilterChip(
                      label: currency.code,
                      selected: currencyFilter == currency.code,
                      onTap: () => ref
                          .read(listCurrencyFilterProvider.notifier)
                          .setCurrency(currency.code),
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
                    selected: typeFilter == null,
                    onTap: () =>
                        ref.read(listTypeFilterProvider.notifier).setType(null),
                  ),
                  for (final type in types)
                    _FilterChip(
                      label: type,
                      selected: typeFilter == type,
                      onTap: () => ref
                          .read(listTypeFilterProvider.notifier)
                          .setType(type),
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
                    selected: sort == ShoppingListSort.highestTotal,
                    onTap: () => ref
                        .read(listSortProvider.notifier)
                        .setSort(ShoppingListSort.highestTotal),
                  ),
                  _SortTile(
                    label: l10n.filterSmallestAmount,
                    selected: sort == ShoppingListSort.lowestTotal,
                    onTap: () => ref
                        .read(listSortProvider.notifier)
                        .setSort(ShoppingListSort.lowestTotal),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _FilterSection(
              title: l10n.sortLists,
              child: Column(
                children: [
                  for (final option in const [
                    ShoppingListSort.newest,
                    ShoppingListSort.oldest,
                    ShoppingListSort.nameAz,
                    ShoppingListSort.nameZa,
                  ])
                    _SortTile(
                      label: _sortLabel(l10n, option),
                      selected: sort == option,
                      onTap: () =>
                          ref.read(listSortProvider.notifier).setSort(option),
                    ),
                ],
              ),
            ),
            if (hasFilters) ...[
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: () {
                  ref
                      .read(listCurrencyFilterProvider.notifier)
                      .setCurrency(null);
                  ref.read(listTypeFilterProvider.notifier).setType(null);
                  ref
                      .read(listSortProvider.notifier)
                      .setSort(ShoppingListSort.newest);
                },
                child: Text(l10n.filterClear),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _sortLabel(AppLocalizations l10n, ShoppingListSort sort) {
    return switch (sort) {
      ShoppingListSort.newest => l10n.sortNewest,
      ShoppingListSort.oldest => l10n.sortOldest,
      ShoppingListSort.nameAz => l10n.sortNameAz,
      ShoppingListSort.nameZa => l10n.sortNameZa,
      ShoppingListSort.highestTotal => l10n.filterBiggestAmount,
      ShoppingListSort.lowestTotal => l10n.filterSmallestAmount,
    };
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
