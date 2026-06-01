import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'SolutionCommentTreeResp.g.dart';

/// 方案评论树分页接口响应
@JsonSerializable()
class SolutionCommentTreeResp extends BaseResp {
  PageCbAppSolutionCommentTreeVO? result;

  SolutionCommentTreeResp();

  factory SolutionCommentTreeResp.fromJson(Map<String, dynamic> json) =>
      _$SolutionCommentTreeRespFromJson(json);

  @override
  SolutionCommentTreeResp parseFromMap(Map<String, dynamic> map) {
    return SolutionCommentTreeResp.fromJson(map);
  }
}

/// PageCbAppSolutionCommentTreeVO：顶层分页 + 列表 + 可选「当前主评」
@JsonSerializable()
class PageCbAppSolutionCommentTreeVO {
  List<CbAppSolutionCommentTreeVO>? records;

  int? total;
  int? size;
  int? current;
  List<MpOrderItem>? orders;
  bool? optimizeCountSql;
  bool? searchCount;
  bool? optimizeJoinOfCountSql;
  String? countId;
  int? maxLimit;

  PageCbAppSolutionCommentTreeVO();

  factory PageCbAppSolutionCommentTreeVO.fromJson(Map<String, dynamic> json) =>
      _$PageCbAppSolutionCommentTreeVOFromJson(json);

  Map<String, dynamic> toJson() => _$PageCbAppSolutionCommentTreeVOToJson(this);
}

/// 列表项：树形评论行（字段与单条评论一致时可与 [CbAppSolutionCommentVO] 同构）
@JsonSerializable()
class CbAppSolutionCommentTreeVO {
  CbAppSolutionCommentVO? top;
  PageCbAppSolutionCommentVO? repliesPage;

  CbAppSolutionCommentTreeVO();

  factory CbAppSolutionCommentTreeVO.fromJson(Map<String, dynamic> json) =>
      _$CbAppSolutionCommentTreeVOFromJson(json);

  Map<String, dynamic> toJson() => _$CbAppSolutionCommentTreeVOToJson(this);
}

/// 单条评论（含回复分页）
@JsonSerializable()
class CbAppSolutionCommentVO {
  String? id;
  String? solutionId;
  String? parentId;
  String? authorId;
  String? content;
  int? status;
  int? likeCount;
  int? replyCount;
  bool? isLiked;
  String? createdAt;
  String? displayName;
  String? avatar;
  String? repliedUserId;
  String? repliedUserName;
  String? timeAgo;

  CbAppSolutionCommentVO();

  factory CbAppSolutionCommentVO.fromJson(Map<String, dynamic> json) =>
      _$CbAppSolutionCommentVOFromJson(json);

  Map<String, dynamic> toJson() => _$CbAppSolutionCommentVOToJson(this);
}

/// 回复分页 PageCbAppSolutionCommentVO
@JsonSerializable()
class PageCbAppSolutionCommentVO {
  List<CbAppSolutionCommentVO>? records;
  int? total;
  int? size;
  int? current;
  List<MpOrderItem>? orders;
  bool? optimizeCountSql;
  bool? searchCount;
  bool? optimizeJoinOfCountSql;
  String? countId;
  int? maxLimit;

  PageCbAppSolutionCommentVO();

  factory PageCbAppSolutionCommentVO.fromJson(Map<String, dynamic> json) =>
      _$PageCbAppSolutionCommentVOFromJson(json);

  Map<String, dynamic> toJson() => _$PageCbAppSolutionCommentVOToJson(this);
}

/// MyBatis-Plus 分页排序项（字段名按常见约定）
@JsonSerializable()
class MpOrderItem {
  String? column;
  bool? asc;

  MpOrderItem();

  factory MpOrderItem.fromJson(Map<String, dynamic> json) =>
      _$MpOrderItemFromJson(json);

  Map<String, dynamic> toJson() => _$MpOrderItemToJson(this);
}
