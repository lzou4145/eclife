import 'package:json_annotation/json_annotation.dart';
part 'CoverModel.g.dart';

@JsonSerializable()
class CoverModel {
  /// 封面类型（IMAGE/VIDEO）
  final String? type;

  /// 封面资源URL
  final String? url;

  /// 宽
  final String? width;

  /// 高
  final String? height;

  CoverModel({this.type, this.url, this.width, this.height});

  factory CoverModel.fromJson(Map<String, dynamic> json) => _$CoverModelFromJson(json);

  @override
  CoverModel parseFromMap(Map<String, dynamic> map) {
    return CoverModel.fromJson(map);
  }
}
