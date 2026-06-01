import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'SolutionDetailResp.g.dart';

@JsonSerializable()
class SolutionDetailResp extends BaseResp {
  SolutionDetail? result;

  SolutionDetailResp({this.result});

  factory SolutionDetailResp.fromJson(Map<String, dynamic> json) =>
      _$SolutionDetailRespFromJson(json);

  @override
  SolutionDetailResp parseFromMap(Map<String, dynamic> map) {
    return SolutionDetailResp.fromJson(map);
  }
}

@JsonSerializable()
class SolutionDetail {
  String? id;
  String? name;
  String? code;
  String? description;
  int? type;
  String? authorId;
  String? authorName;
  String? authorAvatar;
  String? link;
  String? publishTime;
  String? isLiked; //0和1
  String? isSaved; //0和1
  String? isFollowedAuthor;
  bool? hasGoods;
  List<SolutionRoomItem>? itemList;

  SolutionDetail();

  factory SolutionDetail.fromJson(Map<String, dynamic> json) =>
      _$SolutionDetailFromJson(json);

  Map<String, dynamic> toJson() => _$SolutionDetailToJson(this);
}

@JsonSerializable()
class SolutionRoomItem {
  String? id;
  String? roomType;
  List<SolutionImageItem>? itemImgList;
  bool? isSelected;

  SolutionRoomItem();

  factory SolutionRoomItem.fromJson(Map<String, dynamic> json) =>
      _$SolutionRoomItemFromJson(json);

  Map<String, dynamic> toJson() => _$SolutionRoomItemToJson(this);
}

@JsonSerializable()
class SolutionImageItem {
  String? imgUrl;
  int? hotspotNum;
  int? orderNum;
  List<SolutionProduct>? productList;
  List<SolutionHotspot>? hotspotList;

  SolutionImageItem();

  factory SolutionImageItem.fromJson(Map<String, dynamic> json) =>
      _$SolutionImageItemFromJson(json);

  Map<String, dynamic> toJson() => _$SolutionImageItemToJson(this);
}

@JsonSerializable()
class SolutionProduct {
  String? sku;
  String? skuType;
  String? enRemark;
  String? size;
  String? series;
  String? material;
  String? color;
  String? imgUrl;

  SolutionProduct();

  factory SolutionProduct.fromJson(Map<String, dynamic> json) =>
      _$SolutionProductFromJson(json);

  Map<String, dynamic> toJson() => _$SolutionProductToJson(this);
}

@JsonSerializable()
class SolutionHotspot {
  double? axisX;
  double? axisY;

  SolutionHotspot();

  factory SolutionHotspot.fromJson(Map<String, dynamic> json) =>
      _$SolutionHotspotFromJson(json);

  Map<String, dynamic> toJson() => _$SolutionHotspotToJson(this);
}
