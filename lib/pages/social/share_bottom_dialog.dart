import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/social_service.dart';
import 'package:eclife/pages/forum/forum_api_service.dart';
import 'package:eclife/pages/social/model/friend_model.dart';
import 'package:eclife/pages/solution/solution_publish_page.dart';
import 'package:eclife/utils/content_owner_util.dart';
import 'package:eclife/widget/SimpleCachedNetworkImage.dart';
import 'package:eclife/utils/bottom_sheet_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

/// 圆形头像 / 渠道占位图统一尺寸。
const double _kCircleImageSize = 50;
const double _kCircleImageRadius = 25;

/// 设计稿固定高度 331 的「Share to」底部弹窗。
/// 结构与 [RegionBottomSheet] 一致：根节点为固定高度 [Container]，由 [Get.bottomSheet] 承载，不占全屏。
class ShareBottomDialog extends StatefulWidget {
  const ShareBottomDialog({
    super.key,
    this.shareImageUrl,
    this.shareTitle,
    this.shareLink,
    this.msgType,
    this.refId,
    this.authorId,
    this.onEdited,
  });

  /// 当前页要分享的首图、标题、链接（例如方案详情）。
  final String? shareImageUrl;
  final String? shareTitle;
  final String? shareLink;
  final int? msgType;
  final String? refId;
  final String? authorId;
  final VoidCallback? onEdited;

  static Future<void> show({
    int? msgType,
    String? refId,
    String? shareImageUrl,
    String? shareTitle,
    String? shareLink,
    String? authorId,
    VoidCallback? onEdited,
  }) {
    return AppBottomSheet.showGet<void>(
      ShareBottomDialog(
        shareImageUrl: shareImageUrl,
        shareTitle: shareTitle,
        shareLink: shareLink,
        msgType: msgType,
        refId: refId,
        authorId: authorId,
        onEdited: onEdited,
      ),
      isScrollControlled: false,
      ignoreSafeArea: true,
    );
  }

  @override
  State<ShareBottomDialog> createState() => _ShareBottomDialogState();
}

class _ShareBottomDialogState extends State<ShareBottomDialog> {
  static const String _socialTag = 'share_bottom_social';

  late final SocialService _socialService;

  @override
  void initState() {
    super.initState();
    _socialService = Get.put(SocialService(), permanent: false);
    _socialService.getRecentFriends();
  }

  @override
  void dispose() {
    Get.delete<SocialService>(tag: _socialTag, force: true);
    super.dispose();
  }

  List<String> get _platformLabels {
    final labels = <String>['Facebook', 'X'];
    final link = widget.shareLink?.trim() ?? '';
    if (link.isNotEmpty) {
      labels.add('Copy link');
    }
    return labels;
  }

  bool get _isOwner {
    return isCurrentUserContent(authorId: widget.authorId);
  }

  Future<void> _handleEdit() async {
    if (!_isOwner) return;
    final solutionId = widget.refId?.trim() ?? '';
    if (solutionId.isEmpty) return;
    Get.back();
    final refreshed = await Get.to<bool>(
      () => SolutionPublishPage(solutionId: solutionId),
    );
    if (refreshed == true) {
      widget.onEdited?.call();
    }
  }

  Future<void> _handleDelete() async {
    if (!_isOwner) return;
    final solutionId = widget.refId?.trim() ?? '';
    if (solutionId.isEmpty) return;
    final confirmed = await _showDeleteConfirmDialog();
    if (confirmed != true) return;
    try {
      await ForumApiService.instance.deletePost(solutionId);
    } catch (error) {
      Fluttertoast.showToast(msg: error.toString());
      return;
    }
    Get.back();
    await Future<void>.delayed(Duration.zero);
    Get.back(result: kContentDeleted);
  }

