import 'package:flutter/material.dart';
import 'package:ilist/core/storage/image_storage.dart';

import 'shopping_list_card_image.dart';

class ShoppingListCardThumbnails extends StatelessWidget {
  const ShoppingListCardThumbnails({
    super.key,
    required this.imagePaths,
    required this.imageStorage,
    required this.scale,
    required this.borderColor,
  });

  final List<String> imagePaths;
  final ImageStorage imageStorage;
  final double scale;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final paths = imagePaths.take(3).toList(growable: false);
    final size = 25 * scale;
    final overlap = 15 * scale;

    return SizedBox(
      width: size + (paths.length - 1) * overlap,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (int i = paths.length - 1; i >= 0; i--)
            Positioned(
              right: i * overlap,
              top: 0,
              width: size,
              height: size,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: borderColor, width: 1.5 * scale),
                ),
                child: Padding(
                  padding: EdgeInsets.all(1.5 * scale),
                  child: ClipOval(
                    child: ShoppingListCardImage(
                      key: ValueKey(paths[i]),
                      imagePath: paths[i],
                      imageStorage: imageStorage,
                      fallbackColor: const Color(0xFFFFE5C6),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
