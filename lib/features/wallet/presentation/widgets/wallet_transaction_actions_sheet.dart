import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_models.dart';
import 'package:ilist/core/widgets/app_modal_bottom_sheet.dart';
import 'package:ilist/core/widgets/app_svg_icon.dart';
import 'package:ilist/core/widgets/confirm_dialog.dart';
import 'package:ilist/core/widgets/keyboard_aware_bottom_sheet.dart';
import 'package:ilist/features/wallet/data/wallet_repository.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_form_sheet.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_theme.dart';

enum _WalletTransactionAction { edit, delete }

abstract final class WalletTransactionActions {
  static Future<void> open({
    required BuildContext context,
    required WalletRepository repository,
    required WalletTransaction transaction,
  }) async {
    if (transaction.isShopping && transaction.shoppingListId != null) {
      context.push('/lists/${transaction.shoppingListId}');
      return;
    }

    final action = await showAppModalBottomSheet<_WalletTransactionAction>(
      context: context,
      builder: (sheetContext) {
        return WalletTheme(
          child: Builder(
            builder: (themedContext) {
              return KeyboardAwareBottomSheet(
                fitContent: true,
                title: Text(
                  transaction.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(themedContext).textTheme.titleLarge,
                ),
                child: const _WalletTransactionActionsBody(),
              );
            },
          ),
        );
      },
    );

    if (!context.mounted || action == null) return;
    if (action == _WalletTransactionAction.edit) {
      await WalletFormSheet.show(
        context,
        type: transaction.type,
        currency: transaction.currency,
        transaction: transaction,
      );
      return;
    }

    final confirmed = await showConfirmDialog(
      context,
      title: context.l10n.walletDeleteTitle,
      message: context.l10n.walletDeleteBody,
    );
    if (confirmed) {
      await repository.deleteManual(transaction.id);
    }
  }
}

class _WalletTransactionActionsBody extends StatelessWidget {
  const _WalletTransactionActionsBody();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: AppSvgIcon(
            l10n.edit,
            assetPath: 'assets/icon/edit.svg',
            color: theme.colorScheme.onSurface,
          ),
          title: Text(l10n.edit, style: theme.textTheme.bodyLarge),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          onTap: () => Navigator.pop(context, _WalletTransactionAction.edit),
        ),
        const SizedBox(height: AppSpacing.sm),
        ListTile(
          leading: AppSvgIcon(
            l10n.delete,
            assetPath: 'assets/icon/delete.svg',
            color: theme.colorScheme.error,
          ),
          title: Text(
            l10n.delete,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          onTap: () => Navigator.pop(context, _WalletTransactionAction.delete),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}
