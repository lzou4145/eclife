import 'dart:io';
import 'dart:math' as math;

import 'package:eclife/common/paypal_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/pages/WebPage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/my_order_page.dart';
import 'package:eclife/pages/mine/write_review_page.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';

class OrderDetailsPage extends StatefulWidget {
  final OrderListItem order;

  const OrderDetailsPage({super.key, required this.order});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  OrderDetail? _detail;
  bool _loading = true;
  bool _paying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await MineApiService.instance.fetchOrderDetail(
        widget.order.orderNo,
        showLoading: false,
      );
      if (!mounted) return;
      setState(() {
        _detail = detail;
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

  OrderListItem get order => widget.order;

  OrderStatus _statusFromCode(int code) {
    switch (code) {
      case 1:
        return OrderStatus.payment;
      case 2:
        return OrderStatus.processing;
      case 3:
        return OrderStatus.shipping;
      case 4:
        return OrderStatus.completed;
      case 5:
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }

  OrderStatus get _effectiveStatus =>
      _detail != null ? _statusFromCode(_detail!.orderStatus) : order.status;

  bool get _isCompleted => _effectiveStatus == OrderStatus.completed;
  bool get _isPending =>
      _effectiveStatus == OrderStatus.pending ||
      _effectiveStatus == OrderStatus.payment;
  static Color get _cardColor => AppColor.surface;
  static Color get _titleColor => AppColor.textPrimary;
  static Color get _bodyColor => AppColor.textSecondary;
  static Color get _dividerColor => AppColor.divider;

  Future<void> _payNow() async {
    final detail = _detail;
    if (detail == null || !detail.canPayNow || _paying) return;
    setState(() {
      _paying = true;
    });
    try {
      final payment = await MineApiService.instance.createOrderPayment(
        detail.orderNumber,
      );
      if (!mounted) return;
      if (payment.approveUrl?.trim().isNotEmpty == true) {
        await Get.to(() => WebPage(url: payment.approveUrl, title: 'Payment'));
      } else if (payment.payPalOrderId?.trim().isNotEmpty == true) {
        await PayPalService.init();
        PayPalService.startPayment(
          detail.totalAmount,
          payment.payPalOrderId!.trim(),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment is temporarily unavailable right now.'),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _paying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double scale = width / 375;
            double s(double value) => value * scale;
            final double bottomInset = MediaQuery.paddingOf(context).bottom;
            final double pendingFooterHeight =
                s(48) + math.max(bottomInset, s(40));

            return Stack(
              children: [
                Positioned.fill(child: Container(color: AppColor.surfaceMuted)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MinePageHeader(
                      title: 'Order Details',
                      scale: scale,
                      backgroundColor: AppColor.surface,
                    ),
                    Expanded(
                      child: _loading
                          ? const Center(child: CircularProgressIndicator())
                          : _error != null
                          ? Center(
                              child: Text(
                                _error!,
                                style: TextStyle(color: AppColor.textPrimary),
                              ),
                            )
                          : SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              padding: EdgeInsets.only(
                                bottom: _isPending
                                    ? pendingFooterHeight + s(20)
                                    : bottomInset + s(20),
                              ),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  s(12),
                                  s(12),
                                  s(12),
                                  0,
                                ),
                                child: Column(
                                  children: [
                                    _OrderStatusCard(
                                      scale: scale,
                                      order: order,
                                      detail: _detail!,
                                    ),
                                    SizedBox(height: s(10)),
                                    _AddressCard(
                                      scale: scale,
                                      completed: _isCompleted,
                                      detail: _detail!,
                                    ),
                                    SizedBox(height: s(_isCompleted ? 10 : 12)),
                                    _ItemsCard(
                                      scale: scale,
                                      completed: _isCompleted,
                                      detail: _detail!,
                                    ),
                                    SizedBox(height: s(_isCompleted ? 12 : 10)),
                                    _OrderSummaryCard(
                                      scale: scale,
                                      completed: _isCompleted,
                                      detail: _detail!,
                                    ),
                                    if (_isCompleted) ...[
                                      SizedBox(height: s(10)),
                                      _PaymentMethodCard(scale: scale),
                                    ],
                                    if (_isPending) ...[
                                      SizedBox(height: s(10)),
                                      _PendingNotice(scale: scale),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
                if (_isPending)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      height: pendingFooterHeight,
                      decoration: BoxDecoration(
                        color: AppColor.surface,
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.shadow,
                            blurRadius: 8,
                            offset: Offset(0, -1),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.fromLTRB(
                        s(12),
                        s(6),
                        s(12),
                        math.max(bottomInset, s(40)),
                      ),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _payNow,
                        child: Container(
                          height: s(42),
                          decoration: BoxDecoration(
                            color: (_detail?.canPayNow ?? false) && !_paying
                                ? const Color(0xFFE45B3A)
                                : const Color(0x80E45B3A),
                            borderRadius: BorderRadius.circular(s(30)),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _paying
                                ? 'Processing...'
                                : ((_detail?.payProcessing ?? false)
                                      ? 'Processing...'
                                      : 'Pay now'),
                            style: TextStyle(
                              fontSize: s(16),
                              height: 20 / 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              letterSpacing: -0.33 * scale,
                            ),
                          ),
                        ),
                      ),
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

class _OrderStatusCard extends StatelessWidget {
  final double scale;
  final OrderListItem order;
  final OrderDetail detail;

  const _OrderStatusCard({
    required this.scale,
    required this.order,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(s(12), s(10), s(12), s(12)),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(s(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'No.${detail.orderNumber}',
                  style: TextStyle(
                    fontSize: s(12),
                    height: 14 / 12,
                    fontWeight: FontWeight.w500,
                    color: AppColor.textPrimary,
                    letterSpacing: -0.33 * scale,
                  ),
                ),
              ),
              Text(
                order.status.label,
                style: TextStyle(
                  fontSize: s(12),
                  height: 14 / 12,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textPrimary,
                  letterSpacing: -0.33 * scale,
                ),
              ),
            ],
          ),
          SizedBox(height: s(11)),
          Row(
            children: [
              SvgPicture.asset(
                'assets/images/order_status_icon.svg',
                width: s(17),
                height: s(19),
                fit: BoxFit.contain,
              ),
              SizedBox(width: s(10)),
              Text(
                '${detail.orderStatusLabel} Order',
                style: TextStyle(
                  fontSize: s(12),
                  height: 14 / 12,
                  fontWeight: FontWeight.w400,
                  color: AppColor.textSecondary,
                ),
              ),
              SizedBox(width: s(16)),
              Text(
                detail.createTime,
                style: TextStyle(
                  fontSize: s(10),
                  height: 12 / 10,
                  fontWeight: FontWeight.w400,
                  color: AppColor.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final double scale;
  final bool completed;
  final OrderDetail detail;

  const _AddressCard({
    required this.scale,
    required this.completed,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(s(12), s(12), s(12), s(14)),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(s(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Shipping Address',
                style: TextStyle(
                  fontSize: s(10),
                  height: 12 / 10,
                  fontWeight: FontWeight.w400,
                  color: AppColor.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: s(10)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: s(2), right: s(10)),
                child: SvgPicture.asset(
                  'assets/images/order_address_icon.svg',
                  width: s(20),
                  height: s(20),
                  fit: BoxFit.contain,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      detail.shippingUserName,
                      style: TextStyle(
                        fontSize: s(14),
                        height: 17 / 14,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textPrimary,
                        letterSpacing: -0.33 * scale,
                      ),
                    ),
                    SizedBox(height: s(6)),
                    Text(
                      detail.shippingDetail,
                      style: TextStyle(
                        fontSize: s(14),
                        height: 17 / 14,
                        fontWeight: FontWeight.w400,
                        color: AppColor.textPrimary,
                        letterSpacing: -0.33 * scale,
                      ),
                    ),
                    SizedBox(height: s(4)),
                    Text(
                      [
                        detail.shippingDetail2,
                        detail.shippingCity,
                        detail.shippingState,
                        detail.shippingCountry,
                        detail.shippingZipCode,
                      ].where((item) => item.trim().isNotEmpty).join(', '),
                      style: TextStyle(
                        fontSize: s(14),
                        height: 17 / 14,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textPrimary,
                        letterSpacing: -0.33 * scale,
                      ),
                    ),
                    SizedBox(height: s(6)),
                    Row(
                      children: [
                        Text(
                          detail.shippingTel,
                          style: TextStyle(
                            fontSize: s(12),
                            height: 14 / 12,
                            fontWeight: FontWeight.w400,
                            color: AppColor.textSecondary,
                          ),
                        ),
                        SizedBox(width: s(12)),
                        Expanded(
                          child: Text(
                            '',
                            style: TextStyle(
                              fontSize: s(12),
                              height: 14 / 12,
                              fontWeight: FontWeight.w400,
                              color: AppColor.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: s(10)),
          Text(
            'Billing Address',
            style: TextStyle(
              fontSize: s(10),
              height: 12 / 10,
              fontWeight: FontWeight.w400,
              color: AppColor.textSecondary,
            ),
          ),
          SizedBox(height: s(8)),
          Text(
            detail.billingSameAsShipping
                ? 'Same as shipping address'
                : [
                    detail.billingUserName,
                    detail.billingTel,
                    detail.billingDetail,
                    detail.billingDetail2,
                    detail.billingCity,
                    detail.billingState,
                    detail.billingCountry,
                    detail.billingZipCode,
                  ].where((item) => item.trim().isNotEmpty).join(', '),
            style: TextStyle(
              fontSize: s(14),
              height: 17 / 14,
              fontWeight: FontWeight.w400,
              color: AppColor.textPrimary,
              letterSpacing: -0.33 * scale,
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  final double scale;
  final bool completed;
  final OrderDetail detail;

  const _ItemsCard({
    required this.scale,
    required this.completed,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    final items = detail.orderItems;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(s(10), s(16), s(10), s(16)),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(s(12)),
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == items.length - 1 ? 0 : s(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _OrderItemImage(imageUrl: item.skuImg, size: s(50)),
                SizedBox(width: s(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.enRemark,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: s(11),
                          height: 14 / 11,
                          fontWeight: FontWeight.w400,
                          color: AppColor.textPrimary,
                        ),
                      ),
                      SizedBox(height: s(8)),
                      Text(
                        item.size,
                        style: TextStyle(
                          fontSize: s(10),
                          height: 12 / 10,
                          fontWeight: FontWeight.w400,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: s(10)),
                SizedBox(
                  width: s(74),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (completed)
                        Padding(
                          padding: EdgeInsets.only(bottom: s(11)),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              Get.to(
                                () => WriteReviewPage(
                                  orderNumber: detail.orderNumber,
                                  orderItemId: item.id,
                                ),
                              );
                            },
                            child: Container(
                              width: s(69),
                              height: s(24),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE45B3A),
                                borderRadius: BorderRadius.circular(s(17)),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'review',
                                style: TextStyle(
                                  fontSize: s(14),
                                  height: 20 / 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  letterSpacing: -0.24 * scale,
                                ),
                              ),
                            ),
                          ),
                        ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '\$',
                            style: TextStyle(
                              fontSize: s(14),
                              height: 1,
                              fontWeight: FontWeight.w500,
                              color: AppColor.textPrimary,
                            ),
                          ),
                          Text(
                            item.price.toStringAsFixed(2),
                            style: TextStyle(
                              fontSize: s(14),
                              height: 1,
                              fontWeight: FontWeight.w400,
                              color: AppColor.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: s(3)),
                      Text(
                        item.linedPrice.toStringAsFixed(2),
                        style: TextStyle(
                          fontSize: s(10),
                          height: 1,
                          fontWeight: FontWeight.w400,
                          color: AppColor.textMuted,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: AppColor.textMuted,
                        ),
                      ),
                      SizedBox(height: s(2)),
                      Text(
                        'x${item.amount}',
                        style: TextStyle(
                          fontSize: s(10),
                          height: 1,
                          fontWeight: FontWeight.w400,
                          color: AppColor.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  final double scale;
  final bool completed;
  final OrderDetail detail;

  const _OrderSummaryCard({
    required this.scale,
    required this.completed,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    final String subtotal = detail.subtotalAmount.toStringAsFixed(2);
    final String coupon = detail.couponAmount.toStringAsFixed(2);
    final String allTotal = detail.totalAmount.toStringAsFixed(2);

    Widget row(
      String label,
      String value, {
      bool bold = false,
      bool red = false,
      bool negative = false,
      String? inlineCode,
    }) {
      return Padding(
        padding: EdgeInsets.only(bottom: s(6)),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: s(bold ? 14 : 12),
                height: (bold ? 17 : 14) / (bold ? 14 : 12),
                fontWeight: bold ? FontWeight.w500 : FontWeight.w400,
                color: bold ? AppColor.textPrimary : AppColor.textSecondary,
              ),
            ),
            if (inlineCode != null) ...[
              SizedBox(width: s(8)),
              Text(
                inlineCode,
                style: TextStyle(
                  fontSize: s(10),
                  height: 12 / 10,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFFE45B3A),
                ),
              ),
            ],
            const Spacer(),
            Text(
              negative ? '- ' : '',
              style: TextStyle(
                fontSize: s(12),
                height: 14 / 12,
                color: red ? const Color(0xFFE45B3A) : AppColor.textPrimary,
              ),
            ),
            Text(
              '\$$value',
              style: TextStyle(
                fontSize: s(bold ? 14 : 12),
                height: (bold ? 17 : 14) / (bold ? 14 : 12),
                fontWeight: bold ? FontWeight.w500 : FontWeight.w400,
                color: red ? const Color(0xFFE45B3A) : AppColor.textPrimary,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(s(10), s(10), s(10), s(10)),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(s(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Order Summary',
                style: TextStyle(
                  fontSize: s(12),
                  height: 14 / 12,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textPrimary,
                ),
              ),
              SizedBox(width: s(8)),
              Text(
                '(Items ${detail.itemsCount})',
                style: TextStyle(
                  fontSize: s(12),
                  height: 14 / 12,
                  fontWeight: FontWeight.w300,
                  color: AppColor.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '\$${detail.productSubtotalAmount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: s(12),
                  height: 14 / 12,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: s(8)),
          row(
            'Product subtotal',
            detail.productSubtotalAmount.toStringAsFixed(2),
          ),
          row(
            'Discount',
            detail.discountAmount.toStringAsFixed(2),
            negative: true,
          ),
          row('Coupon', coupon, red: true, inlineCode: '#65645415'),
          row(
            'Shipping & Handling',
            detail.shippingHandlingAmount.toStringAsFixed(2),
          ),
          row('Subtotal', subtotal, bold: true),
          row('Tax', detail.taxAmount.toStringAsFixed(2)),
          row('All total', allTotal, bold: true),
        ],
      ),
    );
  }
}

class _PendingNotice extends StatelessWidget {
  final double scale;

  const _PendingNotice({required this.scale});

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(s(12), s(8), s(12), s(8)),
      decoration: BoxDecoration(
        color: AppColor.surfaceMuted,
        borderRadius: BorderRadius.circular(s(8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            'assets/images/order_warning_icon.svg',
            width: s(16),
            height: s(16),
            fit: BoxFit.contain,
          ),
          SizedBox(width: s(8)),
          Expanded(
            child: Text(
              'Please complete payment within 24 hours. Unpaid orders will be automatically cancelled.',
              style: TextStyle(
                fontSize: s(11),
                height: 16 / 11,
                fontWeight: FontWeight.w400,
                color: AppColor.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final double scale;

  const _PaymentMethodCard({required this.scale});

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Container(
      width: double.infinity,
      height: s(42),
      padding: EdgeInsets.symmetric(horizontal: s(10)),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(s(12)),
      ),
      child: Row(
        children: [
          Text(
            'Payment Method',
            style: TextStyle(
              fontSize: s(14),
              height: 20 / 14,
              fontWeight: FontWeight.w400,
              color: AppColor.textSecondary,
            ),
          ),
          const Spacer(),
          Text(
            'PayPal',
            style: TextStyle(
              fontSize: s(14),
              height: 20 / 14,
              fontWeight: FontWeight.w400,
              color: AppColor.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderItemImage extends StatelessWidget {
  final String imageUrl;
  final double size;

  const _OrderItemImage({required this.imageUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    final String url = imageUrl.trim();
    if (url.isEmpty) {
      return _placeholder();
    }

    final uri = Uri.tryParse(url);
    final String scheme = uri?.scheme.toLowerCase() ?? '';
    if (scheme == 'http' || scheme == 'https') {
      return CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (context, imageUrl) => _placeholder(),
        errorWidget: (context, imageUrl, error) => _placeholder(),
      );
    }

    final String filePath = scheme == 'file' ? uri!.toFilePath() : url;
    return Image.file(
      File(filePath),
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(width: size, height: size, color: AppColor.placeholder);
  }
}
