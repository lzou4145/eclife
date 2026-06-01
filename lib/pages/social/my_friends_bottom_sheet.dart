import 'dart:async';

import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/social_service.dart';
import 'package:eclife/pages/social/model/friend_model.dart';
import 'package:eclife/widget/SimpleCachedNetworkImage.dart';
import 'package:eclife/widget/SimpleTextField.dart';
import 'package:eclife/utils/bottom_sheet_util.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// 设计稿固定高度的「Friends」底部弹窗。
/// 结构与 [ShareBottomDialog] 一致：根节点为固定高度 [Container]，由 [Get.bottomSheet] 承载。
class MyFriendsBottomSheet extends StatefulWidget {
  const MyFriendsBottomSheet({super.key, this.onSelect});

  final Future<void> Function(ImRecentFriendVO friend)? onSelect;

  static const double sheetHeight = 480;

  static Future<void> show({
    Future<void> Function(ImRecentFriendVO friend)? onSelect,
  }) {
    return AppBottomSheet.showGet<void>(
      MyFriendsBottomSheet(onSelect: onSelect),
      isScrollControlled: false,
      bottomSafeAreaColor: AppColor.pageBackground,
    );
  }

  @override
  State<MyFriendsBottomSheet> createState() => _MyFriendsBottomSheetState();
}

class _MyFriendsBottomSheetState extends State<MyFriendsBottomSheet> {
  static const String _socialTag = 'my_friends_bottom_sheet';

  final TextEditingController _searchController = TextEditingController();
  late final SocialService _socialService;
  String _keyword = '';

  @override
  void initState() {
    super.initState();
    _socialService = Get.put(
      SocialService(),
      tag: _socialTag,
      permanent: false,
    );
    _socialService.getConversationFriends();
  }

  @override
  void dispose() {
    _searchController.dispose();
    Get.delete<SocialService>(tag: _socialTag, force: true);
    super.dispose();
  }

  void _onSearchChanged(String keyword) {
    setState(() => _keyword = keyword.trim());
  }

  List<ImRecentFriendVO> _filteredFriends(List<ImRecentFriendVO> all) {
    if (_keyword.isEmpty) return all;
    final query = _keyword.toLowerCase();
    return all
        .where((f) => (f.peerNickname ?? '').toLowerCase().contains(query))
        .toList();
  }

  Future<void> _onSendTap(ImRecentFriendVO friend) async {
    final onSelect = widget.onSelect;
    if (onSelect == null) return;
    await onSelect(friend);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MyFriendsBottomSheet.sheetHeight,
      decoration: BoxDecoration(
        color: AppColor.pageBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 32,
                alignment: Alignment.centerLeft,
                child: SimpleTextField(
                  editingController: _searchController,
                  hint: 'Search',
                  fontSize: 12,
                  fontColor: AppColor.textSecondary,
                  fontWeight: FontWeight.w400,
                  onChanged: _onSearchChanged,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Obx(() {
              final all = _socialService.conversationFriends;
              if (all.isEmpty) {
                return Center(
                  child: Text(
                    'No friends yet',
                    style: TextStyle(fontSize: 13, color: AppColor.textMuted),
                  ),
                );
              }
              final friends = _filteredFriends(all);
              if (friends.isEmpty) {
                return Center(
                  child: Text(
                    'No result found',
                    style: TextStyle(fontSize: 13, color: AppColor.textMuted),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: friends.length,
                separatorBuilder: (_, _) => PD(12 + 36 + 10, 0),
                itemBuilder: (context, index) {
                  return _FriendItem(
                    friend: friends[index],
                    onSend: () => unawaited(_onSendTap(friends[index])),
                  );
                },
              );
            }),
          ),
          H(10),
        ],
      ),
    );
  }
}

class _FriendItem extends StatelessWidget {
  const _FriendItem({required this.friend, required this.onSend});

  final ImRecentFriendVO friend;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          W(12),
          SimpleCachedNetworkImage(
            width: 36,
            height: 36,
            imageUrl: friend.peerAvatar,
            radius: 18,
          ),
          W(10),
          Expanded(
            child: Text(
              friend.peerNickname ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColor.textPrimary,
              ),
            ),
          ),
          W(10),
          SmartButton(
            text: 'Send',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            textColor: AppColor.colorWhite,
            backgroundColor: AppColor.primary,
            width: 60,
            height: 26,
            onPressed: onSend,
            radius: 4,
          ),
          W(18),
        ],
      ),
    );
  }
}
