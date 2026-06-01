import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'address_model.g.dart';

@JsonSerializable()
class AddressDefaultResp extends BaseResp {
  AddressDTO? result;

  AddressDefaultResp();

  factory AddressDefaultResp.fromJson(Map<String, dynamic> json) =>
      _$AddressDefaultRespFromJson(json);

  @override
  AddressDefaultResp parseFromMap(Map<String, dynamic> map) {
    return AddressDefaultResp.fromJson(map);
  }
}

/// 收货地址（对应 OpenAPI `AddressDTO`）
@JsonSerializable()
class AddressDTO {
  /// 地址 ID（编辑时必传）
  String? id;
  String? recipientName;
  String? phone;
  String? company;
  String? country;
  String? state;
  String? city;

  /// 详细地址（街道等）
  String? detail;

  /// 详细地址（门牌号等）
  String? detail1;
  String? postcode;
  String? mail;

  /// 默认账单地址（0-否，1-是）
  int? isDefaultBilling;

  /// 默认收件地址（0-否，1-是）
  int? isDefaultShipping;
  String? createTime;
  String? updateTime;

  AddressDTO();

  factory AddressDTO.fromJson(Map<String, dynamic> json) =>
      _$AddressDTOFromJson(json);

  Map<String, dynamic> toJson() => _$AddressDTOToJson(this);

  @override
  AddressDTO parseFromMap(Map<String, dynamic> map) {
    return AddressDTO.fromJson(map);
  }
}

@JsonSerializable()
class AddressListResp extends BaseResp {
  List<AddressDTO>? result;
  AddressListResp();
  factory AddressListResp.fromJson(Map<String, dynamic> json) =>
      _$AddressListRespFromJson(json);
  @override
  AddressListResp parseFromMap(Map<String, dynamic> map) {
    return AddressListResp.fromJson(map);
  }
}
