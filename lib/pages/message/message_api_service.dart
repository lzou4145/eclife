import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:eclife/base/NetworkManager.dart';
import 'package:eclife/common/app_image_url.dart';
import 'package:eclife/common/app_loading.dart';
import 'package:eclife/constants/constant.dart';
import 'package:eclife/pages/message/message_models.dart';
import 'package:eclife/pages/mine/my_order_page.dart';
import 'package:eclife/utils/SpUtil.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class MessageApiException implements Exception {
  final String message;

  MessageApiException(this.message);

  @override
  String toString() => message;
}

class MessageUnreadSummary {
  const MessageUnreadSummary({
    required this.totalUnreadCount,
    required this.messageUnreadCount,
    required this.likeAndSaveUnreadCount,
    required this.commentUnreadCount,
    required this.followUnreadCount,
  });

  final int totalUnreadCount;
  final int messageUnreadCount;
  final int likeAndSaveUnreadCount;
  final int commentUnreadCount;
  final int followUnreadCount;

  factory MessageUnreadSummary.fromMap(Map<String, dynamic> map) {
    return MessageUnreadSummary(
      totalUnreadCount: _asInt(
        map['totalUnreadCount'] ?? map['totalUnread'] ?? map['total'],
      ),
      messageUnreadCount: _asInt(map['messageUnreadCount']),
      likeAndSaveUnreadCount: _asInt(map['likeAndSaveUnreadCount']),
      commentUnreadCount: _asInt(map['commentUnreadCount']),
      followUnreadCount: _asInt(map['followUnreadCount']),
    );
  }

  static const empty = MessageUnreadSummary(
    totalUnreadCount: 0,
    messageUnreadCount: 0,
    likeAndSaveUnreadCount: 0,
    commentUnreadCount: 0,
    followUnreadCount: 0,
  );
}

class MessageInboxData {
  const MessageInboxData({
    required this.categories,
    required this.conversations,
    required this.strangerConversations,
    required this.notifyBoxByType,
    required this.unreadSummary,
  });

  final List<MessageCategoryData> categories;
  final List<MessageConversationData> conversations;
  final List<MessageConversationData> strangerConversations;
  final Map<int, MessageConversationData> notifyBoxByType;
  final MessageUnreadSummary unreadSummary;
}

class MessageApiService {
  MessageApiService._();

  static final MessageApiService instance = MessageApiService._();

  Future<dynamic> _request(
    String path, {
    String method = 'get',
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool showLoading = true,
  }) async {
    final response = showLoading
        ? await AppLoading.wrap(
            NetworkManager().sendRequest(
              path: path,
              data: data,
              method: method,
              queryParameters: queryParameters,
            ),
          )
        : await NetworkManager().sendRequest(
            path: path,
            data: data,
            method: method,
            queryParameters: queryParameters,
          );
    if (response == null) {
      throw MessageApiException('Network error. Please try again later.');
    }

    final code = response['code'];
    final success = response['success'];
    final ok = code == 200 || code == 0 || success == true;
    if (!ok) {
      throw MessageApiException(
        (response['message'] as String?)?.trim().isNotEmpty == true
            ? response['message'] as String
            : 'Request failed.',
      );
    }
    return response['result'];
  }

  Future<MessageInboxData> fetchInbox({
    int pageNo = 1,
    int pageSize = 20,
    bool onlyUnread = false,
  }) async {
    final results = await Future.wait<dynamic>([
      _request(
        'app/im/conversation/conversations',
        queryParameters: {
          'pageNo': pageNo,
          'pageSize': pageSize,
          'onlyUnread': onlyUnread ? 1 : 0,
        },
        showLoading: false,
      ),
      _request('app/im/conversation/unread/summary/full', showLoading: false),
    ]);

    final pageMap = _asMap(results[0]);
    final unreadSummary = MessageUnreadSummary.fromMap(_asMap(results[1]));
    final records = _asList(
      pageMap['records'],
    ).map((e) => _asMap(e)).toList(growable: false);

    final allCategories = buildMessageCategories();
    final notifyBoxByType = <int, MessageConversationData>{};
    final conversations = <MessageConversationData>[];
    final strangerConversations = <MessageConversationData>[];
    MessageConversationData? strangerBoxItem;

    for (final item in records) {
      final mapped = mapConversationListItem(item);
      final itemType = _asString(item['itemType']).toUpperCase();
      final category = _asString(item['category']).toLowerCase();
      final notifyType = _asInt(item['notifyType']);
      if (itemType == 'NOTIFY_BOX' || notifyType > 0) {
        notifyBoxByType[notifyType] = mapped;
        continue;
      }
      // STRANGER_BOX 是汇总盒子，不是真正的会话，记录其预览信息
      if (itemType == 'STRANGER_BOX') {
        strangerBoxItem = mapped;
        continue;
      }
      if (category == 'stranger') {
        strangerConversations.add(mapped);
        continue;
      }
      conversations.add(mapped);
    }

    // 只保留服务器实际返回的通知盒子对应的category，
    // 已删除的通知盒子不会出现在服务器返回的列表中，因此不应在前端显示。
    final updatedCategories = <MessageCategoryData>[];
    for (final category in allCategories) {
      switch (category.type) {
        case MessageCategoryType.orders:
          if (notifyBoxByType.containsKey(6)) {
            updatedCategories.add(
              _mergeCategoryFromNotifyBox(category, notifyBoxByType[6]),
            );
          }
          break;
        case MessageCategoryType.activity:
          if (notifyBoxByType.containsKey(7)) {
            updatedCategories.add(
              _mergeCategoryFromNotifyBox(category, notifyBoxByType[7]),
            );
          }
          break;
        case MessageCategoryType.system:
          if (notifyBoxByType.containsKey(5)) {
            updatedCategories.add(
              _mergeCategoryFromNotifyBox(category, notifyBoxByType[5]),
            );
          }
          break;
        case MessageCategoryType.strangers:
          // strangers category: 优先使用具体的陌生人会话，
          // 如果没有具体会话但存在 STRANGER_BOX 汇总盒子，也应显示入口
          if (strangerConversations.isNotEmpty) {
            final preview = strangerConversations.first;
            updatedCategories.add(
              category.copyWith(
                unreadCount: strangerConversations.fold<int>(
                  0,
                  (sum, item) => sum + item.unreadCount,
                ),
                isPinned: strangerBoxItem?.isPinned,
                isMuted: strangerBoxItem?.isMuted,
                previewTitle: preview.name,
                previewDescription: preview.preview,
                previewTimeLabel: preview.timeLabel,
              ),
            );
          } else if (strangerBoxItem != null) {
            // 主列表没有返回具体陌生人会话，但有 STRANGER_BOX 汇总项，
            // 使用汇总项的预览信息显示入口
            updatedCategories.add(
              category.copyWith(
                unreadCount: strangerBoxItem.unreadCount,
                isPinned: strangerBoxItem.isPinned,
                isMuted: strangerBoxItem.isMuted,
                previewTitle: strangerBoxItem.name,
                previewDescription: strangerBoxItem.preview,
                previewTimeLabel: strangerBoxItem.timeLabel,
              ),
            );
          }
          break;
      }
    }

    return MessageInboxData(
      categories: updatedCategories,
      conversations: conversations,
      strangerConversations: strangerConversations,
      notifyBoxByType: notifyBoxByType,
      unreadSummary: unreadSummary,
    );
  }

