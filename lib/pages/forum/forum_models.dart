import 'dart:math' as math;

/// 将评论时间格式化为 yyyy-MM-dd。
String forumFormatCommentTime(String raw) {
  if (raw.trim().isEmpty) return '';
  final dateTime = DateTime.tryParse(raw);
  if (dateTime == null) return raw;
  final local = dateTime.toLocal();
  final year = local.year.toString().padLeft(4, '0');
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String forumAsString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  if (value is String) return value;
  if (value is num || value is bool) return value.toString();
  return fallback;
}

String forumFirstNonEmptyString(
  Map<String, dynamic> map,
  List<String> keys,
) {
  for (final key in keys) {
    final value = forumAsString(map[key]);
    if (value.isNotEmpty) return value;
  }
  return '';
}

String _forumParseContentType(Map<String, dynamic> map) {
  final contentType = forumAsString(map['contentType']);
  if (contentType.isNotEmpty) return contentType;
  final rawType = map['type'];
  if (rawType is String && rawType.trim().isNotEmpty) {
    return rawType.trim();
  }
  for (final key in const ['entityType', 'bizType', 'itemType']) {
    final value = forumAsString(map[key]);
    if (value.isNotEmpty) return value;
  }
  return '';
}

int forumAsInt(dynamic value, {int fallback = 0}) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? fallback;
}

double forumAsDouble(dynamic value, {double fallback = 0}) {
  if (value == null) return fallback;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? fallback;
}

bool forumAsBool(dynamic value, {bool fallback = false}) {
  if (value == null) return fallback;
  if (value is bool) return value;
  if (value is num) return value != 0;
  final normalized = value.toString().trim().toLowerCase();
  if (normalized == 'true' || normalized == '1' || normalized == 'yes') {
    return true;
  }
  if (normalized == 'false' || normalized == '0' || normalized == 'no') {
    return false;
  }
  return fallback;
}

bool _parsePostFollowedByMe(Map<String, dynamic> map) {
  for (final key in const [
    'followedByMe',
    'isFollowed',
    'followed',
    'followedByMeAuthor',
  ]) {
    if (map.containsKey(key)) {
      return forumAsBool(map[key]);
    }
  }
  return false;
}

Map<String, dynamic> forumAsMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, value) => MapEntry(key.toString(), value));
  }
  return <String, dynamic>{};
}

List<dynamic> forumAsList(dynamic value) {
  if (value is List) return value;
  if (value == null) return const [];
  return [value];
}

List<Map<String, dynamic>> forumAsMapList(dynamic value) {
  return forumAsList(value).map(forumAsMap).toList(growable: false);
}

bool forumLooksLikeVideoUrl(String value) {
  final normalized = value.trim().toLowerCase();
  if (normalized.isEmpty) return false;
  return normalized.endsWith('.mp4') ||
      normalized.endsWith('.mov') ||
      normalized.endsWith('.m4v') ||
      normalized.endsWith('.webm') ||
      normalized.endsWith('.mkv') ||
      normalized.endsWith('.avi') ||
      normalized.endsWith('.flv') ||
      normalized.endsWith('.m3u8');
}

List<ForumMedia> forumParseMediaList(
  dynamic rawMedia, {
  dynamic rawThumbs,
  String videoUrl = '',
  String videoThumbUrl = '',
  int durationSeconds = 0,
}) {
  final list = forumAsList(rawMedia);
  final thumbs = forumAsList(rawThumbs);

  if (list.isEmpty && videoUrl.trim().isNotEmpty) {
    return [
      ForumMedia(
        type: 'VIDEO',
        url: videoUrl,
        thumbUrl: videoThumbUrl.isNotEmpty
            ? videoThumbUrl
            : (thumbs.isNotEmpty ? forumAsString(thumbs.first) : ''),
        ratioWidth: 16,
        ratioHeight: 9,
        durationSeconds: durationSeconds,
        width: 16,
        height: 9,
      ),
    ];
  }

  return list
      .asMap()
      .entries
      .map((entry) {
        final index = entry.key;
        final item = entry.value;
        if (item is String) {
          final itemUrl = forumAsString(item);
          final isVideoItem =
              forumLooksLikeVideoUrl(itemUrl) ||
              forumLooksLikeVideoUrl(videoUrl) ||
              durationSeconds > 0;
          final thumb = index < thumbs.length
              ? forumAsString(thumbs[index])
              : videoThumbUrl;
          return ForumMedia(
            type: isVideoItem ? 'VIDEO' : 'IMAGE',
            url: videoUrl.trim().isNotEmpty ? videoUrl : itemUrl,
            thumbUrl: thumb,
            ratioWidth: 1,
            ratioHeight: 1,
            durationSeconds: durationSeconds,
            width: 1,
            height: 1,
          );
        }
        return ForumMedia.fromMap(forumAsMap(item));
      })
      .toList(growable: false);
}

class ForumMedia {
  const ForumMedia({
    required this.type,
    required this.url,
    required this.thumbUrl,
    required this.ratioWidth,
    required this.ratioHeight,
    required this.durationSeconds,
    required this.width,
    required this.height,
  });

  final String type;
  final String url;
  final String thumbUrl;
  final double ratioWidth;
  final double ratioHeight;
  final int durationSeconds;
  final double width;
  final double height;

