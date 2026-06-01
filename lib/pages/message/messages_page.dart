import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/common/App.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/app_image_url.dart';
import 'package:eclife/pages/message/message_activity_pages.dart';
import 'package:eclife/pages/message/message_api_service.dart';
import 'package:eclife/pages/message/message_chat_page.dart';
import 'package:eclife/pages/message/message_models.dart';
import 'package:eclife/pages/message/message_notification_page.dart';
import 'package:eclife/pages/message/message_page_styles.dart';
import 'package:eclife/pages/message/message_realtime_service.dart';

Color get _messagePrimaryTextColor => AppColor.textPrimary;
Color get _messageSecondaryTextColor => AppColor.textSecondary;

class MessagesPage extends StatefulWidget {
  const MessagesPage({
    super.key,
    this.initialCategories,
    this.initialConversations,
  });

  final List<MessageCategoryData>? initialCategories;
  final List<MessageConversationData>? initialConversations;

  @override
  State<MessagesPage> createState() => MessagesPageState();
}

class MessagesPageState extends State<MessagesPage> {
  static Color get _pageBackgroundColor => AppColor.surface;
  static Color get _surfaceColor => AppColor.surface;
  static const double _swipeActionWidth = 70;
  static const double _swipeMaxOffset = _swipeActionWidth * 3;

  late List<MessageCategoryData> _categories;
  late List<MessageConversationData> _conversations;
  List<MessageConversationData> _strangerConversations = const [];
  MessageUnreadSummary _unreadSummary = MessageUnreadSummary.empty;
  String? _openConversationHandle;
  MessageCategoryType? _openCategoryType;
  bool _isLoading = false;
  bool get _usesRemoteData =>
      widget.initialCategories == null && widget.initialConversations == null;

  @override
  void initState() {
    super.initState();
    final usesRemoteData = _usesRemoteData;
    _categories = List<MessageCategoryData>.from(
      usesRemoteData
          ? const <MessageCategoryData>[]
          : widget.initialCategories ?? buildMessageCategories(),
    );
    _conversations = List<MessageConversationData>.from(
      widget.initialConversations ?? const [],
    );
    _sortCategories();
    _sortConversations();
    if (usesRemoteData && App.isLogin()) {
      _isLoading = true;
      _loadInbox(initialLoad: true);
      MessageRealtimeService.instance.ensureConnected();
      MessageRealtimeService.instance.events.listen((_) {
        if (mounted) {
          _loadInbox(silent: true);
        }
      });
    }
  }

  Future<void> reloadInbox({bool silent = true}) {
    return _loadInbox(silent: silent);
  }

