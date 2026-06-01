import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/gift_checkout_page.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/points_details_page.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_network_image.dart';

class MyPointsPage extends StatefulWidget {
  const MyPointsPage({super.key});

  static Color get _pageBackground => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _primaryText => AppColor.textPrimary;
  static const Color _accent = Color(0xFFE45B3A);
  static Color get _mutedText => AppColor.textMuted;

  @override
  State<MyPointsPage> createState() => _MyPointsPageState();
}

class _MyPointsPageState extends State<MyPointsPage> {
  bool _showRedeemHistory = false;
  final Set<int> _expandedRecords = <int>{0};
  bool _loading = true;
  bool _historyLoading = false;
  String? _error;
  int _availablePoints = 3000;
  List<_RedeemHistoryRecord> _redeemHistory = const [];
  List<GiftItem> _giftItems = const [];
  int _redeemHistoryPageNo = 1;
  final int _redeemHistoryPageSize = 5;
  int _redeemHistoryTotal = 0;

  @override
  void initState() {
    super.initState();
    _loadPoints();
  }

  Future<void> _loadPoints() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final available = await MineApiService.instance.fetchAvailablePoints(showLoading: false);
      final giftItems = await MineApiService.instance.fetchGiftItems(
        pageSize: 50,
        showLoading: false,
      );
      final orders = await MineApiService.instance.fetchGiftOrders(
        pageNo: 1,
        pageSize: _redeemHistoryPageSize,
        showLoading: false,
      );
      if (!mounted) return;
      setState(() {
        _availablePoints = available;
        _giftItems = giftItems.records;
        _redeemHistory = orders.records.map(_mapRedeemRecord).toList();
        _redeemHistoryTotal = orders.total;
        _redeemHistoryPageNo = 1;
        _expandedRecords
          ..clear()
          ..add(0);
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

  int get _redeemHistoryTotalPages {
    if (_redeemHistoryTotal <= 0) {
      return 1;
    }
    return (_redeemHistoryTotal / _redeemHistoryPageSize).ceil();
  }

  Future<void> _loadRedeemHistoryPage(int pageNo) async {
    if (_historyLoading) return;
    final targetPage = pageNo.clamp(1, _redeemHistoryTotalPages);
    setState(() {
      _historyLoading = true;
    });
    try {
      final orders = await MineApiService.instance.fetchGiftOrders(
        pageNo: targetPage,
        pageSize: _redeemHistoryPageSize,
        showLoading: false,
      );
      if (!mounted) return;
      setState(() {
        _redeemHistory = orders.records.map(_mapRedeemRecord).toList();
        _redeemHistoryTotal = orders.total;
        _redeemHistoryPageNo = targetPage;
        _expandedRecords
          ..clear()
          ..add(0);
      });
    } catch (error) {
      logMineError(error);
      if (!mounted) return;
      Get.snackbar('Error', error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _historyLoading = false;
        });
      }
    }
  }

  _RedeemHistoryRecord _mapRedeemRecord(GiftOrderItem item) {
    final created = item.createdAt.split(' ');
    return _RedeemHistoryRecord(
      date: created.isNotEmpty ? created.first : item.createdAt,
      time: created.length > 1 ? created.last : '',
      title: item.giftName,
      quantity: '${item.quantity}x',
      points: item.needPoints.toString(),
      status: _mapRedeemStatus(item.status),
    );
  }