  bool get isVideo {
    final normalized = type.toUpperCase();
    return normalized.contains('VIDEO') ||
        url.toLowerCase().endsWith('.mp4') ||
        durationSeconds > 0;
  }

  double get aspectRatio {
    final ratio = ratioWidth > 0 && ratioHeight > 0
        ? ratioWidth / math.max(1, ratioHeight)
        : width > 0 && height > 0
        ? width / math.max(1, height)
        : 1.0;
    return ratio.isFinite && ratio > 0 ? ratio.toDouble() : 1.0;
  }

  String get displayUrl {
    if (thumbUrl.isNotEmpty) return thumbUrl;
    if (isVideo) return '';
    return url;
  }

  /// 列表/详情展示用：图片优先原图，避免缩略图压缩导致背景色偏差。
  String get preferredImageUrl {
    if (isVideo) return displayUrl;
    final fullUrl = url.trim();
    if (fullUrl.isNotEmpty) return fullUrl;
    return thumbUrl;
  }

  factory ForumMedia.fromMap(Map<String, dynamic> map) {
    final rawVideoUrl = forumAsString(
      map['videoUrl'] ?? forumAsMap(map['video'])['url'],
    );
    final rawUrl = forumAsString(
      map['url'] ??
          map['coverUrl'] ??
          map['imageUrl'] ??
          rawVideoUrl ??
          forumAsMap(map['cover'])['url'],
    );
    final rawType = forumAsString(map['type']);
    final inferredType = rawType.isNotEmpty
        ? rawType
        : (forumLooksLikeVideoUrl(rawVideoUrl) ||
                  forumLooksLikeVideoUrl(rawUrl) ||
                  forumAsInt(
                        map['durationSeconds'] ??
                            forumAsMap(map['video'])['durationSeconds'],
                      ) >
                      0
              ? 'VIDEO'
              : 'IMAGE');
    return ForumMedia(
      type: inferredType,
      url: rawUrl,
      thumbUrl: forumAsString(
        map['thumbUrl'] ??
            map['coverUrl'] ??
            map['thumbImage'] ??
            forumAsMap(map['video'])['coverUrl'] ??
            forumAsMap(map['video'])['thumbUrl'] ??
            forumAsMap(map['cover'])['url'],
      ),
      ratioWidth: forumAsDouble(
        map['ratioWidth'] ?? map['coverRatioWidth'] ?? map['width'] ?? map['coverWidth'],
      ),
      ratioHeight: forumAsDouble(
        map['ratioHeight'] ?? map['coverRatioHeight'] ?? map['height'] ?? map['coverHeight'],
      ),
      durationSeconds: forumAsInt(
        map['durationSeconds'] ?? map['videoDurationSeconds'],
      ),
      width: forumAsDouble(map['width']),
      height: forumAsDouble(map['height']),
    );
  }

  Map<String, dynamic> toRequestMap() {
    final normalizedType = isVideo ? 'VIDEO' : 'IMAGE';
    final normalizedWidth = width > 0 ? width.round() : ratioWidth.round();
    final normalizedHeight = height > 0 ? height.round() : ratioHeight.round();
    return {
      'type': normalizedType,
      'url': url,
      'thumbUrl': thumbUrl,
      'ratioWidth': ratioWidth.round(),
      'ratioHeight': ratioHeight.round(),
      'durationSeconds': durationSeconds,
      'width': normalizedWidth,
      'height': normalizedHeight,
      if (isVideo) ...{
        'videoUrl': url,
        'coverUrl': thumbUrl,
        'thumbImage': thumbUrl,
        'thumbImages': thumbUrl.isEmpty ? const [] : [thumbUrl],
      } else ...{
        'imageUrl': url,
      },
    };
  }

  /// 编辑已发布帖子时的媒体结构，对齐 EditAppPostReq / PostMediaDTO。
  Map<String, dynamic> toEditRequestMap() {
    final map = <String, dynamic>{
      'type': isVideo ? 'VIDEO' : 'IMAGE',
      'url': url,
      'ratioWidth': ratioWidth.round(),
      'ratioHeight': ratioHeight.round(),
    };
    if (durationSeconds > 0) {
      map['durationSeconds'] = durationSeconds;
    }
    return map;
  }
}

class ForumVideoUploadInit {
  const ForumVideoUploadInit({
    required this.method,
    required this.uploadUrl,
    required this.objectKey,
    required this.expireAt,
    required this.confirmToken,
    required this.fileUrl,
    required this.maxSizeMb,
  });

  final String method;
  final String uploadUrl;
  final String objectKey;
  final int expireAt;
  final String confirmToken;
  final String fileUrl;
  final int maxSizeMb;

  factory ForumVideoUploadInit.fromMap(Map<String, dynamic> map) {
    return ForumVideoUploadInit(
      method: forumAsString(map['method'], fallback: 'PUT'),
      uploadUrl: forumAsString(map['uploadUrl']),
      objectKey: forumAsString(map['objectKey']),
      expireAt: forumAsInt(map['expireAt']),
      confirmToken: forumAsString(map['confirmToken']),
      fileUrl: forumAsString(map['fileUrl']),
      maxSizeMb: forumAsInt(map['maxSizeMb']),
    );
  }
}

class ForumTopic {
  const ForumTopic({
    required this.id,
    required this.name,
    required this.norm,
    required this.hotScore,
    required this.selected,
  });

