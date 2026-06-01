import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/app_image_url.dart';
import 'package:flutter/material.dart';

class SimpleCachedNetworkImage extends StatelessWidget {
  final double width;
  final double height;
  final String? imageUrl;
  final double radius;

  const SimpleCachedNetworkImage({
    super.key,
    required this.width,
    required this.height,
    required this.imageUrl,
    this.radius = 0,
  });

  @override
  Widget build(BuildContext context) {
    Widget widget = CachedNetworkImage(
      // color: Colors.red,
      imageUrl: imageUrl ?? '',
      height: height,
      width: width,
      fit: BoxFit.cover,
      placeholder: (context, url) =>
          Container(height: height, width: width, color: AppColor.placeholder),
      errorWidget: (context, url, error) =>
          Container(height: height, width: width, color: AppColor.placeholder),
    );
    if (radius > 0) {
      widget = ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: widget,
      );
    }
    return widget;
  }
}