  Future<bool?> _showDeleteConfirmDialog() {
    return AppBottomSheet.showGet<bool>(
      Builder(
        builder: (context) {
          return ColoredBox(
            color: AppColor.surface,
            child: SafeArea(
              top: false,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      color: AppColor.surface,
                      padding: const EdgeInsets.fromLTRB(0, 18, 0, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
              Text(
                'Delete this post?',
                style: TextStyle(fontSize: 16, color: AppColor.textPrimary),
              ),
              const SizedBox(height: 10),
              Text(
                'This action cannot be undone.',
                style: TextStyle(fontSize: 13, color: AppColor.textSecondary),
              ),
              const SizedBox(height: 18),
              Divider(height: 1, color: AppColor.border),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Get.back(result: false),
                      child: SizedBox(
                        height: 44,
                        child: Center(
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColor.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Get.back(result: true),
                      child: SizedBox(
                        height: 44,
                        child: Center(
                          child: Text(
                            'Delete',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColor.primary,
                            ),
                          ),
                        ),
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
          );
        },
      ),
      isScrollControlled: true,
      ignoreSafeArea: true,
    );
  }

  String? _platformIconAsset(String label) {
    switch (label) {
      case 'Facebook':
        return 'assets/images/forum/forum_share_facebook.svg';
      case 'X':
        return 'assets/images/forum/forum_share_x.svg';
      case 'Copy link':
        return 'assets/images/forum/forum_share_copy.svg';
      default:
        return null;
    }
  }

  Future<void> _onPlatformTap(String label) async {
    final url = widget.shareImageUrl ?? '';
    final title = widget.shareTitle ?? '';
    final link = widget.shareLink ?? '';
    switch (label) {
      case 'Facebook':
        Get.back();
        await _socialService.shareSolutionToFacebook(url, title, link);
        break;
      case 'X':
        Get.back();
        await _socialService.shareSolutionToX(url, title, link);
        break;
      case 'Copy link':
        final trimmedLink = widget.shareLink?.trim() ?? '';
        if (trimmedLink.isEmpty) return;
        await Clipboard.setData(ClipboardData(text: trimmedLink));
        Get.back();
        Fluttertoast.showToast(msg: 'Link copied');
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      height: 331 + bottomInset,
      decoration: const BoxDecoration(
        color: Color(0xffF6F6F6),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          const Text(
            'Share to',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xff191919),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: Obx(() {
              final friends = _socialService.recentFriends;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 1 + friends.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _FriendsShortcutCell(
                      onTap: () {_socialService.showMyFriendsBottomSheet(
                        widget.msgType, widget.refId, widget.shareImageUrl, widget.shareTitle, widget.shareLink);},
                    );
                  }
                  return _RecentFriendCell(friend: friends[index - 1], onTap: () {
                    _socialService.sendMessage(friends[index - 1].conversationId ?? 0, friends[index - 1].peerConsumerId ?? 0, widget.shareTitle ?? '', widget.msgType ?? 1, widget.refId ?? '', widget.shareImageUrl ?? '');
                  });
                },
              );
            }),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _platformLabels.length +
                  (_isOwner ? 2 : 0),
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                if (index < _platformLabels.length) {
                  final label = _platformLabels[index];
                  final asset = _platformIconAsset(label);
                  if (asset == null) {
                    return const SizedBox.shrink();
                  }
                  return _ShareIconActionCell(
                    label: label,
                    iconAsset: asset,
                    onTap: () => _onPlatformTap(label),
                  );
                }
                if (index == _platformLabels.length) {
                  return _ShareIconActionCell(
                    label: 'Edit',
                    iconAsset: 'assets/images/forum/forum_share_edit.svg',
                    onTap: _handleEdit,
                  );
                }
                return _ShareIconActionCell(
                  label: 'Delete',
                  iconAsset: 'assets/images/forum/forum_share_delete.svg',
                  onTap: _handleDelete,
                );
              },
            ),
          ),
          H(10),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Get.back(),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  alignment: Alignment.center,
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xff191919),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}

/// 第一格：Friends + 橙色分享图标
class _FriendsShortcutCell extends StatelessWidget {
  const _FriendsShortcutCell({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 58,
        height: 80,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _kCircleImageSize,
              height: _kCircleImageSize,
              decoration: const BoxDecoration(
                color: Color(0xffE45B3A),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.share_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 6),
            const Text(
              'Friends',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Color(0xff191919)),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentFriendCell extends StatelessWidget {
  const _RecentFriendCell({required this.friend, required this.onTap});

  final ImRecentFriendVO friend;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = friend.peerNickname ?? '';
    return GestureDetector(onTap: () {
      onTap();
    }, child: SizedBox(
      width: 58,
      height: 80,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SimpleCachedNetworkImage(
            width: _kCircleImageSize,
            height: _kCircleImageSize,
            imageUrl: friend.peerAvatar,
            radius: _kCircleImageRadius,
          ),
          const SizedBox(height: 6),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Color(0xff191919)),
          ),
        ],
      ),
    ));
  }
}

/// 第二行统一：50×50 图标 + 文案，与论坛分享弹窗 [_ForumSocialAction] 一致。
class _ShareIconActionCell extends StatelessWidget {
  const _ShareIconActionCell({
    required this.label,
    required this.iconAsset,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 58,
        height: 80,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: _kCircleImageSize,
              height: _kCircleImageSize,
              child: SvgPicture.asset(
                iconAsset,
                width: _kCircleImageSize,
                height: _kCircleImageSize,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: Color(0xff191919)),
            ),
          ],
        ),
      ),
    );
  }
}
