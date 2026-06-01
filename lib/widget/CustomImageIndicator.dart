import 'package:flutter/material.dart';

/// 自定义图片指示器
/// 支持传入 PageController、总页数、选中图片和未选中图片
class CustomImageIndicator extends StatefulWidget {
  final PageController pageController; // 页面控制器
  final int itemCount; // 总页数
  final String selectedImage; // 选中状态的图片路径
  final String unselectedImage; // 未选中状态的图片路径
  final double selectedWidth; // 图片宽度（可选）
  final double selectedHeight; // 图片高度（可选）
  final double unselectedWidth;
  final double unselectedHeight;
  final double spacing; // 图片间距（可选）

  const CustomImageIndicator({
    Key? key,
    required this.pageController,
    required this.itemCount,
    required this.selectedImage,
    required this.unselectedImage,
    this.selectedWidth = 24,
    this.selectedHeight = 24,
    this.unselectedWidth = 24.0,
    this.unselectedHeight = 24.0,
    this.spacing = 8.0,
  }) : super(key: key);

  @override
  _CustomImageIndicatorState createState() => _CustomImageIndicatorState();
}

class _CustomImageIndicatorState extends State<CustomImageIndicator> {
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.pageController.initialPage;
    _addListener();
  }

  void _addListener() {
    widget.pageController.addListener(() {
      // 监听页面变化，更新当前页码
      final int newPage = widget.pageController.page?.round() ?? 0;
      if (newPage != _currentPage) {
        setState(() {
          _currentPage = newPage;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.itemCount, (index) {
        return _buildIndicatorItem(index);
      }),
    );
  }

  Widget _buildIndicatorItem(int index) {
    final bool isSelected = index == _currentPage;

    return GestureDetector(
      onTap: () {
        // 点击指示器跳转到对应页面
        widget.pageController.animateToPage(
          index,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: widget.spacing / 2),
        child: Image.asset(
          isSelected ? widget.selectedImage : widget.unselectedImage,
          width: isSelected ? widget.selectedWidth : widget.unselectedWidth,
          height: isSelected ? widget.selectedHeight : widget.unselectedHeight,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  @override
  void dispose() {
    // 注意：不要在这里 dispose pageController，因为它可能在其他地方被使用
    super.dispose();
  }
}