  final String id;
  final String name;
  final String norm;
  final int hotScore;
  final bool selected;

  String get displayName => name.isNotEmpty ? name : norm;

  ForumTopic copyWith({
    String? id,
    String? name,
    String? norm,
    int? hotScore,
    bool? selected,
  }) {
    return ForumTopic(
      id: id ?? this.id,
      name: name ?? this.name,
      norm: norm ?? this.norm,
      hotScore: hotScore ?? this.hotScore,
      selected: selected ?? this.selected,
    );
  }

  factory ForumTopic.fromMap(Map<String, dynamic> map) {
    return ForumTopic(
      id: forumAsString(
        map['id'] ?? map['topicId'] ?? map['value'] ?? map['topicNo'],
      ),
      name: forumAsString(
        map['name'] ?? map['topicName'] ?? map['label'] ?? map['title'],
      ),
      norm: forumAsString(map['norm'] ?? map['normalizedName']),
      hotScore: forumAsInt(map['hotScore'] ?? map['heat'] ?? map['score']),
      selected: forumAsBool(map['selected']),
    );
  }
}

class ForumBanner {
  const ForumBanner({
    required this.id,
    required this.imageUrl,
    required this.linkUrl,
    required this.title,
    required this.width,
    required this.height,
    required this.type,
    required this.route,
  });

  final String id;
  final String imageUrl;
  final String linkUrl;
  final String title;
  final double width;
  final double height;
  /// banner类型：POINT-积分页面, ABOUT_US-关于我们, ACTIVITY-活动页面
  final String type;
  /// 当type为ACTIVITY时，跳转的webview路由地址
  final String route;

  double get aspectRatio {
    if (width > 0 && height > 0) return width / height;
    return 173 / 90;
  }

  factory ForumBanner.fromMap(Map<String, dynamic> map) {
    return ForumBanner(
      id: forumAsString(map['id'] ?? map['bannerId']),
      imageUrl: forumAsString(
        map['imageUrl'] ??
            map['imgUrl'] ??
            map['coverUrl'] ??
            forumAsMap(map['cover'])['url'],
      ),
      linkUrl: forumAsString(
        map['linkUrl'] ?? map['jumpUrl'] ?? map['targetUrl'] ?? map['url'],
      ),
      title: forumAsString(map['title'] ?? map['name']),
      width: forumAsDouble(map['width']),
      height: forumAsDouble(map['height']),
      type: forumAsString(map['type']),
      route: forumAsString(map['route'] ?? map['routeUrl']),
    );
  }
}

class ForumPostCard {
  const ForumPostCard({
    required this.postId,
    required this.authorId,
    required this.authorName,
    required this.authorAvatar,
    required this.authorLevelNo,
    required this.authorTierIconUrl,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.link,
    required this.likeCount,
    required this.collectCount,
    required this.commentCount,
    required this.shareCount,
    required this.isLiked,
    required this.isCollected,
    required this.isFollowed,
    required this.isMine,
    required this.contentType,
    required this.cover,
    required this.videoUrl,
    required this.durationSeconds,
    required this.mediaList,
    required this.topics,
    required this.hashtags,
  });

  final String postId;
  final String authorId;
  final String authorName;
  final String authorAvatar;
  final int authorLevelNo;
  final String authorTierIconUrl;
  final String title;
  final String content;
  final String createdAt;
  final String link;
  final int likeCount;
  final int collectCount;
  final int commentCount;
  final int shareCount;
  final bool isLiked;
  final bool isCollected;
  final bool isFollowed;
  final bool isMine;
  final String contentType;
  final ForumMedia? cover;
  final String videoUrl;
  final int durationSeconds;
  final List<ForumMedia> mediaList;
  final List<ForumTopic> topics;
  final List<ForumTopic> hashtags;

  bool get isVideo {
    if (videoUrl.trim().isNotEmpty || durationSeconds > 0) return true;
    if (cover?.isVideo == true) return true;
    return mediaList.any((item) => item.isVideo);
  }

  List<ForumMedia> get displayMedia {
    if (mediaList.isNotEmpty) return mediaList;
    if (cover != null) return [cover!];
    return const [];
  }

  ForumMedia? get primaryMedia {
    if (displayMedia.isNotEmpty) return displayMedia.first;
    return null;
  }

  ForumMedia? get firstVideoMedia {
    for (final item in displayMedia) {
      if (item.isVideo) return item;
    }
    return null;
  }

