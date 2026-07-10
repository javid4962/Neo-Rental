import 'package:flutter/material.dart';

class RatingWidget extends StatelessWidget {
  final double rating;
  final int? reviewsCount;
  final double iconSize;
  final double fontSize;

  const RatingWidget({
    super.key,
    required this.rating,
    this.reviewsCount,
    this.iconSize = 16.0,
    this.fontSize = 13.0,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Icons.star_rounded,
          color: Colors.amber[600],
          size: iconSize,
        ),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: fontSize,
          ),
        ),
        if (reviewsCount != null) ...[
          const SizedBox(width: 4),
          Text(
            '($reviewsCount reviews)',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: fontSize - 1,
            ),
          ),
        ],
      ],
    );
  }
}
