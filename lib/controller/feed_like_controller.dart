import 'package:eclife/base/NetworkManager.dart';
import 'package:eclife/network/Api.dart';
import 'package:eclife/pages/forum/forum_api_service.dart';
import 'package:eclife/pages/home/model/FollowingListResp.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Feed 列表点赞：按条锁定、本地乐观更新、后台请求，失败回滚。
class FeedLikeController extends GetxController {
  FeedLikeController({
    required this.getDataList,
    required this.notifyListChanged,
  });

  final List<FollowingModel>? Function() getDataList;
  final VoidCallback notifyListChanged;

  final Set<String> _likingKeys = <String>{};

  String lockKey(FollowingModel item) =>
      '${item.contentType ?? ''}:${item.bizId ?? ''}';

  bool isLiking(FollowingModel item) => _likingKeys.contains(lockKey(item));

  Future<void> toggleLike(FollowingModel item) async {
    final key = lockKey(item);
    final bizId = item.bizId?.trim() ?? '';
    if (bizId.isEmpty || _likingKeys.contains(key)) return;

    final list = getDataList();
    if (list == null || list.isEmpty) return;

    final index = list.indexWhere((e) => lockKey(e) == key);
    if (index < 0) return;

    final target = list[index];
    final snapshot = _LikeSnapshot(
      isLiked: target.isLiked ?? '0',
      likeCount: target.likeCount ?? 0,
    );
    final wasLiked = snapshot.isLiked == '1';

    _likingKeys.add(key);
    _applyLocalToggle(target);
    notifyListChanged();

    try {
      await _sendLikeRequest(
        bizId: bizId,
        contentType: item.contentType ?? '',
        wasLiked: wasLiked,
      );
    } catch (e, st) {
      debugPrint('FeedLikeController.toggleLike failed: $e\n$st');
      _restore(target, snapshot);
      notifyListChanged();
    } finally {
      _likingKeys.remove(key);
    }
  }

  void _applyLocalToggle(FollowingModel item) {
    final liked = item.isLiked == '1';
    item.isLiked = liked ? '0' : '1';
    final count = item.likeCount ?? 0;
    item.likeCount = liked ? (count > 0 ? count - 1 : 0) : count + 1;
  }

  void _restore(FollowingModel item, _LikeSnapshot snapshot) {
    item.isLiked = snapshot.isLiked;
    item.likeCount = snapshot.likeCount;
  }

  Future<void> _sendLikeRequest({
    required String bizId,
    required String contentType,
    required bool wasLiked,
  }) async {
    final type = contentType.toUpperCase();
    if (type.contains('SOLUTION')) {
      final api = Api.likeSolution();
      final result = await NetworkManager().sendRequest(
        path: api.path,
        method: api.method,
        data: {'solutionId': bizId},
      );
      if (result == null || result['code'] != 200) {
        throw Exception(result?['message']?.toString() ?? 'Like failed');
      }
      return;
    }

    await ForumApiService.instance.toggleLike(
      objectType: 'POST',
      objectId: bizId,
      liked: wasLiked,
    );
  }
}

class _LikeSnapshot {
  const _LikeSnapshot({required this.isLiked, required this.likeCount});

  final String isLiked;
  final int likeCount;
}
