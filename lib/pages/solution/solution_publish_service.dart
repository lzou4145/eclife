import 'package:dio/dio.dart';
import 'package:eclife/base/NetworkManager.dart';

class SolutionPublishException implements Exception {
  SolutionPublishException(this.message);

  final String message;

  @override
  String toString() => message;
}

class SolutionPublishService {
  SolutionPublishService._();

  static final SolutionPublishService instance = SolutionPublishService._();

  Future<dynamic> _request(
    String path, {
    String method = 'get',
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool isForm = false,
  }) async {
    final response = await NetworkManager().sendRequest(
      path: path,
      data: data,
      method: method,
      queryParameters: queryParameters,
      isForm: isForm,
    );
    if (response == null) {
      throw SolutionPublishException('Network error. Please try again later.');
    }
    final code = response['code'];
    final success = response['success'];
    if (!(code == 0 || code == 200 || success == true)) {
      throw SolutionPublishException(
        _asString(response['message'], fallback: 'Request failed.'),
      );
    }
    return response['result'];
  }

  Future<List<SolutionSourceOption>> fetchSourceOptions() async {
    final result = await _request(
      'app/typeConfig/listChildByParentCode/source_type',
    );
    return _asList(result)
        .map((item) => SolutionSourceOption.fromMap(_asMap(item)))
        .where((item) => item.value != null)
        .toList(growable: false);
  }