  Future<List<MessageBubbleData>> fetchConversationMessages(
    int conversationId, {
    int pageSize = 50,
    int? cursorMessageId,
  }) async {
    final queryParameters = <String, dynamic>{
      'conversationId': conversationId,
      'pageSize': pageSize,
    };
    if (cursorMessageId != null) {
      queryParameters['cursorMessageId'] = cursorMessageId;
    }
    final result = await _request(
      'app/im/message/messages',
      queryParameters: queryParameters,
      showLoading: false,
    );
    final pageMap = _asMap(result);
    final records = _asList(
      pageMap['records'],
    ).map((item) => _asMap(item)).toList();
    return records.map(mapMessageItem).toList(growable: false);
  }

  Future<MessageConversationData?> fetchConversationDetail(
    int conversationId,
  ) async {
    final result = await _request(
      'app/im/conversation/conversations/$conversationId',
    );
    if (result == null) return null;
    return mapConversationListItem(_asMap(result));
  }

  /// 获取陌生人会话列表（category=2）
  Future<List<MessageConversationData>> fetchStrangerConversations({
    int pageNo = 1,
    int pageSize = 20,
  }) async {
    final result = await _request(
      'app/im/conversation/conversations',
      queryParameters: {'pageNo': pageNo, 'pageSize': pageSize, 'category': 2},
      showLoading: false,
    );
    final pageMap = _asMap(result);
    final records = _asList(
      pageMap['records'],
    ).map((e) => _asMap(e)).toList(growable: false);
    final conversations = <MessageConversationData>[];
    for (final item in records) {
      final itemType = _asString(item['itemType']).toUpperCase();
      // 过滤掉STRANGER_BOX汇总项，只保留真正的会话
      if (itemType == 'STRANGER_BOX') continue;
      conversations.add(mapConversationListItem(item));
    }
    return conversations;
  }

  Future<void> markConversationRead(int conversationId) async {
    await _request(
      'app/im/conversation/conversations/$conversationId/read',
      method: 'post',
    );
  }

  /// 查询与目标用户的关系状态，返回是否已关注对方
  Future<bool> fetchRelationState(int targetConsumerId) async {
    final result = await _request(
      'app/rel/$targetConsumerId/state',
      showLoading: false,
    );
    if (result is Map<String, dynamic>) {
      // 接口返回 isFollowing/isFollowed/followed/following 等字段
      return _asBool(
        result['isFollowing'] ??
            result['isFollowed'] ??
            result['followed'] ??
            result['following'],
      );
    }
    return false;
  }

  /// 关注用户
  Future<void> followUser(String userId) async {
    await _request('app/rel/$userId/follow', method: 'post');
  }

  /// 取消关注用户
  Future<void> unfollowUser(String userId) async {
    await _request('app/rel/$userId/follow', method: 'delete');
  }

  Future<void> updateConversationMute(
    int conversationId, {
    required bool isMuted,
  }) async {
    await _request(
      'app/im/conversation/conversations/$conversationId/mute',
      method: 'post',
      queryParameters: {'isMuted': isMuted ? 1 : 0},
    );
  }

  Future<void> updateConversationPin(
    int conversationId, {
    required bool isPinned,
  }) async {
    await _request(
      'app/im/conversation/conversations/$conversationId/pin',
      method: 'post',
      queryParameters: {'isPinned': isPinned ? 1 : 0},
    );
  }

  Future<void> deleteConversation(int conversationId) async {
    await _request(
      'app/im/conversation/conversations/$conversationId/delete',
      method: 'post',
    );
  }

  Future<void> updateNotifyBoxPin(
    int notifyType, {
    required bool isPinned,
  }) async {
    await _request(
      'app/im/conversation/inbox/notify-box/pin',
      method: 'post',
      queryParameters: {'type': notifyType, 'isPinned': isPinned ? 1 : 0},
    );
  }

  Future<void> updateNotifyBoxMute(
    int notifyType, {
    required bool isMuted,
  }) async {
    await _request(
      'app/im/conversation/inbox/notify-box/mute',
      method: 'post',
      queryParameters: {'type': notifyType, 'isMuted': isMuted ? 1 : 0},
    );
  }

  Future<void> deleteNotifyBox(int notifyType) async {
    await _request(
      'app/im/conversation/inbox/notify-box/delete',
      method: 'post',
      queryParameters: {'type': notifyType},
    );
  }

  Future<void> markNotifyBoxRead(int notifyType) async {
    await _request(
      'app/im/conversation/inbox/notify-box/read',
      method: 'post',
      queryParameters: {'type': notifyType},
    );
  }

  Future<void> updateStrangerBoxPin({required bool isPinned}) async {
    await _request(
      'app/im/conversation/inbox/stranger-box/pin',
      method: 'post',
      queryParameters: {'isPinned': isPinned ? 1 : 0},
    );
  }

  Future<void> updateStrangerBoxMute({required bool isMuted}) async {
    await _request(
      'app/im/conversation/inbox/stranger-box/mute',
      method: 'post',
      queryParameters: {'isMuted': isMuted ? 1 : 0},
    );
  }

  Future<void> deleteStrangerBox() async {
    await _request(
      'app/im/conversation/inbox/stranger-box/delete',
      method: 'post',
    );
  }

