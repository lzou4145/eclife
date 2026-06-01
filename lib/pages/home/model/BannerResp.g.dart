// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'BannerResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BannerResp _$BannerRespFromJson(Map<String, dynamic> json) => BannerResp()
  ..code = (json['code'] as num?)?.toInt()
  ..message = json['message'] as String?
  ..result = (json['result'] as List<dynamic>?)
      ?.map((e) => BannerModel.fromJson(e as Map<String, dynamic>))
      .toList();

Map<String, dynamic> _$BannerRespToJson(BannerResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

BannerModel _$BannerModelFromJson(Map<String, dynamic> json) => BannerModel()
  ..type = json['type'] as String?
  ..bizId = json['bizId'] as String?
  ..bizUrlName = json['bizUrlName'] as String?
  ..imgUrl = json['imgUrl'] as String?;

Map<String, dynamic> _$BannerModelToJson(BannerModel instance) =>
    <String, dynamic>{
      'type': instance.type,
      'bizId': instance.bizId,
      'bizUrlName': instance.bizUrlName,
      'imgUrl': instance.imgUrl,
    };
