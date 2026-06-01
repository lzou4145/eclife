import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/search_controller.dart';
import 'package:eclife/pages/WebPage.dart';
import 'package:eclife/pages/forum/forum_page.dart';
import 'package:eclife/pages/search/model/SearchOverallResultResp.dart';
import 'package:eclife/pages/solution/solution_detail_page.dart';
import 'package:eclife/utils/content_owner_util.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SearchResultItem extends StatelessWidget {
  final String? itemType;
  final AppSearchDynamicResultVO? item;

  const SearchResultItem({super.key, this.itemType, this.item});

  @override
  Widget build(BuildContext context) {
    // print('itemType: $itemType');
    if (itemType == 'USERS') {
      return _buildUserItem();
    } else {
      return _buildIdeaPostItem();
    }
  }

  Widget _buildUserItem() {
    final controller = Get.find<SearchAllController>();
    print('fansCount: ${item?.fansCount}');
    return Container(
      height: 100,
      color: AppColor.surface,
      padding: EdgeInsets.only(left: 16, right: 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: CachedNetworkImage(
              imageUrl: item?.avatarUrl ?? '',
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  VImage('default_avatar', width: 50, height: 50),
            ),
          ),
          W(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                H(18),
                Text(
                  item?.name ?? "",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight(500),
                    color: AppColor.color333333,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                H(10),
                Text(
                  '${item?.fansCount ?? '0'} followers',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight(400),
                    color: AppColor.color999999,
                  ),
                ),
                H(10),
                Text(
                  item?.bio ?? "",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight(400),
                    color: AppColor.color666,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          W(12),
          GestureDetector(
            onTap: () => controller.followSolutionAuthor(item),
            child: VImage(
              item?.isFollowing == true ? 'user_following' : 'user_follow',
              width: 79,
              height: 26,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdeaPostItem() {
    // print('item: ${item?.toString()}');
    return Container(
      width: 100,
      // height: 100,
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: GestureDetector(
        onTap: () async {
          final resolvedTabType = (itemType ?? '').toUpperCase();
          final resolvedItemType = (item?.itemType ?? '').toUpperCase();
          final resolvedId = (item?.id ?? '').trim();
          Object? result;

          if (resolvedTabType == 'POSTS' && resolvedId.isNotEmpty) {
            result = await openForumPostById(resolvedId);
          } else if (resolvedTabType == 'IDEAS' && resolvedId.isNotEmpty) {
            result = await openSolutionDetail(resolvedId);
          } else if (resolvedItemType == 'POST' && resolvedId.isNotEmpty) {
            result = await openForumPostById(resolvedId);
          } else if (resolvedItemType == 'IDEA' && resolvedId.isNotEmpty) {
            result = await openSolutionDetail(resolvedId);
          } else if ((item?.urlName ?? '').isNotEmpty) {
            final url = item!.urlName!.startsWith('http')
                ? item!.urlName!
                : 'https://m.eclife.com${item!.urlName!}';
            Get.to(() => WebPage(url: url, title: item?.title ?? 'Detail'));
            return;
          }

          if (isContentDeletedResult(result)) {
            final controller = Get.find<SearchAllController>();
            controller.onRefresh();
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
              child: CachedNetworkImage(
                imageUrl: item?.cover?.url ?? '',
                placeholder: (context, url) =>
                    Container(height: 135, color: AppColor.placeholder),
                errorWidget: (context, url, error) =>
                    Container(height: 135, color: AppColor.placeholder),
              ),
            ),
            H(10),
            Padding(
              padding: EdgeInsets.only(left: 9, right: 9),
              child: Text(
                item?.title ?? "",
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
                      onTap: () => goToUserDetail(item?.author?.userId ?? ''),
                      child: CachedNetworkImage(
                        imageUrl: item?.author?.avatarUrl ?? '',
                        width: 18,
                        height: 18,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            VImage('default_avatar', width: 18, height: 18),
                      ),
                    ),
                  ),
                  W(4),
                  Text(
                    item?.author?.name ?? "",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight(400),
                      color: AppColor.color333333,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Spacer(),
                  VImage(
                    item?.isLiked == true
                        ? 'comment_ic_liked_18_18'
                        : 'comment_ic_like_18_18',
                    width: 18,
                    height: 18,
                  ),
                  W(2),
                  Text(
                    item?.likeCount?.toString() ?? "0",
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

  void goToUserDetail(String userId) {
    if (userId.trim().isEmpty) return;
    Get.to(() => ForumUserProfilePage(userId: userId));
  }
}
