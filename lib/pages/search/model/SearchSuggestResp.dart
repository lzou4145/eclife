import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'SearchSuggestResp.g.dart';

@JsonSerializable()
class SearchSuggestResp extends BaseResp {
  List<AppSearchSuggestVO>? result;

  SearchSuggestResp();

  factory SearchSuggestResp.fromJson(Map<String, dynamic> json) =>
      _$SearchSuggestRespFromJson(json);

  @override
  SearchSuggestResp parseFromMap(Map<String, dynamic> map) {
    return SearchSuggestResp.fromJson(map);
  }
}

@JsonSerializable()
class AppSearchSuggestVO {
  /// 原始联想词，不包含高亮标签（业务判断、埋点等）
  String? rawKey;

  /// 高亮联想词；命中关键字部分包裹 `{@code }`，用于展示
  String? highlightKey;

  AppSearchSuggestVO();

  factory AppSearchSuggestVO.fromJson(Map<String, dynamic> json) =>
      _$AppSearchSuggestVOFromJson(json);
}
