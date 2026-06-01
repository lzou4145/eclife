import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'TrendingWordResp.g.dart';

@JsonSerializable()
class TrendingWordResp extends BaseResp {
  List<TrendingWordVO>? result;

  TrendingWordResp();

  factory TrendingWordResp.fromJson(Map<String, dynamic> json) =>
      _$TrendingWordRespFromJson(json);

  @override
  TrendingWordResp parseFromMap(Map<String, dynamic> map) {
    return TrendingWordResp.fromJson(map);
  }
}

@JsonSerializable()
class TrendingWordVO {
  /// 热词
  String? keyword;

  /// 排名（使用 order_num 字段）
  int? rank;

  /// 热度分
  String? score;

  /// 徽章可选对象；没有就不展示
  BadgeVO? badge;

  /// 热度等级
  int? level;

  /// 获取安全的排名（null时返回0）
  int get safeRank => rank ?? 0;

  /// 获取安全的热度分（null时返回空字符串）
  String get safeScore => score ?? '';

  /// 获取安全的热词（null时返回空字符串）
  String get safeKeyword => keyword ?? '';

  /// 是否有徽章
  bool get hasBadge => badge != null;

  TrendingWordVO();

  factory TrendingWordVO.fromJson(Map<String, dynamic> json) =>
      _$TrendingWordVOFromJson(json);

  @override
  TrendingWordVO parseFromMap(Map<String, dynamic> map) {
    return TrendingWordVO.fromJson(map);
  }
}

@JsonSerializable()
class BadgeVO {
  /// 徽章类型枚举（HOT等）
  String? code;

  /// 文字（如HOT）
  String? text;

  /// 等级
  int? level;

  /// 获取安全的文字（null时返回空字符串）
  String get safeText => text ?? '';

  /// 获取安全的代码（null时返回空字符串）
  String get safeCode => code ?? '';

  /// 是否热销徽章
  bool get isHot => code == 'HOT';

  /// 是否新品徽章
  bool get isNew => code == 'NEW';

  /// 是否推荐徽章
  bool get isRecommend => code == 'RECOMMEND';

  BadgeVO();

  factory BadgeVO.fromJson(Map<String, dynamic> json) =>
      _$BadgeVOFromJson(json);

  @override
  BadgeVO parseFromMap(Map<String, dynamic> map) {
    return BadgeVO.fromJson(map);
  }
}
