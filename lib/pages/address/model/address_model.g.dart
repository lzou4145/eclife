// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddressDefaultResp _$AddressDefaultRespFromJson(Map<String, dynamic> json) =>
    AddressDefaultResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = json['result'] == null
          ? null
          : AddressDTO.fromJson(json['result'] as Map<String, dynamic>);

Map<String, dynamic> _$AddressDefaultRespToJson(AddressDefaultResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

AddressDTO _$AddressDTOFromJson(Map<String, dynamic> json) => AddressDTO()
  ..id = json['id'] as String?
  ..recipientName = json['recipientName'] as String?
  ..phone = json['phone'] as String?
  ..company = json['company'] as String?
  ..country = json['country'] as String?
  ..state = json['state'] as String?
  ..city = json['city'] as String?
  ..detail = json['detail'] as String?
  ..detail1 = json['detail1'] as String?
  ..postcode = json['postcode'] as String?
  ..mail = json['mail'] as String?
  ..isDefaultBilling = (json['isDefaultBilling'] as num?)?.toInt()
  ..isDefaultShipping = (json['isDefaultShipping'] as num?)?.toInt()
  ..createTime = json['createTime'] as String?
  ..updateTime = json['updateTime'] as String?;

Map<String, dynamic> _$AddressDTOToJson(AddressDTO instance) =>
    <String, dynamic>{
      'id': instance.id,
      'recipientName': instance.recipientName,
      'phone': instance.phone,
      'company': instance.company,
      'country': instance.country,
      'state': instance.state,
      'city': instance.city,
      'detail': instance.detail,
      'detail1': instance.detail1,
      'postcode': instance.postcode,
      'mail': instance.mail,
      'isDefaultBilling': instance.isDefaultBilling,
      'isDefaultShipping': instance.isDefaultShipping,
      'createTime': instance.createTime,
      'updateTime': instance.updateTime,
    };

AddressListResp _$AddressListRespFromJson(Map<String, dynamic> json) =>
    AddressListResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = (json['result'] as List<dynamic>?)
          ?.map((e) => AddressDTO.fromJson(e as Map<String, dynamic>))
          .toList();

Map<String, dynamic> _$AddressListRespToJson(AddressListResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };
