// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'FollowingListResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FollowingListResp _$FollowingListRespFromJson(Map<String, dynamic> json) =>
    FollowingListResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = json['result'] == null
          ? null
          : FollowingListData.fromJson(json['result'] as Map<String, dynamic>);

Map<String, dynamic> _$FollowingListRespToJson(FollowingListResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

FollowingListData _$FollowingListDataFromJson(Map<String, dynamic> json) =>
    FollowingListData()
      ..list = (json['list'] as List<dynamic>?)
          ?.map((e) => FollowingModel.fromJson(e as Map<String, dynamic>))
          .toList();

Map<String, dynamic> _$FollowingListDataToJson(FollowingListData instance) =>
    <String, dynamic>{'list': instance.list};

FollowingModel _$FollowingModelFromJson(Map<String, dynamic> json) =>
    FollowingModel()
      ..cover = json['cover'] == null
          ? null
          : CoverModel.fromJson(json['cover'] as Map<String, dynamic>)
      ..title = json['title'] as String?
      ..authorAvatar = json['authorAvatar'] as String?
      ..authorName = json['authorName'] as String?
      ..likeCount = (json['likeCount'] as num?)?.toInt()
      ..contentType = json['contentType'] as String?
      ..bizId = json['bizId'] as String?
      ..isLiked = json['isLiked'] as String?;

Map<String, dynamic> _$FollowingModelToJson(FollowingModel instance) =>
    <String, dynamic>{
      'cover': instance.cover,
      'title': instance.title,
      'authorAvatar': instance.authorAvatar,
      'authorName': instance.authorName,
      'likeCount': instance.likeCount,
      'contentType': instance.contentType,
      'bizId': instance.bizId,
      'isLiked': instance.isLiked,
    };
