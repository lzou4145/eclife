import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/Refresher.dart';
import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/VLDImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/solution_controller.dart';
import 'package:eclife/pages/solution/SolutionCommentItem.dart';
import 'package:eclife/pages/solution/SolutionDetailItem.dart';
import 'package:eclife/pages/solution/SolutionProductItem.dart';
import 'package:eclife/pages/solution/model/SolutionDetailResp.dart';
import 'package:eclife/controller/social_service.dart';
import 'package:eclife/pages/social/share_bottom_dialog.dart';
import 'package:eclife/widget/CustomImageIndicator.dart';
import 'package:eclife/widget/image_viewer_page.dart';
import 'package:eclife/widget/SimpleTextField.dart';
import 'package:eclife/widget/UserAppBar.dart';
import 'package:eclife/utils/content_owner_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class SolutionDetailPage extends StatefulWidget {
  String solutionId;
  SolutionDetailPage({super.key, required this.solutionId});

  @override
  State<SolutionDetailPage> createState() => _SolutionDetailPageState();
}

Future<Object?> openSolutionDetail(String solutionId) async {
  final id = solutionId.trim();
  if (id.isEmpty) return null;
  final route = Get.to<Object?>(() => SolutionDetailPage(solutionId: id));
  return route == null ? null : await route;
}

