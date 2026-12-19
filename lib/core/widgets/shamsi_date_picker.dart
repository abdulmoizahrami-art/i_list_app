import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart' hide DateFormatter;

import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';
import 'package:ilist/core/utils/date_formatter.dart';

Future<DateTime?> showShamsiDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (dialogContext) {
      return ShamsiDatePickerDialog(
        initialDate: initialDate,
        firstDate: firstDate ?? DateTime(2000),
        lastDate: lastDate ?? DateTime.now().add(const Duration(days: 365)),
      );
    },
  );
}

class ShamsiDatePickerDialog extends StatefulWidget {
  const ShamsiDatePickerDialog({
    super.key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<ShamsiDatePickerDialog> createState() => _ShamsiDatePickerDialogState();
}

class _ShamsiDatePickerDialogState extends State<ShamsiDatePickerDialog> {
  late Jalali _first;
  late Jalali _last;
  late int _year;
  late int _month;
  late int _day;

  @override
  void initState() {
    super.initState();
    _first = Jalali.fromDateTime(widget.firstDate);
    _last = Jalali.fromDateTime(widget.lastDate);
    final initial = Jalali.fromDateTime(widget.initialDate);
    _year = initial.year.clamp(_first.year, _last.year);
    _month = initial.month;
    _day = initial.day;
    _clampDay();
  }

  int get _monthLength => Jalali(_year, _month, 1).monthLength;

  void _clampDay() {
    if (_day > _monthLength) {
      _day = _monthLength;
    }
  }

  String _toPersianDigits(int value) {
    const english = '0123456789';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    return value.toString().split('').map((character) {
      final index = english.indexOf(character);
      return index == -1 ? character : persian[index];
    }).join();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final years = [
      for (var year = _first.year; year <= _last.year; year++) year,
    ];
    final months = [for (var month = 1; month <= 12; month++) month];
    final days = [for (var day = 1; day <= _monthLength; day++) day];
    final fieldStyle = theme.textTheme.bodyLarge;

    return AlertDialog(
      title: Text(l10n.walletDateLabel),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              DateFormatter.formatAfghanDayMonth(
                Jalali(_year, _month, _day).toDateTime(),
              ),
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            DropdownButtonFormField<int>(
              key: ValueKey('shamsi-year-$_year'),
              initialValue: _year,
              isExpanded: true,
              style: fieldStyle,
              decoration: InputDecoration(labelText: l10n.dateYearLabel),
              items: [
                for (final year in years)
                  DropdownMenuItem(
                    value: year,
                    child: Text(_toPersianDigits(year), style: fieldStyle),
                  ),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _year = value;
                  _clampDay();
                });
              },
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<int>(
              key: ValueKey('shamsi-month-$_month-$_year'),
              initialValue: _month,
              isExpanded: true,
              style: fieldStyle,
              decoration: InputDecoration(labelText: l10n.dateMonthLabel),
              items: [
                for (final month in months)
                  DropdownMenuItem(
                    value: month,
                    child: Text(
                      Jalali(_year, month, 1).formatter.mNAf,
                      overflow: TextOverflow.ellipsis,
                      style: fieldStyle,
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _month = value;
                  _clampDay();
                });
              },
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<int>(
              key: ValueKey('shamsi-day-$_day-$_month-$_year'),
              initialValue: _day,
              isExpanded: true,
              style: fieldStyle,
              decoration: InputDecoration(labelText: l10n.dateDayLabel),
              items: [
                for (final day in days)
                  DropdownMenuItem(
                    value: day,
                    child: Text(_toPersianDigits(day), style: fieldStyle),
                  ),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _day = value);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(96, 44),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          ),
          onPressed: () {
            Navigator.of(context).pop(Jalali(_year, _month, _day).toDateTime());
          },
          child: Text(l10n.confirm),
        ),
      ],
    );
  }
}
