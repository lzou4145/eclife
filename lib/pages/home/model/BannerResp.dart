import 'package:json_annotation/json_annotation.dart';
import 'package:eclife/network/response/BaseResp.dart';

part 'BannerResp.g.dart';

@JsonSerializable()
class BannerResp extends BaseResp {
  List<BannerModel>? result;
  BannerResp();

  factory BannerResp.fromJson(Map<String, dynamic> json) => _$BannerRespFromJson(json);

  @override
  BannerResp parseFromMap(Map<String, dynamic> map) {
    return BannerResp.fromJson(map);
  }
}

@JsonSerializable()
class BannerModel {
  String? type;
  String? bizId;
  String? bizUrlName;
  String? imgUrl;

  BannerModel();

  factory BannerModel.fromJson(Map<String, dynamic> json) => _$BannerModelFromJson(json);

  @override
  BannerModel parseFromMap(Map<String, dynamic> map) {
    return BannerModel.fromJson(map);
  }
}