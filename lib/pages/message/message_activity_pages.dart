import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/common/App.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/pages/forum/forum_page.dart';
import 'package:eclife/pages/message/message_api_service.dart';
import 'package:eclife/pages/message/message_models.dart';
import 'package:eclife/pages/message/message_page_styles.dart';
import 'package:eclife/pages/solution/solution_detail_page.dart';
import 'package:eclife/widget/app_back_icon.dart';

enum ActivityFeedType { likes, comments, follows }

class MessageLikesSavesPage extends StatelessWidget {
  const MessageLikesSavesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _ActivityFeedPage(
      title: 'Likes & Saves',
      type: ActivityFeedType.likes,
      items: const [],
    );
  }
}

class MessageCommentsPage extends StatelessWidget {
  const MessageCommentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _ActivityFeedPage(
      title: 'Comments',
      type: ActivityFeedType.comments,
      items: const [],
    );
  }
}

class MessageFollowsPage extends StatelessWidget {
  const MessageFollowsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _ActivityFeedPage(
      title: 'Follows',
      type: ActivityFeedType.follows,
      items: const [],
    );
  }
}

class _ActivityFeedPage extends StatefulWidget {
  const _ActivityFeedPage({
    required this.title,
    required this.type,
    required this.items,
  });

  final String title;
  final ActivityFeedType type;
  final List<_ActivityFeedItem> items;

  @override
  State<_ActivityFeedPage> createState() => _ActivityFeedPageState();
}

