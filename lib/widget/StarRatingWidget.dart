import 'package:eclife/common/VImage.dart';
import 'package:flutter/material.dart';

class StarRatingWidget extends StatelessWidget {
  final double rating;
  final String activeStarUrl;
  final String inactiveStarUrl;
  final int starCount;
  final double size;

  const StarRatingWidget({
    Key? key,
    required this.rating,
    required this.activeStarUrl,
    required this.inactiveStarUrl,
    this.starCount = 5,
    this.size = 13,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(starCount, (index) {
        final starValue = index + 1;
        return starValue <= rating
            ? VImage(activeStarUrl, width: size, height: size)
            : VImage(inactiveStarUrl, width: size, height: size);
      }),
    );
  }
}
