import 'package:eclife/network/model/CoverModel.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';
part 'FollowingListResp.g.dart';

@JsonSerializable()
class FollowingListResp extends BaseResp {

  FollowingListData? result;

  FollowingListResp();
  
  factory FollowingListResp.fromJson(Map<String, dynamic> json) => _$FollowingListRespFromJson(json);

  @override
  FollowingListResp parseFromMap(Map<String, dynamic> map) {
    return FollowingListResp.fromJson(map);
  }
}

@JsonSerializable()
class FollowingListData {
  List<FollowingModel>? list;
  
  FollowingListData();
  
  factory FollowingListData.fromJson(Map<String, dynamic> json) => _$FollowingListDataFromJson(json);

  @override
  FollowingListData parseFromMap(Map<String, dynamic> map) {
    return FollowingListData.fromJson(map);
  }
  
}

@JsonSerializable()
class FollowingModel {
  CoverModel? cover;
  /// 标题
  String? title;
  
  /// 作者头像
   String? authorAvatar;
  
  /// 作者名称
   String? authorName;
  
  /// 点赞数
   int? likeCount;
  
  /// 内容类型（SOLUTION/FORUM）
   String? contentType;
  
  /// 业务ID
   String? bizId;
  
  /// 是否已点赞（1表示已点赞，0表示未点赞）
   String? isLiked;

   FollowingModel();

   factory FollowingModel.fromJson(Map<String, dynamic> json) => _$FollowingModelFromJson(json);

  @override
  FollowingModel parseFromMap(Map<String, dynamic> map) {
    return FollowingModel.fromJson(map);
  }

}

