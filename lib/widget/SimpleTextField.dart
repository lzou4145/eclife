import 'package:eclife/common/app_color.dart';
import 'package:flutter/material.dart';

class SimpleTextField extends StatelessWidget {
  final double borderWidth;
  final Color? borderColor;
  final double radius;
  final TextEditingController editingController;
  final String hint;
  final bool obscureText;
  final Color? backgroundColor;
  final double fontSize;
  final Color? fontColor;
  final FontWeight fontWeight;
  // final Function(String)? onSearch;
  final TextInputAction textInputAction;
  final Function(String)? onSubmitted;
  final Function(String)? onChanged;
  // final int maxLength;
  final int maxLines;
  final FocusNode? focusNode;
  /// 输入框左侧图标（与 [hint] 并排，常用于评论框）。
  final Widget? prefixIcon;
  /// [prefixIcon] 显示尺寸，默认 14。
  final double prefixIconSize;
  final bool inDense;
  final TextAlign textAlign;

  const SimpleTextField({
    super.key,
    required this.editingController,
    this.borderColor,
    this.borderWidth = 0,
    this.radius = 0,
    this.fontSize = 14,
    this.fontColor,
    this.fontWeight = FontWeight.normal,
    this.hint = "",
    this.obscureText = false,
    this.backgroundColor,
    // this.onSearch,
    this.onSubmitted,
    this.onChanged,
    this.textInputAction = TextInputAction.done,
    // this.maxLength = 1,
    this.maxLines = 1,
    this.focusNode,
    this.prefixIcon,
    this.prefixIconSize = 14,
    this.inDense = true,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedFontColor = fontColor ?? AppColor.textPrimary;
    final resolvedBorderColor = borderColor ?? AppColor.colorTransparent;
    final resolvedBackgroundColor =
        backgroundColor ?? AppColor.colorTransparent;

    final Widget? resolvedPrefixIcon = prefixIcon == null
        ? null
        : SizedBox(
            width: prefixIconSize,
            height: prefixIconSize,
            child: FittedBox(
              fit: BoxFit.contain,
              child: prefixIcon,
            ),
          );
    const prefixIconLeft = 12.0;
    const prefixIconGapToText = 4.0;
    final double prefixSlotWidth =
        prefixIconLeft + prefixIconSize + prefixIconGapToText;

    return TextField(
      controller: editingController,
      focusNode: focusNode,
      onTapOutside: (_) {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      obscureText: obscureText,
      keyboardType: obscureText
          ? TextInputType.visiblePassword
          : TextInputType.text,
      autocorrect: !obscureText,
      enableSuggestions: !obscureText,
      autofillHints: obscureText ? const [AutofillHints.password] : null,
      onSubmitted: (value) => onSubmitted?.call(value),
      onChanged: (value) => onChanged?.call(value),
      textInputAction: textInputAction,
      textAlign: textAlign,
      style: TextStyle(
        fontSize: fontSize,
        color: resolvedFontColor,
        fontWeight: fontWeight,
      ),
      // maxLength: maxLength,
      maxLines: maxLines,
      decoration: InputDecoration(
        filled: resolvedBackgroundColor != Colors.transparent,
        fillColor: resolvedBackgroundColor,
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: fontSize,
          color: AppColor.textMuted,
          fontWeight: fontWeight,
        ),
        prefixIcon: resolvedPrefixIcon == null
            ? null
            : Align(
                alignment: Alignment.centerLeft,
                widthFactor: 1,
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.only(left: prefixIconLeft),
                  child: resolvedPrefixIcon,
                ),
              ),
        prefixIconConstraints: resolvedPrefixIcon == null
            ? null
            : BoxConstraints(
                minWidth: prefixSlotWidth,
                maxWidth: prefixSlotWidth,
                minHeight: prefixIconSize,
                maxHeight: prefixIconSize,
              ),
        contentPadding: resolvedPrefixIcon == null
            ? null
            : const EdgeInsets.only(left: 0, right: 8, top: 10, bottom: 10),
        isDense: inDense,
        visualDensity: VisualDensity.compact,
        //   label: Row(
        //   mainAxisSize: MainAxisSize.min,
        //   children: [
        //     Text('用户名', style: TextStyle(color: Colors.grey)),
        //     Text(' *', style: TextStyle(color: Colors.red)),
        //   ],
        // ),
        enabledBorder: OutlineInputBorder(
          // 普通状态
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(
            color: resolvedBorderColor, // 这里会生效
            width: borderWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          // 聚焦状态（可选）
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(
            color: resolvedBorderColor,
            width: 1.5 * borderWidth, // 聚焦时可以稍微加粗
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(
            color: resolvedBorderColor,
            width: borderWidth,
          ),
        ),
      ),
    );
  }
}
