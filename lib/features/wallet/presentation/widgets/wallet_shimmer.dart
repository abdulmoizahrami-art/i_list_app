import 'package:flutter/material.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/widgets/app_shimmer.dart';

class WalletPageShimmer extends StatelessWidget {
  const WalletPageShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final bone = Theme.of(context).colorScheme.primary.withValues(alpha: 0.16);

    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          120,
        ),
        children: [
          ShimmerBox(height: 196, radius: AppRadii.lg, color: bone),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(child: ShimmerBox(height: 48, radius: 14, color: bone)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: ShimmerBox(height: 48, radius: 14, color: bone)),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          ShimmerBox(height: 22, width: 96, radius: 8, color: bone),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ShimmerBox(
                height: 32,
                width: 64,
                radius: AppRadii.md,
                color: bone,
              ),
              ShimmerBox(
                height: 32,
                width: 72,
                radius: AppRadii.md,
                color: bone,
              ),
              ShimmerBox(
                height: 32,
                width: 72,
                radius: AppRadii.md,
                color: bone,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          for (var i = 0; i < 5; i++) ...[
            ShimmerBox(height: 74, radius: AppRadii.md, color: bone),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
