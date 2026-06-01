import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/common/App.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/utils/bottom_sheet_util.dart';
import 'package:eclife/common/app_image_url.dart';
import 'package:eclife/pages/message/message_api_service.dart';
import 'package:eclife/pages/message/message_chat_page.dart';
import 'package:eclife/pages/message/message_models.dart';
import 'package:eclife/pages/message/message_page_styles.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/my_order_page.dart';
import 'package:eclife/widget/app_network_image.dart';
import 'package:eclife/widget/app_back_icon.dart';

class MessageNotificationPage extends StatefulWidget {
  const MessageNotificationPage({
    super.key,
    required this.category,
    required this.conversations,
  });

  final MessageCategoryData category;
  final List<MessageConversationData> conversations;

  @override
  State<MessageNotificationPage> createState() =>
      _MessageNotificationPageState();
}

class _MessageNotificationPageState extends State<MessageNotificationPage> {
  static Color get _pageBackgroundColor => AppColor.surface;

  late List<MessageNotificationData> _items;
  List<_OrderCardData> _orderCards = const [];
  List<_SystemNotificationBlock> _systemBlocks = const [];
  List<_EventNotificationCard> _eventCards = const [];
  bool _specialUnreadCleared = false;
  bool _isLoading = false;

  bool get _isSpecialLayout =>
      widget.category.type == MessageCategoryType.orders ||
      widget.category.type == MessageCategoryType.activity ||
      widget.category.type == MessageCategoryType.system ||
      widget.category.type == MessageCategoryType.strangers;

  bool get _showsMoreAction =>
      widget.category.type == MessageCategoryType.orders ||
      widget.category.type == MessageCategoryType.activity ||
      widget.category.type == MessageCategoryType.system;

  bool get _hasUnread => _isSpecialLayout
      ? !_specialUnreadCleared
      : _items.any((item) => item.unread);

  @override
  void initState() {
    super.initState();
    _items = widget.category.type == MessageCategoryType.strangers
        ? _buildStrangerItems(widget.conversations)
        : const [];
    if (App.isLogin()) {
      _loadRemoteData();
    }
  }

