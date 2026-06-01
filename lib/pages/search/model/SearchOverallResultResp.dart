import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'SearchOverallResultResp.g.dart';

@JsonSerializable()
class SearchOverallResultResp extends BaseResp {
  /// 聚合搜索结果（含生效参数与列表）
  AppSearchResultVO? result;

  SearchOverallResultResp();

  factory SearchOverallResultResp.fromJson(Map<String, dynamic> json) =>
      _$SearchOverallResultRespFromJson(json);

  @override
  SearchOverallResultResp parseFromMap(Map<String, dynamic> map) {
    return SearchOverallResultResp.fromJson(map);
  }
}

@JsonSerializable()
class AppSearchResultVO {
  /// 实际生效的搜索词（规范化后的 q）
  String? q;

  /// ALL / IDEAS / POSTS / USERS
  String? type;

  /// RECOMMENDED / NEWEST / MOST_LIKED
  String? sort;

  /// sort=RECOMMENDED 时由后端生成并回传
  String? sessionId;

  List<AppSearchDynamicResultVO>? items;

  AppSearchResultVO();

  FacetsVO? facets;

  factory AppSearchResultVO.fromJson(Map<String, dynamic> json) =>
      _$AppSearchResultVOFromJson(json);
}

/// 搜索动态条目：IDEA / POST / USER，按 [itemType] 使用对应字段
@JsonSerializable()
class AppSearchDynamicResultVO {
  /// `IDEA` / `POST` / `USER` 等
  String? itemType;

  String? id;

  /// USER：昵称（顶层）；IDEA/POST 一般无此字段
  @JsonKey(includeIfNull: false)
  String? name;

  /// 方案 WEB 路由（IDEA）；POST/USER 通常无此字段
  @JsonKey(includeIfNull: false)
  String? urlName;

  String? title;

  AppSearchDynamicCoverVO? cover;

  /// 帖子首图为视频时的播放地址；非视频为 null，序列化时不输出
  @JsonKey(includeIfNull: false)
  String? videoUrl;

  /// 视频时长（秒）；非视频为 null，序列化时不输出
  @JsonKey(includeIfNull: false)
  int? durationSeconds;

  int? likeCount;

  bool? isLiked;

  /// ISO 8601
  String? createdAt;

  AppSearchDynamicAuthorVO? author;

  /// USER：头像 URL；IDEA/POST 一般用 [author.avatarUrl]
  @JsonKey(includeIfNull: false)
  String? avatarUrl;

  /// USER：当前用户是否已关注
  @JsonKey(includeIfNull: false)
  bool? isFollowing;

  /// USER：个人简介
  @JsonKey(includeIfNull: false)
  String? bio;

  String? fansCount;

  AppSearchDynamicResultVO();

  factory AppSearchDynamicResultVO.fromJson(Map<String, dynamic> json) =>
      _$AppSearchDynamicResultVOFromJson(json);
}

@JsonSerializable()
class AppSearchDynamicCoverVO {
  /// IMAGE / VIDEO
  String? type;

  String? url;

  int? width;

  int? height;

  AppSearchDynamicCoverVO();

  factory AppSearchDynamicCoverVO.fromJson(Map<String, dynamic> json) =>
      _$AppSearchDynamicCoverVOFromJson(json);
}

@JsonSerializable()
class AppSearchDynamicAuthorVO {
  String? userId;

  String? name;

  String? avatarUrl;

  AppSearchDynamicAuthorVO();

  factory AppSearchDynamicAuthorVO.fromJson(Map<String, dynamic> json) =>
      _$AppSearchDynamicAuthorVOFromJson(json);
}

@JsonSerializable()
class FacetsVO {
  CountsVO? counts;

  FacetsVO();

  factory FacetsVO.fromJson(Map<String, dynamic> json) =>
      _$FacetsVOFromJson(json);
}

@JsonSerializable()
class CountsVO {
  int? ALL;
  int? IDEAS;
  int? POSTS;
  int? USERS;

  CountsVO();

  factory CountsVO.fromJson(Map<String, dynamic> json) =>
      _$CountsVOFromJson(json);
}