  /// 用于分享的帖子链接：优先接口 [link]，否则回退 H5 详情页。
  String get resolvedShareLink {
    final trimmed = link.trim();
    if (trimmed.isNotEmpty) {
      if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
        return trimmed;
      }
      final deepLinkMatch =
          RegExp(r'forum/post/([^/?#]+)').firstMatch(trimmed);
      if (deepLinkMatch != null) {
        return 'https://m.eclife.com/forum/post/${deepLinkMatch.group(1)}';
      }
      return trimmed;
    }
    final id = postId.trim();
    if (id.isEmpty) return '';
    return 'https://m.eclife.com/forum/post/$id';
  }

  ForumPostCard copyWith({
    String? authorId,
    String? authorName,
    String? authorAvatar,
    int? authorLevelNo,
    String? authorTierIconUrl,
    String? title,
    String? contentType,
    String? link,
    int? likeCount,
    int? collectCount,
    int? commentCount,
    int? shareCount,
    bool? isLiked,
    bool? isCollected,
    bool? isFollowed,
    bool? isMine,
  }) {
    return ForumPostCard(
      postId: postId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      authorLevelNo: authorLevelNo ?? this.authorLevelNo,
      authorTierIconUrl: authorTierIconUrl ?? this.authorTierIconUrl,
      title: title ?? this.title,
      content: content,
      createdAt: createdAt,
      link: link ?? this.link,
      likeCount: likeCount ?? this.likeCount,
      collectCount: collectCount ?? this.collectCount,
      commentCount: commentCount ?? this.commentCount,
      shareCount: shareCount ?? this.shareCount,
      isLiked: isLiked ?? this.isLiked,
      isCollected: isCollected ?? this.isCollected,
      isFollowed: isFollowed ?? this.isFollowed,
      isMine: isMine ?? this.isMine,
      contentType: contentType ?? this.contentType,
      cover: cover,
      videoUrl: videoUrl,
      durationSeconds: durationSeconds,
      mediaList: mediaList,
      topics: topics,
      hashtags: hashtags,
    );
  }

  factory ForumPostCard.fromMap(Map<String, dynamic> map) {
    final authorMap = forumAsMap(map['author']);
    final postAuthorMap = forumAsMap(map['postAuthor']);
    final userMap = forumAsMap(map['user']);
    final authorId = forumAsString(
      authorMap['authorId'] ??
          authorMap['consumerId'] ??
          authorMap['userId'] ??
          authorMap['uid'] ??
          authorMap['id'] ??
          authorMap['memberId'] ??
          postAuthorMap['authorId'] ??
          postAuthorMap['consumerId'] ??
          postAuthorMap['userId'] ??
          postAuthorMap['uid'] ??
          postAuthorMap['id'] ??
          postAuthorMap['memberId'] ??
          userMap['authorId'] ??
          userMap['consumerId'] ??
          userMap['userId'] ??
          userMap['uid'] ??
          userMap['id'] ??
          userMap['memberId'] ??
          map['authorId'] ??
          map['consumerId'] ??
          map['userId'] ??
          map['uid'] ??
          map['creatorId'] ??
          map['memberId'] ??
          map['publishUserId'] ??
          map['createUserId'],
    );
    final videoUrl = forumAsString(
      map['videoUrl'] ?? forumAsMap(map['video'])['url'],
    );
    final videoThumbUrl = forumAsString(
      map['coverUrl'] ??
          map['thumbUrl'] ??
          map['thumbImage'] ??
          forumAsMap(map['video'])['coverUrl'] ??
          forumAsMap(map['video'])['thumbUrl'],
    );
    final durationSeconds = forumAsInt(
      map['durationSeconds'] ?? forumAsMap(map['video'])['durationSeconds'],
    );
    final mediaList = forumParseMediaList(
      map['mediaList'] ??
          map['medias'] ??
          map['imageList'] ??
          map['images'] ??
          map['videos'],
      rawThumbs: map['thumbImages'],
      videoUrl: videoUrl,
      videoThumbUrl: videoThumbUrl,
      durationSeconds: durationSeconds,
    );
    final coverMap = forumAsMap(map['cover']);
    final cover = coverMap.isEmpty
        ? (mediaList.isNotEmpty ? mediaList.first : null)
        : ForumMedia.fromMap(coverMap);
    return ForumPostCard(
      postId: forumAsString(
        map['postId'] ??
            map['bizId'] ??
            map['id'] ??
            map['draftId'] ??
            map['urlName'],
      ),
      authorId: authorId,
      authorName: forumAsString(
        map['authorName'] ??
            map['consumerName'] ??
            map['username'] ??
            authorMap['username'] ??
            postAuthorMap['username'] ??
            userMap['username'] ??
            authorMap['nickname'] ??
            postAuthorMap['nickname'] ??
            userMap['nickname'] ??
            authorMap['name'],
        fallback: 'Unknown',
      ),
      authorAvatar: forumAsString(
        map['authorAvatar'] ??
            map['avatar'] ??
            map['consumerAvatar'] ??
            authorMap['avatar'] ??
            postAuthorMap['avatar'] ??
            userMap['avatar'] ??
            authorMap['avatarUrl'] ??
            postAuthorMap['avatarUrl'] ??
            userMap['avatarUrl'],
      ),
      authorLevelNo: forumAsInt(map['authorLevelNo']),
      authorTierIconUrl: forumAsString(
        map['authorTierIconUrl'] ?? map['levelIcon'],
      ),
      title: forumAsString(map['title']),
      content: forumAsString(
        map['content'] ?? map['desc'] ?? map['description'],
      ),
      createdAt: forumAsString(
        map['timeAgo'] ??
            map['createdAt'] ??
            map['createTime'] ??
            map['updatedAt'],
      ),
      link: forumAsString(map['link'] ?? map['shareLink'] ?? map['jumpUrl']),
      likeCount: forumAsInt(map['likeCount'] ?? map['praiseCount'] ?? map['thumbCount']),
      collectCount: forumAsInt(map['collectCount'] ?? map['saveCount']),
      commentCount: forumAsInt(
        map['commentCount'] ?? map['replyCount'] ?? map['commentsCount'],
      ),
      shareCount: forumParseShareCount(map),
      isLiked: forumAsBool(map['isLiked'] ?? map['likedByMe']),
      isCollected: forumAsBool(
        map['isCollected'] ?? map['isSaved'] ?? map['collectedByMe'],
      ),
      isFollowed: _parsePostFollowedByMe(map),
      isMine: forumAsBool(map['isMine'] ?? map['mine']),
      contentType: _forumParseContentType(map),
      cover: cover,
      videoUrl: videoUrl,
      durationSeconds: durationSeconds,
      mediaList: mediaList,
      topics: forumAsList(map['topics'])
          .map((item) {
            if (item is String) {
              return ForumTopic(
                id: item,
                name: item,
                norm: item,
                hotScore: 0,
                selected: false,
              );
            }
            return ForumTopic.fromMap(forumAsMap(item));
          })
          .toList(growable: false),
      hashtags: forumAsMapList(
        map['hashtags'],
      ).map(ForumTopic.fromMap).toList(growable: false),
    );
  }

  /// 从 `comments/tree` 响应中解析帖子摘要（根节点或 preview/post 等嵌套）。
  static ForumPostCard? tryParseCommentTreePostMeta(Map<String, dynamic> map) {
    const nestedKeys = [
      'post',
      'postInfo',
      'postDetail',
      'postSummary',
      'postVo',
      'preview',
    ];
    for (final key in nestedKeys) {
      final nested = forumAsMap(map[key]);
      if (nested.isEmpty) continue;
      final card = ForumPostCard.fromMap(nested);
      if (card.postId.isNotEmpty) return card;
    }
    final postId = forumAsString(map['postId'] ?? map['id'] ?? map['bizId']);
    if (postId.isNotEmpty) {
      return ForumPostCard.fromMap(map);
    }
    return null;
  }
}

