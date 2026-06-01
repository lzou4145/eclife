import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_network_image.dart';

class GiftRedeemResultPage extends StatefulWidget {
  const GiftRedeemResultPage({
    super.key,
    required this.orderId,
    this.initialDetail,
  });

  final String orderId;
  final GiftOrderDetail? initialDetail;

  @override
  State<GiftRedeemResultPage> createState() => _GiftRedeemResultPageState();
}

class _GiftRedeemResultPageState extends State<GiftRedeemResultPage> {
  static Color get _pageBackground => AppColor.surfaceSoft;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _primaryText => AppColor.textPrimary;
  static Color get _secondaryText => AppColor.textSecondary;
  static const Color _accent = Color(0xFFE45B3A);

  GiftOrderDetail? _detail;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _detail = widget.initialDetail;
    if (_detail == null) {
      _refreshDetail();
    }
  }

  Future<void> _refreshDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await MineApiService.instance.fetchGiftOrderDetail(
        widget.orderId,
      );
      if (!mounted) return;
      setState(() {
        _detail = detail;
      });
    } catch (error) {
      logMineError(error);
      if (!mounted) return;
      setState(() {
        _error = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  bool get _isCash => (_detail?.categoryId ?? '').toUpperCase() == 'CASH';
  bool get _isPhysical =>
      (_detail?.categoryId ?? '').toUpperCase() == 'PHYSICAL';
  bool get _isVirtual => (_detail?.categoryId ?? '').toUpperCase() == 'VIRTUAL';

  String get _statusTitle {
    final detail = _detail;
    if (detail == null) return 'Redeem Result';
    switch (detail.status.toLowerCase()) {
      case 'success':
        return 'Redeem Success';
      case 'pending':
        return 'Processing';
      case 'cancelled':
        return 'Redeem Cancelled';
      case 'shipped':
        return 'Shipped';
      default:
        return 'Redeem Status';
    }
  }

  String get _statusDescription {
    final detail = _detail;
    if (detail == null) return 'Loading order detail...';
    if (_isCash) {
      if (detail.payoutAccount.isNotEmpty) {
        return 'Cash reward will be sent to ${detail.payoutAccount}.';
      }
      return 'Cash reward is being processed.';
    }
    if (_isPhysical) {
      if (detail.logisticsNo.isNotEmpty) {
        return 'Your gift has been shipped. Logistics No: ${detail.logisticsNo}';
      }
      return detail.deliveryCycleNote.isNotEmpty
          ? detail.deliveryCycleNote
          : 'Your physical gift order has been created.';
    }
    if (_isVirtual) {
      if (detail.voucherCode.isNotEmpty) {
        return 'Voucher code: ${detail.voucherCode}';
      }
      return detail.fulfillNote.isNotEmpty
          ? detail.fulfillNote
          : 'Your virtual reward is being fulfilled.';
    }
    return 'Order submitted successfully.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final scale = width / 375;
            double s(double value) => value * scale;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MinePageHeader(
                  title: 'Redeem Result',
                  scale: scale,
                  backgroundColor: AppColor.surface,
                  trailing: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _loading ? null : _refreshDetail,
                    child: SizedBox(
                      width: s(24),
                      height: s(24),
                      child: Icon(
                        Icons.refresh_rounded,
                        size: s(18),
                        color: _secondaryText,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshDetail,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.only(bottom: s(24)),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight:
                              constraints.maxHeight - s(MinePageStyles.designHeaderHeight),
                        ),
                        child: Column(
                          children: [
                            if (_loading && _detail == null)
                              Padding(
                                padding: EdgeInsets.only(top: s(32)),
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (_error != null && _detail == null)
                              Padding(
                                padding: EdgeInsets.all(s(16)),
                                child: Text(
                                  _error!,
                                  style: TextStyle(
                                    fontSize: s(12),
                                    color: Colors.redAccent,
                                  ),
                                ),
                              )
                            else if (_detail != null) ...[
                              SizedBox(height: s(24)),
                              Container(
                                width: s(72),
                                height: s(72),
                                decoration: BoxDecoration(
                                  color: AppColor.surfaceMuted,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  _detail!.status.toLowerCase() == 'cancelled'
                                      ? Icons.close_rounded
                                      : Icons.check_rounded,
                                  size: s(36),
                                  color:
                                      _detail!.status.toLowerCase() == 'cancelled'
                                      ? const Color(0xFFEC4437)
                                      : _accent,
                                ),
                              ),
                              SizedBox(height: s(16)),
                              Text(
                                _statusTitle,
                                style: TextStyle(
                                  fontSize: s(20),
                                  fontWeight: FontWeight.w700,
                                  color: _primaryText,
                                ),
                              ),
                              SizedBox(height: s(8)),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: s(28)),
                                child: Text(
                                  _statusDescription,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: s(14),
                                    height: 20 / 14,
                                    color: _secondaryText,
                                  ),
                                ),
                              ),
                              SizedBox(height: s(20)),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: s(12)),
                                child: _ResultSummaryCard(
                                  scale: scale,
                                  detail: _detail!,
                                ),
                              ),
                              SizedBox(height: s(16)),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: s(12)),
                                child: _ResultInfoCard(
                                  scale: scale,
                                  detail: _detail!,
                                ),
                              ),
                              SizedBox(height: s(32)),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: s(12)),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => Get.back(result: true),
                                  child: Container(
                                    height: s(42),
                                    decoration: BoxDecoration(
                                      color: _accent,
                                      borderRadius: BorderRadius.circular(s(30)),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      'Done',
                                      style: TextStyle(
                                        fontSize: s(16),
                                        fontWeight: FontWeight.w500,
                                        color: AppColor.surface,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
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

class _ResultSummaryCard extends StatelessWidget {
  const _ResultSummaryCard({required this.scale, required this.detail});

  final double scale;
  final GiftOrderDetail detail;

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(s(12), s(16), s(12), s(16)),
      decoration: BoxDecoration(
        color: _GiftRedeemResultPageState._surfaceColor,
        borderRadius: BorderRadius.circular(s(12)),
      ),
      child: Row(
        children: [
          Container(
            width: s(84),
            height: s(84),
            color: const Color(0xFFEEEEEE),
            child: detail.imageUrl.isNotEmpty
                ? AppNetworkImage(
                    imageUrl: detail.imageUrl,
                    width: s(84),
                    height: s(84),
                    fit: BoxFit.cover,
                    errorWidget: const SizedBox.shrink(),
                  )
                : const SizedBox.shrink(),
          ),
          SizedBox(width: s(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.giftName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: s(13),
                    fontWeight: FontWeight.w500,
                    color: _GiftRedeemResultPageState._primaryText,
                  ),
                ),
                SizedBox(height: s(6)),
                Text(
                  '${detail.quantity}x',
                  style: TextStyle(
                    fontSize: s(10),
                    color: _GiftRedeemResultPageState._secondaryText,
                  ),
                ),
                SizedBox(height: s(14)),
                Text(
                  '${detail.needPoints} points',
                  style: TextStyle(
                    fontSize: s(13),
                    fontWeight: FontWeight.w600,
                    color: _GiftRedeemResultPageState._accent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultInfoCard extends StatelessWidget {
  const _ResultInfoCard({required this.scale, required this.detail});

  final double scale;
  final GiftOrderDetail detail;

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    final rows = <MapEntry<String, String>>[
      MapEntry('Order No', detail.orderNo),
      MapEntry('Created At', detail.createdAt),
      MapEntry('Status', detail.status),
      if (detail.payoutAccount.isNotEmpty)
        MapEntry('Payout Account', detail.payoutAccount),
      if (detail.payoutType.isNotEmpty)
        MapEntry('Payout Type', detail.payoutType),
      if (detail.voucherCode.isNotEmpty)
        MapEntry('Voucher Code', detail.voucherCode),
      if (detail.recipientName.isNotEmpty)
        MapEntry('Recipient', detail.recipientName),
      if (detail.addressLine1.isNotEmpty || detail.city.isNotEmpty)
        MapEntry(
          'Address',
          [
            detail.addressLine1,
            detail.addressLine2,
            detail.city,
            detail.state,
            detail.zip,
            detail.country,
          ].where((item) => item.trim().isNotEmpty).join(', '),
        ),
      if (detail.logisticsNo.isNotEmpty)
        MapEntry('Logistics No', detail.logisticsNo),
      if (detail.logisticsStatus.isNotEmpty)
        MapEntry('Logistics Status', detail.logisticsStatus),
      if (detail.fulfillNote.isNotEmpty)
        MapEntry('Fulfill Note', detail.fulfillNote),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(s(12), s(12), s(12), s(12)),
      decoration: BoxDecoration(
        color: _GiftRedeemResultPageState._surfaceColor,
        borderRadius: BorderRadius.circular(s(12)),
      ),
      child: Column(
        children: rows
            .map(
              (row) => Padding(
                padding: EdgeInsets.only(bottom: s(10)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: s(110),
                      child: Text(
                        row.key,
                        style: TextStyle(
                          fontSize: s(12),
                          color: _GiftRedeemResultPageState._secondaryText,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        row.value,
                        style: TextStyle(
                          fontSize: s(12),
                          color: _GiftRedeemResultPageState._primaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
