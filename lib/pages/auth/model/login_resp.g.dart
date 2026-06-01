// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_resp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginResp _$LoginRespFromJson(Map<String, dynamic> json) => LoginResp()
  ..code = (json['code'] as num?)?.toInt()
  ..message = json['message'] as String?
  ..result = json['result'] == null
      ? null
      : LoginData.fromJson(json['result'] as Map<String, dynamic>);

Map<String, dynamic> _$LoginRespToJson(LoginResp instance) => <String, dynamic>{
  'code': instance.code,
  'message': instance.message,
  'result': instance.result,
};

LoginData _$LoginDataFromJson(Map<String, dynamic> json) => LoginData()
  ..accessToken = json['accessToken'] as String?
  ..registered = json['registered'] as bool?
  ..registerToken = json['registerToken'] as String?;

Map<String, dynamic> _$LoginDataToJson(LoginData instance) => <String, dynamic>{
  'accessToken': instance.accessToken,
  'registered': instance.registered,
  'registerToken': instance.registerToken,
};
