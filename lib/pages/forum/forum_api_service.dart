import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:eclife/base/NetworkManager.dart';
import 'package:eclife/common/app_loading.dart';
import 'package:eclife/pages/forum/forum_models.dart';

class ForumApiException implements Exception {
  ForumApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ForumApiService {
  ForumApiService._();

  static final ForumApiService instance = ForumApiService._();

  ForumMedia? _firstVideoMedia(List<ForumMedia> mediaList) {
    for (final item in mediaList) {
      if (item.isVideo) return item;
    }
    return null;
  }

  Future<dynamic> _request(
    String path, {
    String method = 'get',
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool showLoading = false,
    bool isForm = false,
  }) async {
    final response = showLoading
        ? await AppLoading.wrap(
            NetworkManager().sendRequest(
              path: path,
              data: data,
              method: method,
              queryParameters: queryParameters,
              isForm: isForm,
            ),
          )
        : await NetworkManager().sendRequest(
            path: path,
            data: data,
            method: method,
            queryParameters: queryParameters,
            isForm: isForm,
          );

    if (response == null) {
      throw ForumApiException('Network error. Please try again later.');
    }

    final code = response['code'];
    final success = response['success'];
    final ok = code == 0 || code == 200 || success == true;
    if (!ok) {
      throw ForumApiException(
        forumAsString(response['message'], fallback: 'Request failed.'),
      );
    }

    return response['result'];
  }

  Future<void> postVisitEvent() async {
    await _request(
      'app/points/events/visit-forum',
      method: 'post',
      showLoading: false,
    );
  }

  /// 上报帖子/方案浏览记录
  /// [entityType] 实体类型：POST 或 SOLUTION
  /// [entityId] 实体ID（帖子ID或方案ID）
  Future<void> reportBrowse({
    required String entityId,
    String entityType = 'POST',
  }) async {
    await _request(
      'app/browse/report',
      method: 'post',
      data: {'entityType': entityType, 'entityId': entityId},
      showLoading: false,
    );
  }

  Future<ForumFeedPage> fetchExplorePage({
    String cursor = '',
    String sessionId = '',
    int pageSize = 20,
    bool refresh = true,
    List<String> excludeKeys = const [],
  }) async {
    final result = await _request(
      'app/forum/explore/page',
      method: 'post',
      data: {
        'pageSize': pageSize,
        'sessionId': sessionId,
        'cursor': cursor,
        'refresh': refresh,
        'excludeKeys': excludeKeys,
        'scene': 'APP',
        'algoVersion': 'v1',
      },
      showLoading: false,
    );
    return ForumFeedPage.fromMap(forumAsMap(result));
  }

  Future<ForumFeedPage> fetchFollowingPage({
    String cursor = '',
    String sessionId = '',
    int pageSize = 20,
    bool refresh = true,
    List<String> excludeKeys = const [],
  }) async {
    final result = await _request(
      'app/forum/following/page',
      method: 'post',
      data: {
        'pageSize': pageSize,
        'sessionId': sessionId,
        'cursor': cursor,
        'refresh': refresh,
        'excludeKeys': excludeKeys,
        'scene': 'APP',
        'algoVersion': 'v1',
      },
      showLoading: false,
    );
    return ForumFeedPage.fromMap(forumAsMap(result));
  }

  Future<List<ForumBanner>> fetchBanners() async {
    final result = await _request('app/forum/banner', showLoading: false);
    return forumAsMapList(result)
        .map(ForumBanner.fromMap)
        .where((item) => item.imageUrl.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<ForumTopic>> fetchTopics({int limit = 12}) async {
    final result = await _request(
      'app/forum/topic/list',
      queryParameters: {'limit': limit},
      showLoading: false,
    );
    return forumAsMapList(
      result,
    ).map(ForumTopic.fromMap).toList(growable: false);
  }

  Future<List<ForumTopic>> searchHashtags(
    String keyword, {
    int limit = 10,
  }) async {
    final result = await _request(
      'app/forum/hashtags/autocomplete',
      queryParameters: {'q': keyword, 'size': limit},
      showLoading: false,
    );
    return forumAsMapList(
      result,
    ).map(ForumTopic.fromMap).toList(growable: false);
  }

  Future<ForumPostCard> fetchPostDetail(String postId) async {
    final result = await _request(
      'app/forum/posts/detail',
      queryParameters: {'id': postId},
      showLoading: false,
    );
    return ForumPostCard.fromMap(forumAsMap(result));
  }

  Future<ForumPostCard> fetchDraftDetail(String draftId) async {
    final result = await _request(
      'app/forum/posts/draft/detail',
      queryParameters: {'id': draftId},
      showLoading: false,
    );
    return ForumPostCard.fromMap(forumAsMap(result));
  }

  Future<ForumCommentPage> fetchCommentTree({
    required String postId,
    int page = 1,
    int size = 10,
    String sort = 'top',
    int replyPage = 1,
    int replySize = 2,
    String replySort = 'new',
    bool includePreview = true,
    String commentId = '',
    String replyId = '',
  }) async {
    final queryParameters = <String, dynamic>{
      'postId': postId,
      'page': page,
      'size': size,
      'sort': sort,
      'replyPage': replyPage,
      'replySize': replySize,
      'replySort': replySort,
      'includePreview': includePreview,
    };
    if (commentId.trim().isNotEmpty) {
      queryParameters['commentId'] = commentId;
    }
    if (replyId.trim().isNotEmpty) {
      queryParameters['replyId'] = replyId;
    }
    final result = await _request(
      'app/forum/comments/tree',
      queryParameters: queryParameters,
      showLoading: false,
    );
    return ForumCommentPage.fromMap(forumAsMap(result));
  }

  Future<ForumCommentPage> fetchCommentReplies({
    required String commentId,
    int page = 1,
    int size = 10,
    String sort = 'new',
    bool includePreview = true,
    List<String> excludeIds = const [],
  }) async {
    final queryParameters = <String, dynamic>{
      'commentId': commentId,
      'page': page,
      'size': size,
      'sort': sort,
      'includePreview': includePreview,
    };
    if (excludeIds.isNotEmpty) {
      queryParameters['excludeIds'] = excludeIds.join(',');
    }
    final result = await _request(
      'app/forum/comments/replies',
      queryParameters: queryParameters,
      showLoading: false,
    );
    return ForumCommentPage.fromMap(forumAsMap(result));
  }

  Future<String> createComment({
    required String postId,
    String? parentId,
    required String content,
    List<ForumMedia> mediaList = const [],
  }) async {
    final data = <String, dynamic>{
      'postId': postId,
      'content': content,
      'mediaList': mediaList.map((item) => item.toRequestMap()).toList(),
    };
    if ((parentId ?? '').trim().isNotEmpty) {
      data['parentId'] = parentId!.trim();
    }
    final result = await _request(
      'app/forum/comments',
      method: 'post',
      data: data,
      showLoading: true,
    );
    return forumAsString(result);
  }

  Future<ForumMemberPage> fetchLikeUsers({
    required String postId,
    String cursor = '',
    int limit = 20,
  }) async {
    final result = await _request(
      'app/forum/like/pageList',
      queryParameters: {
        'postId': postId,
        'cursor': cursor,
        'limit': limit.toString(),
      },
      showLoading: false,
    );
    return ForumMemberPage.fromMap(
      forumAsMap(result),
      subtitleKeys: const ['likeAgo', 'timeAgo', 'createdAt', 'createTime'],
    );
  }

  Future<ForumMemberPage> fetchCollectUsers({
    required String postId,
    String cursor = '',
    int limit = 20,
  }) async {
    final result = await _request(
      'app/forum/collect/pageList',
      queryParameters: {
        'postId': postId,
        'cursor': cursor,
        'limit': limit.toString(),
      },
      showLoading: false,
    );
    return ForumMemberPage.fromMap(
      forumAsMap(result),
      subtitleKeys: const ['collectAgo', 'timeAgo', 'createdAt', 'createTime'],
    );
  }

  Future<ForumMemberPage> fetchRepostUsers({
    required String postId,
    String cursor = '',
    int limit = 20,
  }) async {
    final result = await _request(
      'app/forum/repost/pageList',
      queryParameters: {
        'postId': postId,
        'cursor': cursor,
        'limit': limit.toString(),
      },
      showLoading: false,
    );
    return ForumMemberPage.fromMap(
      forumAsMap(result),
      subtitleKeys: const ['collectAgo', 'timeAgo', 'createdAt', 'createTime'],
    );
  }

  Future<void> toggleLike({
    required String objectType,
    required String objectId,
    required bool liked,
  }) async {
    await _request(
      liked ? 'app/forum/interact/unlike' : 'app/forum/interact/like',
      method: 'post',
      data: {'objectType': objectType, 'objectId': objectId},
      showLoading: false,
    );
  }

  Future<void> toggleCollect({
    required String postId,
    required bool collected,
  }) async {
    await _request(
      collected ? 'app/forum/interact/uncollect' : 'app/forum/interact/collect',
      method: 'post',
      data: {'postId': postId},
      showLoading: false,
    );
  }

  /// 记录分享行为（复制链接、社交平台等）。接口未上线或 404 时不抛错，避免影响主流程。
  Future<void> recordShare({
    required String postId,
    String type = 'copy_link',
  }) async {
    final id = postId.trim();
    if (id.isEmpty) return;
    try {
      await _request(
        'app/forum/post/$id/share',
        method: 'post',
        data: {'type': type},
        showLoading: false,
      );
    } catch (error, stackTrace) {
      debugPrint('recordShare skipped ($type, postId=$id): $error');
      debugPrint('$stackTrace');
    }
  }

  Future<List<ForumMentionUser>> searchMentions(
    String keyword, {
    int limit = 10,
  }) async {
    final result = await _request(
      'app/forum/posts/mention-search',
      queryParameters: {'keyword': keyword},
      showLoading: false,
    );
    return forumAsMapList(
      result,
    ).map(ForumMentionUser.fromMap).toList(growable: false);
  }

  Future<List<ForumMentionUser>> fetchRecentInteractionFriends({
    int limit = 20,
  }) async {
    final result = await _request(
      'app/im/conversation/recent-friends',
      queryParameters: {'limit': limit},
      showLoading: false,
    );
    return forumAsMapList(
      result,
    ).map(ForumMentionUser.fromMap).toList(growable: false);
  }

  Future<List<ForumMentionUser>> fetchConversationFriends({
    String keyword = '',
    int limit = 50,
  }) async {
    final queryParameters = <String, dynamic>{'limit': limit};
    if (keyword.trim().isNotEmpty) {
      queryParameters['keyword'] = keyword.trim();
    }
    final result = await _request(
      'app/im/conversation/friends',
      queryParameters: queryParameters,
      showLoading: false,
    );
    return forumAsMapList(
      result,
    ).map(ForumMentionUser.fromMap).toList(growable: false);
  }

  Future<List<ForumSearchSuggestion>> fetchSearchSuggestions(
    String keyword, {
    int limit = 8,
  }) async {
    final result = await _request(
      'app/search/suggest',
      method: 'post',
      data: {'q': keyword, 'type': 'POSTS', 'limit': limit},
      showLoading: false,
    );
    return forumAsMapList(
      result,
    ).map(ForumSearchSuggestion.fromMap).toList(growable: false);
  }

  Future<List<ForumHotWord>> fetchSearchTrendingWords() async {
    final result = await _request(
      'app/search/trendingWord',
      showLoading: false,
    );
    return forumAsMapList(
      result,
    ).map(ForumHotWord.fromMap).toList(growable: false);
  }

  Future<ForumSearchPageData> searchForumPosts({
    required String query,
    required String sort,
    String cursor = '',
    String sessionId = '',
    int limit = 20,
    bool includeFacets = true,
  }) async {
    final result = await _request(
      'app/search/result',
      method: 'post',
      data: {
        'q': query,
        'type': 'POSTS',
        'sort': sort.toUpperCase(),
        'limit': limit,
        'includeFacets': includeFacets,
        if (cursor.trim().isNotEmpty) 'cursor': cursor,
        if (sessionId.trim().isNotEmpty) 'sessionId': sessionId,
      },
      showLoading: false,
    );
    return ForumSearchPageData.fromMap(forumAsMap(result));
  }

  Future<ForumFeedPage> fetchDrafts({
    String cursor = '',
    int pageSize = 20,
  }) async {
    final result = await _request(
      'app/forum/posts/getDraft',
      queryParameters: {'cursor': cursor, 'pageSize': pageSize},
      showLoading: false,
    );
    return ForumFeedPage.fromMap(forumAsMap(result));
  }

  Future<String> createDraft({
    required String title,
    required String content,
    List<String> topicIds = const [],
    List<ForumMedia> mediaList = const [],
  }) async {
    final primaryVideo = _firstVideoMedia(mediaList);
    final result = await _request(
      'app/forum/posts/draft',
      method: 'post',
      data: {
        'title': title,
        'content': content,
        'topicIds': topicIds,
        'mediaList': mediaList.map((item) => item.toRequestMap()).toList(),
        if (primaryVideo != null) 'videoUrl': primaryVideo.url,
        if (primaryVideo != null) 'coverUrl': primaryVideo.thumbUrl,
      },
      showLoading: true,
    );
    return forumAsString(result);
  }

  Future<void> updateDraft({
    required String draftId,
    required String title,
    required String content,
    List<String> topicIds = const [],
    List<ForumMedia> mediaList = const [],
  }) async {
    final primaryVideo = _firstVideoMedia(mediaList);
    await _request(
      'app/forum/posts/draft/$draftId',
      method: 'post',
      data: {
        'title': title,
        'content': content,
        'topicIds': topicIds,
        'mediaList': mediaList.map((item) => item.toRequestMap()).toList(),
        if (primaryVideo != null) 'videoUrl': primaryVideo.url,
        if (primaryVideo != null) 'coverUrl': primaryVideo.thumbUrl,
      },
      showLoading: true,
    );
  }

  Future<String> publishDraft(String draftId) async {
    final result = await _request(
      'app/forum/posts/draft/$draftId/publish',
      method: 'post',
      showLoading: true,
    );
    return forumAsString(result);
  }

  Future<String> createPost({
    required String title,
    required String content,
    List<String> topicIds = const [],
    List<ForumMedia> mediaList = const [],
  }) async {
    final primaryVideo = _firstVideoMedia(mediaList);
    final result = await _request(
      'app/forum/posts/release',
      method: 'post',
      data: {
        'title': title,
        'content': content,
        'topicIds': topicIds,
        'mediaList': mediaList.map((item) => item.toRequestMap()).toList(),
        if (primaryVideo != null) 'videoUrl': primaryVideo.url,
        if (primaryVideo != null) 'coverUrl': primaryVideo.thumbUrl,
      },
      showLoading: true,
    );
    return forumAsString(result);
  }

  Future<void> updatePost({
    required String postId,
    required String title,
    required String content,
    List<String> topicIds = const [],
    List<ForumMedia> mediaList = const [],
  }) async {
    await _request(
      'app/forum/posts/edit',
      method: 'post',
      data: {
        'id': postId,
        'title': title,
        'content': content,
        'topicIds': topicIds,
        'mediaList': mediaList.map((item) => item.toEditRequestMap()).toList(),
      },
      showLoading: true,
    );
  }

  Future<void> deletePost(String postId) async {
    await _request(
      'app/forum/posts/remove',
      method: 'delete',
      queryParameters: {'id': postId},
      showLoading: true,
    );
  }

  Future<String> uploadForumImage(String filePath) async {
    final response = await NetworkManager().sendRequest(
      path: 'app/common/upload/image?biz=forum&module=forum_post_img',
      data: {'file': await MultipartFile.fromFile(filePath)},
      method: 'post',
      isForm: true,
    );
    if (response == null) {
      throw ForumApiException('Image upload failed. Please try again later.');
    }

    final code = response['code'];
    final success = response['success'];
    if (!(code == 0 || code == 200 || success == true)) {
      throw ForumApiException(
        forumAsString(response['message'], fallback: 'Image upload failed.'),
      );
    }

    final result = response['result'];
    if (result is Map) {
      return forumAsString(result['url'] ?? result['imageUrl']);
    }
    return forumAsString(result);
  }

  Future<ForumVideoUploadInit> initVideoUpload({
    required String fileName,
    required String contentType,
    required int contentLength,
  }) async {
    final result = await _request(
      'app/common/upload/video/init',
      method: 'post',
      data: {
        'fileName': fileName,
        'biz': 'forum',
        'contentType': contentType,
        'contentLength': contentLength,
      },
      showLoading: true,
    );
    return ForumVideoUploadInit.fromMap(forumAsMap(result));
  }

  Future<String> confirmVideoUpload({
    required String objectKey,
    required int expireAt,
    required String confirmToken,
  }) async {
    final result = await _request(
      'app/common/upload/video/confirm',
      method: 'post',
      data: {
        'objectKey': objectKey,
        'expireAt': expireAt,
        'confirmToken': confirmToken,
      },
      showLoading: true,
    );
    return forumAsString(result);
  }

  Future<String> uploadForumVideo(String filePath) async {
    final file = File(filePath);
    final length = await file.length();
    final fileName = file.uri.pathSegments.isNotEmpty
        ? file.uri.pathSegments.last
        : 'video.mp4';
    final contentType = _guessContentType(fileName);
    final init = await initVideoUpload(
      fileName: fileName,
      contentType: contentType,
      contentLength: length,
    );

    final dio = Dio();
    final response = await dio.put<dynamic>(
      init.uploadUrl,
      data: file.openRead(),
      options: Options(
        method: init.method,
        headers: {
          HttpHeaders.contentTypeHeader: contentType,
          HttpHeaders.contentLengthHeader: length,
        },
        responseType: ResponseType.plain,
        sendTimeout: const Duration(minutes: 10),
        receiveTimeout: const Duration(minutes: 10),
        followRedirects: false,
        validateStatus: (status) =>
            status != null && status >= 200 && status < 400,
      ),
    );
    if ((response.statusCode ?? 0) < 200 || (response.statusCode ?? 0) >= 400) {
      throw ForumApiException('Video upload failed.');
    }

    final confirmedUrl = await confirmVideoUpload(
      objectKey: init.objectKey,
      expireAt: init.expireAt,
      confirmToken: init.confirmToken,
    );
    if (confirmedUrl.trim().isNotEmpty) return confirmedUrl;
    if (init.fileUrl.trim().isNotEmpty) return init.fileUrl;
    throw ForumApiException(
      'The video was uploaded, but the file URL was not returned.',
    );
  }

  Future<ForumUserRelationState> fetchRelationState(String userId) async {
    final result = await _request('app/rel/$userId/state', showLoading: false);
    return ForumUserRelationState.fromMap(forumAsMap(result));
  }

  Future<ForumExpSummary> fetchMyExpSummary() async {
    final result = await _request('app/exp/me', showLoading: false);
    return ForumExpSummary.fromMap(forumAsMap(result));
  }

  Future<ForumExpRuleTasks> fetchMyExpRules() async {
    final result = await _request('app/exp/rules', showLoading: false);
    return ForumExpRuleTasks.fromMap(forumAsMap(result));
  }

  Future<List<ForumExpTier>> fetchExpTiers() async {
    final result = await _request('app/exp/public/tiers', showLoading: false);
    return forumAsMapList(
      result,
    ).map(ForumExpTier.fromMap).toList(growable: false);
  }

  Future<ForumUserProfileSummary> fetchUserProfileSummary(String userId) async {
    final result = await _request(
      'app/profile/summary/$userId',
      showLoading: false,
    );
    return ForumUserProfileSummary.fromMap(forumAsMap(result));
  }

  Future<ForumFeedPage> fetchUserIdeas({
    required String userId,
    String sessionId = '',
    String cursor = '',
    int pageSize = 20,
    bool refresh = true,
  }) async {
    final result = await _request(
      'app/profile/ideas/pageList',
      queryParameters: {
        'userId': userId,
        'pageSize': pageSize,
        'refresh': refresh,
        if (sessionId.isNotEmpty) 'sessionId': sessionId,
        if (cursor.isNotEmpty) 'cursor': cursor,
      },
      showLoading: false,
    );
    return ForumFeedPage.fromMap(forumAsMap(result));
  }

  Future<ForumFeedPage> fetchUserPosts({
    required String userId,
    String sessionId = '',
    String cursor = '',
    int pageSize = 20,
    bool refresh = true,
  }) async {
    final result = await _request(
      'app/profile/post/pageList',
      queryParameters: {
        'userId': userId,
        'pageSize': pageSize,
        'refresh': refresh,
        if (sessionId.isNotEmpty) 'sessionId': sessionId,
        if (cursor.isNotEmpty) 'cursor': cursor,
      },
      showLoading: false,
    );
    return ForumFeedPage.fromMap(forumAsMap(result));
  }

  Future<ForumFeedPage> fetchUserCollections({
    required String userId,
    String cursor = '',
    int limit = 20,
    int? pageSize,
  }) async {
    final result = await _request(
      'app/profile/collect/pageList',
      queryParameters: {
        'userId': userId,
        'limit': limit,
        'pageSize': pageSize ?? limit,
        if (cursor.isNotEmpty) 'cursor': cursor,
      },
      showLoading: false,
    );
    return ForumFeedPage.fromMap(forumAsMap(result));
  }

  Future<void> followUser(String userId) async {
    await _request(
      'app/rel/$userId/follow',
      method: 'post',
      showLoading: false,
    );
  }

  Future<void> unfollowUser(String userId) async {
    await _request(
      'app/rel/$userId/follow',
      method: 'delete',
      showLoading: false,
    );
  }

  String _guessContentType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.mov')) return 'video/quicktime';
    if (lower.endsWith('.m4v')) return 'video/x-m4v';
    if (lower.endsWith('.mkv')) return 'video/x-matroska';
    return 'video/mp4';
  }
}
