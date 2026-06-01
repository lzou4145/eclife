import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/product/model/FeaturedListResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'TrendingListResp.g.dart';

@JsonSerializable()
class TrendingListResp extends BaseResp {
  List<ShopSkuCardVO>? result;
  TrendingListResp();
  factory TrendingListResp.fromJson(Map<String, dynamic> json) =>
      _$TrendingListRespFromJson(json);
  @override
  TrendingListResp parseFromMap(Map<String, dynamic> map) {
    return TrendingListResp.fromJson(map);
  }
}
