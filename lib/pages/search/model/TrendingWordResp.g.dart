// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'TrendingWordResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrendingWordResp _$TrendingWordRespFromJson(Map<String, dynamic> json) =>
    TrendingWordResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = (json['result'] as List<dynamic>?)
          ?.map((e) => TrendingWordVO.fromJson(e as Map<String, dynamic>))
          .toList();

Map<String, dynamic> _$TrendingWordRespToJson(TrendingWordResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

TrendingWordVO _$TrendingWordVOFromJson(Map<String, dynamic> json) =>
    TrendingWordVO()
      ..keyword = json['keyword'] as String?
      ..rank = (json['rank'] as num?)?.toInt()
      ..score = json['score'] as String?
      ..badge = json['badge'] == null
          ? null
          : BadgeVO.fromJson(json['badge'] as Map<String, dynamic>)
      ..level = (json['level'] as num?)?.toInt();

Map<String, dynamic> _$TrendingWordVOToJson(TrendingWordVO instance) =>
    <String, dynamic>{
      'keyword': instance.keyword,
      'rank': instance.rank,
      'score': instance.score,
      'badge': instance.badge,
      'level': instance.level,
    };

BadgeVO _$BadgeVOFromJson(Map<String, dynamic> json) => BadgeVO()
  ..code = json['code'] as String?
  ..text = json['text'] as String?
  ..level = (json['level'] as num?)?.toInt();

Map<String, dynamic> _$BadgeVOToJson(BadgeVO instance) => <String, dynamic>{
  'code': instance.code,
  'text': instance.text,
  'level': instance.level,
};
