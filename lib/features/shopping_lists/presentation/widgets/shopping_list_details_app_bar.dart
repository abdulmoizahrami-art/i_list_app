import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/providers/core_providers.dart';
import 'package:ilist/core/utils/app_log.dart';
import 'package:ilist/core/utils/date_formatter.dart';
import 'package:ilist/core/widgets/app_back_button.dart';
import 'package:ilist/core/widgets/confirm_dialog.dart';
import 'package:ilist/features/shopping_lists/presentation/pages/create_edit_shopping_list_page.dart';
import 'package:ilist/features/shopping_lists/presentation/widgets/ifinax_catalog_sheet.dart';

class ShoppingListDetailsAppBar extends ConsumerStatefulWidget
    implements PreferredSizeWidget {
  const ShoppingListDetailsAppBar({
    super.key,
    required this.listId,
    required this.listDate,
  });

  final String listId;
  final DateTime listDate;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  ConsumerState<ShoppingListDetailsAppBar> createState() =>
      _ShoppingListDetailsAppBarState();
}

class _ShoppingListDetailsAppBarState
    extends ConsumerState<ShoppingListDetailsAppBar>
    with WidgetsBindingObserver {
  Timer? _midnightTimer;

  late DateTime _today;

  @override
  void initState() {
    super.initState();

    _today = DateTime.now();

    WidgetsBinding.instance.addObserver(this);

    _scheduleMidnightUpdate();
  }

  void _scheduleMidnightUpdate() {
    _midnightTimer?.cancel();

    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    final duration = nextMidnight.difference(now);

    _midnightTimer = Timer(duration + const Duration(seconds: 1), () {
      if (!mounted) return;

      setState(() {
        _today = DateTime.now();
      });

      _scheduleMidnightUpdate();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {
        _today = DateTime.now();
      });

      _scheduleMidnightUpdate();
    }
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppBar(
      automaticallyImplyLeading: false,

      // Back button
      leading: AppBackButton(
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/');
          }
        },
      ),

      // Date stays in its original AppBar position.
      title: Text(
        DateFormatter.formatAfghanDayMonth(_today),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),

      actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 2),
          child: Tooltip(
            message: l10n.shopOnline,
            child: TextButton(
              onPressed: () => IfinaxCatalogSheet.show(context),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/icatalog_logo.png',
                    width: 26,
                    height: 26,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.shopOnline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        PopupMenuButton<String>(
          icon: SvgPicture.asset(
            'assets/icon/menu.svg',
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(
              Theme.of(context).colorScheme.onSurface,
              BlendMode.srcIn,
            ),
          ),
          color: Theme.of(context).colorScheme.surface,
          onSelected: (value) async {
            if (value == 'edit') {
              await CreateEditShoppingListSheet.show(
                context,
                listId: widget.listId,
              );
            } else if (value == 'delete') {
              final confirmed = await showConfirmDialog(
                context,
                title: l10n.deleteListTitle,
                message: l10n.deleteListBody,
              );

              if (!confirmed) {
                AppLog.info(AppLog.listDetails, 'Delete list cancelled');
                return;
              }

              try {
                await ref
                    .read(shoppingListRepositoryProvider)
                    .deleteList(widget.listId);

                AppLog.info(
                  AppLog.listDetails,
                  'Deleted list ${widget.listId}',
                );

                if (context.mounted) {
                  context.go('/');
                }
              } catch (error, stack) {
                AppLog.error(
                  AppLog.listDetails,
                  'Failed to delete list ${widget.listId}',
                  error: error,
                  stackTrace: stack,
                );

                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l10n.genericError)));
                }
              }
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem<String>(
              value: 'edit',
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/icon/edit.svg',
                    width: 22,
                    height: 22,
                    colorFilter: ColorFilter.mode(
                      Theme.of(context).colorScheme.onSurface,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(l10n.edit, style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/icon/delete.svg',
                    width: 22,
                    height: 22,
                    colorFilter: ColorFilter.mode(
                      Theme.of(context).colorScheme.onSurface,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(l10n.delete, style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
