import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/shopping_list_models.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/providers/core_providers.dart';
import 'package:ilist/core/utils/currency_formatter.dart';
import 'package:ilist/features/shopping_items/presentation/providers/shopping_item_providers.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/shopping_list_card/%20utils/shopping_list_card_colors.dart';

import 'widgets/shopping_list_card_footer.dart';
import 'widgets/shopping_list_card_image.dart';

class ShoppingListCard extends ConsumerWidget {
  const ShoppingListCard({
    super.key,
    required this.summary,
    required this.onTap,
    required this.index,
    this.description,
  });

  final ShoppingListSummary summary;
  final VoidCallback onTap;
  final int index;
  final String? description;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final imageStorage = ref.watch(imageStorageProvider);
    final itemsAsync = ref.watch(shoppingItemsProvider(summary.id));
    final items = itemsAsync.valueOrNull ?? [];

    final imagePaths = items
        .where(
          (item) =>
              item.quantity > 0 &&
              item.imagePath != null &&
              item.imagePath!.trim().isNotEmpty,
        )
        .map((item) => item.imagePath!)
        .toSet()
        .toList(growable: false);

    final details = description?.trim();
    final savedNote = summary.details?.trim();

    final String note;
    if (details != null && details.isNotEmpty) {
      note = details;
    } else if (savedNote != null && savedNote.isNotEmpty) {
      note = savedNote;
    } else {
      note = 'جزئیات خالی است.';
    }

    final colors = ShoppingListCardColors.fromIndex(context, index);
    final currencySymbol = WalletCurrency.fromCode(summary.currency).symbol;
    final hasImage = imagePaths.isNotEmpty;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : 240.0;

          final height = constraints.hasBoundedHeight
              ? constraints.maxHeight
              : width * 1.36;

          final scale = width / 240;
          final radius = 32 * scale;

          return SizedBox(
            width: width,
            height: height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(radius),
                boxShadow: [
                  BoxShadow(
                    color: colors.card.withOpacity(0.24),
                    blurRadius: 18 * scale,
                    offset: Offset(0, 9 * scale),
                  ),
                ],
              ),
              child: Material(
                color: colors.card,
                borderRadius: BorderRadius.circular(radius),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 56,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (hasImage)
                                ShoppingListCardImage(
                                  key: ValueKey(imagePaths.first),
                                  imagePath: imagePaths.first,
                                  imageStorage: imageStorage,
                                  fallbackColor: colors.card,
                                )
                              else
                                ColoredBox(
                                  color: colors.card,
                                  child: Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12 * scale,
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          CurrencyFormatter.format(
                                            summary.budgetPul,
                                            symbol: currencySymbol,
                                          ),
                                          maxLines: 1,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: colors.text,
                                            fontSize: 28 * scale,
                                            fontWeight: FontWeight.w900,
                                            height: 1.15,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              if (hasImage)
                                Positioned(
                                  top: 15 * scale,
                                  left: 20 * scale,
                                  right: 20 * scale,
                                  child: Center(
                                    child: Container(
                                      constraints: BoxConstraints(
                                        maxWidth: width * 0.72,
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 11 * scale,
                                        vertical: 2 * scale,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                        borderRadius: BorderRadius.circular(
                                          6 * scale,
                                        ),
                                      ),
                                      child: Text(
                                        CurrencyFormatter.format(
                                          summary.remainingPul,
                                          symbol: currencySymbol,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16 * scale,
                                          fontWeight: FontWeight.w800,
                                          height: 1.2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 48,
                          child: ColoredBox(
                            color: colors.card,
                            child: ShoppingListCardFooter(
                              summary: summary,
                              width: width,
                              scale: scale,
                              textColor: colors.text,
                              secondaryColor: colors.secondaryText,
                              imagePaths: imagePaths,
                              imageStorage: imageStorage,
                              cardColor: colors.card,
                              itemCountText: l10n.itemCount(summary.itemCount),
                              note: note,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Positioned.fill(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onTap,
                          borderRadius: BorderRadius.circular(radius),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
