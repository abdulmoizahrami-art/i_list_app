import 'package:flutter/material.dart';
import 'package:ilist/core/widgets/app_svg_icon.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed, this.tooltip});

  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return IconButton(
      tooltip: tooltip ?? MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      icon: Transform.flip(
        flipX: !isRtl,
        child: const AppSvgIcon('back', assetPath: 'assets/icon/back.svg'),
      ),
    );
  }
}
