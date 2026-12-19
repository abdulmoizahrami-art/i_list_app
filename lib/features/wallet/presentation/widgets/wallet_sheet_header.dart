import 'package:flutter/material.dart';
import 'package:ilist/core/widgets/app_back_button.dart';

class WalletSheetHeader extends StatelessWidget {
  const WalletSheetHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppBackButton(onPressed: () => Navigator.of(context).maybePop()),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}
