import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'region_model.g.dart';

/// 对应 OpenAPI `ResultListRegionOptionVO`：`GET /app/region/states`
@JsonSerializable()
class RegionResp extends BaseResp {
  List<RegionOptionVO>? result;

  RegionResp();

  factory RegionResp.fromJson(Map<String, dynamic> json) =>
      _$RegionRespFromJson(json);

  @override
  RegionResp parseFromMap(Map<String, dynamic> map) {
    return RegionResp.fromJson(map);
  }
}

/// 国家/省/市级联选项（`RegionOptionVO`）
@JsonSerializable()
class RegionOptionVO {
  /// 选项值（ID）
  int? value;
  String? label;

  /// 是否叶子节点（城市为 true）
  bool? leaf;

  /// 区域编码（国家为 ISO2，省/州为 ISO2 或空）
  String? code;

  RegionOptionVO();

  factory RegionOptionVO.fromJson(Map<String, dynamic> json) =>
      _$RegionOptionVOFromJson(json);

  @override
  RegionOptionVO parseFromMap(Map<String, dynamic> map) {
    return RegionOptionVO.fromJson(map);
  }
}
