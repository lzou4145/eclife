import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/solution_controller.dart';
import 'package:eclife/pages/solution/model/SolutionCommentTreeResp.dart';
import 'package:eclife/widget/SimpleCachedNetworkImage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SolutionCommentItem extends StatelessWidget {
  final CbAppSolutionCommentTreeVO? comment;
  const SolutionCommentItem({super.key, required this.comment});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommentTopItem(top: comment?.top),
        H(7),
        ...(comment?.repliesPage?.records?.asMap().entries.map((entry) {
              final index = entry.key;
              final reply = entry.value;
              return Padding(
                padding: EdgeInsets.only(left: 44),
                child: Column(
                  children: [
                    ReplyItem(reply: reply),
                    if (index !=
                        (comment?.repliesPage?.records?.length ?? 0) - 1)
                      H(7), // 间隔
                  ],
                ),
              );
            }).toList() ??
            []),
      ],
    );
  }
}

class CommentTopItem extends StatelessWidget {
  final CbAppSolutionCommentVO? top;
  const CommentTopItem({super.key, required this.top});

  @override
  Widget build(BuildContext context) {
    var controller = Get.find<SolutionController>();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SimpleCachedNetworkImage(
          width: 34,
          height: 34,
          imageUrl: top?.avatar ?? '',
          radius: 17,
        ),
        W(10),
        Expanded(
          child: ColoredBox(
            color: Colors.transparent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                H(2),
                Text(
                  top?.displayName ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColor.colorAAA,
                  ),
                ),
                H(3),
                Text(
                  top?.content ?? '',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColor.colorBlack,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                H(4),
                Row(
                  children: [
                    Text(
                      top?.timeAgo ?? '',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: AppColor.colorAAA,
                      ),
                    ),
                    W(14),
                    GestureDetector(
                      onTap: () {
                        controller.replyComment(top);
                      },
                      child: Text(
                        'Reply',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: AppColor.color666,
                        ),
                      ),
                    ),
                    Spacer(),
                    SmartButton(
                      text: '${top?.likeCount ?? 0}',
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      textColor: AppColor.color666,
                      onPressed: () {
                        controller.likeComment(top);
                      },
                      backgroundColor: Colors.transparent,
                      drawableLeft: VImage(
                        top?.isLiked == true
                            ? 'comment_ic_liked_18_18'
                            : 'comment_ic_like_18_18',
                        width: 18,
                        height: 18,
                      ),
                      drawablePadding: 2,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ReplyItem extends StatelessWidget {
  final CbAppSolutionCommentVO? reply;
  const ReplyItem({super.key, required this.reply});

  @override
  Widget build(BuildContext context) {
    var controller = Get.find<SolutionController>();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SimpleCachedNetworkImage(
          width: 22,
          height: 22,
          imageUrl: reply?.avatar ?? '',
          radius: 11,
        ),
        W(10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              H(2),
              Text(
                reply?.displayName ?? '',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColor.colorAAA,
                ),
              ),
              H(3),
              Text(
                reply?.content ?? '',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColor.colorBlack,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              H(4),
              Row(
                children: [
                  Text(
                    reply?.timeAgo ?? '',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: AppColor.colorAAA,
                    ),
                  ),
                  W(14),
                  GestureDetector(
                    onTap: () {
                      controller.replyComment(reply);
                    },
                    child: Text(
                      'reply',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: AppColor.color666,
                      ),
                    ),
                  ),
                  Spacer(),
                  SmartButton(
                    text: '${reply?.likeCount ?? 0}',
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    textColor: AppColor.color666,
                    onPressed: () {
                      controller.likeReply(reply);
                    },
                    backgroundColor: Colors.transparent,
                    drawableLeft: VImage(
                      reply?.isLiked == true
                          ? 'comment_ic_liked_18_18'
                          : 'comment_ic_like_18_18',
                      width: 18,
                      height: 18,
                    ),
                    drawablePadding: 2,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
