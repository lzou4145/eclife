// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friend_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecentFriendsResp _$RecentFriendsRespFromJson(Map<String, dynamic> json) =>
    RecentFriendsResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..success = json['success'] as bool?
      ..timestamp = (json['timestamp'] as num?)?.toInt()
      ..result = (json['result'] as List<dynamic>?)
          ?.map((e) => ImRecentFriendVO.fromJson(e as Map<String, dynamic>))
          .toList();

Map<String, dynamic> _$RecentFriendsRespToJson(RecentFriendsResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'success': instance.success,
      'timestamp': instance.timestamp,
      'result': instance.result,
    };

ImRecentFriendVO _$ImRecentFriendVOFromJson(Map<String, dynamic> json) =>
    ImRecentFriendVO()
      ..conversationId = (json['conversationId'] as num?)?.toInt()
      ..peerConsumerId = (json['peerConsumerId'] as num?)?.toInt()
      ..peerNickname = json['peerNickname'] as String?
      ..peerAvatar = json['peerAvatar'] as String?
      ..lastMessageTime = json['lastMessageTime'] as String?;

Map<String, dynamic> _$ImRecentFriendVOToJson(ImRecentFriendVO instance) =>
    <String, dynamic>{
      'conversationId': instance.conversationId,
      'peerConsumerId': instance.peerConsumerId,
      'peerNickname': instance.peerNickname,
      'peerAvatar': instance.peerAvatar,
      'lastMessageTime': instance.lastMessageTime,
    };
