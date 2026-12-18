import 'package:flutter/material.dart';

import 'package:ilist/core/models/shopping_list_models.dart';
import 'package:ilist/core/storage/image_storage.dart';

import 'shopping_list_card_header.dart';
import 'shopping_list_card_thumbnails.dart';

class ShoppingListCardFooter extends StatelessWidget {
  const ShoppingListCardFooter({
    super.key,
    required this.summary,
    required this.width,
    required this.scale,
    required this.textColor,
    required this.secondaryColor,
    required this.imagePaths,
    required this.imageStorage,
    required this.cardColor,
    required this.itemCountText,
    required this.note,
  });

  final ShoppingListSummary summary;
  final double width;
  final double scale;
  final Color textColor;
  final Color secondaryColor;
  final List<String> imagePaths;
  final ImageStorage imageStorage;
  final Color cardColor;
  final String itemCountText;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16 * scale,
        16 * scale,
        16 * scale,
        18 * scale,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShoppingListCardHeader(
            summary: summary,
            width: width,
            scale: scale,
            textColor: textColor,
            secondaryColor: secondaryColor,
          ),
          const Spacer(),
          Row(
            children: [
              if (imagePaths.isNotEmpty) ...[
                ShoppingListCardThumbnails(
                  imagePaths: imagePaths,
                  imageStorage: imageStorage,
                  scale: scale,
                  borderColor: cardColor,
                ),
                SizedBox(width: 8 * scale),
              ],
              Expanded(
                child: Text(
                  itemCountText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13.5 * scale,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            note,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: textColor,
              fontSize: 15.5 * scale,
              fontWeight: FontWeight.w600,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
