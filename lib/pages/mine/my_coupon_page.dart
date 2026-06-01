import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/common/device_info_utils.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';

enum CouponTab { available, unavailable }

class MyCouponPage extends StatefulWidget {
  const MyCouponPage({super.key});

  @override
  State<MyCouponPage> createState() => _MyCouponPageState();
}

class _MyCouponPageState extends State<MyCouponPage> {
  static Color get _pageBackground => AppColor.surfaceSoft;
  static Color get _surface => AppColor.surface;
  static const Color _accent = Color(0xFFE45B3A);
  static Color get _primaryText => AppColor.textPrimary;
  static const String _availableCouponAsset =
      'assets/images/coupon_available_bg.svg';
  static const String _unavailableExpiredAsset =
      'assets/images/coupon_unavailable_bg_1.svg';
  static const String _unavailableUsedAsset =
      'assets/images/coupon_unavailable_bg_2.svg';
  static const double _availableUnderlineLeft = 17;
  static const double _unavailableUnderlineLeft = 97;
  static const double _underlineWidth = 38;
  static const double _underlineTop = 117;

  final TextEditingController _redeemController = TextEditingController();
  CouponTab _activeTab = CouponTab.available;
  bool _showRedeemModal = false;
  bool _loading = true;
  bool _redeeming = false;
  String? _error;
  List<_CouponData> _availableCoupons = const [];
  List<_CouponData> _unavailableCoupons = const [];

  @override
  void initState() {
    super.initState();
    _loadCoupons();
  }

  @override
  void dispose() {
    _redeemController.dispose();
    super.dispose();
  }

