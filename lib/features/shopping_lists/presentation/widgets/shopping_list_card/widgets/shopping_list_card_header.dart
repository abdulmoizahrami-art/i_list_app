import 'package:flutter/material.dart';

import 'package:ilist/core/models/shopping_list_models.dart';
import 'package:ilist/core/utils/date_formatter.dart';

class ShoppingListCardHeader extends StatelessWidget {
  const ShoppingListCardHeader({
    super.key,
    required this.summary,
    required this.width,
    required this.scale,
    required this.textColor,
    required this.secondaryColor,
  });

  final ShoppingListSummary summary;
  final double width;
  final double scale;
  final Color textColor;
  final Color secondaryColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (summary.type.trim().isNotEmpty) ...[
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width * 0.3),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF35AE80),
                borderRadius: BorderRadius.circular(6 * scale),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 12 * scale,
                  vertical: 8 * scale,
                ),
                child: Text(
                  summary.type.trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.yellow,
                    fontSize: 11 * scale,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 8 * scale),
        ],
        Expanded(
          flex: 3,
          child: Text(
            summary.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
            style: TextStyle(
              color: textColor,
              fontSize: 15 * scale,
              fontWeight: FontWeight.w900,
              height: 1.4,
            ),
          ),
        ),
        SizedBox(width: 9 * scale),
        Flexible(
          flex: 3,
          child: Text(
            DateFormatter.formatAfghanDayMonth(summary.date),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.left,
            style: TextStyle(
              color: secondaryColor,
              fontSize: 13 * scale,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}