class _SolutionDetailPageState extends State<SolutionDetailPage> {
  late SolutionController _controller;
  late SocialService _socialService;
  late PageController _pageController;
  final FocusNode _commentFocusNode = FocusNode();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    // widget.solutionId = '2047605528847941634'; //'1833799830204579842'; //'1767843352285564929'; //todo: remove this
    _controller = SolutionController();
    _controller.refresher = Refresher(
      _controller,
      physics: const ClampingScrollPhysics(),
    );
    _controller.editingController = TextEditingController();
    _controller.load = () {
      _controller.getCommentList(widget.solutionId, _controller.page, 8);
    };
    // 先删除可能残留的旧实例，避免重复注册报错
    if (Get.isRegistered<SolutionController>()) {
      Get.delete<SolutionController>();
    }
    Get.put<SolutionController>(_controller);
    _controller.onRequestCommentFocus = () {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        FocusScope.of(context).requestFocus(_commentFocusNode);
      });
    };
    _controller.getSolutionDetail(widget.solutionId);
    _controller.load?.call();
    _controller.reportBrowse(widget.solutionId);
    _pageController = PageController(initialPage: 0);
    _socialService = Get.put(SocialService());
  }

  @override
  void dispose() {
    _controller.onRequestCommentFocus = null;
    _commentFocusNode.dispose();
    _pageController.dispose();
    Get.delete<SolutionController>();
    super.dispose();
  }

  void _resetImagePage() {
    if (_currentPage != 0) {
      setState(() => _currentPage = 0);
    }
    if (_pageController.hasClients) {
      final page = _pageController.page?.round() ?? 0;
      if (page != 0) {
        _pageController.jumpToPage(0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.surface,
      resizeToAvoidBottomInset: true,
      appBar: PreferredSize(
        preferredSize: UserAppBar.preferredSizeOf(context),
        child: Obx(
          () => UserAppBar(
            userId: _controller.solutionDetail.value.authorId,
            avaterUrl: _controller.solutionDetail.value.authorAvatar,
            userName: _controller.solutionDetail.value.authorName,
            level: '',
            isFollowed: _controller.solutionDetail.value.isFollowedAuthor,
            showFollowButton: !isCurrentUserContent(
              authorId: _controller.solutionDetail.value.authorId,
            ),
            onMore: () {
              _socialService.showShareBottomDialog(
                5,
                _controller.solutionDetail.value.id ?? '',
                _controller.getSelectedItem()?.itemImgList?.firstOrNull?.imgUrl ?? '',
                _controller.solutionDetail.value.name ?? '',
                _controller.solutionDetail.value.link ?? '',
                authorId: _controller.solutionDetail.value.authorId,
                onEdited: () {
                  _controller.getSolutionDetail(widget.solutionId);
                },
              );
            },
            onFollow: () {
              _controller.followSolutionAuthor();
            },
          ),
        ),
      ),
      body: Obx(
        () => Column(
          children: [
            _buildItemTags(),
            H(12),
            _buildImages(),
            Expanded(child: _buildProductsOrComments()),
            _buildBottomBar(),
          ],
        ),

      ),
    );
  }

  Widget _buildBottomBar() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColor.surface,
        boxShadow: [
          BoxShadow(
            color: AppColor.shadow,
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(14, 6, 14, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 34,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Container(
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColor.surfaceSoft,
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Center(
                          child: SimpleTextField(
                            focusNode: _commentFocusNode,
                            editingController: _controller.editingController,
                            onSubmitted: (value) =>
                                _controller.commentSolution(value),
                            borderColor: Colors.transparent,
                            borderWidth: 1,
                            radius: 17,
                            hint: 'Make a comment',
                            prefixIcon: VImage('ic_make_comment_14_14'),
                            prefixIconSize: 14,
                          ),
                        ),
                      ),
                    ),
                    W(16),
                    SmartButton(
                      text: 'Like',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      textColor: AppColor.textPrimary,
                      onPressed: () {
                        _controller.likeSolution();
                      },
                      backgroundColor: Colors.transparent,
                      height: 34,
                      drawableLeft: VLDImage(
                        _controller.solutionDetail.value.isLiked == '1'
                            ? 'comment_ic_liked_24_24'
                            : 'comment_ic_like_24_24',
                        width: 24,
                        height: 24,
                      ),
                      drawablePadding: 2,
                    ),
                    W(8),
                    SmartButton(
                      text: 'Save',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      textColor: AppColor.textPrimary,
                      onPressed: () {
                        _controller.favoriteSolution();
                      },
                      backgroundColor: Colors.transparent,
                      height: 34,
                      drawableLeft: VLDImage(
                        _controller.solutionDetail.value.isSaved == '1'
                            ? 'comment_ic_saved_24_24'
                            : 'comment_ic_save_24_24',
                        width: 24,
                        height: 24,
                      ),
                      drawablePadding: 2,
                    ),
                  ],
                ),
              ),
              if (_controller.repliedComment.value.displayName != null) ...[
                H(2),
                Text(
                  'Reply to ${_controller.repliedComment.value.displayName} ${_controller.repliedComment.value.content}',
                  style: TextStyle(fontSize: 10, color: AppColor.textMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemTags() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12),
      height: 22,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) => GestureDetector(
          onTap: () {
            _controller.selectItemTag(
              _controller.solutionDetail.value.itemList?[index],
            );
            _resetImagePage();
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
              color:
                  _controller
                          .solutionDetail
                          .value
                          .itemList?[index]
                          .isSelected ==
                      true
                  ? AppColor.textPrimary
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColor.border),
            ),
            child: Center(
              child: Text(
                _controller.solutionDetail.value.itemList?[index].roomType ??
                    '',
                style: TextStyle(
                  fontSize: 13,
                  color:
                      _controller
                              .solutionDetail
                              .value
                              .itemList?[index]
                              .isSelected ==
                          true
                      ? Colors.white
                      : AppColor.textPrimary,
                ),
              ),
            ),
          ),
        ),
        separatorBuilder: (context, index) => W(8),
        itemCount: _controller.solutionDetail.value.itemList?.length ?? 0,
      ),
    );
  }

  Widget _buildImages() {
    final imgs = _controller.getSelectedItem()?.itemImgList;
    final urls = imgs == null
        ? <String>[]
        : List<String>.from(imgs.map((e) => e.imgUrl ?? ''));
    final itemCount = imgs?.length ?? 0;
    if (itemCount > 0 && _currentPage >= itemCount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _resetImagePage();
      });
    }

    return Container(
      height: 221,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 210,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemCount: itemCount,
                  itemBuilder: (context, index) => LayoutBuilder(
                    builder: (context, constraints) {
                      final imageUrl = index < urls.length ? urls[index] : '';
                      Widget image = CachedNetworkImage(
                        imageUrl: imageUrl,
                        height: double.infinity,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          height: double.infinity,
                          width: double.infinity,
                          color: AppColor.placeholder,
                        ),
                        errorWidget: (context, url, error) => Container(
                          height: double.infinity,
                          width: double.infinity,
                          color: AppColor.placeholder,
                        ),
                      );
                      if (imageUrl.trim().isNotEmpty) {
                        image = GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => ImageViewerPage.open(
                            context: context,
                            images: urls,
                            initialIndex: index,
                          ),
                          child: image,
                        );
                      }
                      return Stack(
                        children: [
                          image,
                          ...(_controller
                                  .getSelectedItem()
                                  ?.itemImgList?[index]
                                  .hotspotList
                                  ?.map((hotspot) {
                                    // print('hotspot: ${hotspot.axisX}, ${hotspot.axisY}');
                                    return Positioned(
                                      left:
                                          (hotspot.axisX ?? 0.0) *
                                              constraints.maxWidth -
                                          10,
                                      top:
                                          (hotspot.axisY ?? 0.0) *
                                              constraints.maxHeight -
                                          10,
                                      child: VImage(
                                        'furniture_point_anim.gif',
                                        width: 20,
                                        height: 20,
                                      ),
                                    );
                                  })
                                  .toList() ??
                              []),
                          // Positioned(right: 14, bottom: 0, child:
                          //   GestureDetector(onTap: () { _controller.switchListType();},
                          //     child: VImage('switch_comment_product', width: 30, height: 30),
                          //   ),
                          // ),
                        ],
                      );
                    },
                  ),
                ),
                if (_controller.solutionDetail.value.hasGoods == true)
                  Positioned(
                    right: 14,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: () {
                        _controller.switchListType();
                      },
                      child: VImage(
                        'switch_comment_product',
                        width: 30,
                        height: 30,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          H(6),
          CustomImageIndicator(
            pageController: _pageController,
            itemCount: itemCount,
            selectedImage: 'assets/images/solution_image_indicate_selected.png',
            unselectedImage:
                'assets/images/solution_image_indicate_unselected.png',
            selectedWidth: 5,
            selectedHeight: 5,
            unselectedWidth: 5,
            unselectedHeight: 5,
            spacing: 5,
          ),
        ],
      ),
    );
  }

  Widget _buildProductsOrComments() {
    if (_controller.listType.value == SolutionController.listType_product) {
      return ListView.separated(
        itemBuilder: (context, index) => Container(
          child: SolutionProductItem(
            product: _controller
                .getSelectedItem()
                ?.itemImgList?[_currentPage]
                .productList?[index],
          ),
        ),
        separatorBuilder: (context, index) => H(14),
        itemCount:
            _controller
                .getSelectedItem()
                ?.itemImgList?[_currentPage]
                .productList
                ?.length ??
            0,
        padding: EdgeInsets.all(12),
      );
    } else {
      return RefreshConfiguration(
        springDescription: const SpringDescription(
          mass: 2,
          stiffness: 400,
          damping: 55,
        ),
        child: _controller.refresher?.build(_buildCommentList()) ??
            SizedBox.shrink(),
      );
    }
  }

  Widget _buildCommentList() {
    return ListView.separated(
      physics: const ClampingScrollPhysics(),
      itemBuilder: (context, index) {
        if (index == 0) {
          return SolutionDetailItem(
            solutionDetail: _controller.solutionDetail.value,
            onTap: () => _controller.replyComment(null),
          );
        } else {
          if (_controller.commentList.isEmpty) {
            return Container(
              padding: EdgeInsets.only(top: 60),
              child: Center(
                child: Text('No comments,\ncome be the first to comment.', textAlign: TextAlign.center,
                   style: TextStyle(fontSize: 14, color: AppColor.textSecondary, fontWeight: FontWeight.w400, height: 1.5,),),
              ),
            );
          }
          return SolutionCommentItem(
            comment: _controller.commentList[index - 1],
          );
        }
      },
      separatorBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: D(color: AppColor.border),
          );
        } else {
          return H(7);
        }
      },
      itemCount: 1 + (_controller.commentList.isEmpty ? 1 : _controller.commentList.length),
      padding: EdgeInsets.all(12),
    );
  }
}