  Future<void> _loadRemoteData() async {
    setState(() {
      _isLoading = true;
    });
    try {
      switch (widget.category.type) {
        case MessageCategoryType.orders:
          final items = await MessageApiService.instance.fetchNotifyBoxMessages(
            type: 'ORDER',
          );
          if (!mounted) return;
          final sorted = _sortNotificationItems(items);
          final enriched = await _enrichOrderNotificationItems(sorted);
          if (!mounted) return;
          setState(() {
            _items = enriched;
            _orderCards = enriched.map(_mapOrderCard).toList(growable: false);
          });
        case MessageCategoryType.activity:
          final items = await MessageApiService.instance.fetchNotifyBoxMessages(
            type: 'EVENT',
          );
          if (!mounted) return;
          final sorted = _sortNotificationItems(items);
          setState(() {
            _items = sorted;
            _eventCards = sorted.map(_mapEventCard).toList(growable: false);
          });
        case MessageCategoryType.system:
          final items = await MessageApiService.instance.fetchNotifyBoxMessages(
            type: 'SYSTEM',
          );
          if (!mounted) return;
          final sorted = _sortNotificationItems(items);
          setState(() {
            _items = sorted;
            _systemBlocks = sorted.map(_mapSystemBlock).toList(growable: false);
          });
        case MessageCategoryType.strangers:
          final strangerList = await MessageApiService.instance
              .fetchStrangerConversations();
          if (!mounted) return;
          setState(() {
            _items = _buildStrangerItems(strangerList);
          });
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<List<MessageNotificationData>> _enrichOrderNotificationItems(
    List<MessageNotificationData> items,
  ) async {
    final enriched = List<MessageNotificationData>.from(items);
    Map<String, OrderSummaryItem>? summaryByOrderNumber;
    await Future.wait(
      List<Future<void>>.generate(enriched.length, (index) async {
        var item = enriched[index];
        item = item.copyWith(
          productImageUrls: item.productImageUrls.take(2).toList(growable: false),
        );
        final orderNo = item.orderNumber?.trim() ?? '';
        final needsDetail =
            orderNo.isNotEmpty &&
            (item.productImageUrls.isEmpty ||
                item.orderTotalLabel?.trim().isEmpty == true);
        if (!needsDetail) {
          enriched[index] = item;
          return;
        }
        if (orderNo.isEmpty) {
          enriched[index] = item;
          return;
        }
        try {
          final detail = await MineApiService.instance.fetchOrderDetail(
            orderNo,
            showLoading: false,
          );
          var imageUrls = _collectOrderCardImageUrls(detail, item);
          if (imageUrls.length < 2) {
            summaryByOrderNumber ??= await _loadOrderSummaryByNumber();
            final summary = summaryByOrderNumber?[orderNo];
            if (summary != null) {
              imageUrls = AppImageUrl.resolveOrderProductPreviewUrls([
                ...imageUrls,
                ...summary.skuImages,
              ]).take(2).toList(growable: false);
            }
          }
          imageUrls = imageUrls.take(2).toList(growable: false);
          final currency = detail.currencyCode.trim().isEmpty
              ? 'USD'
              : detail.currencyCode;
          final symbol = currency.toUpperCase() == 'USD' ? r'$' : currency;
          final totalLabel = detail.totalAmount >= 0
              ? 'Total: $symbol${detail.totalAmount.toStringAsFixed(2)}'
              : null;
          enriched[index] = item.copyWith(
            productImageUrls: imageUrls.isNotEmpty
                ? imageUrls
                : item.productImageUrls,
            orderTotalLabel: totalLabel ?? item.orderTotalLabel,
          );
        } catch (_) {
          enriched[index] = item;
        }
      }),
    );
    return enriched;
  }

  Future<Map<String, OrderSummaryItem>> _loadOrderSummaryByNumber() async {
    try {
      final page = await MineApiService.instance.fetchOrders(
        pageSize: 100,
        showLoading: false,
      );
      return {
        for (final summary in page.records)
          if (summary.orderNumber.isNotEmpty) summary.orderNumber: summary,
      };
    } catch (_) {
      return {};
    }
  }

  List<String> _collectOrderCardImageUrls(
    OrderDetail detail,
    MessageNotificationData item,
  ) {
    final detailUrls = <String?>[
      ...detail.skuImages,
      for (final orderItem in detail.orderItems) ...[
        ...orderItem.previewImageUrls,
        orderItem.skuImg,
        orderItem.productColorImg,
      ],
    ];
    final notifyUrls = _resolveOrderImageUrls(item);
    return AppImageUrl.resolveOrderProductPreviewUrls([
      ...detailUrls,
      ...notifyUrls,
    ]).take(2).toList(growable: false);
  }

  List<String> _resolveOrderImageUrls(MessageNotificationData item) {
    return AppImageUrl.resolveOrderProductPreviewUrls([
      ...item.productImageUrls,
      item.targetThumbUrl,
    ]);
  }

  List<MessageNotificationData> _sortNotificationItems(
    List<MessageNotificationData> items,
  ) {
    final list = List<MessageNotificationData>.from(items);
    list.sort((a, b) {
      final aTime = DateTime.tryParse(a.rawTimeValue ?? '');
      final bTime = DateTime.tryParse(b.rawTimeValue ?? '');
      if (aTime != null && bTime != null) {
        return bTime.compareTo(aTime);
      }
      return b.timeLabel.compareTo(a.timeLabel);
    });
    return list;
  }

  List<MessageNotificationData> _buildStrangerItems(
    List<MessageConversationData> conversations,
  ) {
    return conversations
        .map(
          (item) => MessageNotificationData(
            title: '${item.name} sent a message',
            body: item.preview,
            timeLabel: item.timeLabel,
            unread: item.unreadCount > 0,
            avatarLabel: item.avatarLabel,
            avatarColors: item.avatarColors,
            showFollowButton: true,
            isFollowing: false,
            linkedConversation: item,
          ),
        )
        .toList(growable: false);
  }

  Future<void> _clearUnread() async {
    if (widget.category.type == MessageCategoryType.orders) {
      try {
        await MessageApiService.instance.markNotifyBoxRead(6);
      } catch (_) {}
    } else if (widget.category.type == MessageCategoryType.activity) {
      try {
        await MessageApiService.instance.markNotifyBoxRead(7);
      } catch (_) {}
    } else if (widget.category.type == MessageCategoryType.system) {
      try {
        await MessageApiService.instance.markNotifyBoxRead(5);
      } catch (_) {}
    } else if (widget.category.type == MessageCategoryType.strangers) {
      for (final item in widget.conversations) {
        final conversationId = item.conversationId;
        if (conversationId != null) {
          try {
            await MessageApiService.instance.markConversationRead(
              conversationId,
            );
          } catch (_) {}
        }
      }
    }
    setState(() {
      if (_isSpecialLayout) {
        _specialUnreadCleared = true;
      } else {
        _items = _items.map((item) => item.copyWith(unread: false)).toList();
      }
    });
  }

  void _showMoreSheet() {
    AppBottomSheet.show<void>(
      context: context,
      backgroundColor: Colors.transparent,
      padBottomSafeArea: false,
      builder: (context) {
        return AppBottomSheet.floatingCard(
          context: context,
          backgroundColor: AppColor.surface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              _SheetAction(
                label: 'Mark All as Read',
                onTap: () {
                  Get.back();
                  _clearUnread();
                },
              ),
              Divider(height: 1, color: AppColor.divider),
              _SheetAction(label: 'Notification Settings', onTap: Get.back),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackgroundColor,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            _NotificationHeader(
              title: widget.category.title,
              showMore: _showsMoreAction,
              showClear: !_showsMoreAction && _hasUnread,
              onMore: _showMoreSheet,
              onClear: () {
                _clearUnread();
              },
            ),
            Expanded(
              child: Stack(
                children: [
                  _buildContent(),
                  if (_isLoading)
                    Positioned(
                      top: 12,
                      right: 16,
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return RefreshIndicator(
      onRefresh: _loadRemoteData,
      child: _buildListContent(),
    );
  }

  Widget _buildListContent() {
    switch (widget.category.type) {
      case MessageCategoryType.orders:
        if (_orderCards.isEmpty) {
          return _isLoading
              ? const SizedBox.shrink()
              : _buildScrollableEmptyState();
        }
        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemBuilder: (context, index) => _OrderCard(
            data: _orderCards[index],
            onTap: () => _openOrderDetail(_orderCards[index].orderNo),
          ),
          separatorBuilder: (context, index) => const SizedBox(height: 20),
          itemCount: _orderCards.length,
        );
      case MessageCategoryType.activity:
        if (_eventCards.isEmpty) {
          return _isLoading
              ? const SizedBox.shrink()
              : _buildScrollableEmptyState();
        }
        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemBuilder: (context, index) => _EventCard(data: _eventCards[index]),
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemCount: _eventCards.length,
        );
      case MessageCategoryType.system:
        if (_systemBlocks.isEmpty) {
          return _isLoading
              ? const SizedBox.shrink()
              : _buildScrollableEmptyState();
        }
        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 24),
          itemBuilder: (context, index) => _SystemCard(
            data: _systemBlocks[index],
            showUnread: _systemBlocks[index].unread && !_specialUnreadCleared,
          ),
          separatorBuilder: (context, index) => const SizedBox(height: 14),
          itemCount: _systemBlocks.length,
        );
      case MessageCategoryType.strangers:
        if (_items.isEmpty) {
          return _isLoading
              ? const SizedBox.shrink()
              : _buildScrollableEmptyState();
        }
        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          itemBuilder: (context, index) => _StrangerRow(
            item: _items[index],
            showUnread: !_specialUnreadCleared && _items[index].unread,
            showMute: false,
            onTap: () async {
              final linked = _items[index].linkedConversation;
              if (linked != null) {
                await Get.to(() => MessageChatPage(conversation: linked));
                // 从聊天页面返回后刷新列表，更新已读状态
                if (mounted) {
                  _loadRemoteData();
                }
              }
            },
          ),
          separatorBuilder: (context, index) =>
              Divider(height: 1, color: AppColor.divider),
          itemCount: _items.length,
        );
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        'No notifications yet',
        style: TextStyle(fontSize: 14, color: AppColor.textMuted),
      ),
    );
  }

  /// 可滚动的空状态，支持 RefreshIndicator 下拉刷新
  Widget _buildScrollableEmptyState() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: constraints.maxHeight,
            child: _buildEmptyState(),
          ),
        );
      },
    );
  }

  void _openOrderDetail(String orderNo) {
    final trimmed = orderNo.trim();
    if (trimmed.isEmpty) return;
    openOrderDetailsByNumber(trimmed);
  }

  _OrderCardData _mapOrderCard(MessageNotificationData item) {
    final statusText = _resolveOrderStatusLabel(item);
    final statusStyle = _resolveOrderStatusStyle(statusText);
    final resolvedOrderNo = item.orderNumber?.trim() ?? '';
    return _OrderCardData(
      orderNo: resolvedOrderNo,
      orderNumber: _formatOrderNumberLabel(resolvedOrderNo),
      statusLabel: statusText,
      statusBackground: statusStyle.background,
      statusColor: statusStyle.color,
      imageUrls: _resolveOrderImageUrls(item),
      totalLabel: item.orderTotalLabel ?? '',
      dateLabel: item.timeLabel,
    );
  }

  String _resolveOrderStatusLabel(MessageNotificationData item) {
    final title = item.title.trim();
    final body = item.body.trim();
    if (title.isNotEmpty &&
        !looksLikeOrderNumber(title) &&
        !_isGenericOrderStatusLabel(title)) {
      return title;
    }
    if (body.isNotEmpty &&
        !looksLikeOrderNumber(body) &&
        !_isGenericOrderStatusLabel(body)) {
      return body;
    }
    return title.isEmpty ? 'Updated' : title;
  }

  bool _isGenericOrderStatusLabel(String text) {
    final lowered = text.trim().toLowerCase();
    return lowered == 'notification' || lowered == 'order update';
  }

  String _formatOrderNumberLabel(String orderNo) {
    if (orderNo.isEmpty) {
      return 'Order';
    }
    final lowered = orderNo.toLowerCase();
    if (lowered.startsWith('order')) {
      return orderNo;
    }
    return 'Order #$orderNo';
  }

  _OrderStatusStyle _resolveOrderStatusStyle(String statusText) {
    final lowered = statusText.toLowerCase();
    if (lowered.contains('pending') || lowered.contains('cancel')) {
      return const _OrderStatusStyle(
        background: Color(0xFFFFD4D4),
        color: Color(0xFFC20000),
      );
    }
    if (lowered.contains('complete')) {
      return const _OrderStatusStyle(
        background: Color(0xFFFFECD2),
        color: Color(0xFFA96300),
      );
    }
    return const _OrderStatusStyle(
      background: Color(0xFFE8F5E9),
      color: Color(0xFF15803D),
    );
  }

  _SystemNotificationBlock _mapSystemBlock(MessageNotificationData item) {
    return _SystemNotificationBlock(
      chipLabel: item.timeLabel,
      sectionLabel: item.source?.isNotEmpty == true ? item.source! : 'System',
      title: item.title,
      body: item.body,
      actionLabel: item.targetThumbUrl?.isNotEmpty == true
          ? 'View Details'
          : null,
      unread: item.unread,
    );
  }

  _EventNotificationCard _mapEventCard(MessageNotificationData item) {
    return _EventNotificationCard(
      imageAsset: 'assets/images/message_event_christmas.png',
      imageUrl: item.targetThumbUrl,
      title: item.title,
      body: item.body,
      dateLabel: item.timeLabel,
    );
  }
}

