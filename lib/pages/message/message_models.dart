import 'package:flutter/material.dart';

enum MessageCategoryType { orders, activity, system, strangers }

class MessageCategoryData {
  const MessageCategoryData({
    required this.type,
    required this.label,
    required this.title,
    required this.description,
    required this.backgroundColor,
    required this.unreadCount,
    this.isPinned = false,
    this.isMuted = false,
    this.previewTitle,
    this.previewDescription,
    this.previewTimeLabel,
  });

  final MessageCategoryType type;
  final String label;
  final String title;
  final String description;
  final Color backgroundColor;
  final int unreadCount;
  final bool isPinned;
  final bool isMuted;
  final String? previewTitle;
  final String? previewDescription;
  final String? previewTimeLabel;

  MessageCategoryData copyWith({
    String? label,
    String? title,
    String? description,
    Color? backgroundColor,
    int? unreadCount,
    bool? isPinned,
    bool? isMuted,
    String? previewTitle,
    String? previewDescription,
    String? previewTimeLabel,
  }) {
    return MessageCategoryData(
      type: type,
      label: label ?? this.label,
      title: title ?? this.title,
      description: description ?? this.description,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      unreadCount: unreadCount ?? this.unreadCount,
      isPinned: isPinned ?? this.isPinned,
      isMuted: isMuted ?? this.isMuted,
      previewTitle: previewTitle ?? this.previewTitle,
      previewDescription: previewDescription ?? this.previewDescription,
      previewTimeLabel: previewTimeLabel ?? this.previewTimeLabel,
    );
  }
}

class MessageBubbleData {
  const MessageBubbleData._({
    required this.type,
    required this.time,
    required this.isMine,
    this.text,
    this.sectionLabel,
    this.title,
    this.subtitle,
    this.description,
    this.imageAsset,
    this.imageFilePath,
    this.remoteImageUrl,
    this.badgeLabel,
    this.priceLabel,
    this.messageId,
    this.conversationId,
    this.senderId,
    this.senderAvatar,
    this.aspectRatio,
    this.refId,
    this.refType,
    this.strikethroughPriceLabel,
    this.actionLabel,
  });

  const MessageBubbleData.text({
    required String text,
    required String time,
    required bool isMine,
    String? sectionLabel,
    int? messageId,
    int? conversationId,
    int? senderId,
    String? senderAvatar,
  }) : this._(
         type: MessageBubbleType.text,
         text: text,
         time: time,
         isMine: isMine,
         sectionLabel: sectionLabel,
         messageId: messageId,
         conversationId: conversationId,
         senderId: senderId,
         senderAvatar: senderAvatar,
       );

  const MessageBubbleData.articleCard({
    required String time,
    required bool isMine,
    required String title,
    required String description,
    String? imageAsset,
    String? remoteImageUrl,
    String? badgeLabel,
    String? sectionLabel,
    String? senderAvatar,
    int? messageId,
    int? conversationId,
    int? senderId,
    String? refId,
    int? refType,
  }) : this._(
         type: MessageBubbleType.articleCard,
         time: time,
         isMine: isMine,
         title: title,
         description: description,
         imageAsset: imageAsset,
         remoteImageUrl: remoteImageUrl,
         badgeLabel: badgeLabel,
         sectionLabel: sectionLabel,
         senderAvatar: senderAvatar,
         messageId: messageId,
         conversationId: conversationId,
         senderId: senderId,
         refId: refId,
         refType: refType,
       );

  const MessageBubbleData.productCard({
    required String time,
    required bool isMine,
    required String title,
    String? subtitle,
    required String priceLabel,
    String? imageAsset,
    String? remoteImageUrl,
    String? badgeLabel,
    String? senderAvatar,
    int? messageId,
    int? conversationId,
    int? senderId,
    String? refId,
    int? refType,
    String? strikethroughPriceLabel,
    String? actionLabel,
    String? sectionLabel,
  }) : this._(
         type: MessageBubbleType.productCard,
         time: time,
         isMine: isMine,
         title: title,
         subtitle: subtitle,
         priceLabel: priceLabel,
         imageAsset: imageAsset,
         remoteImageUrl: remoteImageUrl,
         badgeLabel: badgeLabel,
         senderAvatar: senderAvatar,
         messageId: messageId,
         conversationId: conversationId,
         senderId: senderId,
         refId: refId,
         refType: refType,
         strikethroughPriceLabel: strikethroughPriceLabel,
         actionLabel: actionLabel,
         sectionLabel: sectionLabel,
       );

