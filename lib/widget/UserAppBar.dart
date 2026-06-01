import 'package:cached_network_image/cached_network_image.dart';

import 'package:eclife/common/VImage.dart';

import 'package:eclife/common/VLDImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/pages/forum/forum_page.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';

class UserAppBar extends StatelessWidget implements PreferredSizeWidget {
  static const double topSpacing = 14;
  static const double bottomSpacing = 12;
  static const double contentHeight = 34;

  static Size preferredSizeOf(BuildContext context) {
    return Size.fromHeight(
      MediaQuery.paddingOf(context).top +
          topSpacing +
          contentHeight +
          bottomSpacing,
    );
  }

  final String? userId;
  final String? avaterUrl;
  final String? userName;
  final String? level;
  final String? isFollowed;
  final Function()? onFollow;
  final Function()? onMore;
  final bool showFollowButton;

  // UserController? userController;

  const UserAppBar({
    super.key,
    this.userId,
    this.avaterUrl,
    this.userName,
    this.level,
    this.isFollowed,
    this.onFollow,
    this.onMore,
    this.showFollowButton = true,
  });
  //  : userController = UserController() {
  //   userController?.isFollowed.value = isFollowed ?? "";
  // }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.only(top: topSpacing, bottom: bottomSpacing),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
          W(12),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: const AppBackIcon(),
          ),

          W(10),
          GestureDetector(
            onTap: () {
              final targetUserId = userId?.trim() ?? '';
              if (targetUserId.isEmpty) return;
              Get.to(() => ForumUserProfilePage(userId: targetUserId));
            },
            child: ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(17)),
              child: CachedNetworkImage(
                // color: Colors.red,
                imageUrl: avaterUrl ?? '',
                height: 34,
                width: 34,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 34,
                  width: 34,
                  color: AppColor.placeholder,
                ),
                errorWidget: (context, url, error) => Container(
                  height: 34,
                  width: 34,
                  color: AppColor.placeholder,
                ),
              ),
            ),
          ),

          W(6),
          Text(
            userName ?? '',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColor.textPrimary,
            ),
          ),
          Spacer(),
          if (showFollowButton) ...[
            GestureDetector(
              onTap: () {
                onFollow?.call();
              },
              child: Container(
                width: 79,
                height: 26,
                decoration: BoxDecoration(
                  color: isFollowed == '1' ? Colors.white : AppColor.mainColor,
                  borderRadius: BorderRadius.circular(13),
                  border: isFollowed == '1'
                      ? Border.all(color: AppColor.border)
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  isFollowed == '1' ? 'Following' : 'Follow',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isFollowed == '1'
                        ? const Color(0xFF333333)
                        : Colors.white,
                  ),
                ),
              ),
            ),
            W(10),
          ],
          GestureDetector(
            onTap: () {
              onMore?.call();
            },
            child: VImage('appbar_more_24_24', width: 24, height: 24),
          ),

          W(12),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(
    topSpacing + contentHeight + bottomSpacing,
  );
}