  Future<List<SolutionTagOption>> fetchRoomOptions() async {
    final result = await _request(
      'app/tagItem/listByTagCode',
      queryParameters: {'tagCode': 'room_type'},
    );
    return _asList(result)
        .map((item) => SolutionTagOption.fromMap(_asMap(item)))
        .where((item) => item.id.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<SolutionTagOption>> fetchStyleOptions() async {
    final result = await _request(
      'app/tagItem/listByTagCode',
      queryParameters: {'tagCode': 'main_style'},
    );
    return _asList(result)
        .map((item) => SolutionTagOption.fromMap(_asMap(item)))
        .where((item) => item.id.isNotEmpty)
        .toList(growable: false);
  }

  Future<SolutionDraftDetail> fetchDraftDetail(String draftId) async {
    final result = await _request(
      'app/solution/draftDetailById',
      queryParameters: {'id': draftId},
    );
    return SolutionDraftDetail.fromMap(_asMap(result));
  }

  Future<Map<String, dynamic>> fetchPublishedDetail(String solutionId) async {
    final result = await _request(
      'app/solution/detailById',
      queryParameters: {'id': solutionId},
    );
    return _asMap(result);
  }

  Future<String> saveDraft(SolutionDraftPayload payload) async {
    final result = await _request(
      'app/solution/saveDraft',
      method: 'post',
      data: payload.toRequestMap(),
    );
    return _asString(result);
  }

  Future<String> publish(SolutionDraftPayload payload) async {
    final result = await _request(
      'app/solution/create',
      method: 'post',
      data: payload.toRequestMap(),
    );
    return _asString(result);
  }

  Future<String> uploadSolutionImage(String filePath) async {
    final response = await NetworkManager().sendRequest(
      path: 'app/common/upload/image?biz=solution&module=solution_img',
      data: {'file': await MultipartFile.fromFile(filePath)},
      method: 'post',
      isForm: true,
    );
    if (response == null) {
      throw SolutionPublishException(
        'Image upload failed. Please try again later.',
      );
    }
    final code = response['code'];
    final success = response['success'];
    if (!(code == 0 || code == 200 || success == true)) {
      throw SolutionPublishException(
        _asString(response['message'], fallback: 'Image upload failed.'),
      );
    }
    final result = response['result'];
    if (result is Map) {
      return _asString(result['url'] ?? result['imageUrl'] ?? result['imgUrl']);
    }
    return _asString(result);
  }
}

class SolutionSourceOption {
  SolutionSourceOption({
    required this.id,
    required this.label,
    required this.code,
    required this.value,
  });

  final String id;
  final String label;
  final String code;
  final int? value;

  factory SolutionSourceOption.fromMap(Map<String, dynamic> map) {
    final code = _asString(map['code']).toLowerCase();
    final label = _firstNonEmpty([
      _asString(map['name']),
      _asString(map['shortName']),
      code,
    ]);
    return SolutionSourceOption(
      id: _asString(map['id']),
      label: label,
      code: code,
      value: _resolveSourceTypeValue(map, code: code, label: label),
    );
  }
}

class SolutionTagOption {
  SolutionTagOption({
    required this.id,
    required this.label,
    required this.code,
  });

  final String id;
  final String label;
  final String code;

  factory SolutionTagOption.fromMap(Map<String, dynamic> map) {
    return SolutionTagOption(
      id: _asString(map['id']),
      label: _firstNonEmpty([
        _asString(map['labelEn']),
        _asString(map['name']),
        _asString(map['labelZh']),
        _asString(map['shortName']),
      ]),
      code: _asString(map['code']),
    );
  }
}

class SolutionDraftDetail {
  SolutionDraftDetail({
    required this.id,
    required this.title,
    required this.description,
    required this.cover,
    required this.sourceType,
    required this.styleTypeId,
    required this.items,
  });

  final String id;
  final String title;
  final String description;
  final SolutionCoverInfo? cover;
  final int? sourceType;
  final String styleTypeId;
  final List<SolutionDraftRoomItem> items;

  factory SolutionDraftDetail.fromMap(Map<String, dynamic> map) {
    return SolutionDraftDetail(
      id: _asString(map['id']),
      title: _asString(map['title']),
      description: _asString(map['description']),
      cover: map['cover'] == null
          ? null
          : SolutionCoverInfo.fromMap(_asMap(map['cover'])),
      sourceType: _asIntOrNull(map['sourceType']),
      styleTypeId: _asString(map['styleTypeId']),
      items: _asList(map['items'])
          .map((item) => SolutionDraftRoomItem.fromMap(_asMap(item)))
          .toList(growable: false),
    );
  }
}

class SolutionDraftRoomItem {
  SolutionDraftRoomItem({
    required this.roomTypeId,
    required this.sortNo,
    required this.images,
  });

  final String roomTypeId;
  final int sortNo;
  final List<SolutionImageInfo> images;

  factory SolutionDraftRoomItem.fromMap(Map<String, dynamic> map) {
    return SolutionDraftRoomItem(
      roomTypeId: _asString(map['roomTypeId']),
      sortNo: _asInt(map['sortNo']),
      images: _asList(map['imgList'])
          .map((item) => SolutionImageInfo.fromMap(_asMap(item)))
          .toList(growable: false),
    );
  }
}

class SolutionCoverInfo {
  SolutionCoverInfo({
    required this.coverUrl,
    required this.coverRatioWidth,
    required this.coverRatioHeight,
  });

  final String coverUrl;
  final String coverRatioWidth;
  final String coverRatioHeight;

  factory SolutionCoverInfo.fromMap(Map<String, dynamic> map) {
    return SolutionCoverInfo(
      coverUrl: _asString(map['coverUrl']),
      coverRatioWidth: _asString(map['coverRatioWidth']),
      coverRatioHeight: _asString(map['coverRatioHeight']),
    );
  }

  Map<String, dynamic> toRequestMap() {
    return {
      'coverUrl': coverUrl,
      'coverRatioWidth': coverRatioWidth,
      'coverRatioHeight': coverRatioHeight,
    };
  }
}

class SolutionImageInfo {
  SolutionImageInfo({
    required this.imgUrl,
    required this.imgRatioWidth,
    required this.imgRatioHeight,
  });

  final String imgUrl;
  final String imgRatioWidth;
  final String imgRatioHeight;

  factory SolutionImageInfo.fromMap(Map<String, dynamic> map) {
    return SolutionImageInfo(
      imgUrl: _asString(map['imgUrl']),
      imgRatioWidth: _asString(map['imgRatioWidth']),
      imgRatioHeight: _asString(map['imgRatioHeight']),
    );
  }

  Map<String, dynamic> toRequestMap() {
    return {
      'imgUrl': imgUrl,
      'imgRatioWidth': imgRatioWidth,
      'imgRatioHeight': imgRatioHeight,
    };
  }
}

class SolutionDraftPayload {
  SolutionDraftPayload({
    required this.id,
    required this.title,
    required this.description,
    required this.cover,
    required this.sourceType,
    required this.styleTypeId,
    required this.items,
  });

  final String id;
  final String title;
  final String description;
  final SolutionCoverInfo cover;
  final int sourceType;
  final String styleTypeId;
  final List<SolutionDraftRoomItem> items;

  Map<String, dynamic> toRequestMap() {
    return {
      if (id.trim().isNotEmpty) 'id': id.trim(),
      'title': title,
      'description': description,
      'cover': cover.toRequestMap(),
      'sourceType': sourceType,
      'styleTypeId': styleTypeId,
      'items': items
          .map(
            (item) => {
              'roomTypeId': item.roomTypeId,
              'sortNo': item.sortNo,
              'imgList': item.images
                  .map((image) => image.toRequestMap())
                  .toList(),
            },
          )
          .toList(growable: false),
    };
  }
}

String _firstNonEmpty(List<String> values, {String fallback = ''}) {
  for (final value in values) {
    final trimmed = value.trim();
    if (trimmed.isNotEmpty) return trimmed;
  }
  return fallback;
}

String _asString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  if (value is String) return value;
  if (value is num || value is bool) return value.toString();
  return fallback;
}

int _asInt(dynamic value, {int fallback = 0}) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? fallback;
}

int? _asIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, value) => MapEntry(key.toString(), value));
  }
  return <String, dynamic>{};
}

List<dynamic> _asList(dynamic value) {
  if (value is List) return value;
  if (value == null) return const [];
  return [value];
}

int? _resolveSourceTypeValue(
  Map<String, dynamic> map, {
  required String code,
  required String label,
}) {
  for (final key in const ['type', 'weight', 'ext6', 'ext7', 'ext8']) {
    final candidate = _asIntOrNull(map[key]);
    if (candidate != null && candidate >= 1 && candidate <= 3) {
      return candidate;
    }
  }
  final normalized = '$code ${label.toLowerCase()}';
  if (normalized.contains('original')) return 1;
  if (normalized.contains('derivative')) return 2;
  if (normalized.contains('reprinted') ||
      normalized.contains('repost') ||
      normalized.contains('转载')) {
    return 3;
  }
  return null;
}
