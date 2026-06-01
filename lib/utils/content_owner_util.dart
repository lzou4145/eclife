import 'dart:convert';

import 'package:eclife/constants/constant.dart';
import 'package:eclife/utils/SpUtil.dart';

/// 内容详情页删除成功后返回给列表页的路由结果。
const kContentDeleted = _ContentDeletedMarker();

class _ContentDeletedMarker {
  const _ContentDeletedMarker();
}

bool isContentDeletedResult(Object? result) => identical(result, kContentDeleted);

/// 是否为方案 / Idea 内容（用于编辑跳转）。
bool isSolutionOrIdeaContent({
  required String contentType,
  String link = '',
}) {
  final normalizedType = contentType.trim().toUpperCase();
  if (normalizedType.contains('SOLUTION') || normalizedType.contains('IDEA')) {
    return true;
  }
  final normalizedLink = link.trim().toLowerCase();
  if (normalizedLink.contains('solution') || normalizedLink.contains('/idea')) {
    return true;
  }
  return false;
}

/// 从登录 token 解析当前用户 ID。
String currentConsumerUserId() {
  try {
    final token = SpUtil.getString(Constant.KEY_TOKEN);
    final parts = token.split('.');
    if (parts.length < 2) return '';
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final data = jsonDecode(payload);
    if (data is Map) {
      for (final key in const ['userId', 'consumerId', 'uid', 'id', 'sub']) {
        final value = data[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString().trim();
        }
      }
    }
  } catch (_) {
    return '';
  }
  return '';
}

/// 是否为当前用户自己的帖子/方案。
/// 优先用 [authorId] 与当前用户比对；仅在作者 ID 缺失时回退 [isMine]。
bool isCurrentUserContent({
  String? authorId,
  bool isMine = false,
}) {
  final currentUserId = currentConsumerUserId();
  if (currentUserId.isEmpty) return false;

  final normalizedAuthorId = authorId?.trim() ?? '';
  if (normalizedAuthorId.isNotEmpty) {
    return normalizedAuthorId == currentUserId;
  }
  return isMine;
}
