import 'package:flutter/material.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/widgets/app_shimmer.dart';

class ShoppingListsShimmer extends StatelessWidget {
  const ShoppingListsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width >= 600
        ? 4
        : width >= 500
        ? 3
        : 2;

    return AppShimmer(
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          96,
        ),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.md,
          childAspectRatio: 0.80,
        ),
        itemCount: AppPagination.listsPageSize,
        itemBuilder: (context, index) => const _ShoppingListCardBone(),
      ),
    );
  }
}

class _ShoppingListCardBone extends StatelessWidget {
  const _ShoppingListCardBone();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / 240;
        return ClipRRect(
          borderRadius: BorderRadius.circular(32 * scale),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(
                flex: 56,
                child: ShimmerBox(
                  radius: 0,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
              Expanded(
                flex: 48,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    16 * scale,
                    16 * scale,
                    16 * scale,
                    18 * scale,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ShimmerBox(height: 16 * scale, radius: 8),
                      const Spacer(),
                      ShimmerBox(height: 12 * scale, width: 80, radius: 8),
                      const Spacer(),
                      ShimmerBox(height: 14 * scale, radius: 8),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
