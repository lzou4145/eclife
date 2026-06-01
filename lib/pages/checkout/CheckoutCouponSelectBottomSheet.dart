// ignore_for_file: file_names

import 'package:eclife/common/app_color.dart';
import 'package:eclife/controller/checkout_controller.dart';
import 'package:eclife/pages/cart/model/CouponModel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class CheckoutCouponSelectBottomSheet extends StatelessWidget {
  final CheckoutController controller = Get.find<CheckoutController>();

  CheckoutCouponSelectBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        height: 562 + bottomInset,
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 13),
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 10),
              child: Row(
                children: [
                  Text(
                    'Select Coupons',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: Get.back,
                    child: Icon(
                      Icons.close,
                      size: 28,
                      color: AppColor.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 13),
            Divider(height: 1, color: AppColor.divider),
            Expanded(
              child: Container(
                color: AppColor.surfaceSoft,
                child: Obx(() {
                  if (controller.couponLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  }
                  if (controller.couponList.isEmpty) {
                    return Center(
                      child: Text(
                        'No coupons available.',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    itemBuilder: (context, index) {
                      final coupon = controller.couponList[index];
                      final selected =
                          controller.selectedCoupon.value.couponId ==
                          coupon.couponId;
                      return _CheckoutCouponCard(
                        coupon: coupon,
                        selected: selected,
                        onTap: () => controller.applyCoupon(coupon),
                      );
                    },
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemCount: controller.couponList.length,
                  );
                }),
              ),
            ),
            SizedBox(height: bottomInset),
          ],
        ),
      ),
    );
  }
}

class _CheckoutCouponCard extends StatelessWidget {
  static const String _availableCouponAsset =
      'assets/images/coupon_available_bg.svg';
  static const String _unavailableCouponAsset =
      'assets/images/coupon_unavailable_bg_1.svg';

  final CartCouponValidationResult coupon;
  final bool selected;
  final VoidCallback onTap;

  const _CheckoutCouponCard({
    required this.coupon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width - 24;
    final scale = width / 351;
    double s(double value) => value * scale;
    final isUsable = coupon.isUsable == true;
    final isPercent = _isPercentCoupon(coupon);
    final amount = _couponAmount(coupon, isPercent);
    final lines = _conditionLines(coupon).take(2).toList();
    final amountColor = isUsable
        ? AppColor.textPrimary
        : AppColor.textSecondary;
    final textColor = isUsable ? AppColor.textPrimary : AppColor.textSecondary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isUsable ? onTap : null,
      child: SizedBox(
        width: double.infinity,
        height: s(114),
        child: Stack(
          children: [
            Positioned.fill(
              child: SvgPicture.asset(
                isUsable ? _availableCouponAsset : _unavailableCouponAsset,
                fit: BoxFit.fill,
              ),
            ),
            for (int i = 0; i < lines.length; i++)
              Positioned(
                left: s(22),
                top: i == 0 ? s(16) : s(38),
                right: s(110),
                child: _CouponBulletLine(
                  scale: scale,
                  text: lines[i],
                  color: textColor,
                ),
              ),
            Positioned(
              left: s(22),
              top: lines.length > 1 ? s(60) : s(38),
              right: s(110),
              child: Text(
                'Valid until: ${coupon.validTo ?? ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: s(12),
                  height: 14 / 12,
                  color: textColor,
                ),
              ),
            ),
            if (isPercent)
              Positioned(
                right: s(18),
                top: s(24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      amount,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: s(48),
                        height: 0.8,
                        fontWeight: FontWeight.w400,
                        fontFamily: 'TheNightWatch',
                        color: amountColor,
                        letterSpacing: -0.6 * scale,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: s(2), left: s(2)),
                      child: Text(
                        'off',
                        style: TextStyle(
                          fontSize: s(16),
                          height: 1,
                          color: amountColor,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Positioned(
                right: s(18),
                top: s(27),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: s(23), right: s(3)),
                      child: Text(
                        '\$',
                        style: TextStyle(
                          fontSize: s(16),
                          height: 1,
                          color: amountColor,
                        ),
                      ),
                    ),
                    Text(
                      amount,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: s(48),
                        height: 0.8,
                        fontWeight: FontWeight.w400,
                        fontFamily: 'TheNightWatch',
                        color: amountColor,
                        letterSpacing: -0.6 * scale,
                      ),
                    ),
                  ],
                ),
              ),
            Positioned(
              left: s(22),
              right: selected || !isUsable ? s(112) : s(18),
              bottom: s(7),
              child: Text(
                'Code: ${coupon.couponCode ?? ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: s(11),
                  height: 13 / 11,
                  color: textColor,
                ),
              ),
            ),
            if (selected)
              Positioned(
                right: s(20),
                bottom: s(7),
                child: Text(
                  'Selected',
                  style: TextStyle(
                    fontSize: s(13),
                    height: 1,
                    fontWeight: FontWeight.w500,
                    color: AppColor.primary,
                  ),
                ),
              )
            else if (!isUsable)
              Positioned(
                right: s(20),
                bottom: s(7),
                child: Text(
                  'Unavailable',
                  style: TextStyle(
                    fontSize: s(13),
                    height: 1,
                    color: AppColor.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  bool _isPercentCoupon(CartCouponValidationResult coupon) {
    final description = coupon.discountDescription ?? '';
    return coupon.discountType?.toUpperCase() == 'PERCENT' ||
        description.contains('%');
  }

  String _couponAmount(CartCouponValidationResult coupon, bool isPercent) {
    final description = coupon.discountDescription ?? '';
    final match = RegExp(
      r'([0-9]+(?:,[0-9]{3})*(?:\.[0-9]+)?)',
    ).firstMatch(description);
    final rawValue =
        (match?.group(1) ??
                (coupon.discountAmount == null
                    ? ''
                    : coupon.discountAmount.toString()))
            .replaceAll(',', '')
            .trim();
    final value = _trimTrailingZeros(rawValue);
    if (value.isEmpty) return isPercent ? '0%' : '0';
    return isPercent && !value.endsWith('%') ? '$value%' : value;
  }

  List<String> _conditionLines(CartCouponValidationResult coupon) {
    final lines = <String>[
      if ((coupon.minimumSpendHint ?? '').trim().isNotEmpty)
        coupon.minimumSpendHint!.trim(),
      if ((coupon.maxDiscountHint ?? '').trim().isNotEmpty)
        coupon.maxDiscountHint!.trim(),
    ];
    if (lines.isEmpty && (coupon.templateName ?? '').trim().isNotEmpty) {
      lines.add(coupon.templateName!.trim());
    }
    return lines;
  }

  String _trimTrailingZeros(String value) {
    if (!value.contains('.')) return value;
    return value
        .replaceFirst(RegExp(r'(\.\d*?[1-9])0+$'), r'$1')
        .replaceFirst(RegExp(r'\.0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
}

class _CouponBulletLine extends StatelessWidget {
  final double scale;
  final String text;
  final Color color;

  const _CouponBulletLine({
    required this.scale,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: s(5), right: s(6)),
          child: Container(
            width: s(5),
            height: s(5),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: s(12),
              height: 14 / 12,
              fontWeight: FontWeight.w400,
              color: color,
              letterSpacing: -0.1 * scale,
            ),
          ),
        ),
      ],
    );
  }
}
