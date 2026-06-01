import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class VImage extends StatelessWidget {
  final String name;           // 图片名（不含路径和扩展名）
  final double? width;         // 可选宽度
  final double? height;        // 可选高度
  final BoxFit fit;            // 图片适应方式
  final Color? color;          // 可选颜色混合
  final void Function()? onTap;

  const VImage(
    this.name, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.color,
    this.onTap,
  }) ;

  @override
  Widget build(BuildContext context) {
    var imageName = name.contains(".") ? name : '$name.png';
    final assetPath = 'assets/images/$imageName';
    Widget widget;
    if (imageName.toLowerCase().endsWith('.svg')) {
      widget = SvgPicture.asset(
        assetPath,
        width: width,
        height: height,
        fit: fit,
        colorFilter: color == null
            ? null
            : ColorFilter.mode(color!, BlendMode.srcIn),
      );
    } else {
      widget = Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: fit,
        color: color,
      );
    }
    if (onTap != null) {
      widget = GestureDetector(onTap: onTap, child: widget);
    }
    return widget;
  }
}
