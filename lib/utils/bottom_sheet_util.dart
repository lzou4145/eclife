import 'package:flutter/material.dart';
import 'package:get/get.dart' as getx;

/// iPhone 等设备底部 Home Indicator 安全区适配工具。
///
/// 原则：安全区内的像素应延续弹窗/底栏的背景色，而不是透明留白或露出遮罩。
class AppBottomSheet {
  AppBottomSheet._();

  /// 在弹窗路由中优先使用 [viewPadding.bottom]，比 [padding.bottom] 更可靠。
  static double bottomInset(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final viewInset = mediaQuery.viewPadding.bottom;
    if (viewInset > 0) return viewInset;
    return mediaQuery.padding.bottom;
  }

  static Color? _resolveBottomFillColor({
    Color? bottomSafeAreaColor,
    Color? backgroundColor,
  }) {
    if (bottomSafeAreaColor != null) return bottomSafeAreaColor;
    if (backgroundColor != null && backgroundColor != Colors.transparent) {
      return backgroundColor;
    }
    return null;
  }

  /// 固定高度底部弹窗：总高度含安全区，[decoration] 铺满含指示条区域，内容区底部留白。
  static Widget fixedHeight({
    required BuildContext context,
    required double height,
    required Widget child,
    Decoration? decoration,
  }) {
    final inset = bottomInset(context);
    return Container(
      height: height + inset,
      decoration: decoration,
      child: Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: child,
      ),
    );
  }

  /// Scaffold [bottomNavigationBar] 根节点：用 [backgroundColor] 铺满含 Home Indicator 的底部区域。
  static Widget scaffoldBottomBar({
    required BuildContext context,
    required Color backgroundColor,
    required Widget child,
  }) {
    final inset = bottomInset(context);
    return ColoredBox(
      color: backgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          SizedBox(height: inset),
        ],
      ),
    );
  }

  /// 在 [child] 下方用 [backgroundColor] 填充 Home Indicator 区域（与弹窗/底栏同色）。
  static Widget extendBackground({
    required BuildContext context,
    required Widget child,
    required Color backgroundColor,
  }) {
    final inset = bottomInset(context);
    if (inset <= 0) return child;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        ColoredBox(color: backgroundColor, child: SizedBox(height: inset)),
      ],
    );
  }

  /// 圆角浮层弹窗：背景与安全区均在同一 [decoration] 内延伸。
  static Widget floatingCard({
    required BuildContext context,
    required Widget child,
    required Color backgroundColor,
    EdgeInsetsGeometry margin = const EdgeInsets.fromLTRB(12, 0, 12, 12),
    BorderRadiusGeometry borderRadius = const BorderRadius.all(
      Radius.circular(24),
    ),
  }) {
    final inset = bottomInset(context);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
      ),
      padding: EdgeInsets.only(bottom: inset),
      child: child,
    );
  }

  static Widget _wrapWithBottomFill({
    required BuildContext context,
    required Widget child,
    required Color fillColor,
  }) {
    return extendBackground(
      context: context,
      backgroundColor: fillColor,
      child: child,
    );
  }

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    Color? backgroundColor,
    Color? barrierColor,
    Color? bottomSafeAreaColor,
    bool isScrollControlled = true,
    bool isDismissible = true,
    bool enableDrag = true,
    ShapeBorder? shape,
    bool useRootNavigator = false,
    RouteSettings? routeSettings,
    bool padBottomSafeArea = true,
    bool showDragHandle = false,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: backgroundColor,
      barrierColor: barrierColor,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      useSafeArea: false,
      showDragHandle: showDragHandle,
      shape: shape,
      useRootNavigator: useRootNavigator,
      routeSettings: routeSettings,
      builder: (sheetContext) {
        final sheet = builder(sheetContext);
        if (!padBottomSafeArea) return sheet;
        final fillColor = _resolveBottomFillColor(
          bottomSafeAreaColor: bottomSafeAreaColor,
          backgroundColor: backgroundColor,
        );
        if (fillColor == null) return sheet;
        return _wrapWithBottomFill(
          context: sheetContext,
          fillColor: fillColor,
          child: sheet,
        );
      },
    );
  }

  static Future<T?> showGet<T>(
    Widget sheet, {
    Color? backgroundColor,
    Color? bottomSafeAreaColor,
    bool isScrollControlled = true,
    bool enableDrag = true,
    bool? isDismissible,
    bool ignoreSafeArea = false,
  }) {
    if (ignoreSafeArea) {
      return getx.Get.bottomSheet<T>(
        sheet,
        backgroundColor: backgroundColor ?? Colors.transparent,
        isScrollControlled: isScrollControlled,
        enableDrag: enableDrag,
        isDismissible: isDismissible ?? true,
      );
    }
    return getx.Get.bottomSheet<T>(
      Builder(
        builder: (context) {
          final fillColor = _resolveBottomFillColor(
            bottomSafeAreaColor: bottomSafeAreaColor,
            backgroundColor: backgroundColor,
          );
          if (fillColor == null) return sheet;
          return _wrapWithBottomFill(
            context: context,
            fillColor: fillColor,
            child: sheet,
          );
        },
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: isScrollControlled,
      enableDrag: enableDrag,
      isDismissible: isDismissible ?? true,
    );
  }
}
