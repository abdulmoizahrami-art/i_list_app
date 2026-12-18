import 'package:flutter/material.dart';

import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/widgets/app_svg_icon.dart';
import 'package:ilist/features/widgets/i_text.dart';
import 'package:ilist/l10n/app_localizations.dart';

class ShopingListHeader extends StatefulWidget {
  const ShopingListHeader({
    super.key,
    required this.pickSort,
    required this.onSearch,
    required this.hideSearch,
    required this.toggleSearch,
  });

  final VoidCallback pickSort;
  final Function(String q) onSearch;
  final VoidCallback hideSearch;
  final VoidCallback toggleSearch;

  @override
  State<ShopingListHeader> createState() => _ShopingListHeaderState();
}

class _ShopingListHeaderState extends State<ShopingListHeader> {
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: _searching
                      ? _buildSearchHeader(l10n)
                      : _buildNormalHeader(l10n),
                ),

                const SizedBox(width: AppSpacing.xs),

                if (!_searching)
                  IconButton(
                    tooltip: l10n.searchListsHint,
                    onPressed: _toggleSearch,
                    icon: const AppSvgIcon(
                      'search',
                      assetPath: 'assets/icon/search.svg',
                    ),
                  ),

                IconButton(
                  tooltip: l10n.sortLists,
                  onPressed: widget.pickSort,
                  icon: const AppSvgIcon(
                    'filter',
                    assetPath: 'assets/icon/filter.svg',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Normal header
  Widget _buildNormalHeader(AppLocalizations l10n) {
    return Row(
      children: [
        Image.asset(
          'assets/images/logo_ilist_logo.png',
          width: 44,
          height: 44,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),

        const SizedBox(width: AppSpacing.sm),

        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IText(
                l10n.listsTitle,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontSize: 16),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              IText(
                l10n.listsSubtitle,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(fontSize: 10),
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