class _ActivityFeedPageState extends State<_ActivityFeedPage> {
  late List<_ActivityFeedItem> _items;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _items = List<_ActivityFeedItem>.from(widget.items);
    if (App.isLogin()) {
      _loadRemoteItems();
    }
  }

  Future<void> _loadRemoteItems() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final dimension = switch (widget.type) {
        ActivityFeedType.likes => 'likeAndSave',
        ActivityFeedType.comments => 'comment',
        ActivityFeedType.follows => 'follow',
      };
      final data = await MessageApiService.instance.fetchConsumerNotifyFeed(
        dimension: dimension,
      );
      if (!mounted) return;
      setState(() {
        _items = data.map(_mapNotifyItem).toList(growable: false);
      });
      // 对于 Follows 页面，后端 followedByMe 字段可能不准确，
      // 需要通过关系状态接口逐个校正真实关注状态
      if (widget.type == ActivityFeedType.follows) {
        _refreshFollowStates();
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

  /// 通过 /app/rel/{userId}/state 接口校正每个用户的真实关注状态
  Future<void> _refreshFollowStates() async {
    final items = List<_ActivityFeedItem>.from(_items);
    // 并发查询所有用户的关注状态
    final futures = <int, Future<bool>>{};
    for (int i = 0; i < items.length; i++) {
      final senderId = items[i].senderId;
      if (senderId == null || senderId.isEmpty) continue;
      final senderIdInt = int.tryParse(senderId);
      if (senderIdInt == null) continue;
      futures[i] = MessageApiService.instance
          .fetchRelationState(senderIdInt)
          .catchError((_) => items[i].isFollowing ?? false);
    }
    if (futures.isEmpty) return;
    final results = await Future.wait(
      futures.entries.map((e) async => MapEntry(e.key, await e.value)),
    );
    if (!mounted) return;
    bool changed = false;
    for (final entry in results) {
      final i = entry.key;
      final isFollowing = entry.value;
      if (isFollowing != (items[i].isFollowing ?? false)) {
        items[i] = items[i].copyWith(isFollowing: isFollowing);
        changed = true;
      }
    }
    if (changed) {
      setState(() {
        _items = items;
      });
    }
  }

  /// 点击单条通知时标记为已读
  Future<void> _markItemAsRead(int index) async {
    final item = _items[index];
    if (!item.showUnread || item.id == null) return;

    setState(() {
      _items[index] = _items[index].copyWith(showUnread: false);
    });
    try {
      await MessageApiService.instance.markConsumerNotifyRead(
        ids: [item.id!],
        category: _readCategoryByType(widget.type),
      );
    } catch (_) {
      // 保持本地已读状态，避免重复触发
    }
  }

  /// 右上角按钮：标记当前类型全部通知为已读
  Future<void> _clearUnread() async {
    final hasUnread = _items.any((item) => item.showUnread);
    if (!hasUnread) return;

    try {
      await MessageApiService.instance.markConsumerNotifyRead(
        ids: const [],
        category: _readCategoryByType(widget.type),
      );
    } catch (_) {
      // Keep local clear behavior even if the API call fails.
    }
    setState(() {
      _items = _items
          .map((item) => item.copyWith(showUnread: false))
          .toList(growable: false);
    });
  }

  Future<void> _toggleFollow(int index) async {
    final item = _items[index];
    final senderId = item.senderId;
    if (senderId == null || senderId.isEmpty) return;

    final nextFollow = !(item.isFollowing ?? false);
    // 先乐观更新UI
    setState(() {
      _items[index] = _items[index].copyWith(isFollowing: nextFollow);
    });
    try {
      if (nextFollow) {
        await MessageApiService.instance.followUser(senderId);
      } else {
        await MessageApiService.instance.unfollowUser(senderId);
      }
    } catch (e) {
      // 失败时回滚UI
      if (mounted) {
        setState(() {
          _items[index] = _items[index].copyWith(isFollowing: !nextFollow);
        });
        Get.snackbar('Error', e.toString());
      }
    }
  }

  _ActivityFeedItem _mapNotifyItem(MessageNotificationData item) {
    final displayName = item.title
        .split(' ')
        .firstWhere((part) => part.trim().isNotEmpty, orElse: () => item.title);
    // 清理引用内容中的@提及格式：@[name](uid:xxx) → @name
    final rawBody = item.body;
    final cleanBody = rawBody.isEmpty
        ? null
        : rawBody.replaceAllMapped(
            RegExp(r'@\[([^\]]+)\]\(uid:\d+\)'),
            (match) => '@${match.group(1)}',
          );
    return _ActivityFeedItem(
      id: item.id,
      categoryCode: item.categoryCode,
      senderId: item.senderId,
      targetId: item.targetId,
      targetType: item.targetType,
      targetThumbUrl: item.targetThumbUrl,
      name: displayName,
      meta: item.actionText?.isNotEmpty == true ? item.actionText! : item.title,
      timeLabel: item.timeLabel,
      avatarColors:
          item.avatarColors ?? const [Color(0xFFD8BCA6), Color(0xFF9E6D53)],
      avatarUrl: item.avatarUrl,
      excerpt: cleanBody,
      showUnread: item.unread,
      isFollowing: widget.type == ActivityFeedType.follows
          ? item.isFollowing
          : null,
    );
  }

  int _readCategoryByType(ActivityFeedType type) {
    switch (type) {
      case ActivityFeedType.likes:
        return 1;
      case ActivityFeedType.comments:
        return 2;
      case ActivityFeedType.follows:
        return 3;
    }
  }

  /// 根据通知类型跳转到对应详情页
  void _navigateByNotification(_ActivityFeedItem item) {
    final targetType = (item.targetType ?? '').toUpperCase();
    final targetId = item.targetId?.trim() ?? '';
    final senderId = item.senderId?.trim() ?? '';

    // Follows 类型：跳转到用户主页
    if (widget.type == ActivityFeedType.follows) {
      if (senderId.isNotEmpty) {
        Get.to(() => ForumUserProfilePage(userId: senderId));
      }
      return;
    }

    // 根据 targetType 跳转
    switch (targetType) {
      case 'POST':
      case 'COMMENT': // 评论类通知跳转到帖子详情
        if (targetId.isNotEmpty) {
          openForumPostById(targetId);
        }
        break;
      case 'SOLUTION':
        if (targetId.isNotEmpty) {
          Get.to(() => SolutionDetailPage(solutionId: targetId));
        }
        break;
      case 'USER':
        final userId = targetId.isNotEmpty ? targetId : senderId;
        if (userId.isNotEmpty) {
          Get.to(() => ForumUserProfilePage(userId: userId));
        }
        break;
      default:
        // 默认跳转到发送者的用户主页
        if (senderId.isNotEmpty) {
          Get.to(() => ForumUserProfilePage(userId: senderId));
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MessagePageStyles.activityPageBackground,
      body: ColoredBox(
        color: MessagePageStyles.activityPageBackground,
        child: SafeArea(
          top: false,
          bottom: false,
          child: Column(
            children: [
              _ActivityHeader(
                title: widget.title,
                onClear: () {
                  _clearUnread();
                },
              ),
              Expanded(
                child: ColoredBox(
                  color: MessagePageStyles.activityPageBackground,
                  child: Stack(
                    children: [
                      _items.isEmpty
                          ? Center(
                              child: Text(
                                'No notifications yet',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.textMuted,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _items.length,
                              padding: const EdgeInsets.only(bottom: 24),
                              itemBuilder: (context, index) {
                                final item = _items[index];
                                return _ActivityRow(
                                  item: item,
                                  type: widget.type,
                                  onTap: () {
                                    _markItemAsRead(index);
                                    _navigateByNotification(item);
                                  },
                                  onFollowTap: item.isFollowing == null
                                      ? null
                                      : () => _toggleFollow(index),
                                );
                              },
                              separatorBuilder: (context, index) => Padding(
                                padding: EdgeInsets.only(left: 62),
                                child: Divider(
                                  height: 1,
                                  color: AppColor.divider,
                                ),
                              ),
                            ),
                      if (_isLoading)
                        const Positioned(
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityHeader extends StatelessWidget {
  const _ActivityHeader({required this.title, required this.onClear});

  final String title;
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
            left: 56,
            right: 56,
            top: MessagePageStyles.headerTitleTop,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: MessagePageStyles.pageTitle,
            ),
          ),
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

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.item,
    required this.type,
    required this.onTap,
    this.onFollowTap,
  });

  final _ActivityFeedItem item;
  final ActivityFeedType type;
  final VoidCallback onTap;
  final VoidCallback? onFollowTap;

  @override
  Widget build(BuildContext context) {
    final bool isFollows = type == ActivityFeedType.follows;
    final bool isComments = type == ActivityFeedType.comments;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: isFollows
                ? const EdgeInsets.symmetric(horizontal: 12, vertical: 15)
                : const EdgeInsets.fromLTRB(12, 17, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 左侧头像 + 未读红点（Figma 187:1573 / 192:2112）
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _buildAvatar(isFollows),
                    if (item.showUnread)
                      Positioned(
                        top: 2,
                        left: isFollows ? 40.4 : 30.4,
                        child: const _ActivityUnreadDot(),
                      ),
                  ],
                ),
                SizedBox(width: isFollows ? 10 : 10),
                // 中间内容区
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: isFollows
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.start,
                    children: [
                      // 第一行：用户名
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // 第二行：动作文本 + 时间
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.meta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF777777),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item.timeLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF777777),
                            ),
                          ),
                        ],
                      ),
                      // 第三行：引用内容（评论内容或被点赞的内容标题）
                      if (item.excerpt != null && item.excerpt!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          '"${item.excerpt!}"',
                          maxLines: isComments ? 3 : 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF777777),
                            height: isComments ? 16 / 12 : 1.2,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // 右侧：Follows显示按钮，其他显示缩略图
                if (isFollows)
                  GestureDetector(
                    onTap: onFollowTap,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 71,
                      height: 22,
                      decoration: BoxDecoration(
                        color: (item.isFollowing ?? false)
                            ? const Color(0x33E45B3A)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: AppColor.mainColor,
                          width: 0.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        (item.isFollowing ?? false) ? 'Following' : 'Follow',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.mainColor,
                        ),
                      ),
                    ),
                  )
                else
                  _buildTargetThumb(),
              ],
            ),
          ),
          // 底部分隔线（从头像右侧开始）
          Padding(
            padding: EdgeInsets.only(left: isFollows ? 72 : 62, right: 12),
            child: Divider(height: 1, thickness: 0.5, color: AppColor.divider),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(bool isFollows) {
    final size = isFollows ? 50.0 : 40.0;
    if (item.avatarUrl != null && item.avatarUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          item.avatarUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildAvatarFallback(size),
        ),
      );
    }
    return _buildAvatarFallback(size);
  }

  Widget _buildAvatarFallback(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: item.avatarColors,
        ),
      ),
    );
  }

  Widget _buildTargetThumb() {
    final thumbUrl = item.targetThumbUrl;
    if (thumbUrl != null && thumbUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.network(
          thumbUrl,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColor.surfaceMuted,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      );
    }
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: AppColor.surfaceMuted,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _ActivityFeedItem {
  const _ActivityFeedItem({
    this.id,
    this.categoryCode,
    this.senderId,
    this.targetId,
    this.targetType,
    this.targetThumbUrl,
    required this.name,
    required this.meta,
    required this.timeLabel,
    required this.avatarColors,
    this.avatarUrl,
    this.excerpt,
    this.showUnread = false,
    this.isFollowing,
  });

  final String? id;
  final int? categoryCode;
  final String? senderId;
  final String? targetId;
  final String? targetType;
  final String? targetThumbUrl;
  final String name;
  final String meta;
  final String timeLabel;
  final List<Color> avatarColors;
  final String? avatarUrl;
  final String? excerpt;
  final bool showUnread;
  final bool? isFollowing;

  _ActivityFeedItem copyWith({bool? showUnread, bool? isFollowing}) {
    return _ActivityFeedItem(
      id: id,
      categoryCode: categoryCode,
      senderId: senderId,
      targetId: targetId,
      targetType: targetType,
      targetThumbUrl: targetThumbUrl,
      name: name,
      meta: meta,
      timeLabel: timeLabel,
      avatarColors: avatarColors,
      avatarUrl: avatarUrl,
      excerpt: excerpt,
      showUnread: showUnread ?? this.showUnread,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }
}

/// 活动通知未读红点：8px 实心圆 + 1px 白描边，贴头像右缘（见 Figma 192:2112）
class _ActivityUnreadDot extends StatelessWidget {
  const _ActivityUnreadDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: const Color(0xFFFF3B30),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1),
      ),
    );
  }
}
