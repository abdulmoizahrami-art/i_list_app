import 'dart:io';

import 'package:flutter/material.dart';
import 'package:ilist/core/storage/image_storage.dart';

class ShoppingListCardImage extends StatefulWidget {
  const ShoppingListCardImage({
    super.key,
    required this.imagePath,
    required this.imageStorage,
    required this.fallbackColor,
  });

  final String imagePath;
  final ImageStorage imageStorage;
  final Color fallbackColor;

  @override
  State<ShoppingListCardImage> createState() => _ShoppingListCardImageState();
}

class _ShoppingListCardImageState extends State<ShoppingListCardImage> {
  late Future<File?> _fileFuture;

  @override
  void initState() {
    super.initState();
    _loadFile();
  }

  @override
  void didUpdateWidget(covariant ShoppingListCardImage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.imagePath != widget.imagePath ||
        oldWidget.imageStorage != widget.imageStorage) {
      _loadFile();
    }
  }

  void _loadFile() {
    _fileFuture = widget.imageStorage.fileFor(widget.imagePath);
  }

  Widget _fallback() {
    return ColoredBox(
      color: widget.fallbackColor,
      child: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest.shortestSide
                .clamp(12.0, 56.0)
                .toDouble();

            return Icon(
              Icons.shopping_basket_outlined,
              size: size * 0.65,
              color: Colors.white.withOpacity(0.65),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<File?>(
      future: _fileFuture,
      builder: (context, snapshot) {
        final file = snapshot.data;

        if (snapshot.connectionState != ConnectionState.done ||
            snapshot.hasError ||
            file == null) {
          return _fallback();
        }

        return Image.file(
          file,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) => _fallback(),
        );
      },
    );
  }
}
