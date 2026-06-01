// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'SolutionDetailResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SolutionDetailResp _$SolutionDetailRespFromJson(Map<String, dynamic> json) =>
    SolutionDetailResp(
        result: json['result'] == null
            ? null
            : SolutionDetail.fromJson(json['result'] as Map<String, dynamic>),
      )
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?;

Map<String, dynamic> _$SolutionDetailRespToJson(SolutionDetailResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

SolutionDetail _$SolutionDetailFromJson(Map<String, dynamic> json) =>
    SolutionDetail()
      ..id = json['id'] as String?
      ..name = json['name'] as String?
      ..code = json['code'] as String?
      ..description = json['description'] as String?
      ..type = (json['type'] as num?)?.toInt()
      ..authorId = json['authorId'] as String?
      ..authorName = json['authorName'] as String?
      ..authorAvatar = json['authorAvatar'] as String?
      ..link = json['link'] as String?
      ..publishTime = json['publishTime'] as String?
      ..isLiked = json['isLiked'] as String?
      ..isSaved = json['isSaved'] as String?
      ..isFollowedAuthor = json['isFollowedAuthor'] as String?
      ..hasGoods = json['hasGoods'] as bool?
      ..itemList = (json['itemList'] as List<dynamic>?)
          ?.map((e) => SolutionRoomItem.fromJson(e as Map<String, dynamic>))
          .toList();

Map<String, dynamic> _$SolutionDetailToJson(SolutionDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
      'description': instance.description,
      'type': instance.type,
      'authorId': instance.authorId,
      'authorName': instance.authorName,
      'authorAvatar': instance.authorAvatar,
      'link': instance.link,
      'publishTime': instance.publishTime,
      'isLiked': instance.isLiked,
      'isSaved': instance.isSaved,
      'isFollowedAuthor': instance.isFollowedAuthor,
      'hasGoods': instance.hasGoods,
      'itemList': instance.itemList,
    };

SolutionRoomItem _$SolutionRoomItemFromJson(Map<String, dynamic> json) =>
    SolutionRoomItem()
      ..id = json['id'] as String?
      ..roomType = json['roomType'] as String?
      ..itemImgList = (json['itemImgList'] as List<dynamic>?)
          ?.map((e) => SolutionImageItem.fromJson(e as Map<String, dynamic>))
          .toList()
      ..isSelected = json['isSelected'] as bool?;

Map<String, dynamic> _$SolutionRoomItemToJson(SolutionRoomItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'roomType': instance.roomType,
      'itemImgList': instance.itemImgList,
      'isSelected': instance.isSelected,
    };

SolutionImageItem _$SolutionImageItemFromJson(Map<String, dynamic> json) =>
    SolutionImageItem()
      ..imgUrl = json['imgUrl'] as String?
      ..hotspotNum = (json['hotspotNum'] as num?)?.toInt()
      ..orderNum = (json['orderNum'] as num?)?.toInt()
      ..productList = (json['productList'] as List<dynamic>?)
          ?.map((e) => SolutionProduct.fromJson(e as Map<String, dynamic>))
          .toList()
      ..hotspotList = (json['hotspotList'] as List<dynamic>?)
          ?.map((e) => SolutionHotspot.fromJson(e as Map<String, dynamic>))
          .toList();

Map<String, dynamic> _$SolutionImageItemToJson(SolutionImageItem instance) =>
    <String, dynamic>{
      'imgUrl': instance.imgUrl,
      'hotspotNum': instance.hotspotNum,
      'orderNum': instance.orderNum,
      'productList': instance.productList,
      'hotspotList': instance.hotspotList,
    };

SolutionProduct _$SolutionProductFromJson(Map<String, dynamic> json) =>
    SolutionProduct()
      ..sku = json['sku'] as String?
      ..skuType = json['skuType'] as String?
      ..enRemark = json['enRemark'] as String?
      ..size = json['size'] as String?
      ..series = json['series'] as String?
      ..material = json['material'] as String?
      ..color = json['color'] as String?
      ..imgUrl = json['imgUrl'] as String?;

Map<String, dynamic> _$SolutionProductToJson(SolutionProduct instance) =>
    <String, dynamic>{
      'sku': instance.sku,
      'skuType': instance.skuType,
      'enRemark': instance.enRemark,
      'size': instance.size,
      'series': instance.series,
      'material': instance.material,
      'color': instance.color,
      'imgUrl': instance.imgUrl,
    };

SolutionHotspot _$SolutionHotspotFromJson(Map<String, dynamic> json) =>
    SolutionHotspot()
      ..axisX = (json['axisX'] as num?)?.toDouble()
      ..axisY = (json['axisY'] as num?)?.toDouble();

Map<String, dynamic> _$SolutionHotspotToJson(SolutionHotspot instance) =>
    <String, dynamic>{'axisX': instance.axisX, 'axisY': instance.axisY};