int forumParseShareCount(Map<String, dynamic> map) {
  final stats = forumAsMap(map['stats']);
  final post = forumAsMap(map['post']);
  final preview = forumAsMap(map['preview']);
  return forumAsInt(
    map['shareCount'] ??
        map['repostCount'] ??
        map['repostsCount'] ??
        map['forwardCount'] ??
        map['shareNum'] ??
        stats['shareCount'] ??
        stats['repostCount'] ??
        post['shareCount'] ??
        post['repostCount'] ??
        preview['shareCount'] ??
        preview['repostCount'],
  );
}

class ForumSearchSuggestion {
  const ForumSearchSuggestion({
    required this.rawKey,
    required this.highlightKey,
  });

  final String rawKey;
  final String highlightKey;

  String get displayText => highlightKey.isNotEmpty ? highlightKey : rawKey;

  factory ForumSearchSuggestion.fromMap(Map<String, dynamic> map) {
    return ForumSearchSuggestion(
      rawKey: forumAsString(map['rawKey']),
      highlightKey: forumAsString(map['highlightKey']),
    );
  }
}

class ForumHotWord {
  const ForumHotWord({
    required this.keyword,
    required this.rank,
    required this.score,
  });

  final String keyword;
  final int rank;
  final String score;

  factory ForumHotWord.fromMap(Map<String, dynamic> map) {
    return ForumHotWord(
      keyword: forumAsString(map['keyword']),
      rank: forumAsInt(map['rank']),
      score: forumAsString(map['score']),
    );
  }
}

class ForumSearchPageData {
  const ForumSearchPageData({
    required this.query,
    required this.type,
    required this.sort,
    required this.sessionId,
    required this.items,
    required this.nextCursor,
    required this.hasMore,
    required this.facetCounts,
  });

  final String query;
  final String type;
  final String sort;
  final String sessionId;
  final List<ForumPostCard> items;
  final String nextCursor;
  final bool hasMore;
  final Map<String, int> facetCounts;

  factory ForumSearchPageData.fromMap(Map<String, dynamic> map) {
    final counts = forumAsMap(
      forumAsMap(map['facets'])['counts'],
    ).map((key, value) => MapEntry(key, forumAsInt(value)));
    return ForumSearchPageData(
      query: forumAsString(map['q']),
      type: forumAsString(map['type']),
      sort: forumAsString(map['sort']),
      sessionId: forumAsString(map['sessionId']),
      items: forumAsMapList(
        map['items'],
      ).map((item) => ForumPostCard.fromMap(item)).toList(growable: false),
      nextCursor: forumAsString(map['nextCursor']),
      hasMore: forumAsBool(map['hasMore']),
      facetCounts: counts,
    );
  }
}

class ForumFeedPage {
  const ForumFeedPage({
    required this.sessionId,
    required this.nextCursor,
    required this.hasMore,
    required this.list,
  });

  final String sessionId;
  final String nextCursor;
  final bool hasMore;
  final List<ForumPostCard> list;

  factory ForumFeedPage.fromMap(Map<String, dynamic> map) {
    return ForumFeedPage(
      sessionId: forumAsString(map['sessionId']),
      nextCursor: forumAsString(map['nextCursor']),
      hasMore: forumAsBool(map['hasMore']),
      list: forumAsMapList(
        map['list'] ?? map['records'] ?? map['items'],
      ).map(ForumPostCard.fromMap).toList(growable: false),
    );
  }
}