  _RedeemStatus _mapRedeemStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return _RedeemStatus.pending;
      case 'shipped':
        return _RedeemStatus.shipped;
      case 'cancelled':
        return _RedeemStatus.cancelled;
      case 'success':
      default:
        return _RedeemStatus.success;
    }
  }

  void _toggleRedeemRecord(int index) {
    setState(() {
      if (_expandedRecords.contains(index)) {
        _expandedRecords.remove(index);
      } else {
        _expandedRecords.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyPointsPage._pageBackground,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double scale = width / 375;
            double s(double value) => value * scale;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MinePageHeader(
                  title: 'My Point',
                  scale: scale,
                  backgroundColor: MyPointsPage._surfaceColor,
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadPoints,
                    child: Stack(
                      children: [
                        SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight:
                                  constraints.maxHeight - s(92),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: s(12)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: s(16)),
                            child: _PointsCard(
                              scale: scale,
                              points: _availablePoints.toString(),
                              onShowRedeemHistory: () {
                                setState(() {
                                  _showRedeemHistory = true;
                                });
                              },
                            ),
                          ),
                          if (_loading)
                            Padding(
                              padding: EdgeInsets.only(top: s(16)),
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          if (_error != null)
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                s(16),
                                s(8),
                                s(16),
                                0,
                              ),
                              child: Text(
                                _error!,
                                style: TextStyle(
                                  fontSize: s(12),
                                  color: Colors.redAccent,
                                ),
                              ),
                            ),
                          SizedBox(height: s(16)),
                          Padding(
                            padding: EdgeInsets.only(left: s(16)),
                            child: Text(
                              'Popular redemption',
                              style: TextStyle(
                                fontSize: s(14),
                                height: 17 / 14,
                                fontWeight: FontWeight.w500,
                                color: MyPointsPage._primaryText,
                              ),
                            ),
                          ),
                          SizedBox(height: s(16)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: s(16)),
                            child: Wrap(
                              spacing: s(15),
                              runSpacing: s(12),
                              children: _giftItems
                                  .map(
                                    (reward) => _RewardCard(
                                      scale: scale,
                                      reward: reward,
                                      onTap: () async {
                                        final result = await Get.to<bool>(
                                          () => GiftCheckoutPage(
                                            itemId: reward.itemId,
                                          ),
                                        );
                                        if (result == true) {
                                          _loadPoints();
                                        }
                                      },
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                                SizedBox(height: s(24)),
                              ],
                            ),
                          ),
                        ),
                        if (_showRedeemHistory)
                          Positioned.fill(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                setState(() {
                                  _showRedeemHistory = false;
                                });
                              },
                              child: Container(
                                color: const Color.fromRGBO(0, 0, 0, 0.25),
                              ),
                            ),
                          ),
                        if (_showRedeemHistory)
                          Positioned(
                            left: s(16),
                            top: s(147),
                            width: s(343),
                            child: _RedeemHistoryModal(
                              scale: scale,
                              records: _redeemHistory,
                              expandedRecords: _expandedRecords,
                              loading: _historyLoading,
                              currentPage: _redeemHistoryPageNo,
                              totalPages: _redeemHistoryTotalPages,
                              onClose: () {
                                setState(() {
                                  _showRedeemHistory = false;
                                });
                              },
                              onToggleRecord: _toggleRedeemRecord,
                              onPageChanged: _loadRedeemHistoryPage,
                            ),
                          ),
                      ],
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

class _PointsCard extends StatelessWidget {
  final double scale;
  final String points;
  final VoidCallback onShowRedeemHistory;

  const _PointsCard({
    required this.scale,
    required this.points,
    required this.onShowRedeemHistory,
  });

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Container(
      width: double.infinity,
      height: s(135),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(s(12)),
        gradient: const LinearGradient(
          begin: Alignment(-0.95, -0.2),
          end: Alignment(1.1, 0.4),
          colors: [
            Color.fromRGBO(228, 91, 58, 0.91),
            Color.fromRGBO(228, 91, 58, 0.67),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: s(20),
            top: s(12),
            child: Text(
              'Points Balance',
              style: TextStyle(
                fontSize: s(14),
                height: 17 / 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: -0.33 * scale,
              ),
            ),
          ),
          Positioned(
            left: s(20),
            top: s(35),
            child: Text(
              points,
              style: TextStyle(
                fontSize: s(36),
                height: 43 / 36,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: -0.33 * scale,
              ),
            ),
          ),
          Positioned(
            right: s(4),
            top: s(-8),
            width: s(144),
            height: s(144),
            child: IgnorePointer(
              child: Image.asset(
                'assets/images/points_coin.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned(
            left: s(20),
            top: s(94),
            child: _ActionButton(
              scale: scale,
              width: s(125),
              label: 'Points Details',
              onTap: () {
                Get.to(
                  () => const PointsDetailsPage(
                    initialTab: PointsRecordTab.expenditure,
                  ),
                );
              },
            ),
          ),
          Positioned(
            right: s(20),
            top: s(94),
            child: _ActionButton(
              scale: scale,
              width: s(125),
              label: 'Redeem History',
              onTap: onShowRedeemHistory,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final double scale;
  final double width;
  final String label;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.scale,
    required this.width,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: width,
        height: 29 * scale,
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.circular(16.5 * scale),
          border: Border.all(color: const Color(0xFFE96849)),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13 * scale,
            height: 16 / 13,
            fontWeight: FontWeight.w400,
            color: AppColor.textPrimary,
            letterSpacing: -0.33 * scale,
          ),
        ),
      ),
    );
  }
}

class _RedeemHistoryModal extends StatelessWidget {
  final double scale;
  final List<_RedeemHistoryRecord> records;
  final Set<int> expandedRecords;
  final bool loading;
  final int currentPage;
  final int totalPages;
  final VoidCallback onClose;
  final ValueChanged<int> onToggleRecord;
  final ValueChanged<int> onPageChanged;