  Future<void> _loadInbox({
    bool silent = false,
    bool initialLoad = false,
  }) async {
    if (!silent && !initialLoad && mounted) {
      setState(() {
        _isLoading = true;
      });
    }
    try {
      final inbox = await MessageApiService.instance.fetchInbox();
      if (!mounted) return;
      setState(() {
        _categories = List<MessageCategoryData>.from(inbox.categories);
        _conversations = List<MessageConversationData>.from(
          inbox.conversations,
        );
        _strangerConversations = List<MessageConversationData>.from(
          inbox.strangerConversations,
        );
        _unreadSummary = inbox.unreadSummary;
        _sortCategories();
        _sortConversations();
      });
    } catch (_) {
    } finally {
      if (!silent && mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _clearUnread() async {
    if (_usesRemoteData) {
      for (final item in _conversations.where((item) => item.unreadCount > 0)) {
        final conversationId = item.conversationId;
        if (conversationId != null) {
          try {
            await MessageApiService.instance.markConversationRead(
              conversationId,
            );
          } catch (_) {
            // Fall back to local state below.
          }
        }
      }
    }
    setState(() {
      _categories = _categories
          .map((item) => item.copyWith(unreadCount: 0))
          .toList();
      _conversations = _conversations
          .map((item) => item.copyWith(unreadCount: 0))
          .toList();
      _sortCategories();
      _sortConversations();
    });
  }

  void _sortConversations() {
    _conversations.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      final aTime = _parseConversationSortValue(a);
      final bTime = _parseConversationSortValue(b);
      if (aTime != null && bTime != null) {
        return bTime.compareTo(aTime);
      }
      if (aTime != null) return -1;
      if (bTime != null) return 1;
      return 0;
    });
  }

  void _sortCategories() {
    _categories.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return 0;
    });
  }

  DateTime? _parseConversationSortValue(MessageConversationData item) {
    if (item.lastMessageAt != null) {
      return item.lastMessageAt;
    }
    final parsedLabel = _parseDateTimeLabel(item.timeLabel);
    if (parsedLabel != null) {
      return parsedLabel;
    }
    return parseMessageTimestamp(item.timeLabel);
  }

  DateTime? _parseDateTimeLabel(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final direct = DateTime.tryParse(trimmed);
    if (direct != null) {
      return direct;
    }
    final now = DateTime.now();
    final today = RegExp(r'^(\d{1,2}):(\d{2})$');
    final todayMatch = today.firstMatch(trimmed);
    if (todayMatch != null) {
      return DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(todayMatch.group(1)!),
        int.parse(todayMatch.group(2)!),
      );
    }
    final yesterday = trimmed.toLowerCase() == 'yesterday';
    if (yesterday) {
      return DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(const Duration(days: 1));
    }
    final lower = trimmed.toLowerCase();
    if (lower == 'now' || lower == 'just now') {
      return now;
    }
    if (lower == 'last week') {
      return now.subtract(const Duration(days: 7));
    }
    if (lower == 'last month') {
      return now.subtract(const Duration(days: 30));
    }
    final daysAgo = RegExp(r'^(\d+)\s+days?\s+ago$', caseSensitive: false)
        .firstMatch(trimmed);
    if (daysAgo != null) {
      final days = int.tryParse(daysAgo.group(1)!);
      if (days != null) {
        return now.subtract(Duration(days: days));
      }
    }
    final hoursAgo = RegExp(r'^(\d+)\s+hours?\s+ago$', caseSensitive: false)
        .firstMatch(trimmed);
    if (hoursAgo != null) {
      final hours = int.tryParse(hoursAgo.group(1)!);
      if (hours != null) {
        return now.subtract(Duration(hours: hours));
      }
    }
    final minutesAgo = RegExp(r'^(\d+)\s+minutes?\s+ago$', caseSensitive: false)
        .firstMatch(trimmed);
    if (minutesAgo != null) {
      final minutes = int.tryParse(minutesAgo.group(1)!);
      if (minutes != null) {
        return now.subtract(Duration(minutes: minutes));
      }
    }
    const weekdays = {
      'mon': DateTime.monday,
      'tue': DateTime.tuesday,
      'wed': DateTime.wednesday,
      'thu': DateTime.thursday,
      'fri': DateTime.friday,
      'sat': DateTime.saturday,
      'sun': DateTime.sunday,
    };
    final weekday =
        weekdays[trimmed
            .substring(0, trimmed.length.clamp(0, 3))
            .toLowerCase()];
    if (weekday != null) {
      final diff = (now.weekday - weekday) % 7;
      return DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: diff == 0 ? 7 : diff));
    }
    return null;
  }

  void _setOpenConversation(String? handle) {
    if (_openConversationHandle == handle) {
      return;
    }
    setState(() {
      _openConversationHandle = handle;
      _openCategoryType = null;
    });
  }

  void _setOpenCategory(MessageCategoryType? type) {
    if (_openCategoryType == type) {
      return;
    }
    setState(() {
      _openCategoryType = type;
      _openConversationHandle = null;
    });
  }

  MessageConversationData? _findConversation(String handle) {
    for (final item in _conversations) {
      if (item.handle == handle) {
        return item;
      }
    }
    return null;
  }

  Future<void> _togglePinned(String handle) async {
    final target = _findConversation(handle);
    if (_usesRemoteData && target?.conversationId != null) {
      try {
        await MessageApiService.instance.updateConversationPin(
          target!.conversationId!,
          isPinned: !target.isPinned,
        );
      } catch (e) {
        // 接口失败时提示用户并不更新本地状态
        Get.snackbar('Error', e.toString());
        return;
      }
    }
    setState(() {
      _conversations = _conversations
          .map(
            (item) => item.handle == handle
                ? item.copyWith(isPinned: !item.isPinned)
                : item,
          )
          .toList();
      _sortConversations();
      _openConversationHandle = null;
    });
  }

  Future<void> _toggleMuted(String handle) async {
    final target = _findConversation(handle);
    if (_usesRemoteData && target?.conversationId != null) {
      try {
        await MessageApiService.instance.updateConversationMute(
          target!.conversationId!,
          isMuted: !target.isMuted,
        );
      } catch (e) {
        // 接口失败时提示用户并不更新本地状态
        Get.snackbar('Error', e.toString());
        return;
      }
    }
    setState(() {
      _conversations = _conversations
          .map(
            (item) => item.handle == handle
                ? item.copyWith(isMuted: !item.isMuted)
                : item,
          )
          .toList();
      _openConversationHandle = null;
    });
  }

  Future<void> _deleteConversation(String handle) async {
    final target = _findConversation(handle);
    if (_usesRemoteData && target?.conversationId != null) {
      try {
        await MessageApiService.instance.deleteConversation(
          target!.conversationId!,
        );
      } catch (e) {
        // 接口失败时提示用户并不更新本地状态
        Get.snackbar('Error', e.toString());
        return;
      }
    }
    setState(() {
      _conversations.removeWhere((item) => item.handle == handle);
      _openConversationHandle = null;
    });
  }

  int? _notifyTypeForCategory(MessageCategoryType type) {
    switch (type) {
      case MessageCategoryType.orders:
        return 6;
      case MessageCategoryType.activity:
        return 7;
      case MessageCategoryType.system:
        return 5;
      case MessageCategoryType.strangers:
        return null;
    }
  }

  Future<void> _toggleCategoryPinned(MessageCategoryType type) async {
    final notifyType = _notifyTypeForCategory(type);
    final currentCategory = _categories.firstWhere((item) => item.type == type);
    final targetPinned = !currentCategory.isPinned;
    if (type == MessageCategoryType.strangers) {
      try {
        await MessageApiService.instance.updateStrangerBoxPin(
          isPinned: targetPinned,
        );
      } catch (e) {
        // 接口失败时提示用户并不更新本地状态
        Get.snackbar('Error', e.toString());
        return;
      }
    } else if (notifyType != null) {
      try {
        await MessageApiService.instance.updateNotifyBoxPin(
          notifyType,
          isPinned: targetPinned,
        );
      } catch (e) {
        // 接口失败时提示用户并不更新本地状态
        Get.snackbar('Error', e.toString());
        return;
      }
    }
    setState(() {
      _categories = _categories
          .map(
            (item) => item.type == type
                ? item.copyWith(isPinned: targetPinned)
                : item,
          )
          .toList();
      _sortCategories();
      _openCategoryType = null;
    });
  }

  Future<void> _toggleCategoryMuted(MessageCategoryType type) async {
    final notifyType = _notifyTypeForCategory(type);
    final currentCategory = _categories.firstWhere((item) => item.type == type);
    final targetMuted = !currentCategory.isMuted;
    if (type == MessageCategoryType.strangers) {
      try {
        await MessageApiService.instance.updateStrangerBoxMute(
          isMuted: targetMuted,
        );
      } catch (e) {
        // 接口失败时提示用户并不更新本地状态
        Get.snackbar('Error', e.toString());
        return;
      }
    } else if (notifyType != null) {
      try {
        await MessageApiService.instance.updateNotifyBoxMute(
          notifyType,
          isMuted: targetMuted,
        );
      } catch (e) {
        // 接口失败时提示用户并不更新本地状态
        Get.snackbar('Error', e.toString());
        return;
      }
    }
    setState(() {
      _categories = _categories
          .map(
            (item) =>
                item.type == type ? item.copyWith(isMuted: targetMuted) : item,
          )
          .toList();
      _openCategoryType = null;
    });
  }

  Future<void> _deleteCategory(MessageCategoryType type) async {
    final notifyType = _notifyTypeForCategory(type);
    if (type == MessageCategoryType.strangers) {
      try {
        await MessageApiService.instance.deleteStrangerBox();
      } catch (e) {
        // 接口失败时提示用户并不更新本地状态
        Get.snackbar('Error', e.toString());
        return;
      }
    } else if (notifyType != null) {
      try {
        await MessageApiService.instance.deleteNotifyBox(notifyType);
      } catch (e) {
        // 接口失败时提示用户并不更新本地状态
        Get.snackbar('Error', e.toString());
        return;
      }
    }
    setState(() {
      _categories = _categories.where((item) => item.type != type).toList();
      _openCategoryType = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isInitialLoading =
        _isLoading && _categories.isEmpty && _conversations.isEmpty;
    return Scaffold(
      backgroundColor: _pageBackgroundColor,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            Container(
              height: MessagePageStyles.headerHeight,
              color: _surfaceColor,
              child: Stack(
                children: [
                  Positioned(
                    top: MessagePageStyles.headerTitleTop,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Text(
                        'Notification',
                        style: MessagePageStyles.pageTitle,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: MessagePageStyles.headerActionTop,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        _clearUnread();
                      },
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
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  if (isInitialLoading)
                    const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    RefreshIndicator(
                      onRefresh: _loadInbox,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 14, 0, 118),
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        children: [
                          _MessageShortcuts(
                            unreadSummary: _unreadSummary,
                            onDetailReturn: () => reloadInbox(),
                          ),
                          const SizedBox(height: 10),
                          ..._categories.map(
                            (item) => _NotificationOverviewTile(
                              data: item,
                              isOpen: _openCategoryType == item.type,
                              maxOffset: _swipeMaxOffset,
                              onOpen: () => _setOpenCategory(item.type),
                              onClose: () => _setOpenCategory(null),
                              onTap: () {
                                Get.to(
                                  () => MessageNotificationPage(
                                    category: item,
                                    conversations:
                                        item.type ==
                                            MessageCategoryType.strangers
                                        ? _strangerConversations
                                        : _conversations,
                                  ),
                                );
                              },
                              onPin: () => _toggleCategoryPinned(item.type),
                              onMute: () => _toggleCategoryMuted(item.type),
                              onDelete: () => _deleteCategory(item.type),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Padding(
                            padding: EdgeInsets.only(left: 6),
                            child: Text(
                              'Recent Chats',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: _messageSecondaryTextColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Column(
                            children: List.generate(_conversations.length, (
                              index,
                            ) {
                              final MessageConversationData item =
                                  _conversations[index];
                              return _ConversationTile(
                                key: ValueKey(item.handle),
                                data: item,
                                isOpen:
                                    _openConversationHandle == item.handle,
                                maxOffset: _swipeMaxOffset,
                                onOpen: () =>
                                    _setOpenConversation(item.handle),
                                onClose: () => _setOpenConversation(null),
                                onTap: () async {
                                  await Get.to(
                                    () => MessageChatPage(conversation: item),
                                  );
                                  if (!mounted) return;
                                  await _loadInbox(silent: true);
                                },
                                onPin: () => _togglePinned(item.handle),
                                onMute: () => _toggleMuted(item.handle),
                                onDelete: () =>
                                    _deleteConversation(item.handle),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  if (_isLoading && !isInitialLoading)
                    Positioned(
                      top: 8,
                      right: 20,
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
}

class _MessageShortcuts extends StatelessWidget {
  const _MessageShortcuts({
    required this.unreadSummary,
    required this.onDetailReturn,
  });

  final MessageUnreadSummary unreadSummary;
  final VoidCallback onDetailReturn;

  @override
  Widget build(BuildContext context) {
    final items =
        <
          ({
            String svgAsset,
            String label,
            double centerX,
            double width,
            int unreadCount,
            VoidCallback onTap,
          })
        >[
          (
            svgAsset: 'assets/images/figma_sync/msg_shortcut_likes.svg',
            label: 'Likes & Saves',
            centerX: 82,
            width: 72,
            unreadCount: unreadSummary.likeAndSaveUnreadCount,
            onTap: () async {
              await Get.to(() => const MessageLikesSavesPage());
              onDetailReturn();
            },
          ),
          (
            svgAsset: 'assets/images/figma_sync/msg_shortcut_comments.svg',
            label: 'Comments & @',
            centerX: 188,
            width: 80,
            unreadCount: unreadSummary.commentUnreadCount,
            onTap: () async {
              await Get.to(() => const MessageCommentsPage());
              onDetailReturn();
            },
          ),
          (
            svgAsset: 'assets/images/figma_sync/msg_shortcut_follows.svg',
            label: 'Follows',
            centerX: 294,
            width: 46,
            unreadCount: unreadSummary.followUnreadCount,
            onTap: () async {
              await Get.to(() => const MessageFollowsPage());
              onDetailReturn();
            },
          ),
        ];

    return SizedBox(
      height: 67,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = MediaQuery.sizeOf(context).width;
          final horizontalScale = screenWidth / 375;
          final listLeftPadding = screenWidth - constraints.maxWidth;
          return Stack(
            clipBehavior: Clip.none,
            children: items
                .map(
                  (item) => Positioned(
                    left:
                        item.centerX * horizontalScale -
                        item.width / 2 -
                        listLeftPadding,
                    top: 0,
                    width: item.width,
                    child: GestureDetector(
                      onTap: item.onTap,
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              SvgPicture.asset(
                                item.svgAsset,
                                width: 46,
                                height: 46,
                              ),
                              if (item.unreadCount > 0)
                                Positioned(
                                  top: -1,
                                  right: -1,
                                  child: _ShortcutUnreadBadge(
                                    count: item.unreadCount,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: item.width,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                item.label,
                                maxLines: 1,
                                softWrap: false,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  height: 16.5 / 11,
                                  color: _messageSecondaryTextColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}

class _NotificationOverviewTile extends StatelessWidget {
  const _NotificationOverviewTile({
    required this.data,
    required this.onTap,
    required this.isOpen,
    required this.maxOffset,
    required this.onOpen,
    required this.onClose,
    required this.onPin,
    required this.onMute,
    required this.onDelete,
  });

  final MessageCategoryData data;
  final VoidCallback onTap;
  final bool isOpen;
  final double maxOffset;
  final VoidCallback onOpen;
  final VoidCallback onClose;
  final VoidCallback onPin;
  final VoidCallback onMute;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final previewTitle = data.previewTitle ?? data.title;
    final previewDescription = data.previewDescription ?? data.description;
    return _CategorySwipeTile(
      data: data,
      isOpen: isOpen,
      maxOffset: maxOffset,
      onOpen: onOpen,
      onClose: onClose,
      onTap: onTap,
      onPin: onPin,
      onMute: onMute,
      onDelete: onDelete,
      previewTitle: previewTitle,
      previewDescription: previewDescription,
    );
  }
}

class _CategorySwipeTile extends StatefulWidget {
  const _CategorySwipeTile({
    required this.data,
    required this.isOpen,
    required this.maxOffset,
    required this.onOpen,
    required this.onClose,
    required this.onTap,
    required this.onPin,
    required this.onMute,
    required this.onDelete,
    required this.previewTitle,
    required this.previewDescription,
  });

  final MessageCategoryData data;
  final bool isOpen;
  final double maxOffset;
  final VoidCallback onOpen;
  final VoidCallback onClose;
  final VoidCallback onTap;
  final VoidCallback onPin;
  final VoidCallback onMute;
  final VoidCallback onDelete;
  final String previewTitle;
  final String previewDescription;

  @override
  State<_CategorySwipeTile> createState() => _CategorySwipeTileState();
}

class _CategorySwipeTileState extends State<_CategorySwipeTile> {
  double _offset = 0;

  @override
  void didUpdateWidget(covariant _CategorySwipeTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen != oldWidget.isOpen) {
      _offset = widget.isOpen ? widget.maxOffset : 0;
    }
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      _offset = (_offset - details.delta.dx).clamp(0.0, widget.maxOffset);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    final bool shouldOpen = details.primaryVelocity == null
        ? _offset > widget.maxOffset / 2
        : details.primaryVelocity! < -200 || _offset > widget.maxOffset / 2;
    if (shouldOpen) {
      widget.onOpen();
      setState(() {
        _offset = widget.maxOffset;
      });
    } else {
      widget.onClose();
      setState(() {
        _offset = 0;
      });
    }
  }

  void _handleTap() {
    if (_offset > 0) {
      widget.onClose();
      setState(() {
        _offset = 0;
      });
      return;
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MessagePageStyles.listItemHeight,
      child: Stack(
        children: [
          Positioned.fill(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _SwipeActionButton(
                  width: MessagesPageState._swipeActionWidth,
                  backgroundColor: const Color(0xFFFF8A22),
                  label: widget.data.isPinned ? 'Unpin' : 'Pin',
                  onTap: widget.onPin,
                ),
                _SwipeActionButton(
                  width: MessagesPageState._swipeActionWidth,
                  backgroundColor: const Color(0xFF9A9AA0),
                  label: widget.data.isMuted ? 'Unmute' : 'Mute',
                  onTap: widget.onMute,
                ),
                _SwipeActionButton(
                  width: MessagesPageState._swipeActionWidth,
                  backgroundColor: const Color(0xFFFF3B30),
                  label: 'Delete',
                  onTap: widget.onDelete,
                ),
              ],
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(-_offset, 0, 0),
            child: Material(
              color: Colors.transparent,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: _handleDragUpdate,
                onHorizontalDragEnd: _handleDragEnd,
                child: InkWell(
                  onTap: _handleTap,
                  child: Container(
                    height: MessagePageStyles.listItemHeight,
                    color: MessagesPageState._pageBackgroundColor,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        _CategoryIconBadge(data: widget.data),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      widget.previewTitle,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: _messagePrimaryTextColor,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    widget.data.previewTimeLabel ?? '',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _messageSecondaryTextColor,
                                    ),
                                  ),
                                  if (widget.data.isPinned) ...[
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.push_pin_rounded,
                                      size: 14,
                                      color: Color(0xFFFF8D28),
                                    ),
                                  ],
                                  if (widget.data.isMuted) ...[
                                    const SizedBox(width: 6),
                                    SvgPicture.asset(
                                      'assets/images/message_mute.svg',
                                      width: 12,
                                      height: 12,
                                      colorFilter: ColorFilter.mode(
                                        AppColor.textMuted,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                widget.previewDescription,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _messageSecondaryTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryIconBadge extends StatelessWidget {
  const _CategoryIconBadge({required this.data});

  final MessageCategoryData data;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(width: 50, height: 50, child: _buildIcon()),
        if (data.unreadCount > 0)
          Positioned(top: -1, right: -1, child: _UnreadDot(size: 14)),
      ],
    );
  }

  Widget _buildIcon() {
    switch (data.type) {
      case MessageCategoryType.orders:
        return const _MessageGlyphSvgAsset(
          assetPath: 'assets/images/figma_sync/msg_order.svg',
          width: 50,
          height: 50,
        );
      case MessageCategoryType.activity:
        return const _MessageGlyphSvgAsset(
          assetPath: 'assets/images/figma_sync/msg_activity.svg',
          width: 50,
          height: 50,
        );
      case MessageCategoryType.system:
        return const _MessageGlyphSvgAsset(
          assetPath: 'assets/images/figma_sync/msg_system.svg',
          width: 50,
          height: 50,
        );
      case MessageCategoryType.strangers:
        return const _MessageGlyphSvgAsset(
          assetPath: 'assets/images/figma_sync/msg_stranger.svg',
          width: 50,
          height: 50,
        );
    }
  }
}

class _MessageGlyphSvgAsset extends StatelessWidget {
  const _MessageGlyphSvgAsset({
    required this.assetPath,
    required this.width,
    required this.height,
  });

  final String assetPath;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      assetPath,
      width: width,
      height: height,
      fit: BoxFit.contain,
    );
  }
}

class _ConversationTile extends StatefulWidget {
  const _ConversationTile({
    super.key,
    required this.data,
    required this.isOpen,
    required this.maxOffset,
    required this.onOpen,
    required this.onClose,
    required this.onTap,
    required this.onPin,
    required this.onMute,
    required this.onDelete,
  });

  final MessageConversationData data;
  final bool isOpen;
  final double maxOffset;
  final VoidCallback onOpen;
  final VoidCallback onClose;
  final VoidCallback onTap;
  final VoidCallback onPin;
  final VoidCallback onMute;
  final VoidCallback onDelete;

  @override
  State<_ConversationTile> createState() => _ConversationTileState();
}

class _ConversationTileState extends State<_ConversationTile> {
  double _offset = 0;

  @override
  void didUpdateWidget(covariant _ConversationTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen != oldWidget.isOpen) {
      _offset = widget.isOpen ? widget.maxOffset : 0;
    }
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      _offset = (_offset - details.delta.dx).clamp(0.0, widget.maxOffset);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    final bool shouldOpen = details.primaryVelocity == null
        ? _offset > widget.maxOffset / 2
        : details.primaryVelocity! < -200 || _offset > widget.maxOffset / 2;
    if (shouldOpen) {
      widget.onOpen();
      setState(() {
        _offset = widget.maxOffset;
      });
    } else {
      widget.onClose();
      setState(() {
        _offset = 0;
      });
    }
  }

  void _handleTap() {
    if (_offset > 0) {
      widget.onClose();
      setState(() {
        _offset = 0;
      });
      return;
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    return SizedBox(
      height: MessagePageStyles.listItemHeight,
      child: Stack(
        children: [
          Positioned.fill(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _SwipeActionButton(
                  width: MessagesPageState._swipeActionWidth,
                  backgroundColor: const Color(0xFFFF8A22),
                  label: data.isPinned ? 'Unpin' : 'Pin',
                  onTap: widget.onPin,
                ),
                _SwipeActionButton(
                  width: MessagesPageState._swipeActionWidth,
                  backgroundColor: const Color(0xFF9A9AA0),
                  label: data.isMuted ? 'Unmute' : 'Mute',
                  onTap: widget.onMute,
                ),
                _SwipeActionButton(
                  width: MessagesPageState._swipeActionWidth,
                  backgroundColor: const Color(0xFFFF3B30),
                  label: 'Delete',
                  onTap: widget.onDelete,
                ),
              ],
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(-_offset, 0, 0),
            child: Material(
              color: Colors.transparent,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: _handleDragUpdate,
                onHorizontalDragEnd: _handleDragEnd,
                child: InkWell(
                  onTap: _handleTap,
                  child: Container(
                    height: MessagePageStyles.listItemHeight,
                    color: MessagesPageState._pageBackgroundColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: (data.peerAvatar ?? '').isEmpty
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: data.avatarColors,
                                  )
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: (data.peerAvatar ?? '').isNotEmpty
                              ? ClipOval(
                                  child: CachedNetworkImage(
                                    imageUrl: AppImageUrl.resolve(data.peerAvatar),
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: data.avatarColors,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        data.avatarLabel,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          letterSpacing: -0.2,
                                        ),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: data.avatarColors,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            data.avatarLabel,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                              letterSpacing: -0.2,
                                            ),
                                          ),
                                        ),
                                  ),
                                )
                              : Text(
                                  data.avatarLabel,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            data.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: _messagePrimaryTextColor,
                                              letterSpacing: -0.2,
                                            ),
                                          ),
                                        ),
                                        if (data.isPinned) ...[
                                          const SizedBox(width: 6),
                                          Icon(
                                            Icons.push_pin_rounded,
                                            size: 14,
                                            color: Color(0xFFFF8D28),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    data.timeLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _messageSecondaryTextColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      data.preview,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        height: 16 / 12,
                                        color: _messageSecondaryTextColor,
                                        letterSpacing: -0.1,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (data.isMuted)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: SvgPicture.asset(
                                        'assets/images/message_mute.svg',
                                        width: 12,
                                        height: 12,
                                        colorFilter: ColorFilter.mode(
                                          AppColor.textMuted,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                    ),
                                  if (data.unreadCount > 0)
                                    Container(
                                      constraints: const BoxConstraints(
                                        minWidth: 16,
                                      ),
                                      height: 16,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColor.mainColor,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        '${data.unreadCount}',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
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
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShortcutUnreadBadge extends StatelessWidget {
  const _ShortcutUnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final display = count > 99 ? '99+' : '$count';
    return Container(
      constraints: const BoxConstraints(minWidth: 16),
      height: 16,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFF3B30),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white, width: 1),
      ),
      alignment: Alignment.center,
      child: Text(
        display,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          height: 1,
        ),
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
        color: Color(0xFFFF3B30),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _SwipeActionButton extends StatelessWidget {
  const _SwipeActionButton({
    required this.width,
    required this.backgroundColor,
    required this.label,
    required this.onTap,
  });

  final double width;
  final Color backgroundColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: width,
        color: backgroundColor,
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