  Future<void> _loadCoupons() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final available = await MineApiService.instance.fetchCoupons(
        status: 'AVAILABLE',
        showLoading: false,
      );
      final unavailable = await MineApiService.instance.fetchCoupons(
        status: 'UNAVAILABLE',
        showLoading: false,
      );
      if (!mounted) return;
      setState(() {
        _availableCoupons = available.records
            .map((item) => _mapCoupon(item, isAvailableList: true))
            .toList();
        _unavailableCoupons = unavailable.records
            .map((item) => _mapCoupon(item, isAvailableList: false))
            .toList();
        _loading = false;
      });
    } catch (error) {
      logMineError(error);
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  _CouponData _mapCoupon(CouponItem item, {required bool isAvailableList}) {
    final description = item.discountDescription.trim();
    final hasPercent =
        item.type.toUpperCase() == 'PERCENT' || description.contains('%');
    final normalizedStatus = item.status.trim().toUpperCase();
    final isUsed = normalizedStatus == 'USED';
    final conditionLines = <String>[
      if (item.minimumSpendHint.trim().isNotEmpty) item.minimumSpendHint.trim(),
      if (item.maxDiscountHint.trim().isNotEmpty) item.maxDiscountHint.trim(),
    ];

    if (conditionLines.isEmpty && item.templateName.trim().isNotEmpty) {
      conditionLines.add(item.templateName.trim());
    }

    return _CouponData(
      backgroundAsset: isAvailableList
          ? _availableCouponAsset
          : (isUsed ? _unavailableUsedAsset : _unavailableExpiredAsset),
      largeValue: _extractCouponAmount(description, hasPercent),
      prefix: hasPercent ? null : '\$',
      suffix: hasPercent ? 'off' : null,
      conditionLines: conditionLines,
      validUntil: item.validTo,
      code: item.code,
      footerStatus: isAvailableList ? null : (isUsed ? 'USED' : 'EXPIRED'),
      faded: !isAvailableList,
      hasEmbeddedDivider: !isAvailableList && isUsed,
    );
  }

  String _extractCouponAmount(String description, bool hasPercent) {
    final RegExpMatch? match = RegExp(
      r'([0-9]+(?:,[0-9]{3})*(?:\.[0-9]+)?)',
    ).firstMatch(description);
    final rawValue = (match?.group(1) ?? description)
        .replaceAll(',', '')
        .trim();
    if (rawValue.isEmpty) return description;

    final normalizedValue = _trimTrailingZeros(rawValue);
    return hasPercent ? '$normalizedValue%' : normalizedValue;
  }

  String _trimTrailingZeros(String value) {
    if (!value.contains('.')) return value;
    return value
        .replaceFirst(RegExp(r'(\.\d*?[1-9])0+$'), r'$1')
        .replaceFirst(RegExp(r'\.0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  Future<void> _redeemCoupon() async {
    if (_redeemController.text.trim().isEmpty || _redeeming) return;
    setState(() {
      _redeeming = true;
    });
    try {
      final deviceId = await DeviceInfoUtils.getDeviceId();
      await MineApiService.instance.redeemCoupon(
        code: _redeemController.text.trim(),
        deviceId: deviceId,
        showLoading: false,
      );
      if (!mounted) return;
      setState(() {
        _showRedeemModal = false;
        _redeemController.clear();
      });
      _loadCoupons();
    } catch (error) {
      logMineError(error);
      if (mounted) {
        Get.snackbar('Error', error.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          _redeeming = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double height = constraints.maxHeight;
            final double scale = width / 375;
            double s(double value) => value * scale;

            final List<_CouponData> coupons = _activeTab == CouponTab.available
                ? _availableCoupons
                : _unavailableCoupons;

            return Stack(
              children: [
                Positioned.fill(child: Container(color: _surface)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: width,
                      height: s(120),
                      color: _surface,
                      child: Stack(
                        children: [
                          Positioned(
                            left: s(12),
                            top: s(50),
                            width: s(24),
                            height: s(24),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: Get.back,
                              child: const AppBackIcon(),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            top: s(54),
                            child: Center(
                              child: Text(
                                'My Coupon',
                                style: MinePageStyles.pageTitle(scale),
                              ),
                            ),
                          ),
                          Positioned(
                            right: s(12),
                            top: s(59),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                setState(() {
                                  _showRedeemModal = true;
                                });
                              },
                              child: Text(
                                'Redeem',
                                style: TextStyle(
                                  fontSize: s(12),
                                  height: 14 / 12,
                                  fontWeight: FontWeight.w400,
                                  color: _primaryText,
                                  letterSpacing: -0.33 * scale,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: s(12),
                            top: s(93),
                            child: _TabLabel(
                              scale: scale,
                              title: 'Available',
                              selected: _activeTab == CouponTab.available,
                              onTap: () {
                                setState(() {
                                  _activeTab = CouponTab.available;
                                });
                              },
                            ),
                          ),
                          Positioned(
                            left: s(85),
                            top: s(93),
                            child: _TabLabel(
                              scale: scale,
                              title: 'Unavailable',
                              selected: _activeTab == CouponTab.unavailable,
                              onTap: () {
                                setState(() {
                                  _activeTab = CouponTab.unavailable;
                                });
                              },
                            ),
                          ),
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOut,
                            left: _activeTab == CouponTab.available
                                ? s(_availableUnderlineLeft)
                                : s(_unavailableUnderlineLeft),
                            top: s(_underlineTop),
                            child: Container(
                              width: s(_underlineWidth),
                              height: s(3),
                              decoration: BoxDecoration(
                                color: _accent,
                                borderRadius: BorderRadius.circular(s(35)),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              height: 1,
                              color: AppColor.divider,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: height - s(120),
                          ),
                          child: Container(
                            width: double.infinity,
                            color: _pageBackground,
                            padding: EdgeInsets.fromLTRB(
                              s(12),
                              s(12),
                              s(12),
                              MediaQuery.paddingOf(context).bottom + s(18),
                            ),
                            child: Column(
                              children: [
                                if (_loading)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 60),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                else if (_error != null)
                                  Padding(
                                    padding: EdgeInsets.only(bottom: s(12)),
                                    child: Text(
                                      _error!,
                                      style: TextStyle(
                                        fontSize: s(12),
                                        color: Colors.redAccent,
                                      ),
                                    ),
                                  )
                                else if (coupons.isEmpty)
                                  Padding(
                                    padding: EdgeInsets.only(top: s(72)),
                                    child: Center(
                                      child: Text(
                                        _activeTab == CouponTab.available
                                            ? 'No available coupons at the moment.'
                                            : 'No unavailable coupons yet.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: s(14),
                                          color: AppColor.textSecondary,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  for (int i = 0; i < coupons.length; i++) ...[
                                    _CouponCard(
                                      scale: scale,
                                      coupon: coupons[i],
                                    ),
                                    if (i != coupons.length - 1)
                                      SizedBox(height: s(8)),
                                  ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_showRedeemModal)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        setState(() {
                          _showRedeemModal = false;
                        });
                      },
                      child: Container(
                        color: const Color.fromRGBO(0, 0, 0, 0.4),
                      ),
                    ),
                  ),
                if (_showRedeemModal)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _RedeemCouponModal(
                      scale: scale,
                      controller: _redeemController,
                      submitting: _redeeming,
                      onRedeem: _redeemCoupon,
                      onClose: () {
                        setState(() {
                          _showRedeemModal = false;
                        });
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TabLabel extends StatelessWidget {
  final double scale;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _TabLabel({
    required this.scale,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12 * scale,
          height: 14 / 12,
          fontWeight: FontWeight.w400,
          color: AppColor.textPrimary,
          letterSpacing: -0.33 * scale,
        ),
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  final double scale;
  final _CouponData coupon;

  const _CouponCard({required this.scale, required this.coupon});

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    final List<String> displayLines = coupon.conditionLines.take(2).toList();
    final bool hasSecondLine = displayLines.length > 1;
    final Color amountColor = coupon.faded
        ? const Color(0xFF555555)
        : Colors.black;
    final Color codeColor = coupon.faded
        ? const Color(0xFF555555)
        : Colors.black;
    final TextStyle metaTextStyle = TextStyle(
      fontSize: s(12),
      height: 14 / 12,
      fontWeight: FontWeight.w400,
      color: Colors.black,
      letterSpacing: -0.1 * scale,
    );
    final TextStyle codeTextStyle = TextStyle(
      fontSize: s(11),
      height: 13 / 11,
      fontWeight: FontWeight.w400,
      color: codeColor,
      letterSpacing: -0.1 * scale,
    );

    return SizedBox(
      width: double.infinity,
      height: s(114),
      child: Stack(
        children: [
          Positioned.fill(
            child: SvgPicture.asset(coupon.backgroundAsset, fit: BoxFit.fill),
          ),
          for (int i = 0; i < displayLines.length; i++)
            Positioned(
              left: s(22),
              top: i == 0 ? s(16) : s(38),
              right: s(107),
              child: _CouponBulletLine(scale: scale, text: displayLines[i]),
            ),
          Positioned(
            left: s(22),
            top: hasSecondLine ? s(60) : s(38),
            right: s(107),
            child: Row(
              children: [
                Text('Valid until:', style: metaTextStyle),
                SizedBox(width: s(8)),
                Expanded(
                  child: Text(
                    coupon.validUntil,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: metaTextStyle,
                  ),
                ),
              ],
            ),
          ),
          if (coupon.prefix != null)
            Positioned(
              right: s(18),
              top: s(27),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: s(23), right: s(3)),
                    child: Text(
                      coupon.prefix!,
                      style: TextStyle(
                        fontSize: s(16),
                        height: 1,
                        fontWeight: FontWeight.w400,
                        color: amountColor,
                      ),
                    ),
                  ),
                  Text(
                    coupon.largeValue,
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
            )
          else
            Positioned(
              right: s(18),
              top: s(24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coupon.largeValue,
                    style: TextStyle(
                      fontSize: s(48),
                      height: 0.8,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'TheNightWatch',
                      color: amountColor,
                      letterSpacing: -0.6 * scale,
                    ),
                  ),
                  if (coupon.suffix != null)
                    Padding(
                      padding: EdgeInsets.only(top: s(2), left: s(2)),
                      child: Text(
                        coupon.suffix!,
                        style: TextStyle(
                          fontSize: s(16),
                          height: 1,
                          fontWeight: FontWeight.w400,
                          color: amountColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (!coupon.hasEmbeddedDivider)
            Positioned(
              left: s(15),
              right: s(15),
              top: s(88.5),
              child: SizedBox(
                height: s(1),
                child: CustomPaint(
                  painter: _DashedLinePainter(
                    color: AppColor.textPrimary,
                    dashWidth: s(6),
                    gapWidth: s(6),
                  ),
                  size: Size(double.infinity, s(1)),
                ),
              ),
            ),
          Positioned(
            left: s(22),
            top: s(95),
            right: coupon.footerStatus == null ? s(18) : s(96),
            child: Row(
              children: [
                Text('Code:', style: codeTextStyle),
                SizedBox(width: s(7)),
                Expanded(
                  child: Text(
                    coupon.code,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: codeTextStyle,
                  ),
                ),
              ],
            ),
          ),
          if (coupon.footerStatus != null)
            Positioned(
              right: s(20),
              top: s(94),
              child: Text(
                coupon.footerStatus!,
                style: TextStyle(
                  fontSize: s(14),
                  height: 1,
                  fontWeight: FontWeight.w400,
                  fontFamily: 'TheNightWatch',
                  color: const Color(0xFF555555),
                  letterSpacing: -0.12 * scale,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CouponBulletLine extends StatelessWidget {
  final double scale;
  final String text;

  const _CouponBulletLine({required this.scale, required this.text});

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
            decoration: BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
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
              color: Colors.black,
              letterSpacing: -0.1 * scale,
            ),
          ),
        ),
      ],
    );
  }
}

class _RedeemCouponModal extends StatelessWidget {
  final double scale;
  final TextEditingController controller;
  final bool submitting;
  final VoidCallback onRedeem;
  final VoidCallback onClose;

  const _RedeemCouponModal({
    required this.scale,
    required this.controller,
    required this.submitting,
    required this.onRedeem,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        height: s(265) + bottomInset,
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(s(16)),
            topRight: Radius.circular(s(16)),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            s(40),
            s(20),
            s(40),
            bottomInset + s(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: Text(
                      'Redeem Coupon',
                      style: TextStyle(
                        fontSize: s(16),
                        height: 19 / 16,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textPrimary,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onClose,
                      child: SizedBox(
                        width: s(20),
                        height: s(20),
                        child: SvgPicture.asset(
                          'assets/images/coupon_modal_close.svg',
                          fit: BoxFit.contain,
                          colorFilter: ColorFilter.mode(
                            AppColor.textPrimary,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: s(20)),
              Text(
                'Code',
                style: TextStyle(
                  fontSize: s(14),
                  height: 17 / 14,
                  fontWeight: FontWeight.w400,
                  color: AppColor.textPrimary,
                ),
              ),
              SizedBox(height: s(8)),
              Container(
                height: s(42),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(s(6)),
                  border: Border.all(color: AppColor.border),
                ),
                alignment: Alignment.centerLeft,
                child: TextField(
                  controller: controller,
                  cursorColor: AppColor.textPrimary,
                  style: TextStyle(
                    fontSize: s(14),
                    height: 17 / 14,
                    fontWeight: FontWeight.w400,
                    color: AppColor.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: s(12)),
                  ),
                ),
              ),
              SizedBox(height: s(6)),
              Text(
                'Enter the coupon code to redeem it and apply it to your account.',
                style: TextStyle(
                  fontSize: s(12),
                  height: 15 / 12,
                  fontWeight: FontWeight.w400,
                  color: AppColor.textMuted,
                ),
              ),
              SizedBox(height: s(28)),
              Align(
                alignment: Alignment.center,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onRedeem,
                  child: Container(
                    width: s(179),
                    height: s(32),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE45B3A),
                      borderRadius: BorderRadius.circular(s(17)),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      submitting ? 'Redeeming...' : 'Redeem Now',
                      style: TextStyle(
                        fontSize: s(14),
                        height: 17 / 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CouponData {
  final String backgroundAsset;
  final String largeValue;
  final String? prefix;
  final String? suffix;
  final List<String> conditionLines;
  final String validUntil;
  final String code;
  final String? footerStatus;
  final bool faded;
  final bool hasEmbeddedDivider;

  const _CouponData({
    required this.backgroundAsset,
    required this.largeValue,
    this.prefix,
    this.suffix,
    required this.conditionLines,
    required this.validUntil,
    required this.code,
    this.footerStatus,
    this.faded = false,
    this.hasEmbeddedDivider = false,
  });
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  final double dashWidth;
  final double gapWidth;

  const _DashedLinePainter({
    required this.color,
    required this.dashWidth,
    required this.gapWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    double startX = 0;
    while (startX < size.width) {
      final double endX = (startX + dashWidth).clamp(0, size.width);
      canvas.drawLine(Offset(startX, 0), Offset(endX, 0), paint);
      startX += dashWidth + gapWidth;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) {
    return color != oldDelegate.color ||
        dashWidth != oldDelegate.dashWidth ||
        gapWidth != oldDelegate.gapWidth;
  }
}
