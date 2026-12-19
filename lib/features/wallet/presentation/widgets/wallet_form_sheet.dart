import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/models/wallet_currency.dart';
import 'package:ilist/core/models/wallet_models.dart';
import 'package:ilist/core/providers/core_providers.dart';
import 'package:ilist/core/utils/date_formatter.dart';
import 'package:ilist/core/utils/money.dart';
import 'package:ilist/core/widgets/app_back_button.dart';
import 'package:ilist/core/widgets/app_modal_bottom_sheet.dart';
import 'package:ilist/core/widgets/keyboard_aware_bottom_sheet.dart';
import 'package:ilist/core/widgets/shamsi_date_picker.dart';
import 'package:ilist/features/wallet/presentation/widgets/wallet_theme.dart';

class WalletFormSheet extends ConsumerStatefulWidget {
  const WalletFormSheet({
    super.key,
    required this.type,
    this.currency = WalletCurrency.afn,
    this.transaction,
  });

  final WalletTransactionType type;
  final WalletCurrency currency;
  final WalletTransaction? transaction;

  static Future<void> show(
    BuildContext context, {
    required WalletTransactionType type,
    WalletCurrency currency = WalletCurrency.afn,
    WalletTransaction? transaction,
  }) {
    return showAppModalBottomSheet<void>(
      context: context,
      builder: (_) => WalletTheme(
        child: WalletFormSheet(
          type: type,
          currency: transaction?.currency ?? currency,
          transaction: transaction,
        ),
      ),
    );
  }

  @override
  ConsumerState<WalletFormSheet> createState() => _WalletFormSheetState();
}

class _WalletFormSheetState extends ConsumerState<WalletFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _title;
  late final TextEditingController _note;
  late DateTime _date;
  bool _saving = false;

  bool get _editing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.transaction;
    _amount = TextEditingController(
      text: existing == null
          ? ''
          : (existing.amountPul / 100).toStringAsFixed(
              existing.amountPul % 100 == 0 ? 0 : 2,
            ),
    );
    _title = TextEditingController(text: existing?.title ?? '');
    _note = TextEditingController(text: existing?.note ?? '');
    _date = existing?.occurredAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _amount.dispose();
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showShamsiDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = Money.tryParse(_amount.text);
    if (amount == null) return;

    setState(() => _saving = true);
    try {
      final repo = ref.read(walletRepositoryProvider);
      if (_editing) {
        await repo.updateManual(
          id: widget.transaction!.id,
          type: widget.type,
          amountPul: amount,
          title: _title.text,
          note: _note.text,
          occurredAt: _date,
        );
      } else {
        await repo.createManual(
          type: widget.type,
          amountPul: amount,
          title: _title.text,
          note: _note.text,
          occurredAt: _date,
          currency: widget.currency,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isIncome = widget.type == WalletTransactionType.income;
    final title = _editing
        ? (isIncome ? l10n.walletEditIncome : l10n.walletEditExpense)
        : (isIncome ? l10n.walletAddIncome : l10n.walletAddExpense);

    final theme = Theme.of(context);

    return KeyboardAwareBottomSheet(
      fitContent: true,
      title: Row(
        children: [
          AppBackButton(onPressed: () => Navigator.of(context).maybePop()),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
      footer: FilledButton(
        onPressed: _saving ? null : _save,
        child: Text(l10n.save),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textDirection: TextDirection.ltr,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: l10n.walletAmountLabel,
                suffixText: widget.currency.code,
              ),
              validator: (value) {
                final parsed = Money.tryParse(value ?? '');
                if (parsed == null) return l10n.walletAmountRequired;
                if (parsed <= 0) return l10n.walletAmountTooSmall;
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _title,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(labelText: l10n.walletTitleLabel),
              validator: (value) {
                if ((value ?? '').trim().isEmpty) {
                  return l10n.walletTitleRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _note,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(labelText: l10n.walletNoteLabel),
            ),
            const SizedBox(height: AppSpacing.lg),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(AppRadii.md),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.walletDateLabel,
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                ),
                child: Text(
                  DateFormatter.formatAfghanDayMonth(_date),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
