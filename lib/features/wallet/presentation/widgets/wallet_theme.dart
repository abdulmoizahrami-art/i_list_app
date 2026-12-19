import 'package:flutter/material.dart';
import 'package:ilist/app/theme/app_theme.dart';

class WalletTheme extends StatelessWidget {
  const WalletTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.walletFrom(Theme.of(context));
    return Theme(
      data: theme,
      child: DefaultTextStyle(
        style: (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(
          color: theme.colorScheme.onSurface,
          fontFamily: 'Qs_Iranyekan',
        ),
        child: child,
      ),
    );
  }
}
