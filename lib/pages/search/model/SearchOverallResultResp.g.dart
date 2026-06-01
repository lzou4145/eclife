// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'SearchOverallResultResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchOverallResultResp _$SearchOverallResultRespFromJson(
  Map<String, dynamic> json,
) => SearchOverallResultResp()
  ..code = (json['code'] as num?)?.toInt()
  ..message = json['message'] as String?
  ..result = json['result'] == null
      ? null
      : AppSearchResultVO.fromJson(json['result'] as Map<String, dynamic>);

Map<String, dynamic> _$SearchOverallResultRespToJson(
  SearchOverallResultResp instance,
) => <String, dynamic>{
  'code': instance.code,
  'message': instance.message,
  'result': instance.result,
};

AppSearchResultVO _$AppSearchResultVOFromJson(Map<String, dynamic> json) =>
    AppSearchResultVO()
      ..q = json['q'] as String?
      ..type = json['type'] as String?
      ..sort = json['sort'] as String?
      ..sessionId = json['sessionId'] as String?
      ..items = (json['items'] as List<dynamic>?)
          ?.map(
            (e) => AppSearchDynamicResultVO.fromJson(e as Map<String, dynamic>),
          )
          .toList()
      ..facets = json['facets'] == null
          ? null
          : FacetsVO.fromJson(json['facets'] as Map<String, dynamic>);

Map<String, dynamic> _$AppSearchResultVOToJson(AppSearchResultVO instance) =>
    <String, dynamic>{
      'q': instance.q,
      'type': instance.type,
      'sort': instance.sort,
      'sessionId': instance.sessionId,
      'items': instance.items,
      'facets': instance.facets,
    };

AppSearchDynamicResultVO _$AppSearchDynamicResultVOFromJson(
  Map<String, dynamic> json,
) => AppSearchDynamicResultVO()
  ..itemType = json['itemType'] as String?
  ..id = json['id'] as String?
  ..name = json['name'] as String?
  ..urlName = json['urlName'] as String?
  ..title = json['title'] as String?
  ..cover = json['cover'] == null
      ? null
      : AppSearchDynamicCoverVO.fromJson(json['cover'] as Map<String, dynamic>)
  ..videoUrl = json['videoUrl'] as String?
  ..durationSeconds = (json['durationSeconds'] as num?)?.toInt()
  ..likeCount = (json['likeCount'] as num?)?.toInt()
  ..isLiked = json['isLiked'] as bool?
  ..createdAt = json['createdAt'] as String?
  ..author = json['author'] == null
      ? null
      : AppSearchDynamicAuthorVO.fromJson(
          json['author'] as Map<String, dynamic>,
        )
  ..avatarUrl = json['avatarUrl'] as String?
  ..isFollowing = json['isFollowing'] as bool?
  ..bio = json['bio'] as String?
  ..fansCount = json['fansCount'] as String?;

Map<String, dynamic> _$AppSearchDynamicResultVOToJson(
  AppSearchDynamicResultVO instance,
) => <String, dynamic>{
  'itemType': instance.itemType,
  'id': instance.id,
  'name': ?instance.name,
  'urlName': ?instance.urlName,
  'title': instance.title,
  'cover': instance.cover,
  'videoUrl': ?instance.videoUrl,
  'durationSeconds': ?instance.durationSeconds,
  'likeCount': instance.likeCount,
  'isLiked': instance.isLiked,
  'createdAt': instance.createdAt,
  'author': instance.author,
  'avatarUrl': ?instance.avatarUrl,
  'isFollowing': ?instance.isFollowing,
  'bio': ?instance.bio,
  'fansCount': instance.fansCount,
};

AppSearchDynamicCoverVO _$AppSearchDynamicCoverVOFromJson(
  Map<String, dynamic> json,
) => AppSearchDynamicCoverVO()
  ..type = json['type'] as String?
  ..url = json['url'] as String?
  ..width = (json['width'] as num?)?.toInt()
  ..height = (json['height'] as num?)?.toInt();

Map<String, dynamic> _$AppSearchDynamicCoverVOToJson(
  AppSearchDynamicCoverVO instance,
) => <String, dynamic>{
  'type': instance.type,
  'url': instance.url,
  'width': instance.width,
  'height': instance.height,
};

AppSearchDynamicAuthorVO _$AppSearchDynamicAuthorVOFromJson(
  Map<String, dynamic> json,
) => AppSearchDynamicAuthorVO()
  ..userId = json['userId'] as String?
  ..name = json['name'] as String?
  ..avatarUrl = json['avatarUrl'] as String?;

Map<String, dynamic> _$AppSearchDynamicAuthorVOToJson(
  AppSearchDynamicAuthorVO instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'name': instance.name,
  'avatarUrl': instance.avatarUrl,
};

FacetsVO _$FacetsVOFromJson(Map<String, dynamic> json) =>
    FacetsVO()
      ..counts = json['counts'] == null
          ? null
          : CountsVO.fromJson(json['counts'] as Map<String, dynamic>);

Map<String, dynamic> _$FacetsVOToJson(FacetsVO instance) => <String, dynamic>{
  'counts': instance.counts,
};

CountsVO _$CountsVOFromJson(Map<String, dynamic> json) => CountsVO()
  ..ALL = (json['ALL'] as num?)?.toInt()
  ..IDEAS = (json['IDEAS'] as num?)?.toInt()
  ..POSTS = (json['POSTS'] as num?)?.toInt()
  ..USERS = (json['USERS'] as num?)?.toInt();

Map<String, dynamic> _$CountsVOToJson(CountsVO instance) => <String, dynamic>{
  'ALL': instance.ALL,
  'IDEAS': instance.IDEAS,
  'POSTS': instance.POSTS,
  'USERS': instance.USERS,
};
