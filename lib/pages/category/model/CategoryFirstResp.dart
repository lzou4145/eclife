import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';
part 'CategoryFirstResp.g.dart';

@JsonSerializable()
class CategoryFirstResp extends BaseResp {
  List<ShopCategoryFirstVO>? result;

  CategoryFirstResp();

  factory CategoryFirstResp.fromJson(Map<String, dynamic> json) =>
      _$CategoryFirstRespFromJson(json);

  @override
  CategoryFirstResp parseFromMap(Map<String, dynamic> map) {
    return CategoryFirstResp.fromJson(map);
  }
}

@JsonSerializable()
class ShopCategoryFirstVO {

  String? id;
  String? name;
  String? image;
  int? goodsCount;
  int? sortNo;
  int? clickCount;

   ShopCategoryFirstVO();

   factory ShopCategoryFirstVO.fromJson(Map<String, dynamic> json) => _$ShopCategoryFirstVOFromJson(json);
   @override
   ShopCategoryFirstVO parseFromMap(Map<String, dynamic> map) {
    return ShopCategoryFirstVO.fromJson(map);
   }
}