  const MessageBubbleData.postCard({
    required String time,
    required bool isMine,
    String? description,
    String? imageAsset,
    String? remoteImageUrl,
    String? badgeLabel,
    String? title,
    String? sectionLabel,
    String? senderAvatar,
    int? messageId,
    int? conversationId,
    int? senderId,
    String? refId,
    int? refType,
  }) : this._(
         type: MessageBubbleType.postCard,
         time: time,
         isMine: isMine,
         title: title,
         description: description,
         imageAsset: imageAsset,
         remoteImageUrl: remoteImageUrl,
         badgeLabel: badgeLabel,
         sectionLabel: sectionLabel,
         senderAvatar: senderAvatar,
         messageId: messageId,
         conversationId: conversationId,
         senderId: senderId,
         refId: refId,
         refType: refType,
       );

  const MessageBubbleData.imageCard({
    required String time,
    required bool isMine,
    required String imageFilePath,
    String? sectionLabel,
    String? remoteImageUrl,
    int? messageId,
    int? conversationId,
    int? senderId,
    String? senderAvatar,
    double? aspectRatio,
  }) : this._(
         type: MessageBubbleType.imageCard,
         time: time,
         isMine: isMine,
         imageFilePath: imageFilePath,
         remoteImageUrl: remoteImageUrl,
         sectionLabel: sectionLabel,
         messageId: messageId,
         conversationId: conversationId,
         senderId: senderId,
         senderAvatar: senderAvatar,
         aspectRatio: aspectRatio,
       );

  final MessageBubbleType type;
  final String time;
  final bool isMine;
  final String? text;
  final String? sectionLabel;
  final String? title;
  final String? subtitle;
  final String? description;
  final String? imageAsset;
  final String? imageFilePath;
  final String? remoteImageUrl;
  final String? badgeLabel;
  final String? priceLabel;
  final int? messageId;
  final int? conversationId;
  final int? senderId;
  final String? senderAvatar;
  final double? aspectRatio;
  final String? refId;
  final int? refType;
  final String? strikethroughPriceLabel;
  final String? actionLabel;
}

enum MessageBubbleType { text, articleCard, productCard, postCard, imageCard }

class MessageConversationData {
  const MessageConversationData({
    required this.name,
    required this.handle,
    required this.preview,
    required this.timeLabel,
    required this.avatarLabel,
    required this.avatarColors,
    required this.unreadCount,
    required this.isMuted,
    required this.messages,
    this.isPinned = false,
    this.conversationId,
    this.peerConsumerId,
    this.peerAvatar,
    this.itemType,
    this.notifyType,
    this.notifyBox,
    this.inboxCategory,
    this.hasUnread,
    this.lastMessageAt,
  });

  final String name;
  final String handle;
  final String preview;
  final String timeLabel;
  final String avatarLabel;
  final List<Color> avatarColors;
  final int unreadCount;
  final bool isMuted;
  final List<MessageBubbleData> messages;
  final bool isPinned;
  final int? conversationId;
  final int? peerConsumerId;
  final String? peerAvatar;
  final String? itemType;
  final int? notifyType;
  final String? notifyBox;
  final String? inboxCategory;
  final bool? hasUnread;
  final DateTime? lastMessageAt;

  MessageConversationData copyWith({
    String? name,
    String? handle,
    String? preview,
    String? timeLabel,
    String? avatarLabel,
    List<Color>? avatarColors,
    int? unreadCount,
    bool? isMuted,
    List<MessageBubbleData>? messages,
    bool? isPinned,
    int? conversationId,
    int? peerConsumerId,
    String? peerAvatar,
    String? itemType,
    int? notifyType,
    String? notifyBox,
    String? inboxCategory,
    bool? hasUnread,
    DateTime? lastMessageAt,
  }) {
    return MessageConversationData(
      name: name ?? this.name,
      handle: handle ?? this.handle,
      preview: preview ?? this.preview,
      timeLabel: timeLabel ?? this.timeLabel,
      avatarLabel: avatarLabel ?? this.avatarLabel,
      avatarColors: avatarColors ?? this.avatarColors,
      unreadCount: unreadCount ?? this.unreadCount,
      isMuted: isMuted ?? this.isMuted,
      messages: messages ?? this.messages,
      isPinned: isPinned ?? this.isPinned,
      conversationId: conversationId ?? this.conversationId,
      peerConsumerId: peerConsumerId ?? this.peerConsumerId,
      peerAvatar: peerAvatar ?? this.peerAvatar,
      itemType: itemType ?? this.itemType,
      notifyType: notifyType ?? this.notifyType,
      notifyBox: notifyBox ?? this.notifyBox,
      inboxCategory: inboxCategory ?? this.inboxCategory,
      hasUnread: hasUnread ?? this.hasUnread,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    );
  }
}

