import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/database/app_database.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/providers/core_providers.dart';
import 'package:ilist/core/utils/currency_formatter.dart';
import 'package:ilist/core/utils/digit_normalizer.dart';
import 'package:ilist/core/utils/money.dart';
import 'package:ilist/core/widgets/app_svg_icon.dart';
import 'package:ilist/features/shopping_items/presentation/widgets/item_image.dart';

class ShoppingItemTile extends ConsumerWidget {
  const ShoppingItemTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  final ShoppingItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final lineTotal = Money.itemTotal(
      price: item.price,
      quantity: item.quantity,
    );
    final imageAsync = ref.watch(imageStorageProvider).fileFor(item.imagePath);
    final symbol = WalletCurrency.fromCode(item.currency).symbol;

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        color: theme.colorScheme.error,
        child: AppSvgIcon(
          l10n.delete,
          assetPath: 'assets/icon/delete.svg',
          color: theme.colorScheme.onError,
        ),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.all(AppSpacing.md),
          leading: FutureBuilder(
            future: imageAsync,
            builder: (context, snapshot) {
              return ItemImage(file: snapshot.data);
            },
          ),
          title: Text(item.name, style: theme.textTheme.titleMedium),
          subtitle: Text(
            '${DigitNormalizer.toPersian(item.quantity.toString())} × ${CurrencyFormatter.format(item.price, symbol: symbol)}',
          ),
          trailing: Text(
            CurrencyFormatter.format(lineTotal, symbol: symbol),
            style: theme.textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}
