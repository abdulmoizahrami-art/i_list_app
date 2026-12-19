import 'package:flutter/material.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/utils/open_external_url.dart';
import 'package:ilist/core/widgets/app_back_button.dart';
import 'package:ilist/core/widgets/app_modal_bottom_sheet.dart';
import 'package:ilist/core/widgets/keyboard_aware_bottom_sheet.dart';

class IfinaxCatalogSheet extends StatefulWidget {
  const IfinaxCatalogSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showAppModalBottomSheet<void>(
      context: context,
      builder: (_) => const IfinaxCatalogSheet(),
    );
  }

  @override
  State<IfinaxCatalogSheet> createState() => _IfinaxCatalogSheetState();
}

class _IfinaxCatalogSheetState extends State<IfinaxCatalogSheet> {
  bool _showInfo = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return KeyboardAwareBottomSheet(
      fitContent: true,
      title: Row(
        children: [
          AppBackButton(onPressed: () => Navigator.of(context).maybePop()),
          Expanded(
            child: Text(
              l10n.shopOnline,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
          ),
          IconButton(
            tooltip: l10n.ifinaxInfo,
            onPressed: () => setState(() => _showInfo = !_showInfo),
            icon: Icon(
              _showInfo ? Icons.info : Icons.info_outline,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
      footer: FilledButton(
        onPressed: () => openExternalUrl(context, IfinaxLinks.catalog),
        child: Text(l10n.shopOnline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _BrandCard(
                  assetPath: 'assets/images/ifinax_logo.png',
                  title: l10n.ifinaxTitle,
                  onTap: () => openExternalUrl(context, IfinaxLinks.website),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _BrandCard(
                  assetPath: 'assets/images/icatalog_logo.png',
                  title: l10n.icatalogTitle,
                  onTap: () => openExternalUrl(context, IfinaxLinks.catalog),
                ),
              ),
            ],
          ),
          if (_showInfo) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.ifinaxInfo,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.ifinaxInfoBody, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: AppSpacing.lg),
          _LinkTile(
            label: l10n.ifinaxWebsite,
            onTap: () => openExternalUrl(context, IfinaxLinks.website),
          ),
          _LinkTile(
            label: l10n.icatalogWebsite,
            onTap: () => openExternalUrl(context, IfinaxLinks.catalog),
          ),
          _LinkTile(
            label: l10n.ifinaxPlayStore,
            onTap: () => openExternalUrl(context, IfinaxLinks.playStore),
          ),
          _LinkTile(
            label: l10n.ifinaxAppStore,
            onTap: () => openExternalUrl(context, IfinaxLinks.appStore),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}

class _BrandCard extends StatelessWidget {
  const _BrandCard({
    required this.assetPath,
    required this.title,
    required this.onTap,
  });

  final String assetPath;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Image.asset(assetPath, width: 64, height: 64),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: onTap,
    );
  }
}
