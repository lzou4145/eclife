import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/app_image_url.dart';
import 'package:flutter/material.dart';

/// 统一网络图片组件
/// 支持 png、jpg、webp 等所有常见图片格式
/// 内置缓存、占位图、错误处理
class AppNetworkImage extends StatelessWidget {
  /// 图片地址
  final String? imageUrl;

  /// 图片宽度
  final double? width;

  /// 图片高度
  final double? height;

  /// 图片填充方式，默认 BoxFit.cover
  final BoxFit fit;

  /// 圆角半径，0 表示无圆角
  final double borderRadius;

  /// 是否为圆形（头像等场景）
  final bool isCircle;

  /// 占位图组件（可选，默认灰色背景）
  final Widget? placeholder;

  /// 错误时显示的组件（可选，默认灰色背景+图标）
  final Widget? errorWidget;

  /// 占位图/错误图的背景色
  final Color? placeholderColor;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = 0,
    this.isCircle = false,
    this.placeholder,
    this.errorWidget,
    this.placeholderColor,
  });

  /// 圆形头像快捷构造
  const AppNetworkImage.circle({
    super.key,
    required this.imageUrl,
    required double size,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
    this.placeholderColor,
  })  : width = size,
        height = size,
        borderRadius = 0,
        isCircle = true;

  @override
  Widget build(BuildContext context) {
    final String url = AppImageUrl.resolve(imageUrl);

    // 空地址直接显示占位图
    if (url.isEmpty) {
      return _buildClip(_buildErrorFallback());
    }

    Widget image = CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      // 支持所有格式（png/jpg/webp/gif等），CachedNetworkImage 内部通过
      // http content-type 自动识别格式并解码
      fadeInDuration: const Duration(milliseconds: 200),
      fadeOutDuration: const Duration(milliseconds: 200),
      placeholder: (context, url) =>
          placeholder ?? _buildPlaceholderFallback(),
      errorWidget: (context, url, error) =>
          errorWidget ?? _buildErrorFallback(),
    );

    return _buildClip(image);
  }

  /// 根据配置包裹裁剪
  Widget _buildClip(Widget child) {
    if (isCircle) {
      return ClipOval(child: child);
    }
    if (borderRadius > 0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: child,
      );
    }
    return child;
  }

  /// 默认占位图
  Widget _buildPlaceholderFallback() {
    return Container(
      width: width,
      height: height,
      color: placeholderColor ?? AppColor.placeholder,
    );
  }

  /// 默认错误图
  Widget _buildErrorFallback() {
    return Container(
      width: width,
      height: height,
      color: placeholderColor ?? AppColor.placeholder,
      alignment: Alignment.center,
      child: Icon(
        Icons.broken_image_outlined,
        size: _errorIconSize,
        color: Colors.grey[400],
      ),
    );
  }

  double get _errorIconSize {
    if (width != null && height != null) {
      final minSide = width! < height! ? width! : height!;
      return (minSide * 0.3).clamp(16.0, 32.0);
    }
    return 24;
  }
}
