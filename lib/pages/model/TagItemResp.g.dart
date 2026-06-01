// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'TagItemResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TagItemResp _$TagItemRespFromJson(Map<String, dynamic> json) => TagItemResp()
  ..code = (json['code'] as num?)?.toInt()
  ..message = json['message'] as String?
  ..result = (json['result'] as List<dynamic>?)
      ?.map((e) => CbTagItem.fromJson(e as Map<String, dynamic>))
      .toList();

Map<String, dynamic> _$TagItemRespToJson(TagItemResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

CbTagItem _$CbTagItemFromJson(Map<String, dynamic> json) => CbTagItem()
  ..id = json['id'] as String?
  ..createBy = json['createBy'] as String?
  ..createTime = json['createTime'] as String?
  ..updateBy = json['updateBy'] as String?
  ..updateTime = json['updateTime'] as String?
  ..sysOrgCode = json['sysOrgCode'] as String?
  ..tagId = json['tagId'] as String?
  ..labelZh = json['labelZh'] as String?
  ..labelEn = json['labelEn'] as String?
  ..code = json['code'] as String?
  ..orderNum = (json['orderNum'] as num?)?.toInt()
  ..weight = (json['weight'] as num?)?.toDouble();

Map<String, dynamic> _$CbTagItemToJson(CbTagItem instance) => <String, dynamic>{
  'id': instance.id,
  'createBy': instance.createBy,
  'createTime': instance.createTime,
  'updateBy': instance.updateBy,
  'updateTime': instance.updateTime,
  'sysOrgCode': instance.sysOrgCode,
  'tagId': instance.tagId,
  'labelZh': instance.labelZh,
  'labelEn': instance.labelEn,
  'code': instance.code,
  'orderNum': instance.orderNum,
  'weight': instance.weight,
};
