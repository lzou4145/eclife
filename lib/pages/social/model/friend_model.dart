import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'friend_model.g.dart';

/// GET `/app/im/conversation/recent-friends`（ResultListImRecentFriendVO）
@JsonSerializable()
class RecentFriendsResp extends BaseResp {
  bool? success;

  /// 时间戳
  int? timestamp;

  List<ImRecentFriendVO>? result;

  RecentFriendsResp();

  factory RecentFriendsResp.fromJson(Map<String, dynamic> json) =>
      _$RecentFriendsRespFromJson(json);

  @override
  RecentFriendsResp parseFromMap(Map<String, dynamic> map) {
    return RecentFriendsResp.fromJson(map);
  }
}

/// 最近互动好友（ImRecentFriendVO）
@JsonSerializable()
class ImRecentFriendVO {
  int? conversationId;
  int? peerConsumerId;
  String? peerNickname;
  String? peerAvatar;
  String? lastMessageTime;

  ImRecentFriendVO();

  factory ImRecentFriendVO.fromJson(Map<String, dynamic> json) =>
      _$ImRecentFriendVOFromJson(json);
}