class ForumComment {
  const ForumComment({
    required this.commentId,
    required this.postId,
    required this.parentId,
    required this.authorId,
    required this.authorName,
    required this.authorAvatar,
    required this.content,
    required this.createdAt,
    required this.likeCount,
    required this.replyCount,
    required this.isLiked,
    required this.previewReplies,
    required this.mediaList,
    required this.hasMoreReplies,
  });

  final String commentId;
  final String postId;
  final String parentId;
  final String authorId;
  final String authorName;
  final String authorAvatar;
  final String content;
  final String createdAt;
  final int likeCount;
  final int replyCount;
  final bool isLiked;
  final List<ForumComment> previewReplies;
  final List<ForumMedia> mediaList;
  final bool hasMoreReplies;

  bool get isTopLevel => parentId.trim().isEmpty;

  ForumComment copyWith({
    int? likeCount,
    bool? isLiked,
    List<ForumComment>? previewReplies,
    int? replyCount,
    bool? hasMoreReplies,
  }) {
    return ForumComment(
      commentId: commentId,
      postId: postId,
      parentId: parentId,
      authorId: authorId,
      authorName: authorName,
      authorAvatar: authorAvatar,
      content: content,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      replyCount: replyCount ?? this.replyCount,
      isLiked: isLiked ?? this.isLiked,
      previewReplies: previewReplies ?? this.previewReplies,
      mediaList: mediaList,
      hasMoreReplies: hasMoreReplies ?? this.hasMoreReplies,
    );
  }

  factory ForumComment.fromMap(Map<String, dynamic> map) {
    final previewReplies = forumAsMapList(
      map['previewReplies'] ??
          map['replyPreviewList'] ??
          map['children'] ??
          map['replies'],
    ).map(ForumComment.fromMap).toList(growable: false);
    return ForumComment(
      commentId: forumAsString(map['commentId'] ?? map['id']),
      postId: forumAsString(map['postId']),
      parentId: forumAsString(map['parentId']),
      authorId: forumAsString(
        map['authorId'] ?? map['consumerId'] ?? map['userId'],
      ),
      authorName: forumAsString(
        map['authorName'] ??
            map['consumerName'] ??
            map['username'] ??
            map['displayName'],
        fallback: 'Unknown',
      ),
      authorAvatar: forumAsString(
        map['authorAvatar'] ?? map['avatar'] ?? map['consumerAvatar'],
      ),
      content: forumAsString(map['content']),
      createdAt: forumAsString(
        map['timeAgo'] ??
            map['createdAt'] ??
            map['createTime'] ??
            map['commentTime'],
      ),
      likeCount: forumAsInt(map['likeCount']),
      replyCount: forumAsInt(map['replyCount']),
      isLiked: forumAsBool(map['isLiked'] ?? map['likedByMe']),
      previewReplies: previewReplies,
      mediaList: forumParseMediaList(
        map['mediaList'] ?? map['medias'] ?? map['images'],
      ),
      hasMoreReplies: forumAsBool(
        map['hasMoreReplies'] ??
            map['hasMore'] ??
            (forumAsInt(map['replyCount']) > previewReplies.length),
      ),
    );
  }
}

class ForumCommentPage {
  const ForumCommentPage({
    required this.list,
    required this.currentPage,
    required this.pageSize,
    required this.hasMore,
    required this.nextCursor,
    this.postMeta,
  });

  final List<ForumComment> list;
  final int currentPage;
  final int pageSize;
  final bool hasMore;
  final String nextCursor;
  /// `comments/tree` 根节点附带的帖子摘要（含 shareCount 等统计）。
  final ForumPostCard? postMeta;

  factory ForumCommentPage.fromMap(Map<String, dynamic> map) {
    final rawRecords = forumAsMapList(map['records']);
    final treeList = rawRecords
        .map((item) {
          final top = ForumComment.fromMap(forumAsMap(item['top']));
          final repliesPage = forumAsMap(item['repliesPage']);
          final replyRecords = forumAsMapList(
            repliesPage['records'] ?? repliesPage['list'],
          ).map(ForumComment.fromMap).toList(growable: false);
          final totalReplies = forumAsInt(
            repliesPage['total'] ?? top.replyCount,
          );
          return top.copyWith(
            previewReplies: replyRecords,
            replyCount: totalReplies > replyRecords.length
                ? totalReplies
                : replyRecords.length,
            hasMoreReplies:
                forumAsBool(repliesPage['hasMore']) ||
                totalReplies > replyRecords.length,
          );
        })
        .where((item) => item.commentId.isNotEmpty)
        .toList(growable: false);

    final postMeta = ForumPostCard.tryParseCommentTreePostMeta(map);

    return ForumCommentPage(
      list: treeList.isNotEmpty
          ? treeList
          : forumAsMapList(
              map['list'] ?? map['records'] ?? map['items'],
            ).map(ForumComment.fromMap).toList(growable: false),
      currentPage: forumAsInt(map['page'] ?? map['current'] ?? map['pageNo']),
      pageSize: forumAsInt(map['size'] ?? map['pageSize'] ?? map['limit']),
      hasMore: forumAsBool(
        map['hasMore'] ??
            (forumAsInt(map['current']) < forumAsInt(map['pages'])),
      ),
      nextCursor: forumAsString(map['nextCursor']),
      postMeta: postMeta,
    );
  }
}