  Future<List<MessageNotificationData>> fetchNotifyBoxMessages({
    required String type,
    int? cursorId,
    int pageSize = 20,
  }) async {
    final queryParameters = <String, dynamic>{
      'type': type,
      'pageSize': pageSize,
    };
    if (cursorId != null) {
      queryParameters['cursorId'] = cursorId;
    }
    final result = await _request(
      'app/notify/messages',
      queryParameters: queryParameters,
      showLoading: false,
    );
    final records = _asList(_asMap(result)['records']);
    return records
        .map((item) => mapNotifyBoxMessage(_asMap(item)))
        .toList(growable: false);
  }

  Future<List<MessageNotificationData>> fetchConsumerNotifyFeed({
    required String dimension,
    int? cursorId,
    int pageSize = 20,
    bool onlyUnread = false,
  }) async {
    final queryParameters = <String, dynamic>{
      'pageSize': pageSize,
      'dimension': dimension,
      'onlyUnread': onlyUnread ? 1 : 0,
    };
    if (cursorId != null) {
      queryParameters['cursorId'] = cursorId;
    }
    final result = await _request(
      'app/consumer/notify/list',
      queryParameters: queryParameters,
      showLoading: false,
    );
    final records = _asList(_asMap(result)['records']);
    return records
        .map((item) => mapConsumerNotifyItem(_asMap(item)))
        .toList(growable: false);
  }

  Future<void> markConsumerNotifyRead({
    List<String> ids = const [],
    required int category,
  }) async {
    // 根据接口文档：ids 和 category 二选一
    // 如果有 ids 则按 ids 标记，否则按 category 批量标记
    final data = <String, dynamic>{};
    if (ids.isNotEmpty) {
      data['ids'] = ids;
    } else {
      data['category'] = category;
    }
    await _request('app/consumer/notify/read', method: 'post', data: data);
  }

  Future<void> deleteConsumerNotify(String id) async {
    await _request('app/consumer/notify/$id', method: 'delete');
  }

  Future<void> deleteConsumerNotifyBatch(List<String> ids) async {
    if (ids.isEmpty) return;
    await _request('app/consumer/notify', method: 'delete', data: {'ids': ids});
  }

  Future<String> uploadChatImage(String filePath) async {
    final response = await NetworkManager().sendRequest(
      path: 'app/common/upload/image?biz=profile&module=chat',
      data: {'file': await MultipartFile.fromFile(filePath)},
      method: 'post',
      isForm: true,
    );
    if (response == null) {
      throw MessageApiException('Image upload failed. Please try again later.');
    }
    final code = response['code'];
    final success = response['success'];
    final ok = code == 200 || code == 0 || success == true;
    if (!ok) {
      throw MessageApiException(
        (response['message'] as String?)?.trim().isNotEmpty == true
            ? response['message'] as String
            : 'Image upload failed.',
      );
    }
    final result = _asString(response['result']);
    if (result.trim().isEmpty) {
      throw MessageApiException('Image upload failed: missing image URL.');
    }
    return result;
  }

  Future<MessageBubbleData> sendTextMessage({
    required MessageConversationData conversation,
    required String content,
  }) async {
    return _sendMessage(
      conversation: conversation,
      msgType: 1,
      content: content,
      mediaUrl: '',
      aspectRatio: 0,
      fallbackMessage: MessageBubbleData.text(
        text: content,
        time: 'Now',
        isMine: true,
        messageId: null,
        conversationId: conversation.conversationId,
      ),
      fallbackText: content,
    );
  }

  Future<MessageBubbleData> sendImageMessage({
    required MessageConversationData conversation,
    required String imageFilePath,
  }) async {
    final uploadedUrl = await uploadChatImage(imageFilePath);
    final aspectRatio = await _readAspectRatio(imageFilePath);
    return _sendMessage(
      conversation: conversation,
      msgType: 2,
      content: '',
      mediaUrl: uploadedUrl,
      aspectRatio: aspectRatio,
      fallbackMessage: MessageBubbleData.imageCard(
        time: 'Now',
        isMine: true,
        imageFilePath: imageFilePath,
        remoteImageUrl: uploadedUrl,
        messageId: null,
        conversationId: conversation.conversationId,
        aspectRatio: aspectRatio,
      ),
    );
  }

  /// 创建或获取单聊会话
  /// 返回会话ID
  Future<int> getOrCreateConversation(int targetConsumerId) async {
    final result = await _request(
      'app/im/conversation/conversations/single',
      method: 'post',
      data: {'targetConsumerId': targetConsumerId},
    );
    return _asInt(result);
  }

  /// 发送分享消息（帖子卡片/方案卡片/商品卡片）给指定用户
  /// msgType: 5=方案卡片；6=论坛帖子卡片；7=商品卡片
  Future<void> sendShareMessage({
    required int targetConsumerId,
    required int msgType,
    required String refId,
  }) async {
    final clientMsgId = _randomClientMessageId();
    await _request(
      'app/im/message/messages/send',
      method: 'post',
      data: {
        'targetConsumerId': targetConsumerId,
        'clientMsgId': clientMsgId,
        'msgType': msgType,
        'refId': refId,
      },
    );
  }

  Future<MessageBubbleData> _sendMessage({
    required MessageConversationData conversation,
    required int msgType,
    required String content,
    required String mediaUrl,
    required double aspectRatio,
    required MessageBubbleData fallbackMessage,
    String? fallbackText,
  }) async {
    final clientMsgId = _randomClientMessageId();
    final data = <String, dynamic>{
      'clientMsgId': clientMsgId,
      'msgType': msgType,
      'content': content,
    };
    // conversationId 和 targetConsumerId 只在有值时传递，避免传0导致服务器误判
    if (conversation.conversationId != null) {
      data['conversationId'] = conversation.conversationId;
    }
    if (conversation.peerConsumerId != null) {
      data['targetConsumerId'] = conversation.peerConsumerId;
    }
    if (mediaUrl.isNotEmpty) {
      data['mediaUrl'] = mediaUrl;
    }
    if (aspectRatio > 0) {
      data['aspectRatio'] = aspectRatio;
    }
    final result = await _request(
      'app/im/message/messages/send',
      method: 'post',
      data: data,
    );

    // 服务器返回的响应只包含 messageId/conversationId/sendTime，
    // 不包含完整的消息内容，所以用发送时的参数构建本地消息对象
    if (result is Map<String, dynamic>) {
      final messageId = _asNullableInt(result['messageId']);
      final respConversationId = _asNullableInt(result['conversationId']);
      final sendTime = _asString(result['sendTime']);
      final timeText = sendTime.isNotEmpty ? _formatTimeLabel(sendTime) : 'Now';

      if (msgType == 2 && mediaUrl.isNotEmpty) {
        // 图片消息
        return MessageBubbleData.imageCard(
          time: timeText,
          isMine: true,
          imageFilePath: '',
          remoteImageUrl: mediaUrl,
          messageId: messageId,
          conversationId: respConversationId,
          aspectRatio: aspectRatio,
        );
      }
      // 文本消息
      return MessageBubbleData.text(
        text: content,
        time: timeText,
        isMine: true,
        messageId: messageId,
        conversationId: respConversationId,
      );
    }

    return fallbackMessage;
  }

