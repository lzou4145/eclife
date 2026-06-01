import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/order_details_page.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_network_image.dart';
import 'package:eclife/widget/app_back_icon.dart';

enum OrderStatusTab {
  all('All orders'),
  pending('Pending'),
  payment('Payment'),
  processing('Processing'),
  shipping('Shipping'),
  completed('Completed'),
  cancelled('Cancelled');

  const OrderStatusTab(this.label);
  final String label;
}

enum OrderStatus {
  pending('Pending'),
  payment('Payment'),
  processing('Processing'),
  shipping('Shipping'),
  completed('Completed'),
  cancelled('Cancelled');

  const OrderStatus(this.label);
  final String label;
}

class OrderListItem {
  final String orderNo;
  final OrderStatus status;
  final int totalItems;
  final double amount;
  final int previewCount;
  final List<String> imageUrls;

  const OrderListItem({
    required this.orderNo,
    required this.status,
    required this.totalItems,
    required this.amount,
    required this.previewCount,
    this.imageUrls = const [],
  });
}

/// Resolves `orderNumber` for `app/order/detail`, same field as order list uses.
String? resolveOrderNumberForDetail({
  String? orderNumber,
  String? orderNo,
  String? businessId,
  String? title,
  String? content,
  String? payload,
}) {
  for (final value in [orderNumber, orderNo]) {
    final candidate = value?.trim() ?? '';
    if (looksLikeOrderNumber(candidate)) {
      return candidate;
    }
  }

  final fromPayload = _orderNumberFromPayload(payload);
  if (fromPayload != null) {
    return fromPayload;
  }

  for (final value in [title, content, businessId]) {
    final candidate = _parseOrderNumberDisplayText(value);
    if (candidate != null) {
      return candidate;
    }
  }

  return null;
}

bool looksLikeOrderNumber(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty || trimmed.contains(' ')) {
    return false;
  }
  if (_isGenericOrderLabel(trimmed)) {
    return false;
  }
  if (!RegExp(r'\d').hasMatch(trimmed)) {
    return false;
  }
  if (!RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(trimmed)) {
    return false;
  }
  return trimmed.length >= 6;
}

String? _orderNumberFromPayload(String? payload) {
  final raw = payload?.trim() ?? '';
  if (raw.isEmpty) {
    return null;
  }
  try {
    final decoded = jsonDecode(raw);
    return _findOrderNumberInJson(decoded);
  } catch (_) {}
  return null;
}

String? _findOrderNumberInJson(dynamic value) {
  if (value is Map) {
    for (final key in const [
      'orderNumber',
      'orderNo',
      'order_number',
      'bizId',
      'biz_id',
    ]) {
      if (!value.containsKey(key)) {
        continue;
      }
      final candidate = value[key]?.toString().trim() ?? '';
      if (looksLikeOrderNumber(candidate)) {
        return candidate;
      }
    }
    for (final nested in value.values) {
      final resolved = _findOrderNumberInJson(nested);
      if (resolved != null) {
        return resolved;
      }
    }
  } else if (value is List) {
    for (final item in value) {
      final resolved = _findOrderNumberInJson(item);
      if (resolved != null) {
        return resolved;
      }
    }
  }
  return null;
}

String? _parseOrderNumberDisplayText(String? text) {
  final trimmed = text?.trim() ?? '';
  if (trimmed.isEmpty) {
    return null;
  }

  if (looksLikeOrderNumber(trimmed)) {
    return trimmed;
  }

  final prefixPatterns = [
    RegExp(r'^Order\s*NO\.?\s*(.+)$', caseSensitive: false),
    RegExp(r'^No\.?\s*(.+)$', caseSensitive: false),
  ];
  for (final pattern in prefixPatterns) {
    final match = pattern.firstMatch(trimmed);
    if (match != null) {
      final captured = match.group(1)?.trim() ?? '';
      if (looksLikeOrderNumber(captured)) {
        return captured;
      }
    }
  }
  return null;
}

