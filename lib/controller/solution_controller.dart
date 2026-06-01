import 'package:eclife/base/NetworkManager.dart';
import 'package:eclife/controller/BaseController.dart';
import 'package:eclife/network/Api.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/social/share_bottom_dialog.dart';
import 'package:eclife/pages/solution/model/SolutionCommentTreeResp.dart';
import 'package:eclife/pages/solution/model/SolutionDetailResp.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SolutionController extends BaseController {

  late TextEditingController editingController;
  var solutionDetail = SolutionDetail().obs; 
  var commentList = <CbAppSolutionCommentTreeVO>[].obs;
  var repliedComment = CbAppSolutionCommentVO().obs;
  static const int listType_product = 0;
  static const int listType_comment = 1;
  var listType = listType_comment.obs;

  /// 由 [SolutionDetailPage] 赋值：回复评论后把焦点交给底部输入框以弹出键盘。
  void Function()? onRequestCommentFocus;

  void getSolutionDetail(String solutionId) {
    sendReq(Api.getSolutionDetail(), SolutionDetailResp(), queryParameters: {'id': solutionId});
  }

  onReqSuccess<T>(T t, int code, String message, String path) {
    if (t is SolutionDetailResp) {
      solutionDetail.value = t.result ?? SolutionDetail();
      solutionDetail.value.itemList?.firstOrNull?.isSelected = true;
      print('isFollowed: ${solutionDetail.value.isFollowedAuthor} hasGoods: ${solutionDetail.value.hasGoods}');
    } else if (t is SolutionCommentTreeResp) {
      print('commentList: ${t.result?.records?.length}');
      refresher?.load(t.result?.records);
      commentList.value = refresher?.data?.map((e) => e as CbAppSolutionCommentTreeVO).toList() ?? [];
    } else if (t is BaseResp) {
      if (path.contains(Api.likeSolution().path)) {
        print('likeSolution success');
        solutionDetail.value.isLiked = solutionDetail.value.isLiked == '1' ? '0' : '1';
        solutionDetail.refresh();
      } else if (path.contains(Api.favoriteSolution().path)) {
        solutionDetail.value.isSaved = solutionDetail.value.isSaved == '1' ? '0' : '1';
        solutionDetail.refresh();
      } else if (path.contains(Api.commentSolution().path)) {
        editingController.clear();
        repliedComment.value = CbAppSolutionCommentVO();
        onRefresh();
      } else if (path.contains('/follow')) {
        solutionDetail.value.isFollowedAuthor = solutionDetail.value.isFollowedAuthor == '1' ? '0' : '1';
        solutionDetail.refresh();
      }
    }
  }

  void selectItemTag(SolutionRoomItem? item) {
    solutionDetail.value.itemList?.forEach((element) {
      if (item?.id == element.id) {
        element.isSelected = true;
      } else {
        element.isSelected = false;
      }
    });
    solutionDetail.refresh();
  }

  SolutionRoomItem? getSelectedItem() {
    return solutionDetail.value.itemList?.firstWhereOrNull((element) => element.isSelected == true);
  }

  void switchListType() {
    listType.value = listType.value == listType_product ? listType_comment : listType_product;
  }

  void replyComment(CbAppSolutionCommentVO? comment) {
    repliedComment.value = comment ?? CbAppSolutionCommentVO();
    onRequestCommentFocus?.call();
  }

  void likeComment(CbAppSolutionCommentVO? comment) {
    sendReq(Api.likeSolutionCommentOrReply(), BaseResp(), data: {'commentId': comment?.id, "type": "1"}, 
      callback: _LikeCallback(comment: comment, commentList: commentList));
  }

  void likeReply(CbAppSolutionCommentVO? reply) {
    sendReq(Api.likeSolutionCommentOrReply(), BaseResp(), data: {'commentId': reply?.id, "type": "2"}, 
      callback: _LikeCallback(comment: reply, commentList: commentList));
  }

  void likeSolution() {
    sendReq(Api.likeSolution(), BaseResp(), data: {'solutionId': solutionDetail.value.id});
  }

  void favoriteSolution() {
    sendReq(Api.favoriteSolution(), BaseResp(), data: {'solutionId': solutionDetail.value.id});
  }

  void followSolutionAuthor() {
    if (solutionDetail.value.isFollowedAuthor == '1') {
      sendReq(Api.unfollowUser(solutionDetail.value.authorId), BaseResp(), 
        callback: _FollowCallback(solutionDetail: solutionDetail, currentIsFollow: '1'));
    } else {
      sendReq(Api.followUser(solutionDetail.value.authorId), BaseResp(), 
        callback: _FollowCallback(solutionDetail: solutionDetail, currentIsFollow: '0'));
    }
  }

  void getCommentList(String? solutionId, int page, int size) {
    var params = {
      'solutionId': solutionId, 
      'page': page, 
      'size': size,
      'sort': 'top',
      'replySort': 'new',
      'replyPage': 1,
      'replySize': 2,
      'includePreview': true,
    };
    sendReq(Api.getSolutionCommentsTree(), SolutionCommentTreeResp(), 
    queryParameters: params);
  }

  void commentSolution(String? content) {
    print('commentSolution: ${repliedComment.value.id}');
    if (content == null || content.isEmpty) {
      return;
    }
    var data = {
      'solutionId': solutionDetail.value.id,
      'content': content,
      'parentId': repliedComment.value.id,
    };
    sendReq(Api.commentSolution(), BaseResp(), data: data);
  }

  void reportBrowse(String solutionId) {
    var data = {
      'entityId': solutionId,
      'entityType': 'SOLUTION',
    };
    sendReq(Api.reportBrowse(), BaseResp(), data: data);
  }
}

class _LikeCallback extends NetworkCallback {

  final RxList<CbAppSolutionCommentTreeVO>? commentList;
  final CbAppSolutionCommentVO? comment;

  _LikeCallback({this.commentList, this.comment});
  @override
  void onReqSuccess<T>(T t, int code, String msg, String path) {
    print("like success");
    comment?.isLiked = comment?.isLiked == true ? false : true;
    if (comment?.isLiked == true) {
      comment?.likeCount = (comment?.likeCount ?? 0) + 1;
    } else {
      comment?.likeCount = (comment?.likeCount ?? 0) - 1;
    }
    commentList?.refresh();
  }
  
  @override
  void onReqError(code, msg) {}
  
  @override
  void onReqStart() {
    print('onReqStart');
  }
  
  @override
  void onReqFinish() {
    print('onReqFinish');
  }
}

class _FollowCallback extends NetworkCallback {

  final Rx<SolutionDetail>? solutionDetail;
  final String? currentIsFollow;

  _FollowCallback({this.solutionDetail, required this.currentIsFollow});

  @override
  void onReqError(int code, String msg) {
  
  }

  @override
  void onReqFinish() {

  }

  @override
  void onReqStart() {

  }

  @override
  void onReqSuccess<T>(T t, int code, String msg, String path) {
     if (currentIsFollow == '1') {
      print('unfollow success');
      solutionDetail?.value.isFollowedAuthor = '0';
    } else {
      print('follow success');
      solutionDetail?.value.isFollowedAuthor = '1';
    }
    solutionDetail?.refresh();
  }

}
