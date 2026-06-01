// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'CheckoutPreviewResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckoutPreviewResp _$CheckoutPreviewRespFromJson(Map<String, dynamic> json) =>
    CheckoutPreviewResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..checkoutToken = json['checkoutToken'] as String?;

Map<String, dynamic> _$CheckoutPreviewRespToJson(
  CheckoutPreviewResp instance,
) => <String, dynamic>{
  'code': instance.code,
  'message': instance.message,
  'checkoutToken': instance.checkoutToken,
};

CheckoutSummaryResp _$CheckoutSummaryRespFromJson(Map<String, dynamic> json) =>
    CheckoutSummaryResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = json['result'] == null
          ? null
          : CheckoutSummaryResponse.fromJson(
              json['result'] as Map<String, dynamic>,
            );

Map<String, dynamic> _$CheckoutSummaryRespToJson(
  CheckoutSummaryResp instance,
) => <String, dynamic>{
  'code': instance.code,
  'message': instance.message,
  'result': instance.result,
};

CheckoutSummaryResponse _$CheckoutSummaryResponseFromJson(
  Map<String, dynamic> json,
) => CheckoutSummaryResponse()
  ..totalLinedPrice = json['totalLinedPrice'] as num?
  ..discount = json['discount'] as num?
  ..couponDiscount = json['couponDiscount'] as num?
  ..couponCode = json['couponCode'] as String?
  ..shipping = json['shipping'] as num?
  ..tax = json['tax'] as num?
  ..subtotal = json['subtotal'] as num?
  ..alltotal = json['alltotal'] as num?
  ..items = (json['items'] as List<dynamic>?)
      ?.map(
        (e) => CheckoutSummaryProductItem.fromJson(e as Map<String, dynamic>),
      )
      .toList();

Map<String, dynamic> _$CheckoutSummaryResponseToJson(
  CheckoutSummaryResponse instance,
) => <String, dynamic>{
  'totalLinedPrice': instance.totalLinedPrice,
  'discount': instance.discount,
  'couponDiscount': instance.couponDiscount,
  'couponCode': instance.couponCode,
  'shipping': instance.shipping,
  'tax': instance.tax,
  'subtotal': instance.subtotal,
  'alltotal': instance.alltotal,
  'items': instance.items,
};

CheckoutSummaryProductItem _$CheckoutSummaryProductItemFromJson(
  Map<String, dynamic> json,
) => CheckoutSummaryProductItem()
  ..coverImage = json['coverImage'] as String?
  ..productName = json['productName'] as String?
  ..linedPrice = json['linedPrice'] as num?
  ..salePrice = json['salePrice'] as num?
  ..size = json['size'] as String?
  ..color = json['color'] as String?
  ..colorUrl = json['colorUrl'] as String?
  ..quantity = (json['quantity'] as num?)?.toInt();

Map<String, dynamic> _$CheckoutSummaryProductItemToJson(
  CheckoutSummaryProductItem instance,
) => <String, dynamic>{
  'coverImage': instance.coverImage,
  'productName': instance.productName,
  'linedPrice': instance.linedPrice,
  'salePrice': instance.salePrice,
  'size': instance.size,
  'color': instance.color,
  'colorUrl': instance.colorUrl,
  'quantity': instance.quantity,
};