class _NotificationHeader extends StatelessWidget {
  const _NotificationHeader({
    required this.title,
    required this.showMore,
    required this.showClear,
    required this.onMore,
    required this.onClear,
  });

  final String title;
  final bool showMore;
  final bool showClear;
  final VoidCallback onMore;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MessagePageStyles.headerHeight,
      color: AppColor.surface,
      child: Stack(
        children: [
          Positioned(
            left: 12,
            top: MessagePageStyles.headerActionTop,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: Get.back,
              child: SizedBox(
                width: 24,
                height: 24,
                child: const AppBackIcon(size: 18),
              ),
            ),
          ),
          Positioned(
            left: 52,
            right: 52,
            top: MessagePageStyles.headerTitleTop,
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: MessagePageStyles.pageTitle,
            ),
          ),
          if (showMore)
            Positioned(
              right: 12,
              top: MessagePageStyles.headerActionTop,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onMore,
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/images/message_more.svg',
                      width: 24,
                      height: 24,
                      fit: BoxFit.contain,
                      colorFilter: ColorFilter.mode(
                        AppColor.textPrimary,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (showClear)
            Positioned(
              right: 12,
              top: MessagePageStyles.headerActionTop,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClear,
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/images/figma_sync/message_clear.svg',
                      width: 19,
                      height: 18,
                      colorFilter: ColorFilter.mode(
                        AppColor.textPrimary,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Divider(height: 1, color: AppColor.divider),
          ),
        ],
      ),
    );
  }
}

