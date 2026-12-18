import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/widgets/illustrations.dart';

class ItemsEmptyState extends StatelessWidget {
  const ItemsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 170),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/icon/exact_image.svg',
              width: 240,
              height: 240,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 0),
            Text(
              l10n.emptyItemsTitle,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.emptyItemsBody,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
