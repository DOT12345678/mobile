import 'package:flutter/material.dart';

class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.rating, this.size = 20});
  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 5; i++)
        Icon(
          i < rating.round() ? Icons.star : Icons.star_border,
          size: size,
          color: Colors.amber,
        ),
    ],
  );
}