class _OrderStatusStyle {
  const _OrderStatusStyle({required this.background, required this.color});

  final Color background;
  final Color color;
}

class _OrderCardData {
  const _OrderCardData({
    required this.orderNo,
    required this.orderNumber,
    required this.statusLabel,
    required this.statusBackground,
    required this.statusColor,
    required this.imageUrls,
    required this.totalLabel,
    required this.dateLabel,
  });

  final String orderNo;
  final String orderNumber;
  final String statusLabel;
  final Color statusBackground;
  final Color statusColor;
  final List<String> imageUrls;
  final String totalLabel;
  final String dateLabel;
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.data, required this.onTap});

  final _OrderCardData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 177),
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColor.border),
          boxShadow: [
            BoxShadow(
              color: AppColor.border,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
            BoxShadow(
              color: AppColor.border,
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(17, 12, 17, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      data.orderNumber,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 14,
                        height: 20 / 14,
                        color: AppColor.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: data.statusBackground,
                    borderRadius: BorderRadius.circular(53),
                  ),
                  child: Text(
                    data.statusLabel,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: data.statusColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (data.imageUrls.isNotEmpty)
              Row(
                children: [
                  for (int i = 0; i < data.imageUrls.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    _OrderThumb(imageUrl: data.imageUrls[i]),
                  ],
                ],
              ),
            const SizedBox(height: 12),
            Divider(height: 1, color: AppColor.divider),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    data.dateLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, color: AppColor.textSecondary),
                  ),
                ),
                const SizedBox(width: 8),
                if (data.totalLabel.isNotEmpty)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 180),
                    child: Text(
                      data.totalLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColor.textPrimary,
                      ),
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

