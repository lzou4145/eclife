import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:eclife/common/App.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/utils/bottom_sheet_util.dart';
import 'package:eclife/pages/forum/forum_models.dart';
import 'package:eclife/pages/forum/forum_page.dart';
import 'package:eclife/pages/main/main_page.dart';
import 'package:eclife/pages/message/message_api_service.dart';
import 'package:eclife/pages/message/message_models.dart';
import 'package:eclife/pages/message/message_page_styles.dart';
import 'package:eclife/pages/message/message_realtime_service.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/product/product_detail_page.dart';
import 'package:eclife/pages/solution/solution_detail_page.dart';
import 'package:eclife/widget/app_network_image.dart';
import 'package:eclife/widget/app_back_icon.dart';

class MessageChatPage extends StatefulWidget {
  const MessageChatPage({super.key, required this.conversation});

  final MessageConversationData conversation;

  @override
  State<MessageChatPage> createState() => _MessageChatPageState();
}

class _MessageChatPageState extends State<MessageChatPage>
    with WidgetsBindingObserver {
  static Color get _pageBackgroundColor => AppColor.surface;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _primaryTextColor => AppColor.color111827;
  static Color get _secondaryTextColor => AppColor.textMuted;
  static Color get _incomingBubbleColor => AppColor.surfaceMuted;
  static Color get _cardShadowColor => AppColor.shadow;
  static const List<String> _emojiOptions = [
    '😀',
    '😍',
    '🥹',
    '🔥',
    '👏',
    '🎉',
    '✨',
    '👍',
    '💡',
    '🛋️',
    '☕',
    '🌿',
  ];

  final TextEditingController _controller = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  late List<MessageBubbleData> _messages;
  bool _isLoading = false;
  StreamSubscription<MessageRealtimeEvent>? _realtimeSubscription;
  String? _myAvatarUrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _messages = List<MessageBubbleData>.from(widget.conversation.messages);
    _controller.addListener(_handleInputChanged);
    if (App.isLogin()) {
      _loadMyAvatar();
    }
    if (widget.conversation.conversationId != null && App.isLogin()) {
      _loadMessages();
      _markReadIfNeeded();
      MessageRealtimeService.instance.ensureConnected();
      _realtimeSubscription = MessageRealtimeService.instance.events.listen((
        event,
      ) {
        if (!mounted) return;
        final currentConversationId = widget.conversation.conversationId;
        final payloadConversationId = int.tryParse(
          event.payload['conversationId']?.toString() ?? '',
        );
        if (currentConversationId != null &&
            payloadConversationId == currentConversationId) {
          _loadMessages(silent: true);
        }
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      if (widget.conversation.conversationId != null) {
        _loadMessages(silent: true);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.removeListener(_handleInputChanged);
    _controller.dispose();
    _realtimeSubscription?.cancel();
    super.dispose();
  }

  void _showSendError(Object error) {
    final message = error is MessageApiException
        ? error.message
        : 'Failed to send message. Please try again.';
    Get.snackbar('Unable to send', message);
  }

  /// 加载当前用户头像
  Future<void> _loadMyAvatar() async {
    try {
      final summary = await MineApiService.instance.fetchProfileSummary(
        showLoading: false,
      );
      if (mounted && summary.avatar.isNotEmpty) {
        setState(() {
          _myAvatarUrl = summary.avatar;
        });
      }
    } catch (_) {
      // 头像加载失败不影响主流程
    }
  }

  Future<void> _loadMessages({bool silent = false}) async {
    final conversationId = widget.conversation.conversationId;
    if (conversationId == null) return;
    if (!silent && mounted) {
      setState(() {
        _isLoading = true;
      });
    }
    try {
      final items = await MessageApiService.instance.fetchConversationMessages(
        conversationId,
      );
      if (!mounted) return;
      // 从已加载的消息中提取当前用户的头像URL
      if (_myAvatarUrl == null || _myAvatarUrl!.isEmpty) {
        for (final msg in items) {
          if (msg.isMine &&
              msg.senderAvatar != null &&
              msg.senderAvatar!.isNotEmpty) {
            _myAvatarUrl = msg.senderAvatar;
            break;
          }
        }
      }
      setState(() {
        _messages = items;
      });
    } catch (_) {
      // Preserve existing local UI when the interface is unavailable.
    } finally {
      if (!silent && mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _markReadIfNeeded() async {
    final conversationId = widget.conversation.conversationId;
    if (conversationId == null) return;
    try {
      await MessageApiService.instance.markConversationRead(conversationId);
    } catch (_) {
      // 已读标记失败时静默忽略
    }
  }

  void _handleInputChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  /// 跳转到对方个人主页
  Future<void> _goToPeerProfile() async {
    final peerId = widget.conversation.peerConsumerId;
    if (peerId == null) return;
    await Get.to(() => ForumUserProfilePage(userId: peerId.toString()));
  }

  /// 跳转到自己的个人中心（和底部 tab "我的" 一样的页面）
  void _goToMyProfile() {
    Get.to(() => const MainPage(initialIndex: MainPage.mineIndex));
  }

  Future<void> _handleSend() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    _controller.clear();
    if (widget.conversation.conversationId != null ||
        widget.conversation.peerConsumerId != null) {
      try {
        final sent = await MessageApiService.instance.sendTextMessage(
          conversation: widget.conversation,
          content: text,
        );
        if (!mounted) return;
        setState(() {
          _messages = [..._messages, sent];
        });
        return;
      } catch (e) {
        if (mounted) {
          _controller.text = text;
          _showSendError(e);
        }
        return;
      }
    }
    if (!mounted) return;
    setState(() {
      _messages = [
        ..._messages,
        MessageBubbleData.text(text: text, time: 'Now', isMine: true),
      ];
    });
  }

  Future<void> _pickImageAndSend() async {
    final XFile? file = await _imagePicker.pickImage(
      source: ImageSource.gallery,
    );
    if (file == null || !mounted) {
      return;
    }
    if (widget.conversation.conversationId != null ||
        widget.conversation.peerConsumerId != null) {
      setState(() {
        _isLoading = true;
      });
      try {
        final sent = await MessageApiService.instance.sendImageMessage(
          conversation: widget.conversation,
          imageFilePath: file.path,
        );
        if (!mounted) return;
        setState(() {
          _messages = [..._messages, sent];
        });
        return;
      } catch (e) {
        if (mounted) {
          _showSendError(e);
        }
        return;
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
    setState(() {
      _messages = [
        ..._messages,
        MessageBubbleData.imageCard(
          time: 'Now',
          isMine: true,
          imageFilePath: file.path,
        ),
      ];
    });
  }

  Future<void> _openEmojiPicker() async {
    final String? emoji = await AppBottomSheet.show<String>(
      context: context,
      backgroundColor: Colors.transparent,
      padBottomSafeArea: false,
      builder: (context) {
        return AppBottomSheet.floatingCard(
          context: context,
          backgroundColor: AppColor.surface,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Insert Emoji',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _primaryTextColor,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _emojiOptions
                      .map(
                        (emoji) => GestureDetector(
                          onTap: () => Navigator.of(context).pop(emoji),
                          child: Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColor.surfaceMuted,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(emoji, style: TextStyle(fontSize: 24)),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (emoji == null) {
      return;
    }
    final nextText = '${_controller.text}$emoji';
    _controller.value = _controller.value.copyWith(
      text: nextText,
      selection: TextSelection.collapsed(offset: nextText.length),
    );
  }

  void _showMoreSheet() {
    AppBottomSheet.show<void>(
      context: context,
      backgroundColor: Colors.transparent,
      padBottomSafeArea: false,
      builder: (context) {
        return AppBottomSheet.floatingCard(
          context: context,
          backgroundColor: _surfaceColor,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              _SheetAction(label: 'Mute Notifications', onTap: Get.back),
                Divider(height: 1, color: AppColor.divider),
                _SheetAction(label: 'Report Conversation', onTap: Get.back),
                Divider(height: 1, color: AppColor.divider),
                _SheetAction(
                  label: 'Clear Messages',
                  destructive: true,
                  onTap: Get.back,
                ),
              ],
            ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackgroundColor,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            Container(
              height: 92,
              color: _surfaceColor,
              child: Stack(
                children: [
                  Positioned(
                    left: 12,
                    top: 56,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: Get.back,
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: const AppBackIcon(size: 18),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 44,
                    top: 51,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _goToPeerProfile,
                      child:
                          (widget.conversation.peerAvatar != null &&
                              widget.conversation.peerAvatar!.isNotEmpty)
                          ? AppNetworkImage.circle(
                              imageUrl: widget.conversation.peerAvatar,
                              size: 32,
                              errorWidget: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: widget.conversation.avatarColors,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  widget.conversation.avatarLabel,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            )
                          : Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: widget.conversation.avatarColors,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                widget.conversation.avatarLabel,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    top: 59,
                    left: 84,
                    right: 56,
                    child: Text(
                      widget.conversation.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MessagePageStyles.pageTitle,
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 56,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _showMoreSheet,
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/images/message_more.svg',
                            width: 20,
                            height: 4.5,
                            colorFilter: ColorFilter.mode(
                              AppColor.textPrimary,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Divider(height: 1, color: AppColor.divider),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 20),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) => _buildMessageItem(
                      _messages[_messages.length - 1 - index],
                    ),
                  ),
                  if (_isLoading)
                    Positioned(
                      top: 8,
                      right: 16,
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              color: AppColor.surface,
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: SafeArea(
                top: false,
                child: Container(
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColor.surfaceMuted,
                    borderRadius: BorderRadius.circular(27),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          minLines: 1,
                          maxLines: 3,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) {
                            _handleSend();
                          },
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: _controller.text.isEmpty
                                ? 'Send message'
                                : null,
                            hintStyle: TextStyle(
                              fontSize: 14,
                              color: AppColor.textMuted,
                            ),
                            isCollapsed: true,
                          ),
                          style: TextStyle(
                            fontSize: 14,
                            color: _primaryTextColor,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _openEmojiPicker,
                        child: Padding(
                          padding: EdgeInsets.only(left: 8, right: 14),
                          child: Icon(
                            Icons.emoji_emotions_outlined,
                            size: 18,
                            color: AppColor.textButton,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _pickImageAndSend,
                        child: Padding(
                          padding: EdgeInsets.only(right: 12),
                          child: Icon(
                            Icons.image_outlined,
                            size: 18,
                            color: AppColor.textButton,
                          ),
                        ),
                      ),
                      if (_controller.text.trim().isNotEmpty)
                        GestureDetector(
                          onTap: _handleSend,
                          child: Container(
                            width: 26,
                            height: 26,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: AppColor.mainColor,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              Icons.north_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 6),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.conversation.avatarColors,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        widget.conversation.avatarLabel,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  /// 构建自己的头像（优先使用接口返回的 senderAvatar，其次使用缓存的头像）
  Widget _buildMyAvatar(String? avatarUrl) {
    final url = (avatarUrl != null && avatarUrl.isNotEmpty)
        ? avatarUrl
        : _myAvatarUrl;
    if (url != null && url.isNotEmpty) {
      return AppNetworkImage.circle(
        imageUrl: url,
        size: 32,
        errorWidget: _buildMyAvatarFallback(),
      );
    }
    return _buildMyAvatarFallback();
  }

  Widget _buildMyAvatarFallback() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFEAC9BF),
      ),
      alignment: Alignment.center,
      child: Icon(Icons.person_rounded, size: 18, color: Colors.white),
    );
  }

  Widget _buildMessageItem(MessageBubbleData message) {
    final bool isMine = message.isMine;
    final peerAvatarUrl = widget.conversation.peerAvatar;
    final avatar = (peerAvatarUrl != null && peerAvatarUrl.isNotEmpty)
        ? AppNetworkImage.circle(
            imageUrl: peerAvatarUrl,
            size: 32,
            errorWidget: _buildFallbackAvatar(),
          )
        : _buildFallbackAvatar();

    final children = <Widget>[];
    if (message.sectionLabel != null) {
      children.add(
        Center(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              message.sectionLabel!,
              style: TextStyle(fontSize: 10, color: _secondaryTextColor),
            ),
          ),
        ),
      );
    }

    Widget content;
    switch (message.type) {
      case MessageBubbleType.text:
        content = _buildTextBubble(message);
      case MessageBubbleType.articleCard:
        content = _buildArticleCard(message);
      case MessageBubbleType.productCard:
        content = _buildProductCard(message);
      case MessageBubbleType.postCard:
        content = _buildPostCard(message);
      case MessageBubbleType.imageCard:
        content = _buildImageCard(message);
    }

    children.add(
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: isMine
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          children: [
            if (!isMine) ...[
              GestureDetector(onTap: _goToPeerProfile, child: avatar),
              const SizedBox(width: 8),
            ],
            Flexible(child: content),
            if (isMine) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _goToMyProfile,
                child: _buildMyAvatar(message.senderAvatar),
              ),
            ],
          ],
        ),
      ),
    );

    return Column(children: children);
  }

  Widget _buildTextBubble(MessageBubbleData message) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 240),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: message.isMine ? AppColor.mainColor : _incomingBubbleColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        message.text ?? '',
        style: TextStyle(
          fontSize: 14,
          height: 20 / 14,
          color: message.isMine ? Colors.white : AppColor.textPrimary,
          letterSpacing: -0.33,
        ),
      ),
    );
  }

  Widget _buildArticleCard(MessageBubbleData message) {
    return GestureDetector(
      onTap: () => _onCardTap(message),
      child: Container(
        width: 240,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: _cardShadowColor,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(
                children: [
                  _buildCardImage(
                    imageAsset: message.imageAsset,
                    remoteImageUrl: message.remoteImageUrl,
                    width: 72,
                    height: 72,
                  ),
                  Positioned(
                    left: 4,
                    bottom: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        message.badgeLabel ?? '',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if ((message.title ?? '').isNotEmpty)
                    Text(
                      message.title!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textPrimary,
                      ),
                    ),
                  if ((message.description ?? '').isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      message.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.3,
                        color: AppColor.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(MessageBubbleData message) {
    return GestureDetector(
      onTap: () => _onCardTap(message),
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColor.border),
          boxShadow: [
            BoxShadow(
              color: _cardShadowColor,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _buildCardImage(
                    imageAsset: message.imageAsset,
                    remoteImageUrl: message.remoteImageUrl,
                    width: 72,
                    height: 72,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.title ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColor.textPrimary,
                        ),
                      ),
                      if ((message.subtitle ?? '').isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          message.subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.3,
                            color: AppColor.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          message.priceLabel ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColor.mainColor,
                          ),
                        ),
                      ),
                      if ((message.strikethroughPriceLabel ?? '').isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            message.strikethroughPriceLabel!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColor.textMuted,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.mainColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    message.actionLabel ?? 'View',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCard(MessageBubbleData message) {
    final width = (message.aspectRatio ?? 1) * 180;
    final imageWidget = message.remoteImageUrl?.isNotEmpty == true
        ? AppNetworkImage(
            imageUrl: message.remoteImageUrl,
            width: width.clamp(120, 260).toDouble(),
            height: 180,
            fit: BoxFit.cover,
          )
        : Image.file(
            File(message.imageFilePath!),
            width: width.clamp(120, 260).toDouble(),
            height: 180,
            fit: BoxFit.cover,
          );
    return GestureDetector(
      onTap: () {
        final imageUrl = message.remoteImageUrl ?? '';
        if (imageUrl.isEmpty && message.imageFilePath == null) return;
        ForumImageViewerPage.open(
          context: context,
          mediaList: [
            ForumMedia(
              type: 'IMAGE',
              url: imageUrl.isNotEmpty ? imageUrl : message.imageFilePath!,
              thumbUrl: '',
              ratioWidth: message.aspectRatio ?? 1,
              ratioHeight: 1,
              durationSeconds: 0,
              width: 0,
              height: 0,
            ),
          ],
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: _cardShadowColor,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: imageWidget,
        ),
      ),
    );
  }

  Widget _buildPostCard(MessageBubbleData message) {
    return GestureDetector(
      onTap: () => _onCardTap(message),
      child: Container(
        width: 200,
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: _cardShadowColor,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                _buildCardImage(
                  imageAsset: message.imageAsset,
                  remoteImageUrl: message.remoteImageUrl,
                  width: 200,
                  height: 150,
                ),
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      message.badgeLabel ?? '',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Text(
                (message.title ?? message.description ?? ''),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                  color: AppColor.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 点击卡片跳转到对应详情页
  void _onCardTap(MessageBubbleData message) {
    final refId = message.refId;
    if (refId == null || refId.isEmpty) return;

    if (message.type == MessageBubbleType.productCard) {
      Get.to(() => ProductDetailPage(skuCode: refId));
      return;
    }

    // refType: 1=方案, 2=帖子; 或通过 bubble type 判断
    if (message.refType == 1 || message.type == MessageBubbleType.articleCard) {
      Get.to(() => SolutionDetailPage(solutionId: refId));
    } else {
      openForumPostById(refId);
    }
  }

  /// 构建卡片图片（支持网络图片和本地资源）
  Widget _buildCardImage({
    String? imageAsset,
    String? remoteImageUrl,
    required double width,
    required double height,
  }) {
    if (remoteImageUrl != null && remoteImageUrl.isNotEmpty) {
      return AppNetworkImage(
        imageUrl: remoteImageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
      );
    }
    if (imageAsset != null && imageAsset.isNotEmpty) {
      return Image.asset(
        imageAsset,
        width: width,
        height: height,
        fit: BoxFit.cover,
      );
    }
    return Container(
      width: width,
      height: height,
      color: AppColor.placeholder,
      alignment: Alignment.center,
      child: Icon(Icons.article_outlined, size: 32, color: Colors.grey[400]),
    );
  }
}

class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: destructive
              ? const Color(0xFFE5484D)
              : const Color(0xFF1F2937),
        ),
      ),
    );
  }
}