  MessageConversationData mapConversationListItem(Map<String, dynamic> map) {
    final peerAvatar = _resolvePeerAvatar(map);
    final displayName =
        _firstNonEmpty([
          map['peerNickname'],
          map['memberBNickname'],
          map['memberANickname'],
          map['notifyBox'],
          map['itemType'],
        ]) ??
        'Conversation';
    final unreadCount = _asInt(map['unreadCount']);
    final preview =
        _firstNonEmpty([
          map['lastMessageContentPreview'],
          map['contentPreview'],
          map['content'],
          map['peerNickname'],
        ]) ??
        '';
    final rawTime =
        _firstNonEmpty([
          map['lastMessageTime'],
          map['sendTime'],
          map['updateTime'],
        ]) ??
        '';
    final parsedTime = parseMessageTimestamp(rawTime);
    final hasPreview = preview.trim().isNotEmpty;
    final lastMessageAt = parsedTime ?? (hasPreview ? DateTime.now() : null);
    final timeText =
        _firstNonEmpty([
          map['lastMessageTimeText'],
          if (parsedTime != null) formatDateTimeLabel(parsedTime),
          if (rawTime.isNotEmpty) _formatTimeLabel(rawTime),
          if (hasPreview) 'Now',
        ]) ??
        '';
    final seed = displayName.isEmpty
        ? _asString(map['conversationId'])
        : displayName;

    return MessageConversationData(
      name: displayName,
      handle: '@${_slugify(displayName)}',
      preview: preview,
      timeLabel: timeText,
      avatarLabel: _buildAvatarLabel(displayName),
      avatarColors: _buildAvatarColors(seed),
      unreadCount: unreadCount,
      isMuted: _asBool(map['isMuted']),
      messages: const [],
      isPinned: _asBool(map['isPinned']),
      conversationId: _asNullableInt(map['conversationId']),
      peerConsumerId: _asNullableInt(map['peerConsumerId']),
      peerAvatar: peerAvatar,
      itemType: _asString(map['itemType']),
      notifyType: _asNullableInt(map['notifyType']),
      notifyBox: _asString(map['notifyBox']),
      inboxCategory: _asString(map['category']),
      hasUnread: _asBool(map['hasUnread']) || unreadCount > 0,
      lastMessageAt: lastMessageAt,
    );
  }

  String _resolvePeerAvatar(Map<String, dynamic> map) {
    final directAvatar = _firstNonEmpty([
      map['peerAvatar'],
      map['peerAvatarUrl'],
      map['avatarUrl'],
      map['avatar'],
      map['consumerAvatar'],
      map['headImg'],
      map['headImage'],
      map['portrait'],
    ]);
    if (directAvatar != null) {
      return directAvatar;
    }

    final currentUserId = _currentUserId();
    final memberAId = _asString(
      map['memberAConsumerId'] ?? map['memberAId'] ?? map['memberAUserId'],
    );
    final memberBId = _asString(
      map['memberBConsumerId'] ?? map['memberBId'] ?? map['memberBUserId'],
    );
    if (currentUserId.isNotEmpty) {
      if (memberAId == currentUserId) {
        return _firstNonEmpty([
              map['memberBAvatar'],
              map['memberBAvatarUrl'],
            ]) ??
            '';
      }
      if (memberBId == currentUserId) {
        return _firstNonEmpty([
              map['memberAAvatar'],
              map['memberAAvatarUrl'],
            ]) ??
            '';
      }
    }

    return _firstNonEmpty([map['memberBAvatar'], map['memberAAvatar']]) ?? '';
  }

  MessageBubbleData mapMessageItem(
    Map<String, dynamic> map, {
    String? fallbackText,
    bool? isMineOverride,
  }) {
    final content = _firstNonEmpty([map['content'], fallbackText]) ?? '';
    final msgType = _asInt(map['msgType']);
    final mediaUrl = _asString(map['mediaUrl']);
    final sectionLabel = _formatSectionLabel(_asString(map['sendTime']));
    final timeText = _formatTimeLabel(_asString(map['sendTime']));
    final senderId = _asNullableInt(map['senderId']);
    final senderAvatar = _asString(map['senderAvatar']);
    final isMine =
        isMineOverride ??
        (senderId != null && senderId.toString() == _currentUserId());

    // 方案/帖子/商品卡片消息
    if (msgType == 5 || msgType == 6 || msgType == 7) {
      return _buildCardBubble(
        map: map,
        msgType: msgType,
        timeText: timeText,
        isMine: isMine,
        sectionLabel: sectionLabel,
        senderAvatar: senderAvatar,
        senderId: senderId,
      );
    }

    // 图片消息
    if (mediaUrl.isNotEmpty) {
      return MessageBubbleData.imageCard(
        time: timeText,
        isMine: isMine,
        imageFilePath: '',
        sectionLabel: sectionLabel,
        messageId: _asNullableInt(map['messageId']),
        conversationId: _asNullableInt(map['conversationId']),
        senderId: senderId,
        senderAvatar: senderAvatar,
        remoteImageUrl: mediaUrl,
        aspectRatio: _asDouble(map['aspectRatio']),
      );
    }

    // 不支持的消息类型
    if (msgType != 1 && content.isEmpty) {
      return MessageBubbleData.text(
        text: _firstNonEmpty([map['contentPreview'], '[Unsupported message]'])!,
        time: timeText,
        isMine: isMine,
        sectionLabel: sectionLabel,
        messageId: _asNullableInt(map['messageId']),
        conversationId: _asNullableInt(map['conversationId']),
        senderAvatar: senderAvatar,
      );
    }

    // 文本消息
    return MessageBubbleData.text(
      text: content,
      time: timeText,
      isMine: isMine,
      sectionLabel: sectionLabel,
      messageId: _asNullableInt(map['messageId']),
      conversationId: _asNullableInt(map['conversationId']),
      senderId: senderId,
      senderAvatar: senderAvatar,
    );
  }