class MessageNotificationData {
  const MessageNotificationData({
    this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.unread,
    this.rawTimeValue,
    this.avatarLabel,
    this.avatarColors,
    this.avatarUrl,
    this.categoryIconType,
    this.showFollowButton = false,
    this.isFollowing = false,
    this.previewColor,
    this.linkedConversation,
    this.source,
    this.senderId,
    this.targetType,
    this.targetId,
    this.orderNumber,
    this.targetThumbUrl,
    this.productImageUrls = const [],
    this.orderTotalLabel,
    this.payload,
    this.followedByMe,
    this.isRead,
    this.categoryCode,
    this.typeCode,
    this.dimension,
    this.actionText,
  });

  final String? id;
  final String title;
  final String body;
  final String timeLabel;
  final bool unread;
  final String? rawTimeValue;
  final String? avatarLabel;
  final List<Color>? avatarColors;
  final String? avatarUrl;
  final MessageCategoryType? categoryIconType;
  final bool showFollowButton;
  final bool isFollowing;
  final Color? previewColor;
  final MessageConversationData? linkedConversation;
  final String? source;
  final String? senderId;
  final String? targetType;
  final String? targetId;
  /// API order number for order-detail navigation (not [targetId]/businessId).
  final String? orderNumber;
  final String? targetThumbUrl;
  final List<String> productImageUrls;
  final String? orderTotalLabel;
  final String? payload;
  final bool? followedByMe;
  final bool? isRead;
  final int? categoryCode;
  final int? typeCode;
  final String? dimension;
  final String? actionText;

  MessageNotificationData copyWith({
    String? id,
    String? title,
    String? body,
    String? timeLabel,
    bool? unread,
    String? rawTimeValue,
    String? avatarLabel,
    List<Color>? avatarColors,
    String? avatarUrl,
    MessageCategoryType? categoryIconType,
    bool? showFollowButton,
    bool? isFollowing,
    Color? previewColor,
    MessageConversationData? linkedConversation,
    String? source,
    String? senderId,
    String? targetType,
    String? targetId,
    String? orderNumber,
    String? targetThumbUrl,
    List<String>? productImageUrls,
    String? orderTotalLabel,
    String? payload,
    bool? followedByMe,
    bool? isRead,
    int? categoryCode,
    int? typeCode,
    String? dimension,
    String? actionText,
  }) {
    return MessageNotificationData(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      timeLabel: timeLabel ?? this.timeLabel,
      unread: unread ?? this.unread,
      rawTimeValue: rawTimeValue ?? this.rawTimeValue,
      avatarLabel: avatarLabel ?? this.avatarLabel,
      avatarColors: avatarColors ?? this.avatarColors,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      categoryIconType: categoryIconType ?? this.categoryIconType,
      showFollowButton: showFollowButton ?? this.showFollowButton,
      isFollowing: isFollowing ?? this.isFollowing,
      previewColor: previewColor ?? this.previewColor,
      linkedConversation: linkedConversation ?? this.linkedConversation,
      source: source ?? this.source,
      senderId: senderId ?? this.senderId,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      orderNumber: orderNumber ?? this.orderNumber,
      targetThumbUrl: targetThumbUrl ?? this.targetThumbUrl,
      productImageUrls: productImageUrls ?? this.productImageUrls,
      orderTotalLabel: orderTotalLabel ?? this.orderTotalLabel,
      payload: payload ?? this.payload,
      followedByMe: followedByMe ?? this.followedByMe,
      isRead: isRead ?? this.isRead,
      categoryCode: categoryCode ?? this.categoryCode,
      typeCode: typeCode ?? this.typeCode,
      dimension: dimension ?? this.dimension,
      actionText: actionText ?? this.actionText,
    );
  }
}

List<MessageCategoryData> buildMessageCategories() {
  return const [
    MessageCategoryData(
      type: MessageCategoryType.orders,
      label: 'Orders',
      title: 'Order Status',
      description: 'Shipping updates, returns, and payment reminders.',
      backgroundColor: Color(0xFF56C2FF),
      unreadCount: 0,
    ),
    MessageCategoryData(
      type: MessageCategoryType.activity,
      label: 'Activity',
      title: 'Event Notification',
      description: 'Likes, comments, follows, and saves from other users.',
      backgroundColor: Color(0xFFF6B14B),
      unreadCount: 0,
    ),
    MessageCategoryData(
      type: MessageCategoryType.system,
      label: 'System',
      title: 'System Notification',
      description: 'Security alerts, feature updates, and product notices.',
      backgroundColor: Color(0xFF5B8CFF),
      unreadCount: 0,
    ),
    MessageCategoryData(
      type: MessageCategoryType.strangers,
      label: 'Strangers',
      title: 'Stranger Messages',
      description: 'New chats from people you do not follow yet.',
      backgroundColor: Color(0xFFF06B8E),
      unreadCount: 0,
    ),
  ];
}

List<MessageConversationData> buildMessageConversations() {
  return const [];
}

List<MessageNotificationData> buildMessageNotifications(
  MessageCategoryType type,
  List<MessageConversationData> conversations,
) {
  return const [];
}
