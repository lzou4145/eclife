import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'login_resp.g.dart';

@JsonSerializable()
class LoginResp extends BaseResp {
  LoginData? result;
  LoginResp();

  factory LoginResp.fromJson(Map<String, dynamic> json) =>
      _$LoginRespFromJson(json);

  @override
  LoginResp parseFromMap(Map<String, dynamic> map) {
    return LoginResp.fromJson(map);
  }
}

@JsonSerializable()
class LoginData {
  String? accessToken;
  bool? registered;
  String? registerToken;

  // @JsonKey(name: 'hx_username')
  // String? hxId;

  // @JsonKey(name: 'hx_password')
  // String? hxPwd;

  LoginData();

  factory LoginData.fromJson(Map<String, dynamic> json) =>
      _$LoginDataFromJson(json);
}