  /// 解析帖子/方案卡片消息
  MessageBubbleData _buildCardBubble({
    required Map<String, dynamic> map,
    required int msgType,
    required String timeText,
    required bool isMine,
    required String? sectionLabel,
    required String senderAvatar,
    required int? senderId,
  }) {
    final cardData = _parseCardExt(map);

    final title = _firstNonEmpty([cardData['title'], map['content']]) ?? '';
    final coverUrl = _extractCardImageUrl(
      cardData,
      mediaUrlFallback: _asString(map['mediaUrl']),
    );
    final description =
        _firstNonEmpty([
          cardData['description'],
          cardData['desc'],
          cardData['summary'],
          cardData['authorName'],
        ]) ??
        '';
    final refId = _asString(map['refId']);
    final refType = _asNullableInt(map['refType']);
    final badgeLabel = (msgType == 5 || refType == 1)
        ? 'Idea'
        : (msgType == 7 ? 'Product' : 'Post');

    if (msgType == 7) {
      final productTitle =
          _firstNonEmpty([
            cardData['title'],
            cardData['enRemark'],
            cardData['skuName'],
            cardData['name'],
            map['content'],
          ]) ??
          '';
      final productSubtitle =
          _firstNonEmpty([
            cardData['subtitle'],
            cardData['size'],
            cardData['spec'],
            cardData['colorName'],
            cardData['secondCategoryName'],
            cardData['firstCategoryName'],
          ]) ??
          '';
      final productImage = _extractCardImageUrl(
        cardData,
        mediaUrlFallback: _asString(map['mediaUrl']),
      );
      final skuCode =
          _firstNonEmpty([
            cardData['sku'],
            cardData['skuCode'],
            cardData['productSku'],
            cardData['code'],
            refId,
          ]) ??
          '';
      final priceLabel = _formatPriceLabel(
        cardData['price'] ??
            cardData['salePrice'] ??
            cardData['currentPrice'] ??
            cardData['finalPrice'],
      );
      final strikethroughPriceLabel = _formatPriceLabel(
        cardData['listPrice'] ??
            cardData['originalPrice'] ??
            cardData['marketPrice'],
      );
      final actionLabel =
          _firstNonEmpty([
            cardData['actionLabel'],
            cardData['buttonText'],
            cardData['ctaText'],
          ]) ??
          'View';

      return MessageBubbleData.productCard(
        time: timeText,
        isMine: isMine,
        title: productTitle.isNotEmpty ? productTitle : title,
        subtitle: productSubtitle.isNotEmpty ? productSubtitle : description,
        priceLabel: priceLabel.isNotEmpty ? priceLabel : '\$0.00',
        remoteImageUrl: productImage,
        badgeLabel: badgeLabel,
        sectionLabel: sectionLabel,
        senderAvatar: senderAvatar,
        messageId: _asNullableInt(map['messageId']),
        conversationId: _asNullableInt(map['conversationId']),
        senderId: senderId,
        refId: skuCode,
        refType: refType,
        strikethroughPriceLabel: strikethroughPriceLabel,
        actionLabel: actionLabel,
      );
    }

    // 方案卡片用 articleCard 样式，帖子卡片用 postCard 样式
    // 优先用 refType 判断（1=方案，2=帖子），其次用 msgType（5=方案，6=帖子）
    final bool isIdea = refType == 1 || msgType == 5;
    if (isIdea) {
      return MessageBubbleData.articleCard(
        time: timeText,
        isMine: isMine,
        title: title,
        description: description,
        remoteImageUrl: coverUrl,
        badgeLabel: badgeLabel,
        sectionLabel: sectionLabel,
        senderAvatar: senderAvatar,
        messageId: _asNullableInt(map['messageId']),
        conversationId: _asNullableInt(map['conversationId']),
        senderId: senderId,
        refId: refId,
        refType: refType,
      );
    }

    return MessageBubbleData.postCard(
      time: timeText,
      isMine: isMine,
      title: title,
      description: description,
      remoteImageUrl: coverUrl,
      badgeLabel: badgeLabel,
      sectionLabel: sectionLabel,
      senderAvatar: senderAvatar,
      messageId: _asNullableInt(map['messageId']),
      conversationId: _asNullableInt(map['conversationId']),
      senderId: senderId,
      refId: refId,
      refType: refType,
    );
  }

  MessageNotificationData mapNotifyBoxMessage(Map<String, dynamic> map) {
    final title =
        _firstNonEmpty([map['title'], map['senderName'], map['source']]) ?? '';
    final body = _firstNonEmpty([map['subContent'], map['content']]) ?? '';
    final payloadRaw = _asString(map['payload']);
    final targetThumbUrl = _asString(map['targetThumbUrl']);
    final payloadMap = _decodeNotifyPayload(payloadRaw);
    final orderCard = _parseOrderNotifyCard(payloadMap);
    final fallbackImages = _extractNotifyOrderImageUrls(
      map,
      payload: payloadMap,
      targetThumbUrl: targetThumbUrl,
      extraSources: [
        payloadMap,
        _decodeNotifyPayload(_asString(map['subContent'])),
        _decodeNotifyPayload(_asString(map['content'])),
        _parseCardExt(map),
      ],
    );
    final productImageUrls = (orderCard?.itemImgs.isNotEmpty == true
            ? orderCard!.itemImgs
            : AppImageUrl.resolveOrderProductPreviewUrls(fallbackImages))
        .take(2)
        .toList(growable: false);
    // 优先使用后端返回的格式化日期字段 createTimeFormatted
    final timeLabel =
        _firstNonEmpty([
          map['createTimeFormatted'],
          orderCard?.orderDate,
          _formatTimeLabel(_asString(map['createTime'])),
        ]) ??
        '';
    return MessageNotificationData(
      id: _asString(map['id']),
      title: title,
      body: body,
      timeLabel: timeLabel,
      unread: !_asBool(map['isRead']),
      rawTimeValue: _asString(map['createTime']),
      avatarLabel: _buildAvatarLabel(_asString(map['senderName'])),
      avatarColors: _buildAvatarColors(_asString(map['senderName'])),
      source: _asString(map['source']),
      senderId: _asString(map['senderId']),
      targetId: _asString(map['businessId']),
      targetType: _asString(map['businessTable']),
      orderNumber: _firstNonEmpty([
        orderCard?.orderNo,
        resolveOrderNumberForDetail(
          orderNumber: _asString(map['orderNumber']),
          orderNo: _asString(map['orderNo']),
          businessId: _asString(map['businessId']),
          title: _asString(map['title']),
          content: _asString(map['content']),
          payload: payloadRaw,
        ),
      ]),
      targetThumbUrl: targetThumbUrl,
      productImageUrls: productImageUrls,
      orderTotalLabel:
          orderCard?.totalLabel ??
          _extractNotifyOrderTotalLabel(map, payload: payloadMap),
      payload: payloadRaw,
      followedByMe: _asBool(map['followedByMe']),
      isRead: _asBool(map['isRead']),
      categoryCode: _asInt(map['category']),
      typeCode: _asInt(map['type']),
    );
  }

