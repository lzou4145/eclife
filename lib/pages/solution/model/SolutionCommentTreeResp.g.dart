// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'SolutionCommentTreeResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SolutionCommentTreeResp _$SolutionCommentTreeRespFromJson(
  Map<String, dynamic> json,
) => SolutionCommentTreeResp()
  ..code = (json['code'] as num?)?.toInt()
  ..message = json['message'] as String?
  ..result = json['result'] == null
      ? null
      : PageCbAppSolutionCommentTreeVO.fromJson(
          json['result'] as Map<String, dynamic>,
        );

Map<String, dynamic> _$SolutionCommentTreeRespToJson(
  SolutionCommentTreeResp instance,
) => <String, dynamic>{
  'code': instance.code,
  'message': instance.message,
  'result': instance.result,
};

PageCbAppSolutionCommentTreeVO _$PageCbAppSolutionCommentTreeVOFromJson(
  Map<String, dynamic> json,
) => PageCbAppSolutionCommentTreeVO()
  ..records = (json['records'] as List<dynamic>?)
      ?.map(
        (e) => CbAppSolutionCommentTreeVO.fromJson(e as Map<String, dynamic>),
      )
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

Map<String, dynamic> _$PageCbAppSolutionCommentTreeVOToJson(
  PageCbAppSolutionCommentTreeVO instance,
) => <String, dynamic>{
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

CbAppSolutionCommentTreeVO _$CbAppSolutionCommentTreeVOFromJson(
  Map<String, dynamic> json,
) => CbAppSolutionCommentTreeVO()
  ..top = json['top'] == null
      ? null
      : CbAppSolutionCommentVO.fromJson(json['top'] as Map<String, dynamic>)
  ..repliesPage = json['repliesPage'] == null
      ? null
      : PageCbAppSolutionCommentVO.fromJson(
          json['repliesPage'] as Map<String, dynamic>,
        );

Map<String, dynamic> _$CbAppSolutionCommentTreeVOToJson(
  CbAppSolutionCommentTreeVO instance,
) => <String, dynamic>{
  'top': instance.top,
  'repliesPage': instance.repliesPage,
};

CbAppSolutionCommentVO _$CbAppSolutionCommentVOFromJson(
  Map<String, dynamic> json,
) => CbAppSolutionCommentVO()
  ..id = json['id'] as String?
  ..solutionId = json['solutionId'] as String?
  ..parentId = json['parentId'] as String?
  ..authorId = json['authorId'] as String?
  ..content = json['content'] as String?
  ..status = (json['status'] as num?)?.toInt()
  ..likeCount = (json['likeCount'] as num?)?.toInt()
  ..replyCount = (json['replyCount'] as num?)?.toInt()
  ..isLiked = json['isLiked'] as bool?
  ..createdAt = json['createdAt'] as String?
  ..displayName = json['displayName'] as String?
  ..avatar = json['avatar'] as String?
  ..repliedUserId = json['repliedUserId'] as String?
  ..repliedUserName = json['repliedUserName'] as String?
  ..timeAgo = json['timeAgo'] as String?;

Map<String, dynamic> _$CbAppSolutionCommentVOToJson(
  CbAppSolutionCommentVO instance,
) => <String, dynamic>{
  'id': instance.id,
  'solutionId': instance.solutionId,
  'parentId': instance.parentId,
  'authorId': instance.authorId,
  'content': instance.content,
  'status': instance.status,
  'likeCount': instance.likeCount,
  'replyCount': instance.replyCount,
  'isLiked': instance.isLiked,
  'createdAt': instance.createdAt,
  'displayName': instance.displayName,
  'avatar': instance.avatar,
  'repliedUserId': instance.repliedUserId,
  'repliedUserName': instance.repliedUserName,
  'timeAgo': instance.timeAgo,
};

PageCbAppSolutionCommentVO _$PageCbAppSolutionCommentVOFromJson(
  Map<String, dynamic> json,
) => PageCbAppSolutionCommentVO()
  ..records = (json['records'] as List<dynamic>?)
      ?.map((e) => CbAppSolutionCommentVO.fromJson(e as Map<String, dynamic>))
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

Map<String, dynamic> _$PageCbAppSolutionCommentVOToJson(
  PageCbAppSolutionCommentVO instance,
) => <String, dynamic>{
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
