// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ProductSearchResultResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductSearchResultResp _$ProductSearchResultRespFromJson(
  Map<String, dynamic> json,
) => ProductSearchResultResp()
  ..code = (json['code'] as num?)?.toInt()
  ..message = json['message'] as String?
  ..result = json['result'] == null
      ? null
      : PageShopSkuCardVO.fromJson(json['result'] as Map<String, dynamic>);

Map<String, dynamic> _$ProductSearchResultRespToJson(
  ProductSearchResultResp instance,
) => <String, dynamic>{
  'code': instance.code,
  'message': instance.message,
  'result': instance.result,
};

PageShopSkuCardVO _$PageShopSkuCardVOFromJson(Map<String, dynamic> json) =>
    PageShopSkuCardVO()
      ..records = (json['records'] as List<dynamic>?)
          ?.map((e) => ShopSkuCardVO.fromJson(e as Map<String, dynamic>))
          .toList()
      ..total = (json['total'] as num?)?.toInt()
      ..size = (json['size'] as num?)?.toInt()
      ..current = (json['current'] as num?)?.toInt()
      ..orders = (json['orders'] as List<dynamic>?)
          ?.map((e) => MpOrderItem.fromJson(e as Map<String, dynamic>))
          .toList()
      ..optimizeCountSql = json['optimizeCountSql'] as bool?
      ..searchCount = json['searchCount'] as bool?
      ..optimizeJoinOfCountSql = json['optimizeJoinOfCountSql'] as bool?
      ..countId = json['countId'] as String?
      ..maxLimit = (json['maxLimit'] as num?)?.toInt();

Map<String, dynamic> _$PageShopSkuCardVOToJson(PageShopSkuCardVO instance) =>
    <String, dynamic>{
      'records': instance.records,
      'total': instance.total,
      'size': instance.size,
      'current': instance.current,
      'orders': instance.orders,
      'optimizeCountSql': instance.optimizeCountSql,
      'searchCount': instance.searchCount,
      'optimizeJoinOfCountSql': instance.optimizeJoinOfCountSql,
      'countId': instance.countId,
      'maxLimit': instance.maxLimit,
    };

MpOrderItem _$MpOrderItemFromJson(Map<String, dynamic> json) => MpOrderItem()
  ..column = json['column'] as String?
  ..asc = json['asc'] as bool?;

Map<String, dynamic> _$MpOrderItemToJson(MpOrderItem instance) =>
    <String, dynamic>{'column': instance.column, 'asc': instance.asc};
