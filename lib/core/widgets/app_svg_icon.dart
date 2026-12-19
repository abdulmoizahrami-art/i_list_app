import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppSvgIcon extends StatelessWidget {
  final String assetPath;
  final double size;
  final Color? color;
  final bool tint;

  const AppSvgIcon(
    String s, {
    super.key,
    required this.assetPath,
    this.size = 24,
    this.color,
    this.tint = true,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor =
        color ??
        IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurface;

    return SvgPicture.asset(
      assetPath,
      width: size,
      height: size,
      colorFilter: tint ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null,
    );
  }
}
