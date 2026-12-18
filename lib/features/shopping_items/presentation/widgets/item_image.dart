import 'dart:io';

import 'package:flutter/material.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/l10n/l10n_x.dart';

class ItemImage extends StatelessWidget {
  const ItemImage({super.key, required this.file, this.size = 56});

  final File? file;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: SizedBox(
        width: size,
        height: size,
        child: file == null
            ? ColoredBox(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.12),
                child: Icon(
                  Icons.image_outlined,
                  semanticLabel: l10n.missingImage,
                  color: Theme.of(context).colorScheme.primary,
                ),
              )
            : Image.file(
                file!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) {
                  return Icon(
                    Icons.broken_image_outlined,
                    semanticLabel: l10n.missingImage,
                  );
                },
              ),
      ),
    );
  }
}
