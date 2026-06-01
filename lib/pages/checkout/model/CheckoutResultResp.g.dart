// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'CheckoutResultResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckoutResultResp _$CheckoutResultRespFromJson(Map<String, dynamic> json) =>
    CheckoutResultResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..success = json['success'] as bool?
      ..result = json['result'] == null
          ? null
          : PaymentStatusResult.fromJson(json['result'] as Map<String, dynamic>)
      ..timestamp = (json['timestamp'] as num?)?.toInt();

Map<String, dynamic> _$CheckoutResultRespToJson(CheckoutResultResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'success': instance.success,
      'result': instance.result,
      'timestamp': instance.timestamp,
    };

PaymentStatusResult _$PaymentStatusResultFromJson(Map<String, dynamic> json) =>
    PaymentStatusResult()
      ..bizId = json['bizId'] as String?
      ..bizType = json['bizType'] as String?
      ..paymentStatus = json['paymentStatus'] as String?
      ..paymentStatusFormatted = json['paymentStatusFormatted'] as String?
      ..bizStatus = json['bizStatus'] as String?
      ..bizStatusFormatted = json['bizStatusFormatted'] as String?
      ..paid = json['paid'] as bool?
      ..needsManualReview = json['needsManualReview'] as bool?;

Map<String, dynamic> _$PaymentStatusResultToJson(
  PaymentStatusResult instance,
) => <String, dynamic>{
  'bizId': instance.bizId,
  'bizType': instance.bizType,
  'paymentStatus': instance.paymentStatus,
  'paymentStatusFormatted': instance.paymentStatusFormatted,
  'bizStatus': instance.bizStatus,
  'bizStatusFormatted': instance.bizStatusFormatted,
  'paid': instance.paid,
  'needsManualReview': instance.needsManualReview,
};
