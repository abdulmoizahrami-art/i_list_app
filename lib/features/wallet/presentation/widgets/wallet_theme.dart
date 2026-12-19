import 'package:flutter/material.dart';
import 'package:ilist/app/theme/app_theme.dart';

class WalletTheme extends StatelessWidget {
  const WalletTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(data: AppTheme.walletFrom(Theme.of(context)), child: child);
  }
}