  const _RedeemHistoryModal({
    required this.scale,
    required this.records,
    required this.expandedRecords,
    required this.loading,
    required this.currentPage,
    required this.totalPages,
    required this.onClose,
    required this.onToggleRecord,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Material(
      color: Colors.transparent,
      child: Container(
        width: s(343),
        height: s(415),
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.circular(s(16)),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: s(22),
              child: Center(
                child: Text(
                  'Redeem History',
                  style: TextStyle(
                    fontSize: s(16),
                    height: 19 / 16,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textPrimary,
                  ),
                ),
              ),
            ),
            Positioned(
              right: s(16),
              top: s(12),
              width: s(20),
              height: s(20),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClose,
                child: SvgPicture.asset(
                  'assets/images/points_modal_close.svg',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              left: s(12),
              top: s(54),
              right: s(12),
              child: Container(
                height: s(44),
                decoration: BoxDecoration(
                  color: AppColor.surfaceMuted,
                  borderRadius: BorderRadius.circular(s(8)),
                ),
                padding: EdgeInsets.symmetric(horizontal: s(20)),
                child: Row(
                  children: [
                    SizedBox(
                      width: s(156),
                      child: Text(
                        'Date',
                        style: TextStyle(
                          fontSize: s(14),
                          height: 17 / 14,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      'Status',
                      style: TextStyle(
                        fontSize: s(14),
                        height: 17 / 14,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: s(12),
              right: s(12),
              top: s(104),
              child: loading
                  ? SizedBox(
                      height: s(220),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : Column(
                      children: [
                        for (int i = 0; i < records.length; i++) ...[
                          _RedeemHistoryTile(
                            scale: scale,
                            record: records[i],
                            expanded: expandedRecords.contains(i),
                            onTap: () => onToggleRecord(i),
                          ),
                          if (i != records.length - 1) SizedBox(height: s(6)),
                        ],
                      ],
                    ),
            ),
            Positioned(
              left: s(81),
              top: s(377),
              child: _ModalPagination(
                scale: scale,
                currentPage: currentPage,
                totalPages: totalPages,
                onPageChanged: onPageChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RedeemHistoryTile extends StatelessWidget {
  final double scale;
  final _RedeemHistoryRecord record;
  final bool expanded;
  final VoidCallback onTap;

  const _RedeemHistoryTile({
    required this.scale,
    required this.record,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    final _RedeemStatusStyle statusStyle = _RedeemStatusStyle.fromStatus(
      record.status,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(minHeight: expanded ? s(107) : s(44)),
        decoration: BoxDecoration(
          color: AppColor.surfaceSoft,
          borderRadius: BorderRadius.circular(s(8)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(s(20), s(13), s(16), s(13)),
          child: expanded
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${record.date}  ${record.time}',
                          style: TextStyle(
                            fontSize: s(12),
                            height: 14 / 12,
                            fontWeight: FontWeight.w400,
                            color: AppColor.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        _StatusBadge(scale: scale, style: statusStyle),
                        SizedBox(width: s(16)),
                        SvgPicture.asset(
                          'assets/images/points_modal_arrow_up.svg',
                          width: s(16),
                          height: s(16),
                        ),
                      ],
                    ),
                    SizedBox(height: s(15)),
                    Text(
                      record.title,
                      style: TextStyle(
                        fontSize: s(12),
                        height: 14 / 12,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    SizedBox(height: s(7)),
                    Text(
                      record.quantity,
                      style: TextStyle(
                        fontSize: s(10),
                        height: 12 / 10,
                        fontWeight: FontWeight.w400,
                        color: AppColor.textSecondary,
                      ),
                    ),
                    SizedBox(height: s(3)),
                    RichText(
                      text: TextSpan(
                        text: record.points,
                        style: TextStyle(
                          fontSize: s(12),
                          height: 14 / 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFE45B3A),
                        ),
                        children: [
                          TextSpan(
                            text: ' points',
                            style: TextStyle(
                              fontSize: s(12),
                              height: 14 / 12,
                              fontWeight: FontWeight.w400,
                              color: AppColor.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${record.date}  ${record.time}',
                        style: TextStyle(
                          fontSize: s(12),
                          height: 14 / 12,
                          fontWeight: FontWeight.w400,
                          color: AppColor.textPrimary,
                        ),
                      ),
                    ),
                    _StatusBadge(scale: scale, style: statusStyle),
                    SizedBox(width: s(16)),
                    SvgPicture.asset(
                      'assets/images/points_modal_arrow_down.svg',
                      width: s(16),
                      height: s(16),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final double scale;
  final _RedeemStatusStyle style;

  const _StatusBadge({required this.scale, required this.style});

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Container(
      height: s(22),
      padding: EdgeInsets.symmetric(horizontal: s(8)),
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: BorderRadius.circular(s(11)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: s(4),
            height: s(4),
            decoration: BoxDecoration(
              color: style.dotColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: s(5)),
          Text(
            style.label,
            style: TextStyle(
              fontSize: s(12),
              height: 14 / 12,
              fontWeight: FontWeight.w500,
              color: style.textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModalPagination extends StatelessWidget {
  final double scale;
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  const _ModalPagination({
    required this.scale,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    final pages = _visiblePages();
    return Row(
      children: [
        Text(
          'Total $totalPages',
          style: TextStyle(
            fontSize: s(12),
            height: 14 / 12,
            fontWeight: FontWeight.w400,
            color: AppColor.textButton,
          ),
        ),
        SizedBox(width: s(16)),
        _PageCircle(
          scale: scale,
          enabled: currentPage > 1,
          onTap: currentPage > 1 ? () => onPageChanged(currentPage - 1) : null,
          child: RotatedBox(
            quarterTurns: 1,
            child: SvgPicture.asset(
              'assets/images/edit_profile_chevron.svg',
              width: s(12),
              height: s(12),
              colorFilter: ColorFilter.mode(
                AppColor.textMuted,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
        for (final page in pages) ...[
          SizedBox(width: s(6)),
          if (page == null)
            _PageCircle(
              scale: scale,
              enabled: false,
              child: Text(
                '•••',
                style: TextStyle(
                  fontSize: s(8),
                  height: 10 / 8,
                  color: AppColor.textButton,
                ),
              ),
            )
          else
            _NumberCircle(
              scale: scale,
              label: '$page',
              active: page == currentPage,
              onTap: () => onPageChanged(page),
            ),
        ],
        SizedBox(width: s(6)),
        _PageCircle(
          scale: scale,
          enabled: currentPage < totalPages,
          onTap: currentPage < totalPages
              ? () => onPageChanged(currentPage + 1)
              : null,
          child: RotatedBox(
            quarterTurns: 3,
            child: SvgPicture.asset(
              'assets/images/edit_profile_chevron.svg',
              width: s(12),
              height: s(12),
              colorFilter: ColorFilter.mode(
                AppColor.textMuted,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<int?> _visiblePages() {
    if (totalPages <= 3) {
      return List<int?>.generate(totalPages, (index) => index + 1);
    }
    if (currentPage <= 2) {
      return <int?>[1, 2, null];
    }
    if (currentPage >= totalPages - 1) {
      return <int?>[null, totalPages - 1, totalPages];
    }
    return <int?>[currentPage - 1, currentPage, currentPage + 1];
  }
}

class _PageCircle extends StatelessWidget {
  final double scale;
  final Widget child;
  final VoidCallback? onTap;
  final bool enabled;

  const _PageCircle({
    required this.scale,
    required this.child,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Container(
          width: 22 * scale,
          height: 22 * scale,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColor.border),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

class _NumberCircle extends StatelessWidget {
  final double scale;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _NumberCircle({
    required this.scale,
    required this.label,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 22 * scale,
        height: 22 * scale,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? AppColor.surfaceMuted : AppColor.surface,
          border: active ? null : Border.all(color: AppColor.border),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12 * scale,
            height: 14 / 12,
            fontWeight: FontWeight.w400,
            color: active ? Colors.white : AppColor.textButton,
          ),
        ),
      ),
    );
  }
}

class _RewardCard extends StatelessWidget {
  final double scale;
  final GiftItem reward;
  final VoidCallback onTap;

  const _RewardCard({
    required this.scale,
    required this.reward,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 164 * scale,
        height: 222 * scale,
        decoration: BoxDecoration(
          color: MyPointsPage._surfaceColor,
          borderRadius: BorderRadius.circular(8 * scale),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    11 * scale,
                    6 * scale,
                    11 * scale,
                    0,
                  ),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: 142 * scale,
                      height: 142 * scale,
                      child:
                          (reward.listImageUrl.isNotEmpty ||
                              reward.imageUrl.isNotEmpty)
                          ? AppNetworkImage(
                              imageUrl: reward.listImageUrl.isNotEmpty
                                  ? reward.listImageUrl
                                  : reward.imageUrl,
                              width: 142 * scale,
                              height: 142 * scale,
                              fit: BoxFit.contain,
                              errorWidget: const SizedBox.shrink(),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10 * scale),
              child: Text(
                reward.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14 * scale,
                  height: 17 / 14,
                  fontWeight: FontWeight.w400,
                  color: MyPointsPage._primaryText,
                ),
              ),
            ),
            SizedBox(height: 6 * scale),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10 * scale),
              child: RichText(
                text: TextSpan(
                  text: '${reward.needPoints}',
                  style: TextStyle(
                    fontSize: 16 * scale,
                    height: 19 / 16,
                    fontWeight: FontWeight.w500,
                    color: MyPointsPage._accent,
                  ),
                  children: [
                    TextSpan(
                      text: ' points',
                      style: TextStyle(
                        fontSize: 12 * scale,
                        height: 14 / 12,
                        fontWeight: FontWeight.w400,
                        color: MyPointsPage._primaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 4 * scale),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10 * scale),
              child: Text(
                reward.listPrice > 0
                    ? '\$${reward.listPrice.toStringAsFixed(2)}'
                    : '\$${reward.cashPrice.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 12 * scale,
                  height: 14 / 12,
                  fontWeight: FontWeight.w400,
                  color: MyPointsPage._mutedText,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: MyPointsPage._mutedText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _RedeemStatus { pending, shipped, cancelled, success }

class _RedeemHistoryRecord {
  final String date;
  final String time;
  final String title;
  final String quantity;
  final String points;
  final _RedeemStatus status;

  const _RedeemHistoryRecord({
    required this.date,
    required this.time,
    required this.title,
    required this.quantity,
    required this.points,
    required this.status,
  });
}

class _RedeemStatusStyle {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color dotColor;

  const _RedeemStatusStyle({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.dotColor,
  });

  factory _RedeemStatusStyle.fromStatus(_RedeemStatus status) {
    switch (status) {
      case _RedeemStatus.pending:
        return _RedeemStatusStyle(
          label: 'Pending',
          backgroundColor: Color.fromRGBO(119, 119, 119, 0.2),
          textColor: AppColor.textSecondary,
          dotColor: AppColor.textSecondary,
        );
      case _RedeemStatus.shipped:
        return const _RedeemStatusStyle(
          label: 'Shipped',
          backgroundColor: Color(0xFFF1E0C7),
          textColor: Color(0xFFDE9931),
          dotColor: Color(0xFFDE9931),
        );
      case _RedeemStatus.cancelled:
        return const _RedeemStatusStyle(
          label: 'Cancelled',
          backgroundColor: Color.fromRGBO(236, 68, 55, 0.2),
          textColor: Color(0xFFEC4437),
          dotColor: Color(0xFFEC4437),
        );
      case _RedeemStatus.success:
        return const _RedeemStatusStyle(
          label: 'Success',
          backgroundColor: Color.fromRGBO(20, 183, 104, 0.2),
          textColor: Color(0xFF14B768),
          dotColor: Color(0xFF14B768),
        );
    }
  }
}
