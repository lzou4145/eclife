import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/display_text.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/pages/forum/forum_page.dart';
import 'package:eclife/pages/solution/solution_detail_page.dart';
import 'package:eclife/utils/content_owner_util.dart';
import 'package:eclife/pages/home/model/FollowingListResp.dart';
import 'package:flutter/material.dart';

class FollowingListItem extends StatelessWidget {
  final FollowingModel following;
  final VoidCallback? onLikeTap;
  final VoidCallback? onContentDeleted;

  FollowingListItem({
    required this.following,
    this.onLikeTap,
    this.onContentDeleted,
  }) : super(key: Key(following.bizId ?? ''));

  @override
  Widget build(BuildContext context) {
    final coverWidth =
        double.tryParse(following.cover?.width?.toString() ?? '') ?? 0;
    final coverHeight =
        double.tryParse(following.cover?.height?.toString() ?? '') ?? 0;
    final rawRatio = coverWidth > 0 && coverHeight > 0
        ? coverWidth / coverHeight
        : (4 / 3);
    final clampedRatio = rawRatio.clamp(3 / 4, 4 / 3);
    final imageHeight = 180 / clampedRatio;
    return Container(
      decoration: BoxDecoration(
        color: AppColor.homeCellBgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: GestureDetector(
        onTap: () => goToDetail(following),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
              child: CachedNetworkImage(
                imageUrl: following.cover?.url ?? '',
                width: double.infinity,
                height: imageHeight,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    Container(height: imageHeight, color: Color(0xffeaeaea)),
                errorWidget: (context, url, error) =>
                    Container(height: imageHeight, color: Color(0xffeaeaea)),
              ),
            ),
            H(10),
            Padding(
              padding: EdgeInsets.only(left: 9, right: 9),
              child: Text(
                displayText(following.title),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight(500),
                  color: AppColor.color333333,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            H(10),
            Padding(
              padding: EdgeInsets.only(left: 9, right: 9),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: GestureDetector(
                      // onTap: () => goToUserDetail(following.authorId ?? ''),
                      child: CachedNetworkImage(
                        imageUrl: following.authorAvatar ?? '',
                        width: 18,
                        height: 18,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            VImage('default_avatar', width: 18, height: 18),
                      ),
                    ),
                  ),
                  W(4),
                  Expanded(
                    child: Text(
                      displayText(following.authorName),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight(400),
                        color: AppColor.color333333,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      onLikeTap?.call();
                    },
                    child: VImage(
                      following.isLiked == "1"
                          ? 'comment_ic_liked_18_18'
                          : 'comment_ic_like_18_18',
                      width: 18,
                      height: 18,
                    ),
                  ),
                  W(2),
                  Text(
                    following.likeCount?.toString() ?? "0",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight(400),
                      color: AppColor.color333333,
                    ),
                  ),
                ],
              ),
            ),
            H(10),
          ],
        ),
      ),
    );
  }

  Future<void> goToDetail(FollowingModel item) async {
    final id = item.bizId ?? '';
    if (id.isEmpty) return;
    final contentType = (item.contentType ?? '').toUpperCase();
    final Object? result;
    if (contentType.contains('SOLUTION')) {
      result = await openSolutionDetail(id);
    } else {
      result = await openForumPostById(id);
    }
    if (isContentDeletedResult(result)) {
      onContentDeleted?.call();
    }
  }

  void goToUserDetail(String userId) {
    debugPrint('goToUserDetail: $userId');
    // Get.to(UserDetailPage(userId: userId));
  }
}
