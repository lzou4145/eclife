// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'SearchSuggestResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchSuggestResp _$SearchSuggestRespFromJson(Map<String, dynamic> json) =>
    SearchSuggestResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = (json['result'] as List<dynamic>?)
          ?.map((e) => AppSearchSuggestVO.fromJson(e as Map<String, dynamic>))
          .toList();

Map<String, dynamic> _$SearchSuggestRespToJson(SearchSuggestResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

AppSearchSuggestVO _$AppSearchSuggestVOFromJson(Map<String, dynamic> json) =>
    AppSearchSuggestVO()
      ..rawKey = json['rawKey'] as String?
      ..highlightKey = json['highlightKey'] as String?;

Map<String, dynamic> _$AppSearchSuggestVOToJson(AppSearchSuggestVO instance) =>
    <String, dynamic>{
      'rawKey': instance.rawKey,
      'highlightKey': instance.highlightKey,
    };