class ForumMentionUser {
  const ForumMentionUser({
    required this.userId,
    required this.displayName,
    required this.avatar,
    required this.subtitle,
  });

  final String userId;
  final String displayName;
  final String avatar;
  final String subtitle;

  factory ForumMentionUser.fromMap(
    Map<String, dynamic> map, {
    List<String> subtitleKeys = const [
      'likeAgo',
      'collectAgo',
      'timeAgo',
      'likedAt',
      'createdAt',
      'createTime',
      'lastMessageTime',
      'subtitle',
      'desc',
    ],
  }) {
    return ForumMentionUser(
      userId: forumAsString(
        map['userId'] ??
            map['consumerId'] ??
            map['consumerID'] ??
            map['peerConsumerId'] ??
            map['targetConsumerId'] ??
            map['followConsumerId'] ??
            map['authorId'] ??
            map['uid'] ??
            map['id'] ??
            map['value'],
      ),
      displayName: forumAsString(
        map['userName'] ??
            map['consumerName'] ??
            map['displayName'] ??
            map['peerNickname'] ??
            map['name'] ??
            map['nickName'] ??
            map['nickname'] ??
            map['username'] ??
            map['label'],
      ),
      avatar: forumAsString(
        map['userAvatar'] ??
            map['avatar'] ??
            map['peerAvatar'] ??
            map['avatarUrl'] ??
            map['headImage'] ??
            map['consumerAvatar'] ??
            map['headImg'],
      ),
      subtitle: forumFirstNonEmptyString(map, subtitleKeys),
    );
  }
}

class ForumUserRelationState {
  const ForumUserRelationState({
    required this.isFollowed,
    required this.isBlocked,
  });

  final bool isFollowed;
  final bool isBlocked;

  factory ForumUserRelationState.fromMap(Map<String, dynamic> map) {
    final relation = forumAsString(map['relation']).trim().toUpperCase();
    return ForumUserRelationState(
      isFollowed:
          forumAsBool(
            map['isFollowed'] ??
                map['isFollowing'] ??
                map['followed'] ??
                map['following'],
          ) ||
          relation == 'FOLLOWING' ||
          relation == 'MUTUAL' ||
          relation == 'FOLLOW_EACH_OTHER',
      isBlocked: forumAsBool(map['isBlocked'] ?? map['blocked']),
    );
  }
}

class ForumUserProfileSummary {
  const ForumUserProfileSummary({
    required this.username,
    required this.avatar,
    required this.bio,
    required this.location,
    required this.gender,
    required this.age,
    required this.followers,
    required this.following,
    required this.relation,
    required this.link,
  });

  final String username;
  final String avatar;
  final String bio;
  final String location;
  final String gender;
  final int age;
  final int followers;
  final int following;
  final String relation;
  final String link;

  bool get isFollowed {
    final normalized = relation.trim().toUpperCase();
    return normalized == '1' ||
        normalized == 'TRUE' ||
        normalized == 'YES' ||
        normalized == 'FOLLOWING' ||
        normalized == 'MUTUAL' ||
        normalized == 'FOLLOW_EACH_OTHER';
  }

  factory ForumUserProfileSummary.fromMap(Map<String, dynamic> map) {
    return ForumUserProfileSummary(
      username: forumAsString(map['username']),
      avatar: forumAsString(map['avatar']),
      bio: forumAsString(map['bio']),
      location: forumAsString(map['location']),
      gender: forumAsString(map['gender']),
      age: forumAsInt(map['age']),
      followers: forumAsInt(map['followers']),
      following: forumAsInt(map['following']),
      relation: forumAsString(map['relation']),
      link: forumAsString(map['link']),
    );
  }
}

class ForumMemberPage {
  const ForumMemberPage({
    required this.nextCursor,
    required this.hasMore,
    required this.users,
  });

  final String nextCursor;
  final bool hasMore;
  final List<ForumMentionUser> users;

  factory ForumMemberPage.fromMap(
    Map<String, dynamic> map, {
    List<String> subtitleKeys = const [
      'likeAgo',
      'collectAgo',
      'timeAgo',
      'likedAt',
      'createdAt',
      'createTime',
      'lastMessageTime',
      'subtitle',
      'desc',
    ],
  }) {
    return ForumMemberPage(
      nextCursor: forumAsString(map['nextCursor']),
      hasMore: forumAsBool(map['hasMore']),
      users: forumAsMapList(
        map['list'] ?? map['records'] ?? map['items'],
      )
          .map(
            (item) => ForumMentionUser.fromMap(
              item,
              subtitleKeys: subtitleKeys,
            ),
          )
          .toList(growable: false),
    );
  }
}

String forumLevelNameByNo(int levelNo) {
  if (levelNo <= 0) return 'New Explorer';
  if (levelNo <= 3) return 'Novice Entry';
  if (levelNo <= 6) return 'Growth & Progression';
  if (levelNo <= 9) return 'Professional Deepening';
  if (levelNo <= 12) return 'Authority & Leadership';
  return 'Legendary Hall';
}

class ForumExpSummary {
  const ForumExpSummary({
    required this.expTotal,
    required this.levelNo,
    required this.nextLevelNo,
    required this.levelNameEn,
    required this.levelMaxExp,
    required this.expPercent,
    required this.todayExp,
    required this.todayDailyDone,
    required this.todayDailyTotal,
    required this.consecutiveLoginDays,
    required this.tierIconUrl,
  });