  MessageNotificationData mapConsumerNotifyItem(Map<String, dynamic> map) {
    final senderName = _asString(map['senderName']);
    final title = senderName.isEmpty
        ? _asString(map['actionText'])
        : '$senderName ${_asString(map['actionText'])}'.trim();
    return MessageNotificationData(
      id: _asString(map['id']),
      title: title.isEmpty ? _asString(map['previewText']) : title,
      body: _asString(map['previewText']),
      timeLabel:
          _firstNonEmpty([
            map['formattedTime'],
            _formatTimeLabel(_asString(map['createTime'])),
          ]) ??
          '',
      unread: !_asBool(map['isRead']),
      rawTimeValue: _asString(map['createTime']),
      avatarLabel: _buildAvatarLabel(senderName),
      avatarColors: _buildAvatarColors(senderName),
      avatarUrl: _asString(map['senderAvatar']),
      showFollowButton: _asString(map['dimension']) == 'follow',
      isFollowing: _asBool(map['followedByMe']),
      source: _asString(map['source']),
      senderId: _asString(map['senderId']),
      targetId: _asString(map['targetId']),
      targetType: _asString(map['targetType']),
      targetThumbUrl: _asString(map['targetThumbUrl']),
      followedByMe: _asBool(map['followedByMe']),
      isRead: _asBool(map['isRead']),
      dimension: _asString(map['dimension']),
      actionText: _asString(map['actionText']),
    );
  }
}

String _currentUserId() {
  try {
    final token = SpUtil.getString(Constant.KEY_TOKEN);
    final parts = token.split('.');
    if (parts.length < 2) return '';
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final data = jsonDecode(payload);
    if (data is Map && data['userId'] != null) {
      return data['userId'].toString();
    }
  } catch (_) {
    return '';
  }
  return '';
}

DateTime? parseMessageTimestamp(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  final direct = DateTime.tryParse(trimmed);
  if (direct != null) {
    return direct.toLocal();
  }
  if (RegExp(r'^\d+$').hasMatch(trimmed)) {
    final value = int.tryParse(trimmed);
    if (value == null) {
      return null;
    }
    if (trimmed.length >= 13) {
      return DateTime.fromMillisecondsSinceEpoch(value).toLocal();
    }
    if (trimmed.length >= 10) {
      return DateTime.fromMillisecondsSinceEpoch(value * 1000).toLocal();
    }
  }
  return null;
}

String formatDateTimeLabel(DateTime dateTime) {
  final local = dateTime.toLocal();
  final now = DateTime.now();
  if (now.year == local.year &&
      now.month == local.month &&
      now.day == local.day) {
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
  final yesterday = now.subtract(const Duration(days: 1));
  if (yesterday.year == local.year &&
      yesterday.month == local.month &&
      yesterday.day == local.day) {
    return 'Yesterday';
  }
  return '${local.month}/${local.day}';
}

MessageCategoryData _mergeCategoryFromNotifyBox(
  MessageCategoryData category,
  MessageConversationData? conversation,
) {
  if (conversation == null) {
    return category.copyWith(unreadCount: 0);
  }
  return category.copyWith(
    unreadCount: conversation.unreadCount,
    isPinned: conversation.isPinned,
    isMuted: conversation.isMuted,
    previewTitle: conversation.name,
    previewDescription: conversation.preview,
    previewTimeLabel: conversation.timeLabel,
  );
}

int _asInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is bool) return value ? 1 : 0;
  if (value == null) return fallback;
  return int.tryParse(value.toString()) ?? fallback;
}

int? _asNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is String && value.trim().isEmpty) return null;
  return _asInt(value);
}

double _asDouble(dynamic value, {double fallback = 1}) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value == null) return fallback;
  return double.tryParse(value.toString()) ?? fallback;
}

bool _asBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  final normalized = value?.toString().trim().toLowerCase() ?? '';
  return normalized == 'true' || normalized == '1';
}

String _asString(dynamic value) => value?.toString() ?? '';

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, val) => MapEntry(key.toString(), val));
  }
  return <String, dynamic>{};
}

List<dynamic> _asList(dynamic value) {
  if (value is List) return value;
  return const [];
}

String? _firstNonEmpty(List<dynamic> values) {
  for (final value in values) {
    final text = _asString(value).trim();
    if (text.isNotEmpty) {
      return text;
    }
  }
  return null;
}

class _OrderNotifyCardPayload {
  const _OrderNotifyCardPayload({
    required this.orderNo,
    required this.itemImgs,
    this.totalLabel,
    this.statusBadge,
    this.orderDate,
  });

  final String orderNo;
  final List<String> itemImgs;
  final String? totalLabel;
  final String? statusBadge;
  final String? orderDate;
}

_OrderNotifyCardPayload? _parseOrderNotifyCard(Map<String, dynamic>? payload) {
  if (payload == null) {
    return null;
  }
  final cardRaw = payload['card'];
  if (cardRaw is! Map) {
    return null;
  }
  final card = cardRaw is Map<String, dynamic>
      ? cardRaw
      : cardRaw.map((key, value) => MapEntry(key.toString(), value));

  final metaRaw = card['meta'];
  final meta = metaRaw is Map<String, dynamic>
      ? metaRaw
      : metaRaw is Map
      ? metaRaw.map((key, value) => MapEntry(key.toString(), value))
      : <String, dynamic>{};

  final itemImgs = AppImageUrl.resolveOrderProductPreviewUrls(
    _asList(meta['itemImgs']).map((item) => _asString(item)),
  );

  final orderNo = _asString(meta['orderNo']);
  final amountText = _asString(meta['amount']);
  String? totalLabel;
  if (amountText.isNotEmpty) {
    final amount = _tryParseNotifyAmount(amountText);
    if (amount != null && amount >= 0) {
      totalLabel = 'Total: \$${amount.toStringAsFixed(2)}';
    }
  }

  return _OrderNotifyCardPayload(
    orderNo: orderNo,
    itemImgs: itemImgs,
    totalLabel: totalLabel,
    statusBadge: _firstNonEmpty([card['badge'], meta['statusName']]),
    orderDate: _asString(meta['orderDate']),
  );
}

