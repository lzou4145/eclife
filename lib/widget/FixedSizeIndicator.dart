import 'package:flutter/material.dart';

class FixedSizeIndicator extends Decoration {
  final Color color;
  final double width;
  final double height;
  final double radius;
  final double yOffset;

  const FixedSizeIndicator({
    required this.color,
    this.width = 16,
    this.height = 4,
    this.radius = 2,
    this.yOffset = 0,
  });

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    return _FixedSizeIndicatorPainter(this, onChanged);
  }
}

class _FixedSizeIndicatorPainter extends BoxPainter {
  final FixedSizeIndicator decoration;

  _FixedSizeIndicatorPainter(this.decoration, VoidCallback? onChanged)
    : super(onChanged);

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size!;
    final paint = Paint()
      ..color = decoration.color
      ..style = PaintingStyle.fill;

    // 计算位置：水平居中，贴底部
    final left = offset.dx + (size.width - decoration.width) / 2;
    final top =
        offset.dy + size.height - decoration.height + decoration.yOffset;
    // final top = offset.dy + size.height - decoration.height;
    final rect = Rect.fromLTWH(left, top, decoration.width, decoration.height);

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(decoration.radius)),
      paint,
    );
  }
}