bool _isGenericOrderLabel(String text) {
  final lowered = text.trim().toLowerCase();
  return lowered == 'order update' ||
      lowered == 'order notification' ||
      lowered == 'updated' ||
      lowered == 'notification' ||
      lowered.contains('status') ||
      lowered.contains('updated') ||
      lowered.contains('shipped') ||
      lowered.contains('pending') ||
      lowered.contains('cancel');
}

void openOrderDetailsByNumber(String orderNo) {
  final trimmed = orderNo.trim();
  if (!looksLikeOrderNumber(trimmed)) return;
  Get.to(
    () => OrderDetailsPage(
      order: OrderListItem(
        orderNo: trimmed,
        status: OrderStatus.pending,
        totalItems: 0,
        amount: 0,
        previewCount: 0,
      ),
    ),
  );
}

class MyOrderPage extends StatefulWidget {
  const MyOrderPage({super.key});

  @override
  State<MyOrderPage> createState() => _MyOrderPageState();
}

class _MyOrderPageState extends State<MyOrderPage> {
  static Color get _pageBackground => AppColor.surfaceSoft;
  static Color get _surface => AppColor.surface;
  static const Color _accent = Color(0xFFE45B3A);

  OrderStatusTab _activeTab = OrderStatusTab.all;
  bool _loading = true;
  String? _error;
  List<OrderListItem> _orders = const [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  List<OrderListItem> get _filteredOrders {
    return _orders;
  }

  Future<void> _loadOrders() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await MineApiService.instance.fetchOrders(
        orderStatus: _orderStatusCode(_activeTab),
        pageSize: 20,
        showLoading: false,
      );
      if (!mounted) return;
      setState(() {
        _orders = page.records.map(_mapOrderItem).toList();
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

  int? _orderStatusCode(OrderStatusTab tab) {
    switch (tab) {
      case OrderStatusTab.all:
        return null;
      case OrderStatusTab.pending:
        return 0;
      case OrderStatusTab.payment:
        return 1;
      case OrderStatusTab.processing:
        return 2;
      case OrderStatusTab.shipping:
        return 3;
      case OrderStatusTab.completed:
        return 4;
      case OrderStatusTab.cancelled:
        return 5;
    }
  }

  OrderStatus _mapStatus(int status) {
    switch (status) {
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

  OrderListItem _mapOrderItem(OrderSummaryItem item) {
    return OrderListItem(
      orderNo: item.orderNumber,
      status: _mapStatus(item.orderStatus),
      totalItems: item.totalAmount,
      amount: item.realisticAmount,
      previewCount: item.skuImages.isEmpty
          ? item.totalAmount
          : item.skuImages.length,
      imageUrls: item.skuImages,
    );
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
            final double scale = width / 375;
            double s(double value) => value * scale;

            return Column(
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
                            'My Order',
                            style: MinePageStyles.pageTitle(scale),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: s(92),
                        child: SizedBox(
                          height: s(28),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.only(left: s(12), right: s(12)),
                            child: Row(
                              children: OrderStatusTab.values.map((tab) {
                                final bool selected = _activeTab == tab;
                                return GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    setState(() {
                                      _activeTab = tab;
                                    });
                                    _loadOrders();
                                  },
                                  child: Container(
                                    margin: EdgeInsets.only(right: s(14)),
                                    padding: EdgeInsets.only(bottom: s(7)),
                                    decoration: BoxDecoration(
                                      border: selected
                                          ? Border(
                                              bottom: BorderSide(
                                                color: _accent,
                                                width: s(3),
                                              ),
                                            )
                                          : null,
                                    ),
                                    child: Text(
                                      tab.label,
                                      style: TextStyle(
                                        fontSize: s(12),
                                        height: 14 / 12,
                                        fontWeight: FontWeight.w400,
                                        color: selected
                                            ? AppColor.textPrimary
                                            : AppColor.textSecondary,
                                        letterSpacing: -0.33 * scale,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColor.divider,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadOrders,
                    child: Container(
                      color: _pageBackground,
                      child: _loading
                          ? ListView(
                              physics: AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(height: 160),
                                Center(child: CircularProgressIndicator()),
                              ],
                            )
                          : _error != null
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(height: s(120)),
                                Center(child: Text(_error!)),
                              ],
                            )
                          : ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              padding: EdgeInsets.fromLTRB(
                                s(12),
                                s(12),
                                s(12),
                                MediaQuery.paddingOf(context).bottom + s(18),
                              ),
                              itemBuilder: (context, index) {
                                final order = _filteredOrders[index];
                                return _OrderCard(
                                  scale: scale,
                                  order: order,
                                  onTap: () {
                                    Get.to(
                                      () => OrderDetailsPage(order: order),
                                    );
                                  },
                                );
                              },
                              separatorBuilder: (_, unused) =>
                                  SizedBox(height: s(12)),
                              itemCount: _filteredOrders.length,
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

class _OrderCard extends StatelessWidget {
  final double scale;
  final OrderListItem order;
  final VoidCallback onTap;

  const _OrderCard({
    required this.scale,
    required this.order,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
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
                    'Order NO.${order.orderNo}',
                    style: TextStyle(
                      fontSize: s(12),
                      height: 14 / 12,
                      fontWeight: FontWeight.w400,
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
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFE45B3A),
                    letterSpacing: -0.33 * scale,
                  ),
                ),
              ],
            ),
            SizedBox(height: s(10)),
            Row(
              children: [
                Expanded(
                  child: _OrderPreviewStrip(
                    scale: scale,
                    previewCount: order.previewCount,
                    imageUrls: order.imageUrls,
                  ),
                ),
                SizedBox(width: s(8)),
                SizedBox(
                  width: s(98),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      RichText(
                        textAlign: TextAlign.right,
                        text: TextSpan(
                          text: '\$',
                          style: TextStyle(
                            fontSize: s(12),
                            height: 14 / 12,
                            fontWeight: FontWeight.w500,
                            color: AppColor.textPrimary,
                          ),
                          children: [
                            TextSpan(
                              text: order.amount.toStringAsFixed(2),
                              style: TextStyle(
                                fontSize: s(18),
                                height: 22 / 18,
                                fontWeight: FontWeight.w400,
                                color: AppColor.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: s(5)),
                      Text(
                        'Total ${order.totalItems} items',
                        style: TextStyle(
                          fontSize: s(10),
                          height: 12 / 10,
                          fontWeight: FontWeight.w400,
                          color: AppColor.textPrimary,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderPreviewStrip extends StatelessWidget {
  final double scale;
  final int previewCount;
  final List<String> imageUrls;

  const _OrderPreviewStrip({
    required this.scale,
    required this.previewCount,
    this.imageUrls = const [],
  });

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    final int visibleCount = previewCount > 4 ? 4 : previewCount.clamp(1, 4);
    final double gap = s(6);
    final double ellipsisGap = s(8);
    final double ellipsisWidth = previewCount > 4 ? s(14) : 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double availableWidth = constraints.maxWidth;
        final double totalGaps = gap * (visibleCount - 1);
        final double reservedWidth =
            totalGaps + (previewCount > 4 ? ellipsisGap + ellipsisWidth : 0);
        final double thumbWidth =
            ((availableWidth - reservedWidth) / visibleCount).clamp(
              s(38),
              s(50),
            );

        return Row(
          children: [
            for (int i = 0; i < visibleCount; i++) ...[
              Container(
                width: thumbWidth,
                height: s(50),
                color: AppColor.placeholder,
                child: (i < imageUrls.length && imageUrls[i].isNotEmpty)
                    ? AppNetworkImage(
                        imageUrl: imageUrls[i],
                        width: thumbWidth,
                        height: s(50),
                        fit: BoxFit.cover,
                        errorWidget: Container(color: AppColor.placeholder),
                      )
                    : null,
              ),
              if (i != visibleCount - 1) SizedBox(width: gap),
            ],
            if (previewCount > 4) ...[
              SizedBox(width: ellipsisGap),
              SizedBox(
                width: ellipsisWidth,
                child: Text(
                  '...',
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: TextStyle(
                    fontSize: s(14),
                    height: 17 / 14,
                    color: AppColor.textPrimary,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
