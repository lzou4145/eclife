// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'CartItemsResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartItemsResp _$CartItemsRespFromJson(Map<String, dynamic> json) =>
    CartItemsResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = json['result'] == null
          ? null
          : CartPageVO.fromJson(json['result'] as Map<String, dynamic>);

Map<String, dynamic> _$CartItemsRespToJson(CartItemsResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

CartPageVO _$CartPageVOFromJson(Map<String, dynamic> json) => CartPageVO()
  ..items = (json['items'] as List<dynamic>?)
      ?.map((e) => CbEclifeSkuCart.fromJson(e as Map<String, dynamic>))
      .toList()
  ..totalQuantity = (json['totalQuantity'] as num?)?.toInt()
  ..checkedQuantity = (json['checkedQuantity'] as num?)?.toInt()
  ..checkedTotalAmount = (json['checkedTotalAmount'] as num?)?.toDouble()
  ..checkedTotalLinedAmount = (json['checkedTotalLinedAmount'] as num?)
      ?.toDouble()
  ..checkedTotalDiscount = (json['checkedTotalDiscount'] as num?)?.toDouble()
  ..checkedShipping = (json['checkedShipping'] as num?)?.toDouble()
  ..allChecked = json['allChecked'] as bool?;

Map<String, dynamic> _$CartPageVOToJson(CartPageVO instance) =>
    <String, dynamic>{
      'items': instance.items,
      'totalQuantity': instance.totalQuantity,
      'checkedQuantity': instance.checkedQuantity,
      'checkedTotalAmount': instance.checkedTotalAmount,
      'checkedTotalLinedAmount': instance.checkedTotalLinedAmount,
      'checkedTotalDiscount': instance.checkedTotalDiscount,
      'checkedShipping': instance.checkedShipping,
      'allChecked': instance.allChecked,
    };

CbEclifeSkuCart _$CbEclifeSkuCartFromJson(Map<String, dynamic> json) =>
    CbEclifeSkuCart()
      ..id = json['id'] as String?
      ..consumerId = json['consumerId'] as String?
      ..sessionId = json['sessionId'] as String?
      ..sku = json['sku'] as String?
      ..skuId = json['skuId'] as String?
      ..fatherSkuId = json['fatherSkuId'] as String?
      ..skuType = (json['skuType'] as num?)?.toInt()
      ..quantity = (json['quantity'] as num?)?.toInt()
      ..isChecked = (json['isChecked'] as num?)?.toInt()
      ..createBy = json['createBy'] as String?
      ..createTime = json['createTime'] as String?
      ..updateBy = json['updateBy'] as String?
      ..updateTime = json['updateTime'] as String?
      ..sysOrgCode = json['sysOrgCode'] as String?
      ..price = json['price'] as num?
      ..addTimePrice = json['addTimePrice'] as num?
      ..linedPrice = json['linedPrice'] as num?
      ..addTimeListPrice = json['addTimeListPrice'] as num?
      ..stock = (json['stock'] as num?)?.toInt()
      ..addTimeStock = (json['addTimeStock'] as num?)?.toInt()
      ..stockStatus = (json['stockStatus'] as num?)?.toInt()
      ..priceChanged = json['priceChanged'] as bool?
      ..enRemark = json['enRemark'] as String?
      ..size = json['size'] as String?
      ..imgUrl = json['imgUrl'] as String?
      ..renderingImage = json['renderingImage'] as String?
      ..colorImageUrl = json['colorImageUrl'] as String?
      ..productMaterial = json['productMaterial'] as String?
      ..productSeries = json['productSeries'] as String?
      ..imgUrlList = (json['imgUrlList'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList()
      ..enoughStock = json['enoughStock'] as bool?
      ..isPriced = json['isPriced'] as bool?
      ..alternates = (json['alternates'] as List<dynamic>?)
          ?.map((e) => CbEclifeSkuCart.fromJson(e as Map<String, dynamic>))
          .toList()
      ..valid = json['valid'] as bool?
      ..invalidReason = json['invalidReason'] as String?;

Map<String, dynamic> _$CbEclifeSkuCartToJson(CbEclifeSkuCart instance) =>
    <String, dynamic>{
      'id': instance.id,
      'consumerId': instance.consumerId,
      'sessionId': instance.sessionId,
      'sku': instance.sku,
      'skuId': instance.skuId,
      'fatherSkuId': instance.fatherSkuId,
      'skuType': instance.skuType,
      'quantity': instance.quantity,
      'isChecked': instance.isChecked,
      'createBy': instance.createBy,
      'createTime': instance.createTime,
      'updateBy': instance.updateBy,
      'updateTime': instance.updateTime,
      'sysOrgCode': instance.sysOrgCode,
      'price': instance.price,
      'addTimePrice': instance.addTimePrice,
      'linedPrice': instance.linedPrice,
      'addTimeListPrice': instance.addTimeListPrice,
      'stock': instance.stock,
      'addTimeStock': instance.addTimeStock,
      'stockStatus': instance.stockStatus,
      'priceChanged': instance.priceChanged,
      'enRemark': instance.enRemark,
      'size': instance.size,
      'imgUrl': instance.imgUrl,
      'renderingImage': instance.renderingImage,
      'colorImageUrl': instance.colorImageUrl,
      'productMaterial': instance.productMaterial,
      'productSeries': instance.productSeries,
      'imgUrlList': instance.imgUrlList,
      'enoughStock': instance.enoughStock,
      'isPriced': instance.isPriced,
      'alternates': instance.alternates,
      'valid': instance.valid,
      'invalidReason': instance.invalidReason,
    };

CartCountResp _$CartCountRespFromJson(Map<String, dynamic> json) =>
    CartCountResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = (json['result'] as num?)?.toInt();

Map<String, dynamic> _$CartCountRespToJson(CartCountResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

CartAddItemResp _$CartAddItemRespFromJson(Map<String, dynamic> json) =>
    CartAddItemResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = (json['result'] as num?)?.toInt();

Map<String, dynamic> _$CartAddItemRespToJson(CartAddItemResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };
