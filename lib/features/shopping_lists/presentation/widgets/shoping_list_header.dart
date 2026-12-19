import 'package:flutter/material.dart';

import 'package:ilist/app/theme/app_colors.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/widgets/app_shimmer.dart';
import 'package:ilist/core/widgets/app_svg_icon.dart';
import 'package:ilist/features/widgets/i_text.dart';
import 'package:ilist/l10n/app_localizations.dart';

class ShoppingListHeader extends StatefulWidget {
  const ShoppingListHeader({
    super.key,
    required this.pickSort,
    required this.onSearch,
    required this.hideSearch,
    required this.toggleSearch,
    required this.openWallet,
    required this.walletBalanceLabel,
    this.walletBalanceLoading = false,
  });

  final VoidCallback pickSort;
  final Function(String q) onSearch;
  final VoidCallback hideSearch;
  final VoidCallback toggleSearch;
  final VoidCallback openWallet;
  final String walletBalanceLabel;
  final bool walletBalanceLoading;

  @override
  State<ShoppingListHeader> createState() => _ShoppingListHeaderState();
}

class _ShoppingListHeaderState extends State<ShoppingListHeader> {
  static const double _searchFieldHeight = 44;

  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  bool _searching = false;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    widget.onSearch(query);

    if (query.isEmpty) {
      _hideSearch();
    }
  }

  void _hideSearch() {
    _searchFocusNode.unfocus();
    _searchController.clear();
    widget.hideSearch();

    if (_searching) {
      setState(() {
        _searching = false;
      });
    }
  }

  void _toggleSearch() {
    if (_searching) {
      _hideSearch();
      return;
    }

    _searchController.clear();
    widget.toggleSearch();

    setState(() {
      _searching = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _searching) {
        _searchFocusNode.requestFocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Material(
      color: Colors.transparent,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 76,
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final ultraCompact = width < 240;
              final compact = width < 360;
              final iconExtent = ultraCompact
                  ? 36.0
                  : compact
                  ? 40.0
                  : 48.0;
              final horizontal = ultraCompact ? AppSpacing.xs : AppSpacing.md;

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: Row(
                  children: [
                    Expanded(
                      child: _searching
                          ? _buildSearchHeader(l10n)
                          : _buildNormalHeader(
                              l10n,
                              showLogo: !ultraCompact,
                              logoSize: compact ? 36 : 44,
                              showSubtitle: !ultraCompact,
                            ),
                    ),
                    if (!_searching) ...[
                      Flexible(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: _walletBalanceButton(
                            tooltip: l10n.walletOpen,
                            label: widget.walletBalanceLabel,
                            loading: widget.walletBalanceLoading,
                            onPressed: widget.openWallet,
                            compact: compact || ultraCompact,
                            ultraCompact: ultraCompact,
                          ),
                        ),
                      ),
                      _headerButton(
                        tooltip: l10n.searchListsHint,
                        onPressed: _toggleSearch,
                        icon: const AppSvgIcon(
                          'search',
                          assetPath: 'assets/icon/search.svg',
                        ),
                        extent: iconExtent,
                      ),
                    ],
                    _headerButton(
                      tooltip: l10n.filterLists,
                      onPressed: widget.pickSort,
                      icon: const AppSvgIcon(
                        'filter',
                        assetPath: 'assets/icon/filter.svg',
                      ),
                      extent: iconExtent,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _walletBalanceButton({
    required String tooltip,
    required String label,
    required bool loading,
    required VoidCallback onPressed,
    required bool compact,
    required bool ultraCompact,
  }) {
    final theme = Theme.of(context);
    final walletColor = theme.brightness == Brightness.dark
        ? AppColors.walletDarkPrimary
        : AppColors.walletPrimary;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 4),
      child: Tooltip(
        message: tooltip,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: walletColor,
            backgroundColor: walletColor.withValues(alpha: 0.12),
            padding: EdgeInsets.symmetric(
              horizontal: ultraCompact
                  ? 6
                  : compact
                  ? 8
                  : 10,
              vertical: 8,
            ),
            minimumSize: Size(
              ultraCompact
                  ? 48
                  : compact
                  ? 64
                  : 88,
              compact ? 36 : 40,
            ),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ultraCompact
                  ? 72
                  : compact
                  ? 92
                  : 148,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSvgIcon(
                  tooltip,
                  assetPath: 'assets/icon/wallet.svg',
                  size: ultraCompact
                      ? 17
                      : compact
                      ? 19
                      : 22,
                  color: walletColor,
                ),
                SizedBox(
                  width: ultraCompact
                      ? 3
                      : compact
                      ? 4
                      : 6,
                ),
                Flexible(
                  child: loading
                      ? AppShimmer(
                          child: ShimmerBox(
                            width: ultraCompact
                                ? 36
                                : compact
                                ? 44
                                : 56,
                            height: ultraCompact ? 10 : 12,
                            radius: 6,
                            color: walletColor.withValues(alpha: 0.28),
                          ),
                        )
                      : Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: walletColor,
                            fontWeight: FontWeight.w800,
                            fontSize: ultraCompact
                                ? 10
                                : compact
                                ? 11
                                : 13,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _headerButton({
    required String tooltip,
    required VoidCallback onPressed,
    required Widget icon,
    required double extent,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      constraints: BoxConstraints.tightFor(width: extent, height: extent),
      icon: icon,
    );
  }

  // Normal header
  Widget _buildNormalHeader(
    AppLocalizations l10n, {
    required bool showLogo,
    required double logoSize,
    required bool showSubtitle,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final titleColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subtitleColor = isDark
        ? AppColors.darkMutedText
        : AppColors.lightMutedText;

    return Row(
      children: [
        if (showLogo) ...[
          Image.asset(
            'assets/images/logo_ilist_logo.png',
            width: logoSize,
            height: logoSize,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IText(
                l10n.listsTitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 16,
                  color: titleColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (showSubtitle)
                IText(
                  l10n.listsSubtitle,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    color: subtitleColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }

  // Search header
  Widget _buildSearchHeader(AppLocalizations l10n) {
    return Container(
      height: _searchFieldHeight,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.10),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.45),
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Expanded(child: _buildSearchField(l10n)),
          SizedBox(
            width: 40,
            height: 40,
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              onPressed: _hideSearch,
              tooltip: l10n.cancel,
              icon: const Icon(Icons.close, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  // Search text field
  Widget _buildSearchField(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 9, end: 4),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        textDirection: Directionality.of(context),
        textAlign: TextAlign.start,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: l10n.searchListsHint,
          contentPadding: const EdgeInsetsDirectional.fromSTEB(0, 10, 4, 10),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          isDense: true,
        ),
        onChanged: _onSearchChanged,
      ),
    );
  }
}
