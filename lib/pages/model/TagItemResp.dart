

import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';
part 'TagItemResp.g.dart';

@JsonSerializable()
class TagItemResp extends BaseResp {
  List<CbTagItem>? result;
  TagItemResp();
  factory TagItemResp.fromJson(Map<String, dynamic> json) => _$TagItemRespFromJson(json);
  @override
  TagItemResp parseFromMap(Map<String, dynamic> map) {
    return TagItemResp.fromJson(map);
  }
}

@JsonSerializable()
class CbTagItem {
  /// 标签ID
  String? id;
  
  /// 创建人
  String? createBy;
  
  /// 创建日期
  String? createTime;
  
  /// 更新人
  String? updateBy;
  
  /// 更新日期
  String? updateTime;
  
  /// 所属部门
  String? sysOrgCode;
  
  /// 标签表id
  String? tagId;
  
  /// 中文名
  String? labelZh;
  
  /// 英文名
  String? labelEn;
  
  /// 标签编码
  String? code;
  
  /// 序号
  int? orderNum;
  
  /// 权重
  double? weight;

  CbTagItem();
  factory CbTagItem.fromJson(Map<String, dynamic> json) => _$CbTagItemFromJson(json);
  @override
  CbTagItem parseFromMap(Map<String, dynamic> map) {
    return CbTagItem.fromJson(map);
  }
}
