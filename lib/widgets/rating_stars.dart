import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  final double rating;
  const RatingStars({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    final r = rating.clamp(0, 5);
    return Row(children: List.generate(5, (i) => Icon(
      i < r ? Icons.star : Icons.star_border, size: 16,
    )));
  }
}