Map<String, dynamic>? _decodeNotifyPayload(String? payloadRaw) {
  final raw = payloadRaw?.trim() ?? '';
  if (raw.isEmpty) {
    return null;
  }
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return decoded.map((key, value) => MapEntry(key.toString(), value));
    }
  } catch (_) {}
  return null;
}

List<String> _extractNotifyOrderImageUrls(
  Map<String, dynamic> map, {
  Map<String, dynamic>? payload,
  String? targetThumbUrl,
  List<Map<String, dynamic>?> extraSources = const [],
}) {
  final urls = <String>[];

  void addUrl(dynamic candidate) {
    final normalized = _normalizeCardImageUrl(candidate);
    if (!AppImageUrl.isOrderProductPreviewUrl(normalized)) {
      return;
    }
    final url = AppImageUrl.resolve(normalized);
    if (url.isNotEmpty && !urls.contains(url)) {
      urls.add(url);
    }
  }

  void collect(dynamic value) {
    if (value == null) {
      return;
    }
    if (value is List) {
      for (final item in value) {
        if (item is Map) {
          final card = item is Map<String, dynamic>
              ? item
              : item.map((key, entry) => MapEntry(key.toString(), entry));
          addUrl(_extractCardImageUrl(card));
          for (final key in const [
            'skuImg',
            'productColorImg',
            'colorImageUrl',
            'renderingImage',
            'imageUrl',
            'mainImage',
            'coverImage',
            'imgUrl',
            'thumbUrl',
            'skuImages',
          ]) {
            addUrl(card[key]);
          }
        } else {
          addUrl(item);
        }
      }
      return;
    }
    if (value is Map) {
      final card = value is Map<String, dynamic>
          ? value
          : value.map((key, entry) => MapEntry(key.toString(), entry));
      addUrl(_extractCardImageUrl(card));
      for (final key in const [
        'items',
        'products',
        'orderItems',
        'skuList',
        'lines',
      ]) {
        collect(card[key]);
      }
      return;
    }
    addUrl(value);
  }

  void addMaybeMultipleUrls(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) {
      return;
    }
    if (text.startsWith('[') || text.startsWith('{')) {
      try {
        collect(jsonDecode(text));
        return;
      } catch (_) {}
    }
    final parts = text.split(RegExp(r'[,|;]'));
    if (parts.length > 1) {
      for (final part in parts) {
        addUrl(part.trim());
      }
      return;
    }
    addUrl(text);
  }

  void collectPayloadMap(Map<String, dynamic> source) {
    for (final key in const [
      'skuImages',
      'itemImgs',
      'images',
      'productImages',
      'thumbUrls',
      'targetThumbUrl',
      'targetThumbUrls',
      'items',
      'products',
      'orderItems',
      'skuList',
    ]) {
      collect(source[key]);
    }
    addUrl(_extractCardImageUrl(source));
    final cardRaw = source['card'];
    if (cardRaw is Map) {
      final card = cardRaw is Map<String, dynamic>
          ? cardRaw
          : cardRaw.map((key, value) => MapEntry(key.toString(), value));
      collect(card['itemImgs']);
      final metaRaw = card['meta'];
      if (metaRaw is Map) {
        final meta = metaRaw is Map<String, dynamic>
            ? metaRaw
            : metaRaw.map((key, value) => MapEntry(key.toString(), value));
        collect(meta['itemImgs']);
      }
    }
    for (final key in const ['order', 'data', 'bizData', 'ext', 'cardData', 'orderInfo']) {
      final nested = source[key];
      if (nested is Map) {
        final card = nested is Map<String, dynamic>
            ? nested
            : nested.map((k, v) => MapEntry(k.toString(), v));
        collectPayloadMap(card);
      }
    }
  }

  if (payload != null) {
    collectPayloadMap(payload);
  }
  for (final extra in extraSources) {
    if (extra != null) {
      collectPayloadMap(extra);
    }
  }

  for (final key in const [
    'skuImages',
    'targetThumbUrls',
    'productImages',
    'images',
    'thumbUrls',
  ]) {
    collect(map[key]);
  }
  addMaybeMultipleUrls(targetThumbUrl);
  return urls;
}

String? _extractNotifyOrderTotalLabel(
  Map<String, dynamic> map, {
  Map<String, dynamic>? payload,
}) {
  final amountKeys = const [
    'realisticAmount',
    'payAmount',
    'orderAmount',
    'totalPrice',
    'amount',
    'paidAmount',
  ];
  double? amount;
  for (final key in amountKeys) {
    amount = _tryParseNotifyAmount(map[key]);
    if (amount != null && amount >= 0) {
      break;
    }
  }
  if ((amount == null || amount < 0) && payload != null) {
    final orderCard = _parseOrderNotifyCard(payload);
    if (orderCard?.totalLabel?.isNotEmpty == true) {
      return orderCard!.totalLabel;
    }
    final cardRaw = payload['card'];
    if (cardRaw is Map) {
      final card = cardRaw is Map<String, dynamic>
          ? cardRaw
          : cardRaw.map((key, value) => MapEntry(key.toString(), value));
      final metaRaw = card['meta'];
      if (metaRaw is Map) {
        amount = _tryParseNotifyAmount(
          metaRaw is Map<String, dynamic>
              ? metaRaw['amount']
              : metaRaw['amount'],
        );
      }
    }
    if (amount == null || amount < 0) {
      for (final key in amountKeys) {
        amount = _tryParseNotifyAmount(payload[key]);
        if (amount != null && amount >= 0) {
          break;
        }
      }
    }
  }
  if (amount == null || amount < 0) {
    return null;
  }

  final currency =
      _firstNonEmpty([
        map['currencyCode'],
        payload?['currencyCode'],
        map['currency'],
        payload?['currency'],
      ]) ??
      'USD';
  final symbol = currency.toUpperCase() == 'USD' ? r'$' : currency;
  return 'Total: $symbol${amount.toStringAsFixed(2)}';
}