class _OrderThumb extends StatelessWidget {
  const _OrderThumb({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = AppImageUrl.resolve(imageUrl);
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 64,
        height: 64,
        color: AppColor.placeholder,
        child: resolvedUrl.isNotEmpty
            ? AppNetworkImage(
                imageUrl: resolvedUrl,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorWidget: Container(color: AppColor.placeholder),
              )
            : null,
      ),
    );
  }
}

class _SystemNotificationBlock {
  const _SystemNotificationBlock({
    required this.chipLabel,
    required this.sectionLabel,
    required this.title,
    required this.body,
    this.actionLabel,
    this.unread = false,
  });

  final String chipLabel;
  final String sectionLabel;
  final String title;
  final String body;
  final String? actionLabel;
  final bool unread;
}

class _SystemCard extends StatelessWidget {
  const _SystemCard({required this.data, required this.showUnread});

  final _SystemNotificationBlock data;
  final bool showUnread;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColor.surfaceMuted,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            data.chipLabel,
            style: TextStyle(fontSize: 12, color: AppColor.textSecondary),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _OfficialAvatar(showUnread: showUnread),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.sectionLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColor.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 288,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      decoration: BoxDecoration(
                        color: AppColor.surfaceMuted,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data.title,
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColor.primary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            data.body,
                            style: TextStyle(
                              fontSize: 14,
                              height: 22.75 / 14,
                              color: AppColor.textSecondary,
                            ),
                          ),
                          if (data.actionLabel != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColor.surface,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColor.border),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                data.actionLabel!,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EventNotificationCard {
  const _EventNotificationCard({
    required this.imageAsset,
    this.imageUrl,
    required this.title,
    required this.body,
    required this.dateLabel,
  });

  final String imageAsset;
  final String? imageUrl;
  final String title;
  final String body;
  final String dateLabel;
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.data});

  final _EventNotificationCard data;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColor.border,
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: AppColor.border,
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          data.imageUrl?.isNotEmpty == true
              ? AppNetworkImage(
                  imageUrl: data.imageUrl,
                  width: double.infinity,
                  height: 160,
                  fit: BoxFit.cover,
                )
              : Image.asset(
                  data.imageAsset,
                  width: double.infinity,
                  height: 160,
                  fit: BoxFit.cover,
                ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 22 / 16,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  data.body,
                  style: TextStyle(
                    fontSize: 14,
                    height: 22.75 / 14,
                    color: AppColor.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: AppColor.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      data.dateLabel,
                      style: TextStyle(fontSize: 12, color: AppColor.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StrangerRow extends StatelessWidget {
  const _StrangerRow({
    required this.item,
    required this.showUnread,
    required this.showMute,
    required this.onTap,
  });

  final MessageNotificationData item;
  final bool showUnread;
  final bool showMute;
  final VoidCallback onTap;

  Widget _buildStrangerAvatar(List<Color> colors) {
    final avatarUrl = item.linkedConversation?.peerAvatar;
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      return AppNetworkImage.circle(
        imageUrl: avatarUrl,
        size: 50,
        errorWidget: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
          ),
        ),
      );
    }
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        item.avatarColors ?? const [Color(0xFFDBD5CF), Color(0xFF988A7B)];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 70,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: [
            // Bug #9 修复：优先显示用户真实头像
            _buildStrangerAvatar(colors),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.linkedConversation?.name ?? item.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColor.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        item.timeLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.body,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (showUnread)
              _UnreadBadge(count: item.linkedConversation?.unreadCount ?? 1)
            else
              const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}

class _OfficialAvatar extends StatelessWidget {
  const _OfficialAvatar({required this.showUnread});

  final bool showUnread;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Color(0xFFFF6B3D),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              'ECLife',
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.4,
              ),
            ),
          ),
          if (showUnread)
            Positioned(top: -1, right: -1, child: _UnreadDot(size: 10)),
        ],
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: Color(0xFFFF3B30),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        '$count',
        style: TextStyle(fontSize: 12, color: Colors.white, height: 1),
      ),
    );
  }
}

class _UnreadDot extends StatelessWidget {
  const _UnreadDot({this.size = 8});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFFF3B30),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _SheetAction extends StatelessWidget {
  const _SheetAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColor.textPrimary,
        ),
      ),
    );
  }
}