  final int expTotal;
  final int levelNo;
  final int nextLevelNo;
  final String levelNameEn;
  final int levelMaxExp;
  final double expPercent;
  final int todayExp;
  final int todayDailyDone;
  final int todayDailyTotal;
  final int consecutiveLoginDays;
  final String tierIconUrl;

  String get displayLevelName =>
      levelNameEn.trim().isNotEmpty ? levelNameEn : forumLevelNameByNo(levelNo);

  bool get hasNextLevel => nextLevelNo > levelNo && levelMaxExp > 0;

  double get progressRatio {
    if (expPercent > 0) {
      final normalized = expPercent > 1 ? expPercent / 100 : expPercent;
      return normalized.clamp(0, 1).toDouble();
    }
    if (levelMaxExp <= 0) return 0;
    return (expTotal / math.max(1, levelMaxExp)).clamp(0, 1).toDouble();
  }

  String get progressTitle =>
      hasNextLevel ? 'Progress to Level $nextLevelNo' : 'Max Level Reached';

  String get progressText => hasNextLevel && levelMaxExp > 0
      ? '$expTotal / $levelMaxExp XP'
      : '$expTotal XP';

  factory ForumExpSummary.fromMap(Map<String, dynamic> map) {
    return ForumExpSummary(
      expTotal: forumAsInt(map['expTotal']),
      levelNo: forumAsInt(map['levelNo']),
      nextLevelNo: forumAsInt(map['nextLevelNo']),
      levelNameEn: forumAsString(
        map['levelNameEN'] ?? map['levelNameEn'] ?? map['levelName'],
      ),
      levelMaxExp: forumAsInt(map['levelMaxExp']),
      expPercent: forumAsDouble(map['expPercent']),
      todayExp: forumAsInt(map['todayExp']),
      todayDailyDone: forumAsInt(map['todayDailyDone']),
      todayDailyTotal: forumAsInt(map['todayDailyTotal']),
      consecutiveLoginDays: forumAsInt(map['consecutiveLoginDays']),
      tierIconUrl: forumAsString(map['tierIconUrl']),
    );
  }
}

class ForumExpTask {
  const ForumExpTask({
    required this.name,
    required this.subtitle,
    required this.iconUrl,
    required this.expValue,
    required this.dailyLimit,
    required this.completed,
    required this.progressPercent,
    required this.remark,
  });

  final String name;
  final String subtitle;
  final String iconUrl;
  final int expValue;
  final int dailyLimit;
  final int completed;
  final double progressPercent;
  final String remark;

  bool get isCompleted =>
      dailyLimit > 0 ? completed >= dailyLimit : normalizedProgress >= 1;

  double get normalizedProgress {
    if (dailyLimit > 0) {
      return (completed / math.max(1, dailyLimit)).clamp(0, 1).toDouble();
    }
    final normalized = progressPercent > 1
        ? progressPercent / 100
        : progressPercent;
    return normalized.clamp(0, 1).toDouble();
  }

  bool get shouldShowProgressBar =>
      dailyLimit > 1 ||
      completed > 1 ||
      (!isCompleted && normalizedProgress > 0);

  String get description {
    if (subtitle.trim().isNotEmpty) return subtitle.trim();
    return remark.trim();
  }

  factory ForumExpTask.fromMap(Map<String, dynamic> map) {
    return ForumExpTask(
      name: forumAsString(map['name']),
      subtitle: forumAsString(map['subtitle']),
      iconUrl: forumAsString(map['iconUrl']),
      expValue: forumAsInt(map['expValue']),
      dailyLimit: forumAsInt(map['dailyLimit']),
      completed: forumAsInt(map['completed']),
      progressPercent: forumAsDouble(map['progressPercent']),
      remark: forumAsString(map['remark']),
    );
  }
}

class ForumExpRuleTasks {
  const ForumExpRuleTasks({
    required this.dailyTasks,
    required this.advancedTasks,
  });

  final List<ForumExpTask> dailyTasks;
  final List<ForumExpTask> advancedTasks;

  factory ForumExpRuleTasks.fromMap(Map<String, dynamic> map) {
    return ForumExpRuleTasks(
      dailyTasks: forumAsMapList(
        map['dailyTasks'],
      ).map(ForumExpTask.fromMap).toList(growable: false),
      advancedTasks: forumAsMapList(
        map['advancedTasks'],
      ).map(ForumExpTask.fromMap).toList(growable: false),
    );
  }
}

class ForumExpTier {
  const ForumExpTier({
    required this.name,
    required this.iconUrl,
    required this.discountRateDesc,
    required this.levelRange,
    required this.expRange,
  });

  final String name;
  final String iconUrl;
  final String discountRateDesc;
  final String levelRange;
  final String expRange;

  factory ForumExpTier.fromMap(Map<String, dynamic> map) {
    return ForumExpTier(
      name: forumAsString(map['name']),
      iconUrl: forumAsString(map['iconUrl']),
      discountRateDesc: forumAsString(map['discountRateDesc']),
      levelRange: forumAsString(map['levelRange']),
      expRange: forumAsString(map['expRange']),
    );
  }
}