double? _tryParseNotifyAmount(dynamic value) {
  if (value == null) {
    return null;
  }
  if (value is num) {
    return value.toDouble();
  }
  final text = value.toString().trim();
  if (text.isEmpty) {
    return null;
  }
  final normalized = text.replaceAll(RegExp(r'[^0-9.-]'), '');
  if (normalized.isEmpty) {
    return null;
  }
  return double.tryParse(normalized);
}

Map<String, dynamic> _parseCardExt(Map<String, dynamic> map) {
  final cardExtRaw = map['cardExt'];
  if (cardExtRaw is Map<String, dynamic>) {
    return cardExtRaw;
  }
  if (cardExtRaw is Map) {
    return cardExtRaw.map((key, value) => MapEntry(key.toString(), value));
  }

  final cardExtStr = _asString(cardExtRaw);
  if (cardExtStr.isEmpty) {
    return {};
  }
  try {
    final decoded = jsonDecode(cardExtStr);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return decoded.map((key, value) => MapEntry(key.toString(), value));
    }
  } catch (_) {}
  return {};
}

String _extractCardImageUrl(
  Map<String, dynamic> cardData, {
  String? mediaUrlFallback,
}) {
  final candidates = <dynamic>[
    cardData['mainImage'],
    cardData['coverUrl'],
    cardData['cover'],
    cardData['imageUrl'],
    cardData['thumbUrl'],
    cardData['images'],
    cardData['skuImg'],
    cardData['imgUrl'],
    cardData['coverImage'],
    cardData['image'],
    cardData['skuImage'],
    cardData['skuImages'],
    cardData['renderingImage'],
    cardData['colorImageUrl'],
  ];
  for (final candidate in candidates) {
    final url = _normalizeCardImageUrl(candidate);
    if (url.isNotEmpty) {
      return url;
    }
  }
  return _normalizeCardImageUrl(mediaUrlFallback);
}

String _normalizeCardImageUrl(dynamic value) {
  if (value == null) return '';
  if (value is List) {
    for (final item in value) {
      final url = _normalizeCardImageUrl(item);
      if (url.isNotEmpty) {
        return url;
      }
    }
    return '';
  }
  if (value is Map) {
    return _normalizeCardImageUrl(
      value['url'] ??
          value['imgUrl'] ??
          value['imageUrl'] ??
          value['coverImage'] ??
          value['skuImg'] ??
          value['thumbUrl'] ??
          value['renderingImage'],
    );
  }

  final raw = value.toString().trim();
  if (raw.isEmpty || raw.startsWith('[') || raw.startsWith('{')) {
    return '';
  }
  if (raw.startsWith('http://') ||
      raw.startsWith('https://') ||
      raw.startsWith('file://')) {
    return AppImageUrl.resolve(raw);
  }
  if (raw.startsWith('//')) {
    return AppImageUrl.resolve('https:$raw');
  }

  String baseUrl = '';
  try {
    baseUrl = NetworkManager().dio.options.baseUrl.trim();
  } catch (_) {
    baseUrl = '';
  }
  final baseUri = Uri.tryParse(baseUrl);
  if (baseUri == null || baseUri.scheme.isEmpty || baseUri.host.isEmpty) {
    return raw;
  }

  final origin =
      '${baseUri.scheme}://${baseUri.host}${baseUri.hasPort ? ':${baseUri.port}' : ''}';
  if (raw.startsWith('/')) {
    return '$origin$raw';
  }
  return '$origin/$raw';
}

String _slugify(String value) {
  final normalized = value.trim().toLowerCase();
  if (normalized.isEmpty) return 'conversation';
  return normalized
      .replaceAll(RegExp(r'[^a-z0-9]+'), '.')
      .replaceAll(RegExp(r'^\.+|\.+$'), '');
}

String _buildAvatarLabel(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return 'EC';
  final parts = trimmed.split(RegExp(r'\s+')).where((item) => item.isNotEmpty);
  if (parts.length >= 2) {
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
  return trimmed.substring(0, min(2, trimmed.length)).toUpperCase();
}

List<Color> _buildAvatarColors(String seed) {
  final palettes = <List<Color>>[
    [const Color(0xFFE7C2A6), const Color(0xFFCF8F72)],
    [const Color(0xFFADC9C0), const Color(0xFF608F83)],
    [const Color(0xFFDACDBE), const Color(0xFFAF8D6E)],
    [const Color(0xFFC6D2E8), const Color(0xFF7D93BB)],
    [const Color(0xFFF3C7C9), const Color(0xFFD98790)],
    [const Color(0xFFB9D7F6), const Color(0xFF5D8CC8)],
  ];
  final index = seed.isEmpty
      ? 0
      : seed.codeUnits.fold<int>(0, (a, b) => a + b) % palettes.length;
  return palettes[index];
}

String _formatTimeLabel(String raw) {
  if (raw.trim().isEmpty) return '';
  final parsed = parseMessageTimestamp(raw);
  if (parsed != null) {
    return formatDateTimeLabel(parsed);
  }
  return raw.trim();
}

String? _formatSectionLabel(String raw) {
  if (raw.trim().isEmpty) return null;
  final dateTime = DateTime.tryParse(raw);
  if (dateTime == null) return null;
  final local = dateTime.toLocal();
  return '${local.month}/${local.day}  ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
}

String _randomClientMessageId() {
  final rand = Random();
  final buffer = StringBuffer(DateTime.now().millisecondsSinceEpoch);
  for (var i = 0; i < 6; i++) {
    buffer.write(rand.nextInt(10));
  }
  return buffer.toString();
}

String _formatPriceLabel(dynamic value) {
  if (value == null) return '';
  if (value is num) {
    return '\$${value.toDouble().toStringAsFixed(2)}';
  }
  final text = value.toString().trim();
  if (text.isEmpty) return '';
  if (text.startsWith('\$')) return text;
  final numeric = double.tryParse(text);
  if (numeric != null) {
    return '\$${numeric.toStringAsFixed(2)}';
  }
  return text;
}

Future<double> _readAspectRatio(String filePath) async {
  try {
    final file = File(filePath);
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    if (image.height == 0) return 1;
    return image.width / image.height;
  } catch (_) {
    return 1;
  }
}
