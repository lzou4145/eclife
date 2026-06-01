import 'dart:io';

import 'package:dio/dio.dart';
import 'package:eclife/controller/BaseController.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/social/model/friend_model.dart';
import 'package:eclife/network/Api.dart';
import 'package:eclife/pages/social/my_friends_bottom_sheet.dart';
import 'package:eclife/pages/social/share_bottom_dialog.dart';
import 'package:eclife/utils/clipboard_util.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:social_sharing_plus/social_sharing_plus.dart';

class SocialService extends BaseController {
  var recentFriends = <ImRecentFriendVO>[].obs;
  var conversationFriends = <ImRecentFriendVO>[].obs;

  @override
  void onReqSuccess<T>(T t, int code, String message, String path) {
    if (t is RecentFriendsResp) {
      if (path.contains('recent-friends')) {
        recentFriends.value = t.result ?? [];
      } else if (path.contains('conversation/friends')) {
        conversationFriends.value = t.result ?? [];
      }
    } else if (t is BaseResp) {
      if (path.contains('app/im/message/messages/send')) {
        print('sendMessage success: ${t.message}');
        Fluttertoast.showToast(msg: 'Send message success');
      }
    }
  }

  void getRecentFriends() {
    sendReq(Api.getRecentFriends(), RecentFriendsResp());
  }

  void getConversationFriends({String keyword = ''}) {
    final queryParameters = <String, dynamic>{'limit': 100};
    final trimmed = keyword.trim();
    if (trimmed.isNotEmpty) {
      queryParameters['keyword'] = trimmed;
    }
    sendReq(
      Api.getConversationFriends(),
      RecentFriendsResp(),
      queryParameters: queryParameters,
    );
  }

  void sendMessage(int? conversationId, int? targetConsumerId, String content, int msgType, String refId, String mediaUrl) {
    var data = <String, dynamic>{
      'conversationId': conversationId,
      'targetConsumerId': targetConsumerId,
      'content': content,
      'msgType': msgType,
      'clientMsgId': DateTime.now().millisecondsSinceEpoch.toString(),
      'refId': refId,
      'mediaUrl': mediaUrl,
    };
    sendReq(Api.sendMessage(), BaseResp(), data: data);
  }

  /// 复制分享链接到剪贴板；[context] 用于复制失败时引导打开系统设置。
  Future<bool> copyShareLink(
    String link, {
    BuildContext? context,
    String successMessage = 'Link copied',
  }) async {
    final result = await ClipboardUtil.copyText(
      link,
      context: context ?? Get.context,
    );
    switch (result) {
      case ClipboardCopyResult.success:
        Fluttertoast.showToast(msg: successMessage);
        return true;
      case ClipboardCopyResult.empty:
        Fluttertoast.showToast(msg: 'No link to copy');
        return false;
      case ClipboardCopyResult.failed:
        Fluttertoast.showToast(msg: 'Failed to copy link');
        return false;
    }
  }

  void showShareBottomDialog(
    int msgType,
    String refId,
    String imageUrl,
    String title,
    String link, {
    String? authorId,
    VoidCallback? onEdited,
  }) {
    print('showShareBottomDialog: $msgType, $refId, $imageUrl, $title, $link');
    ShareBottomDialog.show(
      msgType: msgType,
      refId: refId,
      shareImageUrl: imageUrl,
      shareTitle: title,
      shareLink: link,
      authorId: authorId,
      onEdited: onEdited,
    );
  }
  
  void showMyFriendsBottomSheet(int? msgType, String? refId, String? imageUrl, String? title, String? link) {
    MyFriendsBottomSheet.show(
      onSelect: (friend) async {
        if (msgType == null || refId == null) return;
        sendMessage(friend.conversationId, friend.peerConsumerId ?? 0, title ?? '', 
          msgType, refId, imageUrl ?? '');
      },
    );
  }

  /// 将方案分享到 Facebook（`social_sharing_plus` 需要本地文件路径，网络图会先下载到缓存）。
  Future<void> shareSolutionToFacebook(String imageUrl, String title, String link) {
    print('shareSolutionToFacebook: $imageUrl, $title, $link');
    return _shareSolutionToSocial(
      SocialPlatform.facebook,
      notInstalledTitle: 'Facebook',
      openFailedMessage: 'Could not open Facebook. Please try again.',
      imageUrl: imageUrl,
      title: title,
      link: link,
    );
  }

  /// 将方案分享到 X（插件侧为 [SocialPlatform.twitter]，对应 Android 包 `com.twitter.android`）。
  Future<void> shareSolutionToX(String imageUrl, String title, String link) {
    print('shareSolutionToX: $imageUrl, $title, $link');
    return _shareSolutionToSocial(
      SocialPlatform.twitter,
      notInstalledTitle: 'X',
      openFailedMessage: 'Could not open X. Please try again.',
      imageUrl: imageUrl,
      title: title,
      link: link,
    );
  }

  Future<void> _shareSolutionToSocial(
    SocialPlatform platform, {
    required String notInstalledTitle,
    required String openFailedMessage,
    required String imageUrl,
    required String title,
    required String link,
  }) async {
    final lines = <String>[];
    if (title.isNotEmpty) lines.add(title);
    if (link.isNotEmpty) lines.add(link);
    final content = lines.isEmpty ? ' ' : lines.join('\n');

    String? localMedia;
    try {
      if (imageUrl.trim().isNotEmpty) {
        localMedia = await _downloadImageForShare(imageUrl.trim());
        print('localMedia: $localMedia');
      }
      var paths = <String>[];
      if (localMedia != null) {
        paths.add(localMedia);
      }
      await SocialSharingPlus.shareToSocialMediaWithMultipleMedia(
        platform,
        content: content,
        media: paths,
        isOpenBrowser: true,
        onAppNotInstalled: () {
          Get.snackbar(
            notInstalledTitle,
            '$notInstalledTitle is not installed.',
            snackPosition: SnackPosition.BOTTOM,
          );
        },
      );
    } catch (e, st) {
      debugPrint('_shareSolutionToSocial($platform): $e\n$st');
      Get.snackbar(
        'Share',
        openFailedMessage,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<String?> _downloadImageForShare(String url) async {
    if (!url.startsWith('http')) return null;
    try {
      final response = await Dio().get(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) return null;
      final dir = await getTemporaryDirectory();
      // final lower = url.toLowerCase();
      // final ext = lower.contains('.webp')
      //     ? 'webp'
      //     : lower.contains('.png')
      //         ? 'png'
      //         : 'jpg';
      final file = File('${dir.path}/share_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } catch (e) {
      debugPrint('download share image failed: $e');
      return null;
    }
  }
}