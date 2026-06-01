

import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/category/model/CategoryFirstResp.dart';
import 'package:json_annotation/json_annotation.dart';
part 'CategorySecondResp.g.dart';

@JsonSerializable()
class CategorySecondResp extends BaseResp  {

  List<ShopCategorySecondVO>? result;
  CategorySecondResp();
  factory CategorySecondResp.fromJson(Map<String, dynamic> json) => _$CategorySecondRespFromJson(json);
  @override
  CategorySecondResp parseFromMap(Map<String, dynamic> map) {
    return CategorySecondResp.fromJson(map);
  }
}  

@JsonSerializable()
class ShopCategorySecondVO extends ShopCategoryFirstVO {
  String? firstId;
  

  ShopCategorySecondVO();

  factory ShopCategorySecondVO.fromJson(Map<String, dynamic> json) => _$ShopCategorySecondVOFromJson(json);
  @override
  ShopCategorySecondVO parseFromMap(Map<String, dynamic> map) {
    return ShopCategorySecondVO.fromJson(map);
  }
}