import 'package:eclife/common/VImage.dart';
import 'package:flutter/material.dart';

/// 自定义复选框
/// 支持宽高、未选中/选中图片，点击切换，通过 value + onChanged 由外部获取或控制选中状态
class CustomCheckbox extends StatelessWidget {
  /// 是否选中
  final bool value;

  /// 点击切换时回调，外部可在此保存状态以“获取”是否选中
  final ValueChanged<bool?>? onChanged;

  /// 宽度
  final double width;

  /// 高度
  final double height;

  /// 未选中时显示的图片（Asset 路径或网络 URL）
  final String uncheckedImage;

  /// 选中时显示的图片（Asset 路径或网络 URL）
  final String checkedImage;

  const CustomCheckbox({
    Key? key,
    required this.value,
    required this.uncheckedImage,
    required this.checkedImage,
    this.onChanged,
    this.width = 24.0,
    this.height = 24.0,
  }) : super(key: key);

  bool get _isNetworkImage =>
      uncheckedImage.startsWith('http://') ||
      uncheckedImage.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged?.call(!value),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: width,
        height: height,
        child: _isNetworkImage
            ? Image.network(
                value ? checkedImage : uncheckedImage,
                width: width,
                height: height,
                fit: BoxFit.contain,
              )
            : VImage(
                value ? checkedImage : uncheckedImage,
                width: width,
                height: height,
                fit: BoxFit.contain,
              ),
      ),
    );
  }
}
