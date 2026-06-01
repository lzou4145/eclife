import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/app_loading.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/app_image_url.dart';
import 'package:eclife/pages/forum/forum_api_service.dart';
import 'package:eclife/pages/forum/forum_models.dart';
import 'package:eclife/pages/forum/forum_text_cover_generator.dart';
import 'package:eclife/pages/forum/forum_widgets.dart';
import 'package:eclife/pages/message/message_api_service.dart';
import 'package:eclife/pages/message/message_chat_page.dart';
import 'package:eclife/pages/message/message_models.dart';
import 'package:eclife/pages/forum/forum_level_system_page.dart';
import 'package:eclife/pages/mine/my_points_page.dart';
import 'package:eclife/pages/mine/about_us_page.dart';
import 'package:eclife/pages/mine/mine_follow_list_page.dart';
import 'package:eclife/pages/solution/solution_detail_page.dart';
import 'package:eclife/pages/solution/solution_publish_page.dart';
import 'package:eclife/pages/WebPage.dart';
import 'package:eclife/utils/bottom_sheet_util.dart';
import 'package:eclife/utils/clipboard_util.dart';
import 'package:eclife/utils/content_owner_util.dart';
import 'package:eclife/utils/media_upload_limits.dart';
import 'package:eclife/widget/edge_swipe_back_wrapper.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_view/photo_view.dart';
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart' as vt;

Future<({double width, double height, double ratioWidth, double ratioHeight})>
_readForumImageRequestMetrics(String filePath) async {
  ui.Codec? codec;
  ui.Image? image;
  try {
    final bytes = await File(filePath).readAsBytes();
    if (bytes.isEmpty) {
      return (width: 1.0, height: 1.0, ratioWidth: 1.0, ratioHeight: 1.0);
    }
    codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    image = frame.image;
    final width = image.width <= 0 ? 1 : image.width;
    final height = image.height <= 0 ? 1 : image.height;
    final divisor = _forumGreatestCommonDivisor(width, height);
    return (
      width: width.toDouble(),
      height: height.toDouble(),
      ratioWidth: (width ~/ divisor).toDouble(),
      ratioHeight: (height ~/ divisor).toDouble(),
    );
  } catch (_) {
    return (width: 1.0, height: 1.0, ratioWidth: 1.0, ratioHeight: 1.0);
  } finally {
    image?.dispose();
    codec?.dispose();
  }
}

int _forumGreatestCommonDivisor(int a, int b) {
  var left = a.abs();
  var right = b.abs();
  while (right != 0) {
    final next = left % right;
    left = right;
    right = next;
  }
  return left == 0 ? 1 : left;
}

class _ForumFullscreenImage extends StatefulWidget {
  const _ForumFullscreenImage({
    required this.imageUrl,
    required this.screenWidth,
    required this.fallbackHeight,
    this.onHeightResolved,
  });

  final String imageUrl;
  final double screenWidth;
  final double fallbackHeight;
  final ValueChanged<double>? onHeightResolved;

  @override
  State<_ForumFullscreenImage> createState() => _ForumFullscreenImageState();
}

class _ForumFullscreenImageState extends State<_ForumFullscreenImage> {
  ImageStream? _imageStream;
  ImageStreamListener? _imageStreamListener;
  double? _resolvedHeight;

  @override
  void initState() {
    super.initState();
    _resolveImageSize();
  }

  @override
  void didUpdateWidget(covariant _ForumFullscreenImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl ||
        oldWidget.screenWidth != widget.screenWidth) {
      _removeImageListener();
      _resolvedHeight = null;
      _resolveImageSize();
    }
  }

  @override
  void dispose() {
    _removeImageListener();
    super.dispose();
  }

  void _resolveImageSize() {
    final url = AppImageUrl.networkUrl(widget.imageUrl);
    if (url.isEmpty) return;
    final imageProvider = CachedNetworkImageProvider(url);
    final stream = imageProvider.resolve(const ImageConfiguration());
    final listener = ImageStreamListener((imageInfo, synchronousCall) {
      if (!mounted) return;
      final image = imageInfo.image;
      if (image.width <= 0 || image.height <= 0) return;
      final height = widget.screenWidth * image.height / image.width;
      void apply() {
        if (!mounted) return;
        setState(() {
          _resolvedHeight = height;
        });
        widget.onHeightResolved?.call(height);
      }

      // 缓存命中时可能在父级 build 中同步回调，须延后 setState。
      if (synchronousCall) {
        WidgetsBinding.instance.addPostFrameCallback((_) => apply());
      } else {
        apply();
      }
    });
    _imageStream = stream;
    _imageStreamListener = listener;
    stream.addListener(listener);
  }

  void _removeImageListener() {
    if (_imageStream != null && _imageStreamListener != null) {
      _imageStream!.removeListener(_imageStreamListener!);
    }
    _imageStream = null;
    _imageStreamListener = null;
  }

  @override
  Widget build(BuildContext context) {
    final height = _resolvedHeight ?? widget.fallbackHeight;
    return ForumNetworkImage(
      imageUrl: widget.imageUrl,
      width: widget.screenWidth,
      height: height,
      radius: 0,
      fit: BoxFit.fitWidth,
    );
  }
}

Future<Object?> _openForumPostRoute(Widget Function() page) async {
  final route = Get.to<Object?>(page);
  return route == null ? null : await route;
}

Future<Object?> openForumPost(ForumPostCard post) {
  if (post.isVideo) {
    return _openForumPostRoute(
      () => ForumVideoViewerPage(post: post, media: post.firstVideoMedia),
    );
  }
  return _openForumPostRoute(
    () => ForumDetailPage(postId: post.postId, initialPost: post),
  );
}

Future<Object?> openForumPostById(
  String postId, {
  ForumPostCard? initialPost,
}) async {
  final id = postId.trim();
  if (id.isEmpty) return null;
  if (initialPost != null) return openForumPost(initialPost);

  try {
    final post = await AppLoading.wrap(
      ForumApiService.instance.fetchPostDetail(id),
    );
    return openForumPost(post);
  } catch (_) {
    return _openForumPostRoute(() => ForumDetailPage(postId: id));
  }
}

class ForumPage extends StatefulWidget {
  const ForumPage({super.key});

  @override
  State<ForumPage> createState() => ForumPageState();
}

class ForumPageState extends State<ForumPage>
    with SingleTickerProviderStateMixin {
  static const double _pinnedTabBarExtent = 40;

  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();
  final ScrollController _scrollController = ScrollController();
  late final TabController _tabController;
  final _exploreFeed = _ForumFeedBundle();
  final _followingFeed = _ForumFeedBundle();

  final ForumApiService _service = ForumApiService.instance;

  int _tabIndex = 1;
  bool _loadingBanners = true;
  String? _bannerError;
  List<ForumBanner> _banners = const [];

  _ForumFeedBundle get _activeFeed =>
      _tabIndex == 0 ? _followingFeed : _exploreFeed;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: 1);
    _tabController.addListener(_onTabControllerChanged);
    _scrollController.addListener(_onScroll);
    _loadBanners();
    _loadActiveFeed(refresh: true);
    unawaited(_service.postVisitEvent());
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabControllerChanged);
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onTabControllerChanged() {
    if (_tabController.indexIsChanging) return;
    _onTabIndexChanged(_tabController.index);
  }

  void _onTabIndexChanged(int index) {
    if (_tabIndex == index) return;
    setState(() {
      _tabIndex = index;
    });
    if (_feedForTab(index).items.isEmpty) {
      unawaited(_loadActiveFeed(refresh: true));
    }
  }

  _ForumFeedBundle _feedForTab(int index) =>
      index == 0 ? _followingFeed : _exploreFeed;

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 480) {
      _loadActiveFeed();
    }
  }

  bool _onFeedScrollNotification(ScrollNotification notification, int tabIndex) {
    if (_tabIndex != tabIndex) return false;
    if (notification is! ScrollUpdateNotification &&
        notification is! ScrollEndNotification) {
      return false;
    }
    final metrics = notification.metrics;
    if (metrics.extentAfter < 480) {
      _loadActiveFeed();
    }
    return false;
  }

  Future<void> _loadBanners() async {
    setState(() {
      _loadingBanners = true;
      _bannerError = null;
    });
    try {
      final banners = await _service.fetchBanners();
      if (!mounted) return;
      setState(() {
        _banners = banners;
        _loadingBanners = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _bannerError = error.toString();
        _loadingBanners = false;
      });
    }
  }

  Future<void> _loadActiveFeed({bool refresh = false}) async {
    final target = _activeFeed;
    if (target.loading) return;
    if (!refresh && !target.hasMore && target.items.isNotEmpty) return;

    setState(() {
      target.loading = true;
      if (refresh) {
        target.error = null;
      }
    });
    try {
      final page = _tabIndex == 0
          ? await _service.fetchFollowingPage(
              cursor: refresh ? '' : target.cursor,
              sessionId: refresh ? '' : target.sessionId,
              pageSize: 20,
              refresh: refresh,
            )
          : await _service.fetchExplorePage(
              cursor: refresh ? '' : target.cursor,
              sessionId: refresh ? '' : target.sessionId,
              pageSize: 20,
              refresh: refresh,
            );
      if (!mounted) return;
      setState(() {
        target.loading = false;
        target.sessionId = page.sessionId;
        target.cursor = page.nextCursor;
        target.hasMore = page.hasMore;
        target.items = refresh ? page.list : [...target.items, ...page.list];
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        target.loading = false;
        target.error = error.toString();
      });
    }
  }

  Future<void> _onRefresh() async {
    await Future.wait([_loadBanners(), _loadActiveFeed(refresh: true)]);
    // 刷新完成后确保滚动位置回到顶部，避免瀑布流内容替换后偏移量不一致
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.jumpTo(0);
    }
  }

  /// 底部栏再次点击「社区」时由 [MainPage] 调用：滚顶并触发下拉刷新动画。
  Future<void> scrollToTopAndRefresh() async {
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      await _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
    await _refreshIndicatorKey.currentState?.show();
  }

  Future<void> _triggerRefreshFromHeader() => scrollToTopAndRefresh();

  void _replaceFeedPost(ForumPostCard nextPost) {
    List<ForumPostCard> replace(List<ForumPostCard> source) {
      return source
          .map((item) => item.postId == nextPost.postId ? nextPost : item)
          .toList(growable: false);
    }

    setState(() {
      _exploreFeed.items = replace(_exploreFeed.items);
      _followingFeed.items = replace(_followingFeed.items);
    });
  }

  Future<void> _toggleFeedPostLike(ForumPostCard post) async {
    final next = !post.isLiked;
    final updated = post.copyWith(
      isLiked: next,
      likeCount: next
          ? post.likeCount + 1
          : (post.likeCount - 1).clamp(0, 1 << 30),
    );
    _replaceFeedPost(updated);
    try {
      await _service.toggleLike(
        objectType: 'POST',
        objectId: post.postId,
        liked: post.isLiked,
      );
    } catch (error) {
      if (!mounted) return;
      _replaceFeedPost(post);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  void _switchTab(int index) {
    if (_tabIndex == index) return;
    _tabController.animateTo(index);
  }

  void _openUploadPlan() {
    Get.to(() => const ForumPublishPage());
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 4),
          GestureDetector(
            onTap: _triggerRefreshFromHeader,
            behavior: HitTestBehavior.opaque,
            child: Text(
              'Space',
              style: TextStyle(
                fontSize: 22,
                height: 1.15,
                fontWeight: FontWeight.w600,
                color: AppColor.textPrimary,
              ),
            ),
          ),
          SizedBox(height: 14),
          Container(
            height: 34,
            padding: EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColor.specInputFill,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/images/post_search_icon.svg',
                  width: 22,
                  height: 22,
                ),
                SizedBox(width: 6),
                Expanded(
                  child: TextField(
                    textAlignVertical: TextAlignVertical.center,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Search topics you\'re interested in',
                      hintStyle: TextStyle(
                        fontSize: 14,
                        color: AppColor.textMuted,
                      ),
                      isCollapsed: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: TextStyle(fontSize: 14, color: AppColor.textPrimary),
                    onSubmitted: (value) {
                      if (value.trim().isNotEmpty) {
                        Get.to(
                          () => ForumSearchPage(initialKeyword: value.trim()),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          if (_loadingBanners)
            SizedBox(
              height: 188,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (_bannerError != null && _banners.isEmpty)
            const ForumSectionEmpty(
              message: 'Unable to load banners',
              padding: EdgeInsets.symmetric(vertical: 32),
            )
          else
            _ForumBannerGrid(banners: _banners),
          SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildPinnedTabBar({required bool pinned}) {
    return Container(
      padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: AppColor.pageBackground,
        border: pinned
            ? Border(
                bottom: BorderSide(color: AppColor.border, width: 0.5),
              )
            : null,
      ),
      child: SizedBox(
        height: 28,
        child: Row(
          children: [
            _ForumTopTab(
              label: 'Following',
              selected: _tabIndex == 0,
              onTap: () => _switchTab(0),
            ),
            SizedBox(width: 22),
            _ForumTopTab(
              label: 'Explore',
              selected: _tabIndex == 1,
              onTap: () => _switchTab(1),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFeedSliversFor(int tabIndex) {
    final feed = _feedForTab(tabIndex);
    if (feed.items.isEmpty && feed.loading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ];
    }
    if (feed.items.isEmpty && feed.error != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    feed.error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColor.textSecondary,
                    ),
                  ),
                  SizedBox(height: 14),
                  GestureDetector(
                    onTap: () {
                      if (_tabIndex != tabIndex) {
                        _switchTab(tabIndex);
                      }
                      unawaited(_loadActiveFeed(refresh: true));
                    },
                    child: Container(
                      height: 34,
                      padding: EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        color: AppColor.mainColor,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Retry',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }
    if (feed.items.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: ForumSectionEmpty(message: 'No posts yet'),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(5, 6, 5, 96),
        sliver: SliverMasonryGrid.count(
          crossAxisCount: 2,
          mainAxisSpacing: 5,
          crossAxisSpacing: 5,
          childCount: feed.items.length + (feed.loading ? 2 : 0),
          itemBuilder: (context, index) {
            if (index >= feed.items.length) {
              return Container(
                height: 120,
                decoration: BoxDecoration(
                  color: AppColor.surfaceSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
              );
            }
            final post = feed.items[index];
            return ForumPostCardTile(
              post: post,
              onAuthorTap: () {
                if (post.authorId.isEmpty) return;
                Get.to(() => ForumUserProfilePage(userId: post.authorId));
              },
              onLikeTap: () => _toggleFeedPostLike(post),
              onTap: () async {
                final result = await openForumPost(post);
                if (!mounted) return;
                if (isContentDeletedResult(result)) {
                  unawaited(_loadActiveFeed(refresh: true));
                }
              },
            );
          },
        ),
      ),
    ];
  }

  Widget _buildFeedTab(int tabIndex) {
    return Builder(
      builder: (context) {
        final overlapHandle =
            NestedScrollView.sliverOverlapAbsorberHandleFor(context);
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) =>
              _onFeedScrollNotification(notification, tabIndex),
          child: ColoredBox(
            color: AppColor.pageBackground,
            child: CustomScrollView(
              key: PageStorageKey<String>('forum_feed_$tabIndex'),
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                SliverOverlapInjector(handle: overlapHandle),
                ..._buildFeedSliversFor(tabIndex),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: _buildUploadPlanFab(),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          key: _refreshIndicatorKey,
          onRefresh: _onRefresh,
          child: NestedScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              final overlapHandle =
                  NestedScrollView.sliverOverlapAbsorberHandleFor(context);
              return [
                SliverToBoxAdapter(child: _buildHeader()),
                SliverOverlapAbsorber(
                  handle: overlapHandle,
                  sliver: SliverPersistentHeader(
                    pinned: true,
                    delegate: _ForumPinnedTabBarDelegate(
                      extent: _pinnedTabBarExtent,
                      pinned: innerBoxIsScrolled,
                      child: _buildPinnedTabBar(pinned: innerBoxIsScrolled),
                    ),
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildFeedTab(0),
                _buildFeedTab(1),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadPlanFab() {
    return Padding(
      padding: const EdgeInsets.only(right: 4, bottom: 4),
      child: GestureDetector(
        onTap: _openUploadPlan,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 50,
          height: 50,
          child: SvgPicture.asset(
            'assets/images/forum/forum_upload_plan_fab.svg',
            width: 50,
            height: 50,
          ),
        ),
      ),
    );
  }
}

class _ForumBounceTap extends StatefulWidget {
  const _ForumBounceTap({
    required this.onTap,
    required this.child,
  });

  final VoidCallback? onTap;
  final Widget child;

  @override
  State<_ForumBounceTap> createState() => _ForumBounceTapState();
}

class _ForumBounceTapState extends State<_ForumBounceTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 1.22)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.22, end: 1)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 55,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    final onTap = widget.onTap;
    if (onTap == null) {
      return;
    }
    onTap();
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap == null ? null : _handleTap,
      behavior: HitTestBehavior.opaque,
      child: ScaleTransition(
        scale: _scale,
        child: widget.child,
      ),
    );
  }
}

class ForumDetailPage extends StatefulWidget {
  const ForumDetailPage({
    super.key,
    required this.postId,
    this.initialPost,
    this.initialMediaIndex = 0,
    this.initialVideoPosition = Duration.zero,
  });

  final String postId;
  final ForumPostCard? initialPost;
  final int initialMediaIndex;
  final Duration initialVideoPosition;

  @override
  State<ForumDetailPage> createState() => _ForumDetailPageState();
}

enum _ForumDetailSection { comments, likes, saves, reposts }

class _ForumDetailPageState extends State<ForumDetailPage> {
  static const int _replyPreviewLimit = 2;

  final ScrollController _scrollController = ScrollController();
  final ForumApiService _service = ForumApiService.instance;

  ForumPostCard? _post;
  VideoPlayerController? _inlineVideoController;
  bool _loading = true;
  String? _error;

  List<ForumComment> _comments = const [];
  bool _commentsLoading = true;
  String? _commentsError;
  final Set<String> _expandedReplyCommentIds = <String>{};
  final Set<String> _loadingReplyCommentIds = <String>{};

  String? _replyToCommentId;
  String? _replyToName;
  late int _mediaPageIndex;
  final Map<int, double> _resolvedMediaHeights = <int, double>{};
  Duration? _pendingInlineVideoPosition;
  _ForumDetailSection _section = _ForumDetailSection.comments;
  bool _shareLoading = false;
  final _likesBundle = _ForumUserBundle();
  final _savesBundle = _ForumUserBundle();
  final _repostsBundle = _ForumUserBundle();

  bool _isCurrentPostAuthor(ForumPostCard? post) {
    if (post == null) return false;
    return _forumIsCurrentPostAuthor(post);
  }

  ForumPostCard _mergePostDetail(
    ForumPostCard detail, {
    bool? isFollowed,
    ForumPostCard? commentTreeMeta,
  }) {
    final previous = _post ?? widget.initialPost;
    final previousAuthorId = previous?.authorId.trim() ?? '';
    final shouldKeepPreviousAuthor =
        previousAuthorId.isNotEmpty &&
        detail.authorId.trim() != previousAuthorId;
    final fallbackShareCount = commentTreeMeta != null
        ? commentTreeMeta.shareCount
        : detail.shareCount > 0
        ? detail.shareCount
        : previous?.shareCount ?? detail.shareCount;
    final treeCollectCount = commentTreeMeta?.collectCount ?? 0;
    final fallbackCollectCount = treeCollectCount > 0
        ? treeCollectCount
        : detail.collectCount > 0
        ? detail.collectCount
        : previous?.collectCount ?? 0;
    final treeCommentCount = commentTreeMeta?.commentCount ?? 0;
    final fallbackCommentCount = treeCommentCount > 0
        ? treeCommentCount
        : detail.commentCount > 0
        ? detail.commentCount
        : previous?.commentCount ?? 0;
    final treeLikeCount = commentTreeMeta?.likeCount ?? 0;
    final fallbackLikeCount = treeLikeCount > 0
        ? treeLikeCount
        : detail.likeCount > 0
        ? detail.likeCount
        : previous?.likeCount ?? 0;
    final fallbackTitle = detail.title.isNotEmpty
        ? detail.title
        : previous?.title ?? '';
    final fallbackContentType = detail.contentType.isNotEmpty
        ? detail.contentType
        : previous?.contentType ?? '';
    final fallbackLink = detail.link.isNotEmpty
        ? detail.link
        : previous?.link ?? '';
    return detail.copyWith(
      authorId: shouldKeepPreviousAuthor ? previous?.authorId : null,
      authorName: shouldKeepPreviousAuthor ? previous?.authorName : null,
      authorAvatar: shouldKeepPreviousAuthor ? previous?.authorAvatar : null,
      authorLevelNo: shouldKeepPreviousAuthor ? previous?.authorLevelNo : null,
      authorTierIconUrl: shouldKeepPreviousAuthor
          ? previous?.authorTierIconUrl
          : null,
      title: fallbackTitle,
      contentType: fallbackContentType,
      link: fallbackLink,
      collectCount: fallbackCollectCount,
      commentCount: fallbackCommentCount,
      likeCount: fallbackLikeCount,
      shareCount: fallbackShareCount,
      isFollowed: isFollowed ?? detail.isFollowed,
      isMine: shouldKeepPreviousAuthor ? previous?.isMine : null,
    );
  }

  @override
  void initState() {
    super.initState();
    _post = widget.initialPost;
    _mediaPageIndex = widget.initialMediaIndex < 0
        ? 0
        : widget.initialMediaIndex;
    _pendingInlineVideoPosition = widget.initialVideoPosition > Duration.zero
        ? widget.initialVideoPosition
        : null;
    _loadPage();
    // 上报帖子浏览记录
    unawaited(
      _service.reportBrowse(entityId: widget.postId, entityType: 'POST'),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _inlineVideoController?.dispose();
    super.dispose();
  }

  void _showCenterToast(String message) {
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: IgnorePointer(
          child: SafeArea(
            child: Align(
              alignment: const Alignment(0, -0.12),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(entry);
    Future.delayed(const Duration(milliseconds: 1200), () {
      entry.remove();
    });
  }

  double _detailMediaHeight({
    required ForumMedia media,
    required int index,
    required double screenWidth,
  }) {
    if (media.isVideo) return screenWidth / media.aspectRatio;
    return _resolvedMediaHeights[index] ?? screenWidth / media.aspectRatio;
  }

  void _onDetailMediaHeightResolved(int index, double height) {
    final cached = _resolvedMediaHeights[index];
    if (cached != null && (cached - height).abs() < 0.5) return;
    _resolvedMediaHeights[index] = height;
    if (!mounted || index != _mediaPageIndex) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || index != _mediaPageIndex) return;
      setState(() {});
    });
  }

  Future<void> _loadPage() async {
    setState(() {
      _loading = true;
      _error = null;
      _commentsLoading = true;
      _commentsError = null;
      _expandedReplyCommentIds.clear();
      _loadingReplyCommentIds.clear();
      _resolvedMediaHeights.clear();
    });
    try {
      final results = await Future.wait<dynamic>([
        _service.fetchPostDetail(widget.postId),
        _service.fetchCommentTree(postId: widget.postId),
      ]);
      final fetchedPost = results[0] as ForumPostCard;
      final comments = results[1] as ForumCommentPage;
      final post = _mergePostDetail(
        fetchedPost,
        commentTreeMeta: comments.postMeta,
      );
      ForumUserRelationState? relation;
      if (!post.isMine && post.authorId.isNotEmpty) {
        try {
          relation = await _service.fetchRelationState(post.authorId);
        } catch (_) {
          relation = null;
        }
      }
      if (!mounted) return;
      setState(() {
        _post = _mergePostDetail(
          fetchedPost,
          isFollowed: relation?.isFollowed,
          commentTreeMeta: comments.postMeta,
        );
        _comments = comments.list;
        _loading = false;
        _commentsLoading = false;
      });
      unawaited(_syncInlineVideoPlayer());
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
        _commentsLoading = false;
        _commentsError = error.toString();
      });
    }
  }

  Future<void> _disposeInlineVideoController() async {
    final controller = _inlineVideoController;
    _inlineVideoController = null;
    if (controller != null) {
      await controller.dispose();
    }
  }

  Future<void> _syncInlineVideoPlayer() async {
    final post = _post;
    final mediaList = post?.displayMedia ?? const <ForumMedia>[];
    if (mediaList.isEmpty) {
      await _disposeInlineVideoController();
      if (mounted) setState(() {});
      return;
    }

    final currentIndex = _mediaPageIndex.clamp(0, mediaList.length - 1);
    final media = mediaList[currentIndex];
    if (!media.isVideo || media.url.trim().isEmpty) {
      await _disposeInlineVideoController();
      if (mounted) setState(() {});
      return;
    }

    final currentController = _inlineVideoController;
    if (currentController != null &&
        currentController.dataSource == media.url &&
        currentController.value.isInitialized) {
      final pendingPosition = _pendingInlineVideoPosition;
      if (pendingPosition != null && pendingPosition > Duration.zero) {
        final safePosition = pendingPosition > currentController.value.duration
            ? currentController.value.duration
            : pendingPosition;
        await currentController.seekTo(safePosition);
        _pendingInlineVideoPosition = null;
      }
      if (!currentController.value.isPlaying) {
        await currentController.play();
      }
      return;
    }

    await _disposeInlineVideoController();
    final controller = VideoPlayerController.networkUrl(Uri.parse(media.url));
    try {
      await controller.initialize();
      final pendingPosition = _pendingInlineVideoPosition;
      if (pendingPosition != null && pendingPosition > Duration.zero) {
        final safePosition = pendingPosition > controller.value.duration
            ? controller.value.duration
            : pendingPosition;
        await controller.seekTo(safePosition);
        _pendingInlineVideoPosition = null;
      }
      await controller.setLooping(true);
      await controller.play();
    } catch (_) {
      await controller.dispose();
      return;
    }
    if (!mounted) {
      await controller.dispose();
      return;
    }
    setState(() {
      _inlineVideoController = controller;
    });
  }

  Future<void> _openVideoViewerFromDetail(
    ForumPostCard post,
    ForumMedia media,
  ) async {
    final inlineController = _inlineVideoController;
    final initialPosition = inlineController?.value.position ?? Duration.zero;
    await inlineController?.pause();
    final updatedPost = await Get.to<Object?>(
      () => ForumVideoViewerPage(
        post: post,
        media: media,
        initialPosition: initialPosition,
      ),
    );
    if (!mounted) return;
    if (isContentDeletedResult(updatedPost)) {
      Get.back(result: kContentDeleted);
      return;
    }
    if (updatedPost is ForumPostCard) {
      setState(() {
        _post = _mergePostDetail(
          updatedPost,
          isFollowed: updatedPost.isFollowed,
        );
      });
    } else {
      // 手势返回时 result 为 null，重新加载帖子详情以同步状态
      try {
        final refreshed = await _service.fetchPostDetail(post.postId);
        if (mounted) {
          setState(() {
            _post = _mergePostDetail(
              refreshed,
              isFollowed: refreshed.isFollowed,
            );
          });
        }
      } catch (_) {}
    }
    await _syncInlineVideoPlayer();
  }

  Future<void> _toggleFollow() async {
    final post = _post;
    if (post == null || post.authorId.isEmpty || post.isMine) return;
    final nextFollow = !post.isFollowed;
    Object? requestError;
    setState(() {
      _post = post.copyWith(isFollowed: nextFollow);
    });
    try {
      if (nextFollow) {
        await _service.followUser(post.authorId);
      } else {
        await _service.unfollowUser(post.authorId);
      }
    } catch (error) {
      requestError = error;
    }

    ForumUserRelationState? relation;
    try {
      relation = await _service.fetchRelationState(post.authorId);
    } catch (_) {
      relation = null;
    }

    if (!mounted) return;
    if (relation != null) {
      setState(() {
        _post = post.copyWith(isFollowed: relation!.isFollowed);
      });
      return;
    }

    setState(() {
      _post = post;
    });
    if (requestError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(requestError.toString())));
    }
  }

  Future<void> _togglePostLike() async {
    final post = _post;
    if (post == null) return;
    final next = !post.isLiked;
    setState(() {
      _post = post.copyWith(
        isLiked: next,
        likeCount: next
            ? post.likeCount + 1
            : (post.likeCount - 1).clamp(0, 1 << 30),
      );
    });
    try {
      await _service.toggleLike(
        objectType: 'POST',
        objectId: post.postId,
        liked: post.isLiked,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _post = post;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _toggleCollect() async {
    final post = _post;
    if (post == null) return;
    final next = !post.isCollected;
    setState(() {
      _post = post.copyWith(
        isCollected: next,
        collectCount: next
            ? post.collectCount + 1
            : (post.collectCount - 1).clamp(0, 1 << 30),
      );
    });
    try {
      await _service.toggleCollect(
        postId: post.postId,
        collected: post.isCollected,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _post = post;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _toggleCommentLike(ForumComment comment) async {
    final next = !comment.isLiked;
    setState(() {
      _comments = _comments
          .map((item) => _replaceCommentLike(item, comment.commentId, next))
          .toList(growable: false);
    });
    try {
      await _service.toggleLike(
        objectType: 'COMMENT',
        objectId: comment.commentId,
        liked: comment.isLiked,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _comments = _comments
            .map(
              (item) =>
                  _replaceCommentLike(item, comment.commentId, comment.isLiked),
            )
            .toList(growable: false);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  ForumComment _replaceCommentLike(
    ForumComment item,
    String targetId,
    bool liked,
  ) {
    if (item.commentId == targetId) {
      return item.copyWith(
        isLiked: liked,
        likeCount: liked
            ? item.likeCount + 1
            : (item.likeCount - 1).clamp(0, 1 << 30),
      );
    }
    if (item.previewReplies.isEmpty) return item;
    return item.copyWith(
      previewReplies: item.previewReplies
          .map((reply) => _replaceCommentLike(reply, targetId, liked))
          .toList(growable: false),
    );
  }

  Future<void> _loadMoreReplies(ForumComment comment) async {
    if (_loadingReplyCommentIds.contains(comment.commentId)) return;

    final loadedReplyCount = comment.previewReplies.length;
    final totalReplyCount = _effectiveReplyCount(comment);
    final shouldExpandOnly =
        !comment.hasMoreReplies || loadedReplyCount >= totalReplyCount;
    if (shouldExpandOnly) {
      setState(() {
        _expandedReplyCommentIds.add(comment.commentId);
      });
      return;
    }

    setState(() {
      _loadingReplyCommentIds.add(comment.commentId);
    });
    try {
      final remainingReplyCount = totalReplyCount - loadedReplyCount;
      final page = await _service.fetchCommentReplies(
        commentId: comment.commentId,
        size: remainingReplyCount > 0 ? remainingReplyCount : 10,
        excludeIds: comment.previewReplies.map((e) => e.commentId).toList(),
      );
      if (!mounted) return;
      setState(() {
        _expandedReplyCommentIds.add(comment.commentId);
        _loadingReplyCommentIds.remove(comment.commentId);
        _comments = _comments
            .map((item) {
              if (item.commentId != comment.commentId) return item;
              final mergedReplies = <ForumComment>[
                ...item.previewReplies,
                ...page.list.where(
                  (reply) => item.previewReplies.every(
                    (existing) => existing.commentId != reply.commentId,
                  ),
                ),
              ];
              final nextReplyCount =
                  _effectiveReplyCount(item) > mergedReplies.length
                  ? _effectiveReplyCount(item)
                  : mergedReplies.length;
              return item.copyWith(
                previewReplies: mergedReplies,
                replyCount: nextReplyCount,
                hasMoreReplies:
                    page.hasMore && mergedReplies.length < nextReplyCount,
              );
            })
            .toList(growable: false);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingReplyCommentIds.remove(comment.commentId);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _submitComment({
    required String content,
    List<XFile> imageFiles = const [],
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty && imageFiles.isEmpty) return;

    final mediaList = <ForumMedia>[];
    for (final item in imageFiles) {
      final metrics = await _readForumImageRequestMetrics(item.path);
      final url = await _service.uploadForumImage(item.path);
      mediaList.add(
        ForumMedia(
          type: 'IMAGE',
          url: url,
          thumbUrl: url,
          ratioWidth: metrics.ratioWidth,
          ratioHeight: metrics.ratioHeight,
          durationSeconds: 0,
          width: metrics.width,
          height: metrics.height,
        ),
      );
    }

    await _service.createComment(
      postId: widget.postId,
      parentId: _replyToCommentId,
      content: trimmed,
      mediaList: mediaList,
    );

    final results = await Future.wait<dynamic>([
      _service.fetchPostDetail(widget.postId),
      _service.fetchCommentTree(postId: widget.postId),
    ]);
    if (!mounted) return;

    final latestPost = results[0] as ForumPostCard;
    final latestComments = results[1] as ForumCommentPage;
    setState(() {
      _post = _mergePostDetail(
        latestPost,
        isFollowed: _post?.isFollowed ?? latestPost.isFollowed,
        commentTreeMeta: latestComments.postMeta,
      );
      _comments = latestComments.list;
      _expandedReplyCommentIds.clear();
      _loadingReplyCommentIds.clear();
      _replyToCommentId = null;
      _replyToName = null;
    });
  }

  Future<void> _showShareSheet() async {
    final post = _post;
    if (post == null) return;
    if (_shareLoading) return;
    setState(() {
      _shareLoading = true;
    });
    List<ForumMentionUser> contacts = const [];
    try {
      contacts = await _service.fetchRecentInteractionFriends(limit: 8);
    } catch (_) {
      try {
        contacts = await _service.searchMentions('');
      } catch (_) {
        contacts = const [];
      }
    }
    if (!mounted) return;
    setState(() {
      _shareLoading = false;
    });
    await AppBottomSheet.show<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      barrierColor: AppColor.overlay,
      builder: (sheetContext) {
        final navigator = Navigator.of(sheetContext);
        final recentFriends = contacts.take(5).toList(growable: false);
        return _ForumShareSheet(
          post: post,
          recentFriends: recentFriends,
          onFriendsTap: () async {
            navigator.pop();
            await _showFriendsShareSheet(post);
          },
          onRecentFriendTap: (friend) async {
            navigator.pop();
            await _sharePostToFriend(post, friend);
          },
          onFacebookTap: () async {
            await _service.recordShare(postId: post.postId, type: 'facebook');
            if (!mounted) return;
            navigator.pop();
          },
          onPinterestTap: () async {
            await _service.recordShare(postId: post.postId, type: 'pinterest');
            if (!mounted) return;
            navigator.pop();
          },
          onXTap: () async {
            await _service.recordShare(postId: post.postId, type: 'x');
            if (!mounted) return;
            navigator.pop();
          },
          onCopyLinkTap: () async {
            final result = await ClipboardUtil.copyText(
              post.resolvedShareLink,
              context: context,
            );
            if (!mounted) return;
            if (result == ClipboardCopyResult.success) {
              navigator.pop();
              _showCenterToast('Link copied');
            } else if (result == ClipboardCopyResult.empty) {
              _showCenterToast('No link to copy');
            }
          },
          onReportTap: _isCurrentPostAuthor(post)
              ? null
              : () {
                  navigator.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Report submitted')),
                  );
                },
          onMoreTap: () async {
            final result = await ClipboardUtil.copyText(
              post.resolvedShareLink,
              context: context,
            );
            if (!mounted) return;
            if (result == ClipboardCopyResult.success) {
              await _service.recordShare(postId: post.postId, type: 'more');
              if (!mounted) return;
              navigator.pop();
              _showCenterToast('Link copied');
            } else if (result == ClipboardCopyResult.empty) {
              _showCenterToast('No link to copy');
            }
          },
          onEditTap: _forumIsCurrentPostAuthor(post)
              ? () async {
                  navigator.pop();
                  final refreshed = await _forumNavigateToPostEditor(post);
                  if (!mounted || refreshed != true) return;
                  await _loadPage();
                }
              : null,
          onDeleteTap: _forumIsCurrentPostAuthor(post)
              ? () async {
                  final shouldDelete =
                      await _forumShowDeletePostConfirmDialog(context);
                  if (shouldDelete != true) return;
                  await _service.deletePost(post.postId);
                  if (!mounted) return;
                  await _forumFinishPostDeleted(context, navigator);
                }
              : null,
        );
      },
    );
  }

  Future<void> _showFriendsShareSheet(ForumPostCard post) async {
    await AppBottomSheet.show<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColor.overlay,
      builder: (sheetContext) {
        final navigator = Navigator.of(sheetContext);
        return _ForumFriendsShareSheet(
          service: _service,
          onSelect: (friend) async {
            navigator.pop();
            await _sharePostToFriend(post, friend);
          },
        );
      },
    );
  }

  /// 分享帖子给好友：创建/获取会话 → 发送帖子卡片消息
  Future<void> _sharePostToFriend(
    ForumPostCard post,
    ForumMentionUser friend,
  ) async {
    try {
      final peerId = int.tryParse(friend.userId);
      if (peerId == null) return;
      // 发送帖子卡片消息给好友（msgType=6 论坛帖子卡片）
      await MessageApiService.instance.sendShareMessage(
        targetConsumerId: peerId,
        msgType: 6,
        refId: post.postId,
      );
      if (mounted) {
        Get.snackbar('Success', 'Shared to ${friend.displayName}');
      }
    } catch (e) {
      if (mounted) {
        Get.snackbar('Error', e.toString());
      }
    }
  }

  Widget _buildMedia() {
    final post = _post;
    final mediaList = post?.displayMedia ?? const <ForumMedia>[];
    if (mediaList.isEmpty) {
      return Container(height: 197, color: AppColor.placeholder);
    }

    final currentIndex = _mediaPageIndex.clamp(0, mediaList.length - 1);
    final media = mediaList[currentIndex];
    final screenWidth = Get.width;
    final height = _detailMediaHeight(
      media: media,
      index: currentIndex,
      screenWidth: screenWidth,
    );

    return Column(
      children: [
        SizedBox(
          height: height,
          width: double.infinity,
          child: GestureDetector(
            onTap: () async {
              if (post == null) return;
              if (media.isVideo) {
                await _openVideoViewerFromDetail(post, media);
              } else {
                ForumImageViewerPage.open(
                  context: context,
                  mediaList: mediaList,
                  initialIndex: currentIndex,
                );
              }
            },
            child: PageView.builder(
              itemCount: mediaList.length,
              onPageChanged: (index) {
                setState(() {
                  _mediaPageIndex = index;
                });
                unawaited(_syncInlineVideoPlayer());
              },
              itemBuilder: (context, index) {
                final item = mediaList[index];
                final detailImageUrl = item.preferredImageUrl;
                final itemHeight = _detailMediaHeight(
                  media: item,
                  index: index,
                  screenWidth: screenWidth,
                );
                final inlineController = _inlineVideoController;
                final showInlineVideo =
                    item.isVideo &&
                    index == currentIndex &&
                    inlineController != null &&
                    inlineController.value.isInitialized;
                return Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    if (showInlineVideo)
                      SizedBox(
                        width: screenWidth,
                        height: itemHeight,
                        child: FittedBox(
                          fit: BoxFit.fitWidth,
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            width: inlineController.value.size.width,
                            height: inlineController.value.size.height,
                            child: VideoPlayer(inlineController),
                          ),
                        ),
                      )
                    else
                      _ForumFullscreenImage(
                        imageUrl: detailImageUrl,
                        screenWidth: screenWidth,
                        fallbackHeight: itemHeight,
                        onHeightResolved: item.isVideo
                            ? null
                            : (resolvedHeight) => _onDetailMediaHeightResolved(
                                index,
                                resolvedHeight,
                              ),
                      ),
                    if (item.isVideo &&
                        (!showInlineVideo || !inlineController.value.isPlaying))
                      SizedBox(
                        width: screenWidth,
                        height: itemHeight,
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/images/forum/forum_video_play.svg',
                            width: 50,
                            height: 50,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        if (mediaList.length > 1)
          Padding(
            padding: EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(mediaList.length, (index) {
                return Container(
                  width: 5,
                  height: 5,
                  margin: EdgeInsets.only(left: index == 0 ? 0 : 5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index == _mediaPageIndex
                        ? AppColor.mainColor
                        : AppColor.border,
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildTopBar() {
    final post = _post;
    return Container(
      color: AppColor.surface,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 54,
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              // 返回按钮
              GestureDetector(
                onTap: Get.back,
                behavior: HitTestBehavior.opaque,
                child: const SizedBox(
                  width: 24,
                  height: 24,
                  child: AppBackIcon(),
                ),
              ),
              SizedBox(width: 12),
              // 作者头像 + 名字 + 等级
              if (post != null)
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (post.authorId.trim().isEmpty) return;
                      Get.to(() => ForumUserProfilePage(userId: post.authorId));
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      children: [
                        ClipOval(
                          child: ForumNetworkImage(
                            imageUrl: post.authorAvatar,
                            width: 34,
                            height: 34,
                            radius: 17,
                          ),
                        ),
                        SizedBox(width: 8),
                        Flexible(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      post.authorName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColor.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (post.authorLevelNo > 0) ...[
                                    SizedBox(width: 4),
                                    GestureDetector(
                                      onTap: () {
                                        Get.to(
                                          () => const ForumLevelSystemPage(),
                                        );
                                      },
                                      behavior: HitTestBehavior.opaque,
                                      child: _ForumLevelBadge(
                                        level: post.authorLevelNo,
                                        tierIconUrl: post.authorTierIconUrl,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                const Spacer(),
              // 关注按钮
              if (post != null && !_isCurrentPostAuthor(post))
                GestureDetector(
                  onTap: _toggleFollow,
                  child: Container(
                    height: 26,
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: post.isFollowed
                          ? Colors.white
                          : AppColor.mainColor,
                      borderRadius: BorderRadius.circular(13),
                      border: post.isFollowed
                          ? Border.all(color: AppColor.border)
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      post.isFollowed ? 'Following' : 'Follow',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: post.isFollowed
                            ? const Color(0xFF333333)
                            : Colors.white,
                      ),
                    ),
                  ),
                ),
              SizedBox(width: 12),
              // 更多按钮
              GestureDetector(
                onTap: _shareLoading ? null : _showShareSheet,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: _shareLoading
                      ? Padding(
                          padding: EdgeInsets.all(4),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const _ForumSvgIcon(
                          'assets/images/figma_sync/forum_detail_more.svg',
                          size: 24,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final post = _post;
    if (post == null) return const SizedBox.shrink();
    return Container(
      color: AppColor.surface,
      padding: EdgeInsets.fromLTRB(22, 24, 22, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 正文内容（Figma: fs=16, #333333）
          if (post.content.isNotEmpty)
            ForumRichText(
              text: post.content,
              style: TextStyle(
                fontSize: 16,
                height: 1.45,
                color: AppColor.textPrimary,
              ),
              onTopicTap: (topic) {
                Get.to(() => ForumSearchPage(initialKeyword: topic));
              },
              onMentionTap: (userId) {
                Get.to(() => ForumUserProfilePage(userId: userId));
              },
            ),
          // 话题标签（Figma: 白色背景圆角badge, #333333 文字, fs=12）
          // if (post.hashtags.isNotEmpty || post.topics.isNotEmpty)
          //   Padding(
          //     padding: EdgeInsets.only(top: 12),
          //     child: Wrap(
          //       spacing: 8,
          //       runSpacing: 8,
          //       children: [
          //         ...post.hashtags.map(
          //           (topic) => GestureDetector(
          //             onTap: () {
          //               Get.to(
          //                 () => ForumSearchPage(
          //                   initialKeyword: topic.displayName,
          //                 ),
          //               );
          //             },
          //             child: _ForumTopicChip(label: '#${topic.displayName}'),
          //           ),
          //         ),
          //         ...post.topics
          //             .where((topic) => topic.displayName.isNotEmpty)
          //             .map(
          //               (topic) => GestureDetector(
          //                 onTap: () {
          //                   Get.to(
          //                     () => ForumSearchPage(
          //                       initialKeyword: topic.displayName,
          //                     ),
          //                   );
          //                 },
          //                 child: _ForumTopicChip(label: topic.displayName),
          //               ),
          //             ),
          //       ],
          //     ),
          //   ),
          // 发布时间（Figma: fs=12, fw=510, #777777）
          Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text(
              post.createdAt,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColor.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTabs() {
    final post = _post;
    if (post == null) return const SizedBox.shrink();
    return Container(
      color: AppColor.surface,
      child: Column(
        children: [
          Stack(
            children: [
              // 底部分割线
              Positioned(
                left: 12,
                right: 12,
                bottom: 0,
                child: Divider(height: 1, color: AppColor.divider),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: SizedBox(
                  height: 20,
                  child: Row(
                    children: [
                      _ForumDetailTab(
                        label:
                            'Comments ${post.commentCount > 0 ? post.commentCount : ''}',
                        selected: _section == _ForumDetailSection.comments,
                        onTap: () =>
                            _selectSection(_ForumDetailSection.comments),
                      ),
                      SizedBox(width: 16),
                      _ForumDetailTab(
                        label: 'Likes ${post.likeCount}',
                        selected: _section == _ForumDetailSection.likes,
                        onTap: () => _selectSection(_ForumDetailSection.likes),
                      ),
                      SizedBox(width: 16),
                      _ForumDetailTab(
                        label: 'Saves ${post.collectCount}',
                        selected: _section == _ForumDetailSection.saves,
                        onTap: () => _selectSection(_ForumDetailSection.saves),
                      ),
                      SizedBox(width: 16),
                      _ForumDetailTab(
                        label: 'Repost ${post.shareCount}',
                        selected: _section == _ForumDetailSection.reposts,
                        onTap: () =>
                            _selectSection(_ForumDetailSection.reposts),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _selectSection(_ForumDetailSection section) {
    if (_section == section) return;
    setState(() {
      _section = section;
    });
    if (section != _ForumDetailSection.comments) {
      unawaited(_loadUserSection(section, refresh: true));
    }
  }

  _ForumUserBundle _bundleForSection(_ForumDetailSection section) {
    switch (section) {
      case _ForumDetailSection.likes:
        return _likesBundle;
      case _ForumDetailSection.saves:
        return _savesBundle;
      case _ForumDetailSection.reposts:
        return _repostsBundle;
      case _ForumDetailSection.comments:
        return _likesBundle;
    }
  }

  Future<void> _loadUserSection(
    _ForumDetailSection section, {
    bool refresh = false,
  }) async {
    final post = _post;
    if (post == null) return;
    final bundle = _bundleForSection(section);
    if (bundle.loading && !refresh) return;
    if (!refresh && !bundle.hasMore) return;
    setState(() {
      bundle.loading = true;
      if (refresh) bundle.error = null;
    });
    try {
      final page = switch (section) {
        _ForumDetailSection.likes => await _service.fetchLikeUsers(
          postId: post.postId,
          cursor: refresh ? '' : bundle.cursor,
        ),
        _ForumDetailSection.saves => await _service.fetchCollectUsers(
          postId: post.postId,
          cursor: refresh ? '' : bundle.cursor,
        ),
        _ForumDetailSection.reposts => await _service.fetchRepostUsers(
          postId: post.postId,
          cursor: refresh ? '' : bundle.cursor,
        ),
        _ForumDetailSection.comments => const ForumMemberPage(
          nextCursor: '',
          hasMore: false,
          users: [],
        ),
      };
      if (!mounted) return;
      setState(() {
        bundle.loading = false;
        bundle.cursor = page.nextCursor;
        bundle.hasMore = page.hasMore;
        bundle.items = refresh ? page.users : [...bundle.items, ...page.users];
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        bundle.loading = false;
        bundle.error = error.toString();
      });
    }
  }

  Widget _buildUserSection(_ForumDetailSection section) {
    final bundle = _bundleForSection(section);
    if (bundle.loading && bundle.items.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (bundle.error != null && bundle.items.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Center(child: Text(bundle.error!)),
      );
    }
    if (bundle.items.isEmpty) {
      return const ForumSectionEmpty(
        message: 'No activity yet',
        padding: EdgeInsets.symmetric(vertical: 28),
      );
    }
    return Column(
      children: [
        for (var index = 0; index < bundle.items.length; index++) ...[
          _ForumDetailUserListRow(
            user: bundle.items[index],
            onTap: bundle.items[index].userId.isEmpty
                ? null
                : () => Get.to(
                    () => ForumUserProfilePage(
                      userId: bundle.items[index].userId,
                    ),
                  ),
          ),
          if (index < bundle.items.length - 1)
            Divider(
              height: 1,
              thickness: 1,
              indent: _ForumDetailUserListRow.dividerIndent,
              color: AppColor.divider,
            ),
        ],
        SizedBox(height: 96),
      ],
    );
  }

  Widget _buildCommentMediaList(ForumComment comment, {required bool isReply}) {
    if (comment.mediaList.isEmpty) return const SizedBox.shrink();
    final imageSize = isReply ? 72.0 : 88.0;
    return Padding(
      padding: EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final entry in comment.mediaList.asMap().entries)
            GestureDetector(
              onTap: () {
                ForumImageViewerPage.open(
                  context: context,
                  mediaList: comment.mediaList,
                  initialIndex: entry.key,
                );
              },
              child: ForumNetworkImage(
                imageUrl: entry.value.displayUrl,
                width: imageSize,
                height: imageSize,
                radius: 8,
              ),
            ),
        ],
      ),
    );
  }

  List<ForumComment> _visibleRepliesForComment(
    ForumComment comment, {
    required bool isReply,
  }) {
    if (isReply ||
        _expandedReplyCommentIds.contains(comment.commentId) ||
        comment.previewReplies.length <= _replyPreviewLimit) {
      return comment.previewReplies;
    }
    return comment.previewReplies
        .take(_replyPreviewLimit)
        .toList(growable: false);
  }

  int _effectiveReplyCount(ForumComment comment) {
    return comment.replyCount > comment.previewReplies.length
        ? comment.replyCount
        : comment.previewReplies.length;
  }

  int _countDisplayedReplies(List<ForumComment> replies) {
    if (replies.isEmpty) return 0;
    return replies.fold<int>(
      0,
      (total, reply) =>
          total + 1 + _countDisplayedReplies(reply.previewReplies),
    );
  }

  Widget _buildCommentItem(ForumComment comment, {bool isReply = false}) {
    final avatarSize = isReply ? 22.0 : 34.0;
    final visibleReplies = _visibleRepliesForComment(comment, isReply: isReply);
    final displayedReplyCount = _countDisplayedReplies(visibleReplies);
    final totalReplyCount = _effectiveReplyCount(comment);
    final remainingReplyCount = totalReplyCount > displayedReplyCount
        ? totalReplyCount - displayedReplyCount
        : 0;
    final hasCollapsedReplies =
        visibleReplies.length < comment.previewReplies.length;
    final canLoadMoreReplies =
        !isReply &&
        remainingReplyCount > 0 &&
        (comment.hasMoreReplies || hasCollapsedReplies);
    final isLoadingReplies = _loadingReplyCommentIds.contains(
      comment.commentId,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(isReply ? 56 : 12, isReply ? 12 : 16, 12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 头像
              GestureDetector(
                onTap: () {
                  if (comment.authorId.trim().isEmpty) return;
                  Get.to(() => ForumUserProfilePage(userId: comment.authorId));
                },
                child: ClipOval(
                  child: ForumNetworkImage(
                    imageUrl: comment.authorAvatar,
                    width: avatarSize,
                    height: avatarSize,
                    radius: avatarSize / 2,
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 作者名 (Figma: name #aaaaaa fs=14)
                    Text(
                      comment.authorName,
                      style: TextStyle(fontSize: 14, color: AppColor.textMuted),
                    ),
                    SizedBox(height: 8),
                    // 评论内容 (Figma: fs=13, #000000)
                    ForumRichText(
                      text: comment.content,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    _buildCommentMediaList(comment, isReply: isReply),
                    SizedBox(height: 8),
                    // 底部操作行: 时间 + Reply + 点赞 (Figma: time fs=11 #aaaaaa, reply fs=11 #666666)
                    Row(
                      children: [
                        if (comment.createdAt.isNotEmpty) ...[
                          Text(
                            comment.createdAt,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColor.textMuted,
                            ),
                          ),
                          SizedBox(width: 14),
                        ],
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _replyToCommentId = comment.commentId;
                              _replyToName = comment.authorName;
                            });
                            _showCommentInput();
                          },
                          child: Text(
                            'Reply',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColor.textSecondary,
                            ),
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => _toggleCommentLike(comment),
                          behavior: HitTestBehavior.opaque,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset(
                                comment.isLiked
                                    ? 'assets/images/figma_sync/forum_detail_like_filled.svg'
                                    : 'assets/images/figma_sync/forum_detail_like.svg',
                                width: 18,
                                height: 18,
                              ),
                              if (comment.likeCount > 0) ...[
                                SizedBox(width: 2),
                                Text(
                                  comment.likeCount.toString(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColor.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          // 子回复
          for (final reply in visibleReplies)
            _buildCommentItem(reply, isReply: true),
          if (canLoadMoreReplies)
            Padding(
              padding: EdgeInsets.only(left: 44, top: 8),
              child: GestureDetector(
                onTap: isLoadingReplies
                    ? null
                    : () => _loadMoreReplies(comment),
                child: Text(
                  isLoadingReplies
                      ? 'Loading replies...'
                      : 'View $remainingReplyCount more replies',
                  style: TextStyle(fontSize: 12, color: Color(0xFF1F6DCC)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildComments() {
    if (_commentsLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (_commentsError != null && _comments.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Text(
          _commentsError!,
          style: TextStyle(fontSize: 14, color: AppColor.textMuted),
        ),
      );
    }
    if (_comments.isEmpty) {
      return const ForumSectionEmpty(
        message: 'No comments yet',
        padding: EdgeInsets.symmetric(vertical: 28),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final comment in _comments) _buildCommentItem(comment),
        SizedBox(height: 96),
      ],
    );
  }

  Widget _buildDetailSection() {
    // 列表内容区：浅色纯白 / 暗黑模式 AppColor.surface；页面底色见 Scaffold
    return ColoredBox(
      color: AppColor.surface,
      child: Align(
        alignment: Alignment.topCenter,
        child: switch (_section) {
          _ForumDetailSection.comments => _buildComments(),
          _ForumDetailSection.likes =>
            _buildUserSection(_ForumDetailSection.likes),
          _ForumDetailSection.saves =>
            _buildUserSection(_ForumDetailSection.saves),
          _ForumDetailSection.reposts =>
            _buildUserSection(_ForumDetailSection.reposts),
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final post = _post;
    return Scaffold(
      backgroundColor: AppColor.specContentSurface,
      body: Column(
        children: [
          // 顶部导航栏
          _buildTopBar(),
          // 可滚动内容区域
          Expanded(
            child: Stack(
              children: [
                if (_loading && post == null)
                  Center(child: CircularProgressIndicator(strokeWidth: 2))
                else if (_error != null && post == null)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: Text(_error!),
                    ),
                  )
                else
                  CustomScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      // 帖子内容区（白色背景）
                      SliverToBoxAdapter(
                        child: Container(
                          color: AppColor.surface,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [_buildMedia()],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: _buildContent()),
                      SliverToBoxAdapter(child: _buildSectionTabs()),
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _buildDetailSection(),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          // 底部操作栏
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final post = _post;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColor.surface,
        boxShadow: _section == _ForumDetailSection.comments
            ? [
                BoxShadow(
                  color: AppColor.border,
                  blurRadius: 5.5,
                  offset: Offset(0, -1),
                ),
              ]
            : null,
      ),
      child: SafeArea(
        top: false,
        child: _section == _ForumDetailSection.comments
            ? _buildCommentTriggerBar(post)
            : _buildStatsActionBar(post),
      ),
    );
  }

  Widget _buildCommentTriggerBar(ForumPostCard? post) {
    return SizedBox(
      height: 52,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: _showCommentInput,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 34,
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColor.surfaceSoft,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Row(
                    children: [
                      _ForumSvgIcon(
                        'assets/images/forum/forum_comment_edit.svg',
                        size: 14,
                        color: AppColor.textSecondary,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _replyToName == null
                              ? 'Make a comment'
                              : 'Reply @$_replyToName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColor.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildCommentBarStat(
                  post: post,
                  count: post?.likeCount ?? 0,
                  onTap: _togglePostLike,
                  bounceOnTap: true,
                  alwaysShowCount: post != null,
                  iconBuilder: (p) => SvgPicture.asset(
                    p != null && p.isLiked
                        ? 'assets/images/figma_sync/forum_detail_like_filled.svg'
                        : 'assets/images/figma_sync/forum_detail_like.svg',
                    width: 24,
                    height: 24,
                  ),
                ),
                SizedBox(width: 12),
                _buildCommentBarStat(
                  post: post,
                  count: post?.collectCount ?? 0,
                  onTap: _toggleCollect,
                  alwaysShowCount: post != null,
                  iconBuilder: (p) => SvgPicture.asset(
                    p != null && p.isCollected
                        ? 'assets/images/figma_sync/forum_detail_collect_filled.svg'
                        : 'assets/images/figma_sync/forum_detail_collect.svg',
                    width: 24,
                    height: 24,
                  ),
                ),
                SizedBox(width: 12),
                _buildCommentBarStat(
                  post: post,
                  count: post?.shareCount ?? 0,
                  onTap: _shareLoading ? null : _showShareSheet,
                  loading: _shareLoading,
                  alwaysShowCount: post != null,
                  iconBuilder: (p) => SvgPicture.asset(
                    'assets/images/figma_sync/forum_detail_repost.svg',
                    width: 24,
                    height: 24,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentBarStat({
    required ForumPostCard? post,
    required int count,
    required Widget Function(ForumPostCard? post) iconBuilder,
    VoidCallback? onTap,
    bool bounceOnTap = false,
    bool loading = false,
    bool alwaysShowCount = false,
  }) {
    final showCount = alwaysShowCount || count > 0;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (loading)
          SizedBox(
            width: 24,
            height: 24,
            child: Padding(
              padding: EdgeInsets.all(4),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        else
          iconBuilder(post),
        if (showCount) ...[
          SizedBox(width: 4),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColor.textPrimary,
            ),
          ),
        ],
      ],
    );
    if (bounceOnTap) {
      return _ForumBounceTap(onTap: onTap, child: child);
    }
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: child,
    );
  }

  Widget _buildStatsActionBar(ForumPostCard? post) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColor.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 5.5,
            offset: Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildDetailStatAction(
            iconAsset: 'assets/images/figma_sync/forum_detail_comment.svg',
            label: (post?.commentCount ?? 0) > 0
                ? post!.commentCount.toString()
                : '',
            onTap: () => _selectSection(_ForumDetailSection.comments),
          ),
          _buildDetailStatAction(
            iconAsset: post != null && post.isLiked
                ? 'assets/images/figma_sync/forum_detail_like_filled.svg'
                : 'assets/images/figma_sync/forum_detail_like.svg',
            label: post != null ? post.likeCount.toString() : '',
            onTap: _togglePostLike,
            isActive: post?.isLiked ?? false,
            bounceOnTap: true,
          ),
          _buildDetailStatAction(
            iconAsset: post != null && post.isCollected
                ? 'assets/images/figma_sync/forum_detail_collect_filled.svg'
                : 'assets/images/figma_sync/forum_detail_save.svg',
            label: post != null ? post.collectCount.toString() : '',
            onTap: _toggleCollect,
            isActive: post?.isCollected ?? false,
          ),
          _buildDetailStatAction(
            iconAsset: 'assets/images/figma_sync/forum_detail_repost.svg',
            label: post != null ? post.shareCount.toString() : '',
            onTap: _showShareSheet,
            loading: _shareLoading,
            flipIcon: false,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailStatAction({
    required String iconAsset,
    required String label,
    required VoidCallback onTap,
    bool loading = false,
    bool isActive = false,
    bool flipIcon = false,
    bool bounceOnTap = false,
  }) {
    final content = SizedBox(
      height: 56,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (loading)
            SizedBox(
              width: 24,
              height: 24,
              child: Padding(
                padding: EdgeInsets.all(3),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Transform.flip(
                flipX: flipIcon,
                child: SvgPicture.asset(
                  iconAsset,
                  width: 24,
                  height: 24,
                  colorFilter: isActive
                      ? null
                      : ColorFilter.mode(
                          AppColor.textPrimary,
                          BlendMode.srcIn,
                        ),
                ),
              ),
            ),
          SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColor.textPrimary,
            ),
          ),
        ],
      ),
    );

    return Expanded(
      child: bounceOnTap
          ? _ForumBounceTap(
              onTap: loading ? null : onTap,
              child: content,
            )
          : GestureDetector(
              onTap: loading ? null : onTap,
              behavior: HitTestBehavior.opaque,
              child: content,
            ),
    );
  }

  void _showCommentInput() {
    AppBottomSheet.show<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColor.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (context) {
        return _ForumCommentComposerSheet(
          service: _service,
          hintText: _replyToName == null
              ? 'Make a comment'
              : 'Reply @$_replyToName',
          onSubmit: (content, imageFiles) =>
              _submitComment(content: content, imageFiles: imageFiles),
        );
      },
    );
  }
}

class _ForumCommentComposerSheet extends StatefulWidget {
  const _ForumCommentComposerSheet({
    required this.service,
    required this.hintText,
    required this.onSubmit,
  });

  final ForumApiService service;
  final String hintText;
  final Future<void> Function(String content, List<XFile> imageFiles) onSubmit;

  @override
  State<_ForumCommentComposerSheet> createState() =>
      _ForumCommentComposerSheetState();
}

class _ForumCommentComposerSheetState
    extends State<_ForumCommentComposerSheet> {
  final _ForumComposeTextController _controller = _ForumComposeTextController();
  final FocusNode _focusNode = FocusNode();
  final ImagePicker _picker = ImagePicker();

  List<ForumMentionUser> _mentionUsers = const [];
  List<XFile> _imageFiles = const [];
  String? _activeMentionQuery;
  int _mentionRequestId = 0;
  bool _loadingMentions = false;
  bool _sending = false;

  bool get _canSend =>
      _controller.text.trim().isNotEmpty || _imageFiles.isNotEmpty;

  bool get _showMentionPanel =>
      _activeMentionQuery != null &&
      (_loadingMentions || _mentionUsers.isNotEmpty);

  void _scheduleRefocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _focusNode.hasFocus) return;
      _focusNode.requestFocus();
      _showKeyboard();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _focusNode.hasFocus) return;
        _focusNode.requestFocus();
        _showKeyboard();
      });
    });
  }

  void _showKeyboard() {
    if (!_focusNode.hasFocus) return;
    SystemChannels.textInput.invokeMethod<void>('TextInput.show');
  }

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleTextChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    final shouldKeepFocus = _focusNode.hasFocus;
    final query = _extractMentionQuery();
    if (query != _activeMentionQuery) {
      _activeMentionQuery = query;
      if (query == null) {
        _mentionRequestId++;
        _mentionUsers = const [];
        _loadingMentions = false;
      } else {
        unawaited(_searchMentions(query));
      }
    }
    if (mounted) {
      if (shouldKeepFocus) {
        _focusNode.requestFocus();
      }
      setState(() {});
      if (shouldKeepFocus) {
        _scheduleRefocus();
      }
    }
  }

  String? _extractMentionQuery() {
    final text = _controller.text;
    final selection = _controller.selection;
    final cursor = selection.baseOffset < 0
        ? text.length
        : selection.baseOffset;
    final prefix = text.substring(0, cursor);
    final match = RegExp(r'(?:^|\s)@([^\s@]{0,32})$').firstMatch(prefix);
    if (match == null) return null;
    return match.group(1) ?? '';
  }

  Future<void> _searchMentions(String keyword) async {
    final requestId = ++_mentionRequestId;
    setState(() {
      _loadingMentions = true;
    });
    _scheduleRefocus();
    try {
      final result = await widget.service.searchMentions(keyword);
      if (!mounted || requestId != _mentionRequestId) return;
      final normalizedKeyword = keyword.trim().toLowerCase();
      setState(() {
        _mentionUsers = result
            .where(
              (item) =>
                  normalizedKeyword.isEmpty ||
                  item.displayName.toLowerCase().contains(normalizedKeyword),
            )
            .take(6)
            .toList(growable: false);
        _loadingMentions = false;
      });
      _scheduleRefocus();
    } catch (_) {
      if (!mounted || requestId != _mentionRequestId) return;
      setState(() {
        _mentionUsers = const [];
        _loadingMentions = false;
      });
      _scheduleRefocus();
    }
  }

  Future<void> _pickImages() async {
    final files = await _picker.pickMultiImage(imageQuality: 92);
    if (files.isEmpty || !mounted) return;
    setState(() {
      _imageFiles = [..._imageFiles, ...files];
    });
  }

  void _removeImage(int index) {
    if (index < 0 || index >= _imageFiles.length) return;
    setState(() {
      _imageFiles = [..._imageFiles]..removeAt(index);
    });
  }

  void _insertPlainText(String value) {
    final selection = _controller.selection;
    final start = selection.start < 0
        ? _controller.text.length
        : selection.start;
    final end = selection.end < 0 ? _controller.text.length : selection.end;
    final newText = _controller.text.replaceRange(start, end, value);
    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + value.length),
    );
    _scheduleRefocus();
  }

  void _insertMention(ForumMentionUser user) {
    final text = _controller.text;
    final selection = _controller.selection;
    final cursor = selection.baseOffset < 0
        ? text.length
        : selection.baseOffset;
    final prefix = text.substring(0, cursor);
    final match = RegExp(r'(?:^|\s)@([^\s@]{0,32})$').firstMatch(prefix);
    if (match == null) return;

    var start = match.start;
    if (prefix[start] == ' ') {
      start += 1;
    }
    final mention = '@[${user.displayName}](uid:${user.userId}) ';
    final newText = text.replaceRange(start, cursor, mention);
    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + mention.length),
    );
    setState(() {
      _activeMentionQuery = null;
      _mentionUsers = const [];
      _loadingMentions = false;
    });
    _scheduleRefocus();
  }

  Future<void> _handleSend() async {
    if (!_canSend || _sending) return;
    setState(() {
      _sending = true;
    });
    try {
      await widget.onSubmit(_controller.text, _imageFiles);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColor.surface,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            if (_showMentionPanel)
              AnimatedSize(
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeOut,
                alignment: Alignment.topCenter,
                child: Container(
                constraints: BoxConstraints(maxHeight: 108),
                width: double.infinity,
                color: AppColor.surface,
                padding: EdgeInsets.only(top: 5, bottom: 5),
                child: _loadingMentions
                    ? SizedBox(
                        height: 60,
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _mentionUsers.map((user) {
                            return GestureDetector(
                              onTap: () => _insertMention(user),
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: EdgeInsets.only(right: 8),
                                child: SizedBox(
                                  width: 58,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ClipOval(
                                        child: ForumNetworkImage(
                                          imageUrl: user.avatar,
                                          width: 50,
                                          height: 50,
                                          radius: 25,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        user.displayName,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 10,
                                          height: 1.2,
                                          color: AppColor.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
              ),
              ),
            Container(
              width: double.infinity,
              color: AppColor.surface,
              padding: EdgeInsets.fromLTRB(8, 5, 8, 5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 34,
                    padding: EdgeInsets.fromLTRB(
                      _controller.text.isEmpty ? 12 : 8,
                      0,
                      12,
                      0,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.surfaceSoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        if (_controller.text.isEmpty)
                          SizedBox(
                            width: 22,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _ForumSvgIcon(
                                'assets/images/forum/forum_comment_edit.svg',
                                size: 14,
                                color: AppColor.textSecondary,
                              ),
                            ),
                          ),
                        Expanded(
                          child: TextField(
                            key: const ValueKey('forum_comment_input'),
                            controller: _controller,
                            focusNode: _focusNode,
                            autofocus: true,
                            maxLines: 1,
                            inputFormatters: _ForumMentionTextInputFormatter.formatters,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _handleSend(),
                            onTap: () => _focusNode.requestFocus(),
                            decoration: InputDecoration(
                              isCollapsed: true,
                              contentPadding: EdgeInsets.zero,
                              border: InputBorder.none,
                              hintText: widget.hintText,
                              hintStyle: TextStyle(
                                fontSize: 13,
                                color: AppColor.textSecondary,
                              ),
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColor.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_imageFiles.isNotEmpty) ...[
                    SizedBox(height: 8),
                    SizedBox(
                      height: 46,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _imageFiles.length,
                        separatorBuilder: (_, index) => SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  File(_imageFiles[index].path),
                                  width: 46,
                                  height: 46,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: GestureDetector(
                                  onTap: () => _removeImage(index),
                                  child: Container(
                                    width: 16,
                                    height: 16,
                                    decoration: BoxDecoration(
                                      color: Color(0xB3000000),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.close,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                  SizedBox(height: 8),
                  Row(
                    children: [
                      SizedBox(width: 11),
                      GestureDetector(
                        onTap: _pickImages,
                        behavior: HitTestBehavior.opaque,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const _ForumSvgIcon(
                              'assets/images/comment_img.svg',
                              size: 30,
                            ),
                            if (_imageFiles.isNotEmpty)
                              Positioned(
                                top: -2,
                                right: -6,
                                child: Container(
                                  height: 16,
                                  constraints: const BoxConstraints(
                                    minWidth: 16,
                                  ),
                                  padding: EdgeInsets.symmetric(horizontal: 4),
                                  decoration: BoxDecoration(
                                    color: AppColor.mainColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    _imageFiles.length.toString(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(width: 29),
                      GestureDetector(
                        onTap: () {
                          _focusNode.requestFocus();
                          _insertPlainText('@');
                        },
                        behavior: HitTestBehavior.opaque,
                        child: const _ForumSvgIcon(
                          'assets/images/forum/forum_publish_mention.svg',
                          size: 22,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _handleSend,
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          width: 50,
                          height: 24,
                          decoration: BoxDecoration(
                            color: _canSend
                                ? AppColor.mainColor
                                : AppColor.surfaceMuted,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _canSend
                                  ? AppColor.mainColor
                                  : AppColor.border,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: _sending
                              ? SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Send',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: _canSend
                                        ? Colors.white
                                        : AppColor.textSecondary,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _ForumShareSheet extends StatelessWidget {
  const _ForumShareSheet({
    required this.post,
    required this.recentFriends,
    required this.onFriendsTap,
    required this.onRecentFriendTap,
    required this.onFacebookTap,
    required this.onPinterestTap,
    required this.onXTap,
    required this.onCopyLinkTap,
    required this.onMoreTap,
    this.onReportTap,
    this.onEditTap,
    this.onDeleteTap,
  });

  final ForumPostCard post;
  final List<ForumMentionUser> recentFriends;
  final VoidCallback onFriendsTap;
  final Future<void> Function(ForumMentionUser friend) onRecentFriendTap;
  final Future<void> Function() onFacebookTap;
  final Future<void> Function() onPinterestTap;
  final Future<void> Function() onXTap;
  final Future<void> Function() onCopyLinkTap;
  final VoidCallback? onReportTap;
  final Future<void> Function() onMoreTap;
  final Future<void> Function()? onEditTap;
  final Future<void> Function()? onDeleteTap;

  @override
  Widget build(BuildContext context) {
    final firstRowCount = 1 + recentFriends.length;
    final secondRowCount =
        3 +
        (onReportTap != null ? 1 : 0) +
        (onEditTap != null ? 1 : 0) +
        (onDeleteTap != null ? 1 : 0);
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            behavior: HitTestBehavior.opaque,
            child: const SizedBox.expand(),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColor.surfaceSoft,
              borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(0, 12, 0, 8 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Share to',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textPrimary,
                    ),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    height: 92,
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      scrollDirection: Axis.horizontal,
                      itemCount: firstRowCount,
                      separatorBuilder: (_, index) => SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return _ForumSocialAction(
                            label: 'Friends',
                            icon: const _ForumSvgIcon(
                              'assets/images/forum/forum_share_friends.svg',
                              size: 50,
                            ),
                            backgroundColor: Colors.transparent,
                            onTap: onFriendsTap,
                          );
                        }
                        final user = recentFriends[index - 1];
                        return _ForumAvatarAction(
                          label: user.displayName,
                          imageUrl: user.avatar,
                          onTap: () {
                            unawaited(onRecentFriendTap(user));
                          },
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 8),
                  SizedBox(
                    height: 92,
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      scrollDirection: Axis.horizontal,
                      itemCount: secondRowCount,
                      separatorBuilder: (_, index) => SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final items = <Widget>[
                          _ForumSocialAction(
                            label: 'Facebook',
                            icon: const _ForumSvgIcon(
                              'assets/images/forum/forum_share_facebook.svg',
                              size: 50,
                            ),
                            backgroundColor: Colors.transparent,
                            onTap: () => unawaited(onFacebookTap()),
                          ),
                          // Temporarily hide Pinterest share action.
                          // _ForumSocialAction(
                          //   label: 'Pinterest',
                          //   icon: const _ForumSvgIcon(
                          //     'assets/images/forum/forum_share_pinterest.svg',
                          //     size: 50,
                          //   ),
                          //   backgroundColor: Colors.transparent,
                          //   onTap: () => unawaited(onPinterestTap()),
                          // ),
                          _ForumSocialAction(
                            label: 'X',
                            icon: const _ForumSvgIcon(
                              'assets/images/forum/forum_share_x.svg',
                              size: 50,
                            ),
                            backgroundColor: Colors.transparent,
                            onTap: () => unawaited(onXTap()),
                          ),
                          _ForumSocialAction(
                            label: 'Copy link',
                            icon: const _ForumSvgIcon(
                              'assets/images/forum/forum_share_copy.svg',
                              size: 50,
                            ),
                            backgroundColor: Colors.transparent,
                            onTap: () => unawaited(onCopyLinkTap()),
                          ),
                          // Temporarily hide the "More" share action.
                          // _ForumSocialAction(
                          //   label: 'More',
                          //   icon: const _ForumSvgIcon(
                          //     'assets/images/forum/forum_share_more.svg',
                          //     size: 50,
                          //   ),
                          //   backgroundColor: Colors.transparent,
                          //   onTap: () => unawaited(onMoreTap()),
                          // ),
                        ];
                        if (onReportTap != null) {
                          items.add(
                            _ForumSocialAction(
                              label: 'Report',
                              icon: const _ForumSvgIcon(
                                'assets/images/forum/forum_share_report.svg',
                                size: 50,
                              ),
                              backgroundColor: Colors.transparent,
                              onTap: onReportTap!,
                            ),
                          );
                        }
                        if (onEditTap != null) {
                          items.add(
                            _ForumSocialAction(
                              label: 'Edit',
                              icon: const _ForumSvgIcon(
                                'assets/images/forum/forum_share_edit.svg',
                                size: 50,
                              ),
                              backgroundColor: Colors.transparent,
                              onTap: () => unawaited(onEditTap!()),
                            ),
                          );
                        }
                        if (onDeleteTap != null) {
                          items.add(
                            _ForumSocialAction(
                              label: 'Delete',
                              icon: const _ForumSvgIcon(
                                'assets/images/forum/forum_share_delete.svg',
                                size: 50,
                              ),
                              backgroundColor: Colors.transparent,
                              onTap: () => unawaited(onDeleteTap!()),
                            ),
                          );
                        }
                        return items[index];
                      },
                    ),
                  ),
                  SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 351,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColor.surface,
                        borderRadius: BorderRadius.circular(20.5),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColor.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ForumFriendsShareSheet extends StatefulWidget {
  const _ForumFriendsShareSheet({
    required this.service,
    required this.onSelect,
  });

  final ForumApiService service;
  final Future<void> Function(ForumMentionUser friend) onSelect;

  @override
  State<_ForumFriendsShareSheet> createState() =>
      _ForumFriendsShareSheetState();
}

class _ForumFriendsShareSheetState extends State<_ForumFriendsShareSheet> {
  final TextEditingController _controller = TextEditingController();
  List<ForumMentionUser> _friends = const [];
  bool _loading = true;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _loadFriends();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadFriends([String keyword = '']) async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
    });
    try {
      final result = await widget.service.fetchConversationFriends(
        keyword: keyword,
        limit: 50,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _friends = result;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _friends = const [];
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    // 占屏幕高度的60%，顶部留出空间可以看到原帖子
    final sheetHeight = screenHeight * 0.6;
    return SizedBox.expand(
      child: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        behavior: HitTestBehavior.opaque,
        child: GestureDetector(
          onTap: () {}, // 阻止内部点击穿透关闭
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: sheetHeight,
              decoration: BoxDecoration(
                color: AppColor.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    // 顶部拖拽指示条
                    Padding(
                      padding: EdgeInsets.only(top: 10, bottom: 6),
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColor.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Text(
                      'Friends',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 12),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: _controller,
                        onChanged: _loadFriends,
                        decoration: InputDecoration(
                          hintText: 'Search friend',
                          filled: true,
                          fillColor: AppColor.surfaceSoft,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    Expanded(
                      child: _loading
                          ? Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : _friends.isEmpty
                          ? Center(
                              child: Text(
                                'No friends yet',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColor.textMuted,
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              itemCount: _friends.length,
                              separatorBuilder: (_, index) =>
                                  Divider(height: 1, color: AppColor.border),
                              itemBuilder: (context, index) {
                                final friend = _friends[index];
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: ClipOval(
                                    child: ForumNetworkImage(
                                      imageUrl: friend.avatar,
                                      width: 44,
                                      height: 44,
                                      radius: 22,
                                    ),
                                  ),
                                  title: Text(
                                    friend.displayName,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColor.textPrimary,
                                    ),
                                  ),
                                  subtitle: friend.subtitle.isEmpty
                                      ? null
                                      : Text(
                                          friend.subtitle,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColor.textMuted,
                                          ),
                                        ),
                                  onTap: () =>
                                      unawaited(widget.onSelect(friend)),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ForumMentionTextInputFormatter extends TextInputFormatter {
  static final RegExp _mentionRegExp = RegExp(r'@\[([^\]]+)\]\(uid:([^)]+)\)');

  static final List<TextInputFormatter> formatters = [
    _ForumMentionTextInputFormatter(),
  ];

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text == oldValue.text) {
      return newValue;
    }

    var result = newValue.text.length < oldValue.text.length
        ? _expandMentionDeletion(oldValue, newValue)
        : newValue;

    final stripped = _stripBrokenMentionFragments(result.text);
    if (stripped == result.text) {
      return result;
    }

    final offset = _mapOffsetAfterStrip(
      result.text,
      stripped,
      result.selection.baseOffset,
    );
    return TextEditingValue(
      text: stripped,
      selection: TextSelection.collapsed(offset: offset),
      composing: TextRange.empty,
    );
  }

  TextEditingValue _expandMentionDeletion(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final oldText = oldValue.text;
    final newText = newValue.text;

    var prefixLen = 0;
    while (prefixLen < oldText.length &&
        prefixLen < newText.length &&
        oldText[prefixLen] == newText[prefixLen]) {
      prefixLen++;
    }

    var oldSuffix = oldText.length;
    var newSuffix = newText.length;
    while (oldSuffix > prefixLen &&
        newSuffix > prefixLen &&
        oldText[oldSuffix - 1] == newText[newSuffix - 1]) {
      oldSuffix--;
      newSuffix--;
    }

    final deleteStart = prefixLen;
    final deleteEnd = oldSuffix;
    if (deleteStart >= deleteEnd) {
      return newValue;
    }

    var expandedStart = deleteStart;
    var expandedEnd = deleteEnd;

    for (final match in _mentionRegExp.allMatches(oldText)) {
      var mentionStart = match.start;
      var mentionEnd = match.end;
      if (mentionEnd < oldText.length && oldText[mentionEnd] == ' ') {
        mentionEnd += 1;
      }

      if (deleteStart < mentionEnd && deleteEnd > mentionStart) {
        if (mentionStart < expandedStart) {
          expandedStart = mentionStart;
        }
        if (mentionEnd > expandedEnd) {
          expandedEnd = mentionEnd;
        }
      }
    }

    if (expandedStart == deleteStart && expandedEnd == deleteEnd) {
      return newValue;
    }

    final fixedText = oldText.replaceRange(expandedStart, expandedEnd, '');
    return TextEditingValue(
      text: fixedText,
      selection: TextSelection.collapsed(offset: expandedStart),
      composing: TextRange.empty,
    );
  }

  String _stripBrokenMentionFragments(String text) {
    final buffer = StringBuffer();
    var index = 0;
    while (index < text.length) {
      if (text.startsWith('@[', index)) {
        final match = _mentionRegExp.matchAsPrefix(text, index);
        if (match != null) {
          buffer.write(match.group(0));
          index = match.end;
          continue;
        }
        index = _skipBrokenMentionFragment(text, index);
        continue;
      }
      buffer.write(text[index]);
      index++;
    }
    return buffer.toString();
  }

  int _skipBrokenMentionFragment(String text, int start) {
    var index = start + 2;
    while (index < text.length && text[index] != ']') {
      index++;
    }
    if (index < text.length) {
      index++;
    }
    if (text.startsWith('(uid:', index)) {
      index += 5;
      while (index < text.length && text[index] != ')') {
        index++;
      }
      if (index < text.length && text[index] == ')') {
        index++;
      }
    }
    if (index < text.length && text[index] == ' ') {
      index++;
    }
    return index;
  }

  int _mapOffsetAfterStrip(String before, String after, int offset) {
    if (offset < 0) {
      return after.length;
    }

    final buffer = StringBuffer();
    var index = 0;
    var mappedOffset = 0;
    while (index < before.length && buffer.length < offset) {
      if (before.startsWith('@[', index)) {
        final match = _mentionRegExp.matchAsPrefix(before, index);
        if (match != null) {
          final token = match.group(0)!;
          buffer.write(token);
          if (buffer.length <= offset) {
            mappedOffset = buffer.length;
          }
          index = match.end;
          continue;
        }

        final end = _skipBrokenMentionFragment(before, index);
        if (index < offset) {
          mappedOffset = buffer.length;
        }
        index = end;
        continue;
      }

      buffer.write(before[index]);
      if (buffer.length <= offset) {
        mappedOffset = buffer.length;
      }
      index++;
    }
    return mappedOffset.clamp(0, after.length);
  }
}

class _ForumComposeTextController extends TextEditingController {
  _ForumComposeTextController();

  static final RegExp _hashtagRegExp = RegExp(r'#([A-Za-z0-9_]{1,64})');
  static final RegExp _mentionRegExp = RegExp(r'@\[([^\]]+)\]\(uid:([^)]+)\)');

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final baseStyle = style ?? const TextStyle();
    if (!withComposing || !value.composing.isValid) {
      return TextSpan(
        style: baseStyle,
        children: _buildStyledSpans(baseStyle, text),
      );
    }

    final composing = value.composing;
    return TextSpan(
      style: baseStyle,
      children: [
        ..._buildStyledSpans(baseStyle, text.substring(0, composing.start)),
        TextSpan(
          text: text.substring(composing.start, composing.end),
          style: baseStyle.copyWith(
            decoration: TextDecoration.underline,
            decorationColor: baseStyle.color?.withValues(alpha: 0.45),
          ),
        ),
        ..._buildStyledSpans(baseStyle, text.substring(composing.end)),
      ],
    );
  }

  List<InlineSpan> _buildStyledSpans(TextStyle baseStyle, String textValue) {
    if (textValue.isEmpty) {
      return const <InlineSpan>[];
    }

    final spans = <InlineSpan>[];
    var current = 0;
    final matches = <RegExpMatch>[
      ..._hashtagRegExp.allMatches(textValue),
      ..._mentionRegExp.allMatches(textValue),
    ]..sort((a, b) => a.start.compareTo(b.start));

    for (final match in matches) {
      if (match.start < current) continue;
      if (match.start > current) {
        spans.add(TextSpan(text: textValue.substring(current, match.start)));
      }
      final raw = textValue.substring(match.start, match.end);
      final display = match.pattern == _mentionRegExp
          ? '@${match.group(1) ?? ''}'
          : raw;
      spans.add(
        TextSpan(
          text: display,
          style: baseStyle.copyWith(color: Color(0xFF1FA74C)),
        ),
      );
      current = match.end;
    }

    if (current < textValue.length) {
      spans.add(TextSpan(text: textValue.substring(current)));
    }
    return spans;
  }
}

class ForumPublishPage extends StatefulWidget {
  const ForumPublishPage({
    super.key,
    this.initialPost,
    this.draftId,
    this.postId,
    this.autoPickImages = false,
  });

  final ForumPostCard? initialPost;
  final String? draftId;
  final String? postId;
  final bool autoPickImages;

  @override
  State<ForumPublishPage> createState() => _ForumPublishPageState();
}

class _ForumPublishPageState extends State<ForumPublishPage> {
  final ForumApiService _service = ForumApiService.instance;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _titleController = TextEditingController();
  final _ForumComposeTextController _contentController =
      _ForumComposeTextController();
  final FocusNode _contentFocusNode = FocusNode();
  late final VoidCallback _contentListener;

  List<ForumTopic> _topics = const [];
  final List<ForumMedia> _mediaList = [];
  bool _loadingTopics = true;
  bool _loadingDraftDetail = false;
  bool _savingDraft = false;
  bool _publishing = false;
  String? _draftId;
  ForumPostCard? _loadedDraftPost;
  bool _showDeleteZone = false;
  List<ForumMentionUser> _mentionSuggestions = const [];
  bool _loadingMentionSuggestions = false;
  int _mentionRequestId = 0;
  String? _activeMentionQuery;
  List<String> _videoThumbnailPaths = const [];
  int _selectedVideoThumbnailIndex = 0;
  final List<String> _imageRoomCategories = [
    'Living Room',
    'Bedroom',
    'Bathroom',
    'Dining Room',
  ];
  final Map<String, String> _imageRoomAssignments = {};
  String _selectedImageRoomCategory = 'Living Room';
  String? _selectedImageStyle;
  String? _selectedSourceType;

  @override
  void initState() {
    super.initState();
    _contentListener = _handlePublishContentChanged;
    _contentController.addListener(_contentListener);
    _draftId = widget.draftId?.trim();
    final draftId = (_draftId ?? '').trim();
    if (draftId.isNotEmpty) {
      unawaited(_loadDraftDetail());
    } else if (widget.initialPost != null) {
      _loadedDraftPost = widget.initialPost;
      _applyInitialPost(widget.initialPost!);
    }
    _loadTopics();
    if (widget.autoPickImages &&
        widget.initialPost == null &&
        draftId.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _pickImages(closeIfCancelled: true);
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _contentFocusNode.requestFocus();
        }
      });
    }
  }

  @override
  void dispose() {
    _contentController.removeListener(_contentListener);
    _titleController.dispose();
    _contentController.dispose();
    _contentFocusNode.dispose();
    super.dispose();
  }

  bool get _canPublish {
    return _contentController.text.trim().isNotEmpty || _mediaList.isNotEmpty;
  }

  bool get _isImageEditorMode => false;

  bool get _isEditingPublishedPost =>
      (widget.postId ?? '').isNotEmpty && (_draftId ?? '').isEmpty;

  bool get _hasUnsavedChanges {
    return _titleController.text.trim().isNotEmpty ||
        _contentController.text.trim().isNotEmpty ||
        _mediaList.isNotEmpty ||
        _imageRoomAssignments.isNotEmpty ||
        (_selectedImageStyle ?? '').isNotEmpty ||
        (_selectedSourceType ?? '').isNotEmpty ||
        _topics.any((item) => item.selected);
  }

  String get _requestTitle {
    final explicit = _titleController.text.trim();
    if (explicit.isNotEmpty) return explicit;
    final derived = _contentController.text
        .trim()
        .replaceAll('\n', ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
    if (derived.isEmpty) return '';
    return derived.length > 60 ? derived.substring(0, 60) : derived;
  }

  int get _contentCount => _contentController.text.length;

  bool get _showPublishMentionList =>
      _activeMentionQuery != null &&
      (_loadingMentionSuggestions || _mentionSuggestions.isNotEmpty);

  ForumPostCard? get _topicSourcePost => _loadedDraftPost ?? widget.initialPost;

  void _applyInitialPost(ForumPostCard post) {
    _titleController.text = post.title;
    _contentController.text = post.content;
    _mediaList
      ..clear()
      ..addAll(post.displayMedia);
    _imageRoomAssignments.clear();
    _ensureSeedImageRoomAssignments();
  }

  void _syncTopicSelectionFromPost() {
    final source = _topicSourcePost;
    if (source == null || _topics.isEmpty) return;
    final selectedNames =
        source.topics.map((topic) => topic.displayName).toSet();
    setState(() {
      _topics = _topics
          .map(
            (item) => item.copyWith(
              selected: selectedNames.contains(item.displayName),
            ),
          )
          .toList(growable: false);
    });
  }

  Future<void> _loadDraftDetail() async {
    final draftId = (_draftId ?? '').trim();
    if (draftId.isEmpty) return;
    setState(() {
      _loadingDraftDetail = true;
    });
    try {
      final draft = await _service.fetchDraftDetail(draftId);
      if (!mounted) return;
      _loadedDraftPost = draft;
      _applyInitialPost(draft);
      _syncTopicSelectionFromPost();
      setState(() {
        _loadingDraftDetail = false;
      });
    } catch (error) {
      if (!mounted) return;
      if (widget.initialPost != null) {
        _loadedDraftPost = widget.initialPost;
        _applyInitialPost(widget.initialPost!);
        _syncTopicSelectionFromPost();
      }
      setState(() {
        _loadingDraftDetail = false;
      });
      Get.snackbar(
        'Error',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _loadTopics() async {
    try {
      final topics = await _service.fetchTopics(limit: 16);
      if (!mounted) return;
      final selectedNames =
          _topicSourcePost?.topics.map((e) => e.displayName).toSet() ?? {};
      setState(() {
        _topics = topics
            .map(
              (item) => item.copyWith(
                selected: selectedNames.contains(item.displayName),
              ),
            )
            .toList(growable: false);
        _loadingTopics = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingTopics = false;
      });
    }
  }

  Future<void> _loadPublishMentionSuggestions(String keyword) async {
    final requestId = ++_mentionRequestId;
    setState(() {
      _loadingMentionSuggestions = true;
    });
    try {
      final result = keyword.trim().isEmpty
          ? await _service.fetchRecentInteractionFriends(limit: 8)
          : await _service.searchMentions(keyword, limit: 8);
      if (!mounted || requestId != _mentionRequestId) return;
      final normalizedKeyword = keyword.trim().toLowerCase();
      setState(() {
        _mentionSuggestions = result
            .where(
              (item) =>
                  normalizedKeyword.isEmpty ||
                  item.displayName.toLowerCase().contains(normalizedKeyword),
            )
            .toList(growable: false);
        _loadingMentionSuggestions = false;
      });
    } catch (_) {
      if (!mounted || requestId != _mentionRequestId) return;
      setState(() {
        _mentionSuggestions = const [];
        _loadingMentionSuggestions = false;
      });
    }
  }

  String? _extractPublishMentionQuery() {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final cursor = selection.baseOffset < 0
        ? text.length
        : selection.baseOffset;
    final prefix = text.substring(0, cursor);
    final match = RegExp(r'(?:^|\s)@([^\s@]{0,32})$').firstMatch(prefix);
    if (match == null) return null;
    return match.group(1) ?? '';
  }

  void _handlePublishContentChanged() {
    final query = _extractPublishMentionQuery();
    if (query != _activeMentionQuery) {
      _activeMentionQuery = query;
      if (query == null) {
        _mentionRequestId++;
        _mentionSuggestions = const [];
        _loadingMentionSuggestions = false;
      } else {
        unawaited(_loadPublishMentionSuggestions(query));
      }
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _insertPublishText(String value) {
    final selection = _contentController.selection;
    final currentText = _contentController.text;
    final start = selection.start < 0 ? currentText.length : selection.start;
    final end = selection.end < 0 ? currentText.length : selection.end;
    final nextText = currentText.replaceRange(start, end, value);
    _contentController.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: start + value.length),
    );
    _contentFocusNode.requestFocus();
  }

  void _insertPublishMention(ForumMentionUser user) {
    final currentText = _contentController.text;
    final selection = _contentController.selection;
    final cursor = selection.baseOffset < 0
        ? currentText.length
        : selection.baseOffset;
    final prefix = currentText.substring(0, cursor);
    final match = RegExp(r'(?:^|\s)@([^\s@]{0,32})$').firstMatch(prefix);
    if (match == null) return;
    var start = match.start;
    if (prefix[start] == ' ') {
      start += 1;
    }
    final mention = '@[${user.displayName}](uid:${user.userId}) ';
    final nextText = currentText.replaceRange(start, cursor, mention);
    _contentController.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: start + mention.length),
    );
    setState(() {
      _activeMentionQuery = null;
      _mentionSuggestions = const [];
      _loadingMentionSuggestions = false;
    });
    _contentFocusNode.requestFocus();
  }

  void _ensureSeedImageRoomAssignments() {
    if (_imageRoomAssignments.isNotEmpty ||
        _mediaList.isEmpty ||
        !_isImageEditorMode) {
      return;
    }
    final count = _mediaList.length > 5 ? 5 : _mediaList.length;
    for (var i = 0; i < count; i++) {
      _imageRoomAssignments[_mediaList[i].url] = _selectedImageRoomCategory;
    }
  }

  List<ForumMedia> _assignedImagesForRoom(String room) {
    return _mediaList
        .where((item) => _imageRoomAssignments[item.url] == room)
        .toList(growable: false);
  }

  bool _isImageAssigned(ForumMedia media) =>
      _imageRoomAssignments.containsKey(media.url);

  void _toggleImageRoomAssignment(ForumMedia media) {
    setState(() {
      if (_imageRoomAssignments[media.url] == _selectedImageRoomCategory) {
        _imageRoomAssignments.remove(media.url);
      } else {
        _imageRoomAssignments[media.url] = _selectedImageRoomCategory;
      }
    });
  }

  void _assignImageToSelectedRoom(ForumMedia media) {
    setState(() {
      _imageRoomAssignments[media.url] = _selectedImageRoomCategory;
    });
  }

  void _removeMediaAt(int index) {
    if (index < 0 || index >= _mediaList.length) return;
    final removed = _mediaList[index];
    setState(() {
      _mediaList.removeAt(index);
      _imageRoomAssignments.remove(removed.url);
      if (_mediaList.isEmpty || !_mediaList.any((item) => item.isVideo)) {
        _videoThumbnailPaths = const [];
        _selectedVideoThumbnailIndex = 0;
      }
      _showDeleteZone = false;
    });
  }

  Future<void> _pickImages({bool closeIfCancelled = false}) async {
    if (_mediaList.any((item) => item.isVideo)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Video posts do not support adding images together.'),
        ),
      );
      return;
    }
    if (_mediaList.length >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can upload up to 10 images.')),
      );
      return;
    }
    final remainCount = 10 - _mediaList.length;
    final selectedPaths = await Get.to<List<String>>(
      () => ForumPhotoPickerPage(maxSelection: remainCount),
    );
    if (selectedPaths == null || selectedPaths.isEmpty) {
      if (closeIfCancelled && mounted && _mediaList.isEmpty) {
        Get.back();
      }
      return;
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final validPaths = await MediaUploadLimits.filterValidImagePaths(
      selectedPaths.take(remainCount),
      onRejected: (message) {
        messenger.showSnackBar(SnackBar(content: Text(message)));
      },
    );
    if (validPaths.isEmpty) {
      return;
    }
    messenger.showSnackBar(
      const SnackBar(content: Text('Uploading images...')),
    );
    try {
      final uploaded = <ForumMedia>[];
      for (final path in validPaths) {
        final metrics = await _readForumImageRequestMetrics(path);
        final url = await _service.uploadForumImage(path);
        uploaded.add(
          ForumMedia(
            type: 'IMAGE',
            url: url,
            thumbUrl: url,
            ratioWidth: metrics.ratioWidth,
            ratioHeight: metrics.ratioHeight,
            durationSeconds: 0,
            width: metrics.width,
            height: metrics.height,
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        _videoThumbnailPaths = const [];
        _selectedVideoThumbnailIndex = 0;
        _mediaList.addAll(uploaded);
        _ensureSeedImageRoomAssignments();
      });
      messenger.hideCurrentSnackBar();
    } catch (error) {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _pickVideo() async {
    if (_mediaList.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Video posts only support one video at a time.'),
        ),
      );
      return;
    }
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file == null) return;
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final validationError = await MediaUploadLimits.validateVideoPath(file.path);
    if (validationError != null) {
      messenger.showSnackBar(SnackBar(content: Text(validationError)));
      return;
    }
    try {
      messenger.showSnackBar(
        const SnackBar(content: Text('Generating thumbnails...')),
      );
      final thumbnails = await _generateVideoThumbnails(file.path);
      messenger.hideCurrentSnackBar();
      final selectedIndex = await _showThumbnailSelector(thumbnails);
      if (selectedIndex == null ||
          selectedIndex < 0 ||
          selectedIndex >= thumbnails.length) {
        return;
      }
      final selectedThumbnail = thumbnails[selectedIndex];
      messenger.showSnackBar(
        const SnackBar(content: Text('Uploading video...')),
      );
      final localController = VideoPlayerController.file(File(file.path));
      await localController.initialize();
      final durationSeconds = localController.value.duration.inSeconds;
      final videoSize = localController.value.size;
      final videoWidth = videoSize.width > 0 ? videoSize.width : 16.0;
      final videoHeight = videoSize.height > 0 ? videoSize.height : 9.0;
      await localController.dispose();
      final url = await _service.uploadForumVideo(file.path);
      final thumbUrl = await _service.uploadForumImage(selectedThumbnail);
      if (!mounted) return;
      setState(() {
        _videoThumbnailPaths = thumbnails;
        _selectedVideoThumbnailIndex = selectedIndex;
        _mediaList
          ..clear()
          ..add(
            ForumMedia(
              type: 'VIDEO',
              url: url,
              thumbUrl: thumbUrl,
              ratioWidth: videoWidth,
              ratioHeight: videoHeight,
              durationSeconds: durationSeconds,
              width: videoWidth,
              height: videoHeight,
            ),
          );
      });
      messenger.hideCurrentSnackBar();
    } catch (error) {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _reselectVideoCover() async {
    if (_mediaList.isEmpty ||
        !_mediaList.first.isVideo ||
        _videoThumbnailPaths.isEmpty) {
      return;
    }
    final index = await _showThumbnailSelector(
      _videoThumbnailPaths,
      initialIndex: _selectedVideoThumbnailIndex,
    );
    if (index == null ||
        index < 0 ||
        index >= _videoThumbnailPaths.length ||
        index == _selectedVideoThumbnailIndex) {
      return;
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Updating thumbnail...')),
    );
    try {
      final thumbUrl = await _service.uploadForumImage(
        _videoThumbnailPaths[index],
      );
      if (!mounted) return;
      final current = _mediaList.first;
      setState(() {
        _selectedVideoThumbnailIndex = index;
        _mediaList
          ..clear()
          ..add(
            ForumMedia(
              type: current.type,
              url: current.url,
              thumbUrl: thumbUrl,
              ratioWidth: current.ratioWidth,
              ratioHeight: current.ratioHeight,
              durationSeconds: current.durationSeconds,
              width: current.width,
              height: current.height,
            ),
          );
      });
      messenger.hideCurrentSnackBar();
    } catch (error) {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<List<String>> _generateVideoThumbnails(String videoPath) async {
    final controller = VideoPlayerController.file(File(videoPath));
    await controller.initialize();
    final durationMs = controller.value.duration.inMilliseconds;
    await controller.dispose();

    final files = <String>[];
    for (var i = 0; i < 10; i++) {
      final ratio = i / 9;
      final timeMs = durationMs <= 0 ? i * 500 : (durationMs * ratio).round();
      final thumb = await vt.VideoThumbnail.thumbnailFile(
        video: videoPath,
        imageFormat: vt.ImageFormat.JPEG,
        timeMs: timeMs,
        quality: 75,
        maxWidth: 280,
      );
      if (thumb != null && thumb.trim().isNotEmpty) {
        files.add(thumb);
      }
    }
    if (files.isEmpty) throw Exception('Failed to generate video thumbnails.');
    return files;
  }

  Future<int?> _showThumbnailSelector(
    List<String> thumbnailPaths, {
    int initialIndex = 0,
  }) async {
    var selectedIndex = initialIndex.clamp(0, thumbnailPaths.length - 1);
    return AppBottomSheet.show<int>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: AppColor.overlay,
      padBottomSafeArea: false,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AppBottomSheet.fixedHeight(
              context: context,
              height: 414,
              decoration: BoxDecoration(
                color: AppColor.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                  children: [
                    Container(
                      height: 60,
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColor.divider),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Select Thumbnail',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColor.textPrimary,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(sheetContext).pop(),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              width: 34,
                              height: 34,
                              alignment: Alignment.center,
                              child: _ForumSvgIcon(
                                'assets/images/forum/forum_publish_cover_close.svg',
                                size: 18,
                                color: AppColor.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(14, 14, 14, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Select image',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              height: 246,
                              decoration: BoxDecoration(
                                color: AppColor.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColor.textMuted),
                              ),
                              padding: EdgeInsets.all(12),
                              child: GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: thumbnailPaths.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 4,
                                      mainAxisSpacing: 8,
                                      crossAxisSpacing: 8,
                                      childAspectRatio: 1,
                                    ),
                                itemBuilder: (context, index) {
                                  final path = thumbnailPaths[index];
                                  final isSelected = selectedIndex == index;
                                  return GestureDetector(
                                    onTap: () {
                                      setModalState(() {
                                        selectedIndex = index;
                                      });
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: isSelected
                                              ? AppColor.mainColor
                                              : Colors.transparent,
                                          width: 1.5,
                                        ),
                                      ),
                                      padding: EdgeInsets.all(
                                        isSelected ? 1 : 0,
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: Image.file(
                                          File(path),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const Spacer(),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 40),
                              child: GestureDetector(
                                onTap: () => Navigator.of(
                                  sheetContext,
                                ).pop(selectedIndex),
                                child: Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColor.mainColor,
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Confirm',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
            );
          },
        );
      },
    );
  }

  Future<void> _selectImageCover() async {
    if (_mediaList.length <= 1 || !_isImageEditorMode) return;
    var selectedIndex = 0;
    final result = await AppBottomSheet.show<int>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: AppColor.overlay,
      padBottomSafeArea: false,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AppBottomSheet.fixedHeight(
              context: context,
              height: 414,
              decoration: BoxDecoration(
                color: AppColor.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                  children: [
                    Container(
                      height: 60,
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColor.divider),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Select Thumbnail',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColor.textPrimary,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(sheetContext).pop(),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              width: 34,
                              height: 34,
                              alignment: Alignment.center,
                              child: _ForumSvgIcon(
                                'assets/images/forum/forum_publish_cover_close.svg',
                                size: 18,
                                color: AppColor.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(14, 14, 14, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Select image',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              height: 246,
                              decoration: BoxDecoration(
                                color: AppColor.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColor.textMuted),
                              ),
                              padding: EdgeInsets.all(12),
                              child: GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _mediaList.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 4,
                                      mainAxisSpacing: 8,
                                      crossAxisSpacing: 8,
                                      childAspectRatio: 1,
                                    ),
                                itemBuilder: (context, index) {
                                  final media = _mediaList[index];
                                  final isSelected = selectedIndex == index;
                                  return GestureDetector(
                                    onTap: () {
                                      setModalState(() {
                                        selectedIndex = index;
                                      });
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: isSelected
                                              ? AppColor.mainColor
                                              : Colors.transparent,
                                          width: 1.5,
                                        ),
                                      ),
                                      padding: EdgeInsets.all(
                                        isSelected ? 1 : 0,
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: Image.network(
                                          media.displayUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return Container(
                                                  color: Color(0xFFF2F2F2),
                                                );
                                              },
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const Spacer(),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 40),
                              child: GestureDetector(
                                onTap: () => Navigator.of(
                                  sheetContext,
                                ).pop(selectedIndex),
                                child: Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColor.mainColor,
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Confirm',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
            );
          },
        );
      },
    );
    if (result == null || result <= 0 || result >= _mediaList.length) return;
    setState(() {
      final selected = _mediaList.removeAt(result);
      _mediaList.insert(0, selected);
    });
  }

  Future<String?> _showSingleChoiceSheet({
    required String title,
    required List<String> options,
    String? initialValue,
  }) async {
    var selected = initialValue;
    return AppBottomSheet.show<String>(
      context: context,
      backgroundColor: AppColor.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(0, 12, 0, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Color(0xFFC9C9C9),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  SizedBox(height: 14),
                  Text(
                    title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    SizedBox(height: 10),
                    for (final option in options)
                      InkWell(
                        onTap: () {
                          setModalState(() {
                            selected = option;
                          });
                          Navigator.of(sheetContext).pop(option);
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  option,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColor.textPrimary,
                                  ),
                                ),
                              ),
                              if (selected == option)
                                Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: AppColor.primary,
                                ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _selectImageStyle() async {
    final result = await _showSingleChoiceSheet(
      title: 'Select Style',
      options: const [
        'Industrial Style',
        'Modern Minimalist',
        'Nordic Style',
        'Cream Aesthetic',
      ],
      initialValue: _selectedImageStyle,
    );
    if (result == null) return;
    setState(() {
      _selectedImageStyle = result;
    });
  }

  Future<void> _selectSourceType() async {
    final result = await _showSingleChoiceSheet(
      title: 'Source Type',
      options: const [
        'Original Work',
        'Inspiration Reference',
        'Renovation Record',
        'Product Recommendation',
      ],
      initialValue: _selectedSourceType,
    );
    if (result == null) return;
    setState(() {
      _selectedSourceType = result;
    });
  }

  Future<ForumMedia> _generateTextCoverMedia() async {
    final text = _contentController.text.trim();
    final bytes = await ForumTextCoverGenerator.generatePngBytes(text);
    final directory = await getTemporaryDirectory();
    final file = File(
      '${directory.path}/forum_text_cover_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(bytes, flush: true);
    final url = await _service.uploadForumImage(file.path);
    return ForumMedia(
      type: 'IMAGE',
      url: url,
      thumbUrl: url,
      ratioWidth: ForumTextCoverGenerator.designWidth,
      ratioHeight: ForumTextCoverGenerator.designHeight,
      durationSeconds: 0,
      width: ForumTextCoverGenerator.outputWidth,
      height: ForumTextCoverGenerator.outputHeight,
    );
  }

  Future<List<ForumMedia>> _mediaListForPublish() async {
    if (_mediaList.isNotEmpty) {
      return List<ForumMedia>.from(_mediaList);
    }
    if (_isEditingPublishedPost) {
      return const [];
    }
    return [await _generateTextCoverMedia()];
  }

  Future<void> _addRoomCategory() async {
    var inputValue = '';
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Add Room Category'),
          content: TextField(
            maxLength: 16,
            onChanged: (value) {
              inputValue = value;
            },
            decoration: InputDecoration(
              hintText: 'Enter category name',
              counterText: '',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(inputValue.trim()),
              child: Text('Add'),
            ),
          ],
        );
      },
    );
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty || _imageRoomCategories.contains(trimmed)) return;
    setState(() {
      _imageRoomCategories.add(trimmed);
      _selectedImageRoomCategory = trimmed;
    });
  }

  void _insertMention() {
    _insertPublishText('@');
  }

  Future<void> _saveDraft() async {
    if (_savingDraft) return;
    setState(() {
      _savingDraft = true;
    });
    try {
      final topicIds = _topics
          .where((item) => item.selected)
          .map((e) => e.id)
          .toList();
      if (_isEditingPublishedPost) {
        await _service.updatePost(
          postId: widget.postId!,
          title: _requestTitle,
          content: _contentController.text.trim(),
          topicIds: topicIds,
          mediaList: _mediaList,
        );
      } else if ((_draftId ?? '').isNotEmpty) {
        await _service.updateDraft(
          draftId: _draftId!,
          title: _requestTitle,
          content: _contentController.text.trim(),
          topicIds: topicIds,
          mediaList: _mediaList,
        );
      } else {
        _draftId = await _service.createDraft(
          title: _requestTitle,
          content: _contentController.text.trim(),
          topicIds: topicIds,
          mediaList: _mediaList,
        );
      }
      if (!mounted) return;
      setState(() {
        _savingDraft = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditingPublishedPost
                ? 'The post has been saved.'
                : 'Draft saved successfully.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _savingDraft = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _publish() async {
    if (_publishing || !_canPublish) return;
    setState(() {
      _publishing = true;
    });
    try {
      final topicIds = _topics
          .where((item) => item.selected)
          .map((e) => e.id)
          .toList();
      final publishMediaList = await _mediaListForPublish();
      if (_isEditingPublishedPost) {
        await _service.updatePost(
          postId: widget.postId!,
          title: _requestTitle,
          content: _contentController.text.trim(),
          topicIds: topicIds,
          mediaList: publishMediaList,
        );
      } else if ((_draftId ?? '').isNotEmpty) {
        await _service.updateDraft(
          draftId: _draftId!,
          title: _requestTitle,
          content: _contentController.text.trim(),
          topicIds: topicIds,
          mediaList: publishMediaList,
        );
        await _service.publishDraft(_draftId!);
      } else {
        await _service.createPost(
          title: _requestTitle,
          content: _contentController.text.trim(),
          topicIds: topicIds,
          mediaList: publishMediaList,
        );
      }
      if (!mounted) return;
      setState(() {
        _publishing = false;
      });
      Get.back(result: true);
      Get.snackbar(
        'Success',
        _isEditingPublishedPost
            ? 'The post has been updated.'
            : 'Your post has been published.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _publishing = false;
      });
      Get.snackbar(
        'Error',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _handleClose() async {
    if (_isEditingPublishedPost) {
      Get.back();
      return;
    }
    if (!_hasUnsavedChanges) {
      Get.back();
      return;
    }
    await AppBottomSheet.show<void>(
      context: context,
      backgroundColor: Colors.transparent,
      padBottomSafeArea: false,
      builder: (sheetContext) => _buildDraftPromptSheet(),
    );
  }

  void _toggleTopic(ForumTopic topic) {
    setState(() {
      _topics = _topics
          .map(
            (item) => item.id == topic.id
                ? item.copyWith(selected: !item.selected)
                : item,
          )
          .toList(growable: false);
    });
  }

  bool get _showTopicSection =>
      _topics.any((item) => item.selected) ||
      (_topicSourcePost?.topics.isNotEmpty ?? false) ||
      (_draftId ?? '').isNotEmpty;

  Widget _buildPublishMentionPanel() {
    if (!_showPublishMentionList) return const SizedBox.shrink();
    return Container(
      height: 184,
      color: AppColor.surface,
      child: _loadingMentionSuggestions
          ? Center(child: CircularProgressIndicator(strokeWidth: 2))
          : ListView.separated(
              itemCount: _mentionSuggestions.length,
              separatorBuilder: (context, index) => Padding(
                padding: EdgeInsets.only(left: 58),
                child: Divider(height: 1, color: AppColor.divider),
              ),
              itemBuilder: (context, index) {
                final user = _mentionSuggestions[index];
                return ListTile(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 2,
                  ),
                  leading: ClipOval(
                    child: ForumNetworkImage(
                      imageUrl: user.avatar,
                      width: 36,
                      height: 36,
                      radius: 18,
                    ),
                  ),
                  title: Text(
                    user.displayName,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColor.textSecondary,
                    ),
                  ),
                  onTap: () => _insertPublishMention(user),
                );
              },
            ),
    );
  }

  Widget _buildPublishBottomBar() {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: AppColor.surface,
        border: Border(top: BorderSide(color: Color(0xFFDADADA), width: 0.5)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          _buildPublishAction(
            icon: const _ForumSvgIcon(
              'assets/images/forum/forum_publish_image.svg',
              size: 22,
            ),
            label: 'Add photo',
            onTap: _pickImages,
          ),
          SizedBox(width: 18),
          _buildPublishAction(
            icon: const _ForumSvgIcon(
              'assets/images/forum/forum_publish_video.svg',
              size: 22,
            ),
            label: 'Add video',
            onTap: _pickVideo,
          ),
          SizedBox(width: 18),
          _buildPublishAction(
            icon: const _ForumSvgIcon(
              'assets/images/forum/forum_publish_mention.svg',
              size: 20,
            ),
            label: 'Users',
            onTap: _insertMention,
          ),
        ],
      ),
    );
  }

  Widget _buildPublishAction({
    required Widget icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          SizedBox(width: 30, height: 30, child: Center(child: icon)),
          SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(fontSize: 14, color: AppColor.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildDraftPromptSheet() {
    final bottomInset = AppBottomSheet.bottomInset(context);
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            color: AppColor.surfaceSoft,
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 19),
            child: Text(
              'Do you want to save it as a draft?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColor.textPrimary),
            ),
          ),
          Container(
            width: double.infinity,
            color: Colors.white,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 70,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                            Get.back();
                          },
                          child: SizedBox(
                            height: 36,
                            child: Center(
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            Navigator.of(context).pop();
                            await _saveDraft();
                            if (!mounted) return;
                            Get.back();
                          },
                          child: SizedBox(
                            height: 36,
                            child: Center(
                              child: Text(
                                'Save Draft',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF1FA74C),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: bottomInset),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaDeleteBadge({required VoidCallback onTap}) {
    return Positioned(
      top: 2,
      right: 2,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 18,
          height: 18,
          decoration: const BoxDecoration(
            color: Color(0xB3000000),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.close, size: 12, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildPublishMediaSection() {
    if (_mediaList.isEmpty) return const SizedBox.shrink();
    final hasVideo = _mediaList.any((item) => item.isVideo);
    if (hasVideo) {
      final media = _mediaList.first;
      final tile = Container(
        width: 146,
        height: 146,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          image: media.thumbUrl.isNotEmpty
              ? DecorationImage(
                  image: NetworkImage(media.thumbUrl),
                  fit: BoxFit.cover,
                )
              : null,
          color: media.thumbUrl.isEmpty ? AppColor.placeholder : null,
        ),
        alignment: Alignment.center,
        child: media.thumbUrl.isEmpty ? const ForumPlayBadge() : null,
      );
      return Padding(
        padding: EdgeInsets.only(top: 18),
        child: LongPressDraggable<int>(
          data: 0,
          onDragStarted: () {
            setState(() {
              _showDeleteZone = true;
            });
          },
          onDragEnd: (_) {
            if (mounted) {
              setState(() {
                _showDeleteZone = false;
              });
            }
          },
          feedback: Material(
            color: Colors.transparent,
            child: Opacity(opacity: 0.92, child: tile),
          ),
          childWhenDragging: Opacity(opacity: 0.35, child: tile),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              GestureDetector(
                onTap: _videoThumbnailPaths.isEmpty ? null : _reselectVideoCover,
                child: Stack(
                  children: [
                    tile,
                    Positioned(
                      left: 0,
                      bottom: 0,
                      child: Container(
                        width: 146,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(4),
                          ),
                        ),
                        alignment: Alignment.centerLeft,
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          _formatDuration(media.durationSeconds),
                          style: TextStyle(fontSize: 13, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _buildMediaDeleteBadge(onTap: () => _removeMediaAt(0)),
            ],
          ),
        ),
      );
    }

    const tileSize = 90.0;
    return Padding(
      padding: EdgeInsets.only(top: 18),
      child: Wrap(
        spacing: 7,
        runSpacing: 7,
        children: [
          for (var index = 0; index < _mediaList.length; index++)
            _buildDraggableMediaTile(index, tileSize),
          GestureDetector(
            onTap: _pickImages,
            child: Container(
              width: tileSize,
              height: tileSize,
              decoration: BoxDecoration(
                color: AppColor.surfaceSoft,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Center(
                child: SizedBox(
                  width: 30,
                  height: 30,
                  child: Stack(
                    children: [
                      Center(
                        child: SizedBox(
                          width: 2,
                          height: 22,
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: AppColor.border),
                          ),
                        ),
                      ),
                      Center(
                        child: SizedBox(
                          width: 22,
                          height: 2,
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: AppColor.border),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDraggableMediaTile(int index, double tileSize) {
    final media = _mediaList[index];
    final tile = ForumNetworkImage(
      imageUrl: media.displayUrl,
      width: tileSize,
      height: tileSize,
      radius: 4,
    );
    return LongPressDraggable<int>(
      data: index,
      onDragStarted: () {
        setState(() {
          _showDeleteZone = true;
        });
      },
      onDragEnd: (_) {
        if (mounted) {
          setState(() {
            _showDeleteZone = false;
          });
        }
      },
      feedback: Material(
        color: Colors.transparent,
        child: Opacity(opacity: 0.92, child: tile),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: tile),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          tile,
          _buildMediaDeleteBadge(onTap: () => _removeMediaAt(index)),
        ],
      ),
    );
  }

  Widget _buildImageEditorTopGrid() {
    const tileSize = 81.0;
    return Wrap(
      spacing: 8,
      runSpacing: 9,
      children: [
        for (var index = 0; index < _mediaList.length; index++)
          _buildImageEditorSourceTile(index, tileSize),
        if (_mediaList.length < 10)
          GestureDetector(
            onTap: _pickImages,
            child: Container(
              width: tileSize,
              height: tileSize,
              decoration: BoxDecoration(
                color: Color(0xFFEEEEEE),
                borderRadius: BorderRadius.circular(4),
              ),
              alignment: Alignment.center,
              child: const _ForumSvgIcon(
                'assets/images/forum/forum_publish_plus_black.svg',
                size: 21,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildImageEditorSourceTile(int index, double tileSize) {
    final media = _mediaList[index];
    final assigned = _isImageAssigned(media);
    final tileChild = Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Opacity(
            opacity: assigned ? 0.5 : 1,
            child: ForumNetworkImage(
              imageUrl: media.displayUrl,
              width: tileSize,
              height: tileSize,
              radius: 4,
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          width: 20,
          height: 20,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _ForumSvgIcon(
                assigned
                    ? 'assets/images/forum/forum_photo_picker_indicator_selected.svg'
                    : 'assets/images/forum/forum_photo_picker_indicator_unselected.svg',
                size: 20,
              ),
              if (assigned)
                Center(
                  child: _ForumSvgIcon(
                    'assets/images/forum/forum_photo_picker_indicator_check.svg',
                    size: 11,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    return LongPressDraggable<int>(
      data: index,
      onDragStarted: () {
        setState(() {
          _showDeleteZone = true;
        });
      },
      onDragEnd: (_) {
        if (!mounted) return;
        setState(() {
          _showDeleteZone = false;
        });
      },
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: tileSize,
          height: tileSize,
          child: Opacity(opacity: 0.92, child: tileChild),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: tileChild),
      child: GestureDetector(
        onTap: () => _toggleImageRoomAssignment(media),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(width: tileSize, height: tileSize, child: tileChild),
            Positioned(
              top: 4,
              left: 4,
              child: GestureDetector(
                onTap: () => _removeMediaAt(index),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: Color(0xB3000000),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 12, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomCategoryChip(String label, {required bool selected}) {
    final isCustom = !_imageRoomCategories.take(4).contains(label);
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedImageRoomCategory = label;
        });
      },
      child: Container(
        height: 22,
        padding: EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.black : Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.black, width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: selected ? Colors.white : AppColor.textPrimary,
              ),
            ),
            if (selected && isCustom) ...[
              SizedBox(width: 4),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _imageRoomCategories.remove(label);
                    _imageRoomAssignments.removeWhere(
                      (key, value) => value == label,
                    );
                    _selectedImageRoomCategory = _imageRoomCategories.first;
                  });
                },
                child: Icon(Icons.close, size: 12, color: Colors.white),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAssignedRoomGrid() {
    const tileSize = 81.0;
    final assigned = _assignedImagesForRoom(_selectedImageRoomCategory);
    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => true,
      onAcceptWithDetails: (details) {
        final index = details.data;
        if (index >= 0 && index < _mediaList.length) {
          _assignImageToSelectedRoom(_mediaList[index]);
        }
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          constraints: const BoxConstraints(minHeight: 81),
          alignment: Alignment.topLeft,
          child: Wrap(
            spacing: 8,
            runSpacing: 9,
            children: [
              for (final media in assigned)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    GestureDetector(
                      onTap: () => _toggleImageRoomAssignment(media),
                      child: ForumNetworkImage(
                        imageUrl: media.displayUrl,
                        width: tileSize,
                        height: tileSize,
                        radius: 4,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      left: 4,
                      child: GestureDetector(
                        onTap: () {
                          final index = _mediaList.indexWhere(
                            (item) => item.url == media.url,
                          );
                          if (index >= 0) {
                            _removeMediaAt(index);
                          }
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            color: Color(0xB3000000),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  void _showImageCoverUnavailableTip() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('At least 2 images are required to set a cover.'),
      ),
    );
  }

  Widget _buildImageEditorActionRow({
    required String label,
    required VoidCallback onTap,
    bool requiredFlag = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 49,
        child: Row(
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textPrimary,
                ),
                children: [
                  if (requiredFlag)
                    const TextSpan(
                      text: '*',
                      style: TextStyle(color: Color(0xFFFB1515)),
                    ),
                  TextSpan(text: label),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: 16,
              height: 16,
              child: Image.asset(
                'assets/images/ic_right_arrow_gray_16_16.png',
                width: 16,
                height: 16,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageEditorBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 32,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _titleController,
                  maxLines: 1,
                  maxLength: 35,
                  onChanged: (_) {
                    if (mounted) setState(() {});
                  },
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: 'Good headlines attract more people!',
                    border: InputBorder.none,
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: AppColor.textMuted,
                    ),
                  ),
                  style: TextStyle(fontSize: 14, color: AppColor.textPrimary),
                ),
              ),
              SizedBox(width: 12),
              Text(
                '${_titleController.text.length.clamp(0, 35)}',
                style: TextStyle(fontSize: 13, color: AppColor.textMuted),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: AppColor.divider),
        SizedBox(
          height: 98,
          child: TextField(
            controller: _contentController,
            focusNode: _contentFocusNode,
            expands: true,
            minLines: null,
            maxLines: null,
            maxLength: 500,
            inputFormatters: _ForumMentionTextInputFormatter.formatters,
            textAlignVertical: TextAlignVertical.top,
            cursorColor: const Color(0xFF1FA74C),
            cursorHeight: 13 * 1.35,
            decoration: InputDecoration(
              counterText: '',
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            style: TextStyle(
              fontSize: 13,
              height: 1.35,
              color: AppColor.textPrimary,
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '${_contentCount.clamp(0, 500)}/500',
            style: TextStyle(fontSize: 13, color: AppColor.textMuted),
          ),
        ),
        Divider(height: 1, color: AppColor.divider),
        SizedBox(height: 12),
        Text(
          'Edit Pictures',
          style: TextStyle(fontSize: 14, color: AppColor.textPrimary),
        ),
        SizedBox(height: 6),
        _buildImageEditorTopGrid(),
        SizedBox(height: 6),
        Text(
          'Drag and drop to the appropriate room',
          style: TextStyle(fontSize: 10, color: AppColor.textSecondary),
        ),
        SizedBox(height: 10),
        Text(
          'Room Category',
          style: TextStyle(fontSize: 14, color: AppColor.textPrimary),
        ),
        SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final room in _imageRoomCategories)
              _buildRoomCategoryChip(
                room,
                selected: room == _selectedImageRoomCategory,
              ),
            GestureDetector(
              onTap: _addRoomCategory,
              child: SizedBox(
                width: 22,
                height: 22,
                child: _ForumSvgIcon(
                  'assets/images/forum/forum_publish_add_room.svg',
                  size: 22,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        _buildAssignedRoomGrid(),
        SizedBox(height: 12),
        Divider(height: 1, color: AppColor.divider),
        _buildImageEditorActionRow(
          label: 'Crop/Select Thumbnail',
          onTap: _mediaList.length > 1
              ? _selectImageCover
              : _showImageCoverUnavailableTip,
        ),
        _buildImageEditorActionRow(
          label: 'Select Style',
          onTap: _selectImageStyle,
          requiredFlag: true,
        ),
        _buildImageEditorActionRow(
          label: 'Source Type',
          onTap: _selectSourceType,
          requiredFlag: true,
        ),
      ],
    );
  }

  String _formatDuration(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remain = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remain';
  }

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.of(context).viewInsets.bottom;
    return EdgeSwipeBackWrapper(
      onBackRequested: _handleClose,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          await _handleClose();
        },
        child: Scaffold(
          backgroundColor: AppColor.pageBackground,
          resizeToAvoidBottomInset: true,
          body: Stack(
            children: [
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(14, 14, 14, 0),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: _handleClose,
                        behavior: HitTestBehavior.opaque,
                        child: const SizedBox(
                          width: 24,
                          height: 24,
                          child: AppBackIcon(),
                        ),
                      ),
                      SizedBox(width: 16),
                      Text(
                        _isImageEditorMode
                            ? 'Creat your idea'
                            : (_isEditingPublishedPost
                                  ? 'Edit post'
                                  : 'Creat a post'),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColor.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      if (!_isEditingPublishedPost)
                        GestureDetector(
                          onTap: _saveDraft,
                          behavior: HitTestBehavior.opaque,
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: _savingDraft
                                ? Padding(
                                    padding: EdgeInsets.all(4),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColor.textPrimary,
                                    ),
                                  )
                                : Stack(
                                    children: [
                                      Positioned.fill(
                                        child: _ForumSvgIcon(
                                          'assets/images/forum/forum_save_draft_box.svg',
                                          size: 24,
                                        ),
                                      ),
                                      Positioned.fill(
                                        child: _ForumSvgIcon(
                                          'assets/images/forum/forum_save_draft_arrow.svg',
                                          size: 24,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      if (!_isEditingPublishedPost) SizedBox(width: 12),
                      GestureDetector(
                        onTap: _publish,
                        child: Container(
                          width: 65,
                          height: 28,
                          decoration: BoxDecoration(
                            color: _canPublish
                                ? Color(0xFF1FA74C)
                                : Color(0xFF8FD49A),
                            borderRadius: BorderRadius.circular(14.5),
                          ),
                          alignment: Alignment.center,
                          child: _publishing
                              ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  _isEditingPublishedPost ? 'Save' : 'Send',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(14, 16, 14, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_isImageEditorMode)
                          _buildImageEditorBody()
                        else ...[
                          SizedBox(
                            height: 220,
                            child: Stack(
                              children: [
                                TextField(
                                  controller: _contentController,
                                  focusNode: _contentFocusNode,
                                  maxLines: null,
                                  minLines: null,
                                  expands: true,
                                  inputFormatters:
                                      _ForumMentionTextInputFormatter.formatters,
                                  textAlignVertical: TextAlignVertical.top,
                                  cursorColor: const Color(0xFF1FA74C),
                                  cursorHeight: 13 * 1.35,
                                  decoration: InputDecoration(
                                    hintText: 'Please enter content',
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.zero,
                                    hintStyle: TextStyle(
                                      fontSize: 13,
                                      height: 1.35,
                                      color: AppColor.textMuted,
                                    ),
                                  ),
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.35,
                                    color: AppColor.textPrimary,
                                  ),
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Text(
                                    '${_contentCount.clamp(0, 500)}/500',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColor.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_showTopicSection) ...[
                            SizedBox(height: 12),
                            if (_loadingTopics)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            else
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _topics
                                    .map(
                                      (topic) => GestureDetector(
                                        onTap: () => _toggleTopic(topic),
                                        child: Container(
                                          height: 24,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 13,
                                          ),
                                          decoration: BoxDecoration(
                                            color: topic.selected
                                                ? Color(0xFF8FD49A)
                                                : Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                            border: Border.all(
                                              color: AppColor.border,
                                              width: 0.5,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            topic.displayName,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: topic.selected
                                                  ? Colors.white
                                                  : AppColor.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(growable: false),
                              ),
                          ],
                          if (_mediaList.isNotEmpty)
                            SizedBox(height: _showTopicSection ? 40 : 80),
                          _buildPublishMediaSection(),
                        ],
                      ],
                    ),
                  ),
                ),
                  ],
                ),
              ),
              if (_loadingDraftDetail)
                Positioned.fill(
                  child: ColoredBox(
                    color: AppColor.pageBackground.withValues(alpha: 0.72),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColor.primary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: ColoredBox(
            color: _showDeleteZone
                ? const Color(0xFFFF8E8E)
                : AppColor.surface,
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(bottom: keyboardInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildPublishMentionPanel(),
                  if (_showDeleteZone)
                    DragTarget<int>(
                      onWillAcceptWithDetails: (details) => true,
                      onAcceptWithDetails: (details) {
                        _removeMediaAt(details.data);
                      },
                      builder: (context, candidateData, rejectedData) {
                        return Container(
                          height: 76,
                          alignment: const Alignment(0, -0.05),
                          child: Text(
                            'Drag here to delete',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    )
                  else if (!_isImageEditorMode)
                    _buildPublishBottomBar(),
                  SizedBox(
                    height: MediaQuery.viewPaddingOf(context).bottom,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ForumPhotoPickerPage extends StatefulWidget {
  const ForumPhotoPickerPage({super.key, required this.maxSelection});

  final int maxSelection;

  @override
  State<ForumPhotoPickerPage> createState() => _ForumPhotoPickerPageState();
}

class _ForumPhotoPickerPageState extends State<ForumPhotoPickerPage>
    with WidgetsBindingObserver {
  final ImagePicker _picker = ImagePicker();
  final ScrollController _scrollController = ScrollController();
  final Map<String, AssetEntity> _selectedAssets = {};

  List<AssetPathEntity> _albums = const [];
  AssetPathEntity? _currentAlbum;
  List<AssetEntity> _assets = const [];

  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  bool _confirming = false;
  bool _permissionDenied = false;
  int _page = 0;
  bool _reloadOnResume = false;

  String get _albumTitle {
    if (_currentAlbum == null) return 'Recent Projects';
    if (_currentAlbum!.isAll) return 'Recent Projects';
    return _currentAlbum!.name;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onScroll);
    _loadAlbums();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted && _reloadOnResume) {
      _reloadOnResume = false;
      _loadAlbums();
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loadingMore || !_hasMore) return;
    if (_scrollController.position.extentAfter < 600) {
      _loadAssets();
    }
  }

  Future<void> _loadAlbums() async {
    setState(() {
      _loading = true;
      _permissionDenied = false;
    });
    final permission = await PhotoManager.requestPermissionExtend(
      requestOption: const PermissionRequestOption(
        iosAccessLevel: IosAccessLevel.readWrite,
        androidPermission: AndroidPermission(
          type: RequestType.image,
          mediaLocation: false,
        ),
      ),
    );
    if (!permission.hasAccess) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _permissionDenied = true;
      });
      return;
    }

    final filter = FilterOptionGroup(
      orders: const [OrderOption(type: OrderOptionType.createDate, asc: false)],
    );
    final albums = await PhotoManager.getAssetPathList(
      hasAll: true,
      onlyAll: false,
      type: RequestType.image,
      filterOption: filter,
    );
    if (!mounted) return;
    final current = albums.where((item) => item.isAll).isNotEmpty
        ? albums.firstWhere((item) => item.isAll)
        : (albums.isNotEmpty ? albums.first : null);
    setState(() {
      _albums = albums;
      _currentAlbum = current;
      _assets = const [];
      _page = 0;
      _hasMore = true;
      _loading = false;
    });
    await _loadAssets(refresh: true);
  }

  Future<void> _loadAssets({bool refresh = false}) async {
    final album = _currentAlbum;
    if (album == null) return;
    if (_loadingMore && !refresh) return;
    if (!refresh && !_hasMore) return;
    setState(() {
      _loadingMore = true;
    });
    final nextPage = refresh ? 0 : _page;
    final items = await album.getAssetListPaged(page: nextPage, size: 80);
    if (!mounted) return;
    setState(() {
      _loadingMore = false;
      _page = nextPage + 1;
      _hasMore = items.length == 80;
      _assets = refresh ? items : [..._assets, ...items];
    });
  }

  Future<void> _selectAlbum() async {
    if (_albums.isEmpty) return;
    final selected = await AppBottomSheet.show<AssetPathEntity>(
      context: context,
      backgroundColor: AppColor.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: _albums.length,
            separatorBuilder: (context, index) =>
                Divider(height: 1, color: AppColor.divider),
            itemBuilder: (context, index) {
              final album = _albums[index];
              final isSelected = album.id == _currentAlbum?.id;
              return ListTile(
                title: Text(album.isAll ? 'Recent Projects' : album.name),
                trailing: isSelected
                    ? Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: AppColor.primary,
                      )
                    : null,
                onTap: () => Navigator.of(sheetContext).pop(album),
              );
            },
          ),
        );
      },
    );
    if (selected == null || selected.id == _currentAlbum?.id) return;
    setState(() {
      _currentAlbum = selected;
      _assets = const [];
      _page = 0;
      _hasMore = true;
    });
    await _loadAssets(refresh: true);
  }

  void _toggleSelectAsset(AssetEntity entity) {
    final alreadySelected = _selectedAssets.containsKey(entity.id);
    if (!alreadySelected && _selectedAssets.length >= widget.maxSelection) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('You can select up to ${widget.maxSelection} images.'),
        ),
      );
      return;
    }
    setState(() {
      if (alreadySelected) {
        _selectedAssets.remove(entity.id);
      } else {
        _selectedAssets[entity.id] = entity;
      }
    });
  }

  Future<void> _pickCameraImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 92,
    );
    if (file == null || !mounted) return;
    final validationError = await MediaUploadLimits.validateImagePath(file.path);
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validationError)),
      );
      return;
    }
    Get.back(result: [file.path]);
  }

  Future<void> _confirmSelection() async {
    if (_selectedAssets.isEmpty || _confirming) return;
    setState(() {
      _confirming = true;
    });
    try {
      final paths = <String>[];
      for (final asset in _selectedAssets.values) {
        final file = await asset.file;
        if (file != null && file.path.trim().isNotEmpty) {
          paths.add(file.path);
        }
      }
      if (!mounted) return;
      setState(() {
        _confirming = false;
      });
      if (paths.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to read the image. Please try again.'),
          ),
        );
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      final validPaths = await MediaUploadLimits.filterValidImagePaths(
        paths,
        onRejected: (message) {
          messenger.showSnackBar(SnackBar(content: Text(message)));
        },
      );
      if (validPaths.isEmpty) {
        return;
      }
      Get.back(result: validPaths);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _confirming = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Widget _buildPickerHeader() {
    final count = _selectedAssets.length;
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 14, 14, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: Get.back,
            behavior: HitTestBehavior.opaque,
            child: const SizedBox(
              width: 24,
              height: 24,
              child: AppBackIcon(),
            ),
          ),
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: _permissionDenied ? null : _selectAlbum,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _albumTitle,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    SizedBox(width: 4),
                    const _ForumSvgIcon(
                      'assets/images/forum/forum_photo_picker_dropdown.svg',
                      size: 12,
                    ),
                  ],
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: count > 0 ? _confirmSelection : null,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 86,
              child: Align(
                alignment: Alignment.centerRight,
                child: _confirming
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColor.primary,
                        ),
                      )
                    : Text(
                        'Confirm($count)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: count > 0
                              ? AppColor.primary
                              : Color(0xFFBDBDBD),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionFooter() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        32,
        12,
        32,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Photo library access is required to select images.',
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColor.textPrimary),
            ),
          ),
          SizedBox(height: 14),
          GestureDetector(
            onTap: () {
              _reloadOnResume = true;
              PhotoManager.openSetting();
            },
            child: Container(
              height: 40,
              padding: EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: AppColor.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Text(
                'Open Settings',
                style: TextStyle(fontSize: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    final itemCount = _assets.length + 1 + (_loadingMore ? 4 : 0);
    return GridView.builder(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(3, 12, 3, 12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 3,
        crossAxisSpacing: 3,
        childAspectRatio: 1,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index == 0) {
          return GestureDetector(
            onTap: _pickCameraImage,
            child: Container(
              color: AppColor.surfaceSoft,
              alignment: Alignment.center,
              child: const _ForumSvgIcon(
                'assets/images/forum/forum_photo_picker_camera.svg',
                size: 30,
              ),
            ),
          );
        }
        final assetIndex = index - 1;
        if (assetIndex >= _assets.length) {
          return Container(color: AppColor.placeholder);
        }
        final asset = _assets[assetIndex];
        final selected = _selectedAssets.containsKey(asset.id);
        return _ForumPhotoPickerAssetTile(
          entity: asset,
          selected: selected,
          onTap: () => _toggleSelectAsset(asset),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildPickerHeader(),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        _buildGrid(),
                        if (_loading && !_permissionDenied && _assets.isEmpty)
                          Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                  ),
                  if (_permissionDenied) _buildPermissionFooter(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ForumPhotoPickerAssetTile extends StatefulWidget {
  const _ForumPhotoPickerAssetTile({
    required this.entity,
    required this.selected,
    required this.onTap,
  });

  final AssetEntity entity;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_ForumPhotoPickerAssetTile> createState() =>
      _ForumPhotoPickerAssetTileState();
}

class _ForumPhotoPickerAssetTileState
    extends State<_ForumPhotoPickerAssetTile> {
  late Future<Uint8List?> _thumbnailFuture;

  @override
  void initState() {
    super.initState();
    _thumbnailFuture = widget.entity.thumbnailDataWithSize(
      const ThumbnailSize.square(240),
      quality: 80,
    );
  }

  @override
  void didUpdateWidget(covariant _ForumPhotoPickerAssetTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entity.id != widget.entity.id) {
      _thumbnailFuture = widget.entity.thumbnailDataWithSize(
        const ThumbnailSize.square(240),
        quality: 80,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FutureBuilder<Uint8List?>(
            future: _thumbnailFuture,
            builder: (context, snapshot) {
              if (snapshot.data == null || snapshot.data!.isEmpty) {
                return Container(color: AppColor.placeholder);
              }
              return Image.memory(snapshot.data!, fit: BoxFit.cover);
            },
          ),
          Positioned(
            top: 4,
            right: 4,
            width: 20,
            height: 20,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _ForumSvgIcon(
                  widget.selected
                      ? 'assets/images/forum/forum_photo_picker_indicator_selected.svg'
                      : 'assets/images/forum/forum_photo_picker_indicator_unselected.svg',
                  size: 20,
                ),
                if (widget.selected)
                  Center(
                    child: _ForumSvgIcon(
                      'assets/images/forum/forum_photo_picker_indicator_check.svg',
                      size: 11,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ForumUserBundle {
  List<ForumMentionUser> items = const [];
  String cursor = '';
  bool hasMore = true;
  bool loading = false;
  String? error;
}

class ForumImageViewerPage extends StatefulWidget {
  const ForumImageViewerPage({
    super.key,
    required this.mediaList,
    this.initialIndex = 0,
  });

  final List<ForumMedia> mediaList;
  final int initialIndex;

  /// 全屏看图：不透明黑色底 + 关闭无淡出，避免与详情页同图叠影闪一下。
  static Future<void> open({
    required BuildContext context,
    required List<ForumMedia> mediaList,
    int initialIndex = 0,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'ImageViewer',
      barrierColor: Colors.black,
      transitionDuration: Duration.zero,
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          child,
      pageBuilder: (context, animation, secondaryAnimation) {
        return ForumImageViewerPage(
          mediaList: mediaList,
          initialIndex: initialIndex,
        );
      },
    );
  }

  @override
  State<ForumImageViewerPage> createState() => _ForumImageViewerPageState();
}

class _ForumImageViewerPageState extends State<ForumImageViewerPage> {
  static const double _dismissDragThreshold = 72;

  late final PageController _pageController = PageController(
    initialPage: widget.initialIndex,
  );
  late final PhotoViewScaleStateController _scaleStateController =
      PhotoViewScaleStateController();
  int _currentIndex = 0;
  bool _closing = false;
  Offset _dragOffset = Offset.zero;
  Offset? _dragStartPosition;
  bool _dismissDragActive = false;
  int _activePointerCount = 0;
  bool _suppressTapClose = false;
  bool _hadMultiTouchThisGesture = false;

  void _scheduleResetTapCloseSuppression() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _activePointerCount > 0) return;
      _suppressTapClose = false;
      _hadMultiTouchThisGesture = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(
      0,
      widget.mediaList.isEmpty ? 0 : widget.mediaList.length - 1,
    );
  }

  bool get _canDragToDismiss =>
      _scaleStateController.scaleState == PhotoViewScaleState.initial;

  void _resetDismissDrag() {
    _dismissDragActive = false;
    _dragOffset = Offset.zero;
    _dragStartPosition = null;
  }

  void _handleDismissPointerDown(PointerDownEvent event) {
    _activePointerCount++;
    if (_activePointerCount > 1) {
      _hadMultiTouchThisGesture = true;
      _suppressTapClose = true;
    }
    if (!_canDragToDismiss) return;
    _dragStartPosition = event.position;
  }

  void _handleDismissPointerMove(PointerMoveEvent event) {
    if (!_canDragToDismiss || _dragStartPosition == null) return;
    final delta = event.position - _dragStartPosition!;
    if (!_dismissDragActive) {
      if (delta.distance < 8) return;
      // 仅垂直方向触发关闭，水平滑动留给 PageView 切图。
      if (delta.dy.abs() <= delta.dx.abs()) return;
      _dismissDragActive = true;
    }
    setState(() {
      _dragOffset = Offset(0, delta.dy);
    });
  }

  void _handleDismissPointerUp(PointerUpEvent event) {
    if (_activePointerCount > 0) {
      _activePointerCount--;
    }
    if (_activePointerCount == 0 && _suppressTapClose) {
      _scheduleResetTapCloseSuppression();
    }
    if (!_dismissDragActive) {
      _dragStartPosition = null;
      return;
    }
    if (_dragOffset.dy.abs() >= _dismissDragThreshold) {
      _closeViewer();
      return;
    }
    setState(_resetDismissDrag);
  }

  void _handleDismissPointerCancel(PointerCancelEvent event) {
    if (_activePointerCount > 0) {
      _activePointerCount--;
    }
    if (_activePointerCount == 0 && _suppressTapClose) {
      _scheduleResetTapCloseSuppression();
    }
    if (_dismissDragActive) {
      setState(_resetDismissDrag);
    } else {
      _dragStartPosition = null;
    }
  }

  void _handlePhotoTapUp(
    BuildContext context,
    TapUpDetails details,
    PhotoViewControllerValue controllerValue,
  ) {
    if (_suppressTapClose || _activePointerCount > 0) return;
    _closeViewer();
  }

  void _handlePhotoScaleEnd(
    BuildContext context,
    ScaleEndDetails details,
    PhotoViewControllerValue controllerValue,
  ) {
    if (!_hadMultiTouchThisGesture) return;
    _suppressTapClose = true;
    _scheduleResetTapCloseSuppression();
  }

  ImageProvider _imageProvider(String imageUrl) {
    final url = AppImageUrl.networkUrl(imageUrl);
    final lower = url.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return CachedNetworkImageProvider(url);
    }
    return FileImage(File(url));
  }

  void _closeViewer() {
    if (_closing || !mounted) return;
    setState(() => _closing = true);
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scaleStateController.dispose();
    super.dispose();
  }

  Future<void> _saveCurrentImage() async {
    final media = widget.mediaList[_currentIndex];
    final imageUrl = media.displayUrl.isNotEmpty ? media.displayUrl : media.url;
    if (imageUrl.isEmpty || media.isVideo) {
      return;
    }
    try {
      final response = await Dio().get<List<int>>(
        imageUrl,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = Uint8List.fromList(response.data ?? const []);
      if (bytes.isEmpty) throw Exception();
      await ImageGallerySaverPlus.saveImage(bytes);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Saved to Album')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Save failed')));
    }
  }

  Future<void> _showActionSheet() async {
    await AppBottomSheet.show<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _ForumMediaActionSheet(
        children: [
          _ForumMediaActionCard(
            iconAsset: 'assets/images/forum/forum_media_save.svg',
            title: 'Save to Album',
            onTap: () async {
              Navigator.of(context).pop();
              await _saveCurrentImage();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_closing) {
      return const Material(color: Colors.black, child: SizedBox.expand());
    }

    final viewportSize = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final dragProgress = (_dragOffset.dy.abs() / 280).clamp(0.0, 1.0);
    final backdropOpacity = (1.0 - dragProgress * 0.85).clamp(0.15, 1.0);

    return Material(
      color: Colors.black.withValues(alpha: backdropOpacity),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Listener(
            onPointerDown: _handleDismissPointerDown,
            onPointerMove: _handleDismissPointerMove,
            onPointerUp: _handleDismissPointerUp,
            onPointerCancel: _handleDismissPointerCancel,
            child: GestureDetector(
              onLongPress: _showActionSheet,
              behavior: HitTestBehavior.deferToChild,
              child: Transform.translate(
                offset: _dragOffset,
                child: AbsorbPointer(
                  absorbing: _dismissDragActive,
                  child: SizedBox(
                    width: viewportSize.width,
                    height: viewportSize.height,
                    child: PageView.builder(
                    controller: _pageController,
                    physics: _dismissDragActive
                        ? const NeverScrollableScrollPhysics()
                        : const PageScrollPhysics(),
                    onPageChanged: (index) {
                      setState(() {
                        _currentIndex = index;
                        _resetDismissDrag();
                      });
                    },
                    itemCount: widget.mediaList.length,
                    itemBuilder: (context, index) {
                      final media = widget.mediaList[index];
                      final imageUrl = media.displayUrl.isNotEmpty
                          ? media.displayUrl
                          : media.url;
                      if (imageUrl.isEmpty) {
                        return ColoredBox(
                          color: Colors.black,
                          child: Center(
                            child: SvgPicture.asset(
                              'assets/images/forum/forum_video_play.svg',
                              width: 56,
                              height: 56,
                            ),
                          ),
                        );
                      }
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Positioned.fill(
                            child: PhotoView(
                              imageProvider: _imageProvider(imageUrl),
                              scaleStateController: index == _currentIndex
                                  ? _scaleStateController
                                  : null,
                              customSize: viewportSize,
                              initialScale: PhotoViewComputedScale.contained,
                              minScale: PhotoViewComputedScale.contained,
                              maxScale: PhotoViewComputedScale.covered * 2.5,
                              basePosition: Alignment.center,
                              backgroundDecoration: const BoxDecoration(
                                color: Colors.black,
                              ),
                              filterQuality: FilterQuality.high,
                              onTapUp: _handlePhotoTapUp,
                              onScaleEnd: _handlePhotoScaleEnd,
                            ),
                          ),
                          if (media.isVideo)
                            Center(
                              child: SvgPicture.asset(
                                'assets/images/forum/forum_video_play.svg',
                                width: 56,
                                height: 56,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          ),
          if (widget.mediaList.length > 1)
            Positioned(
              top: topInset + 12,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${_currentIndex + 1}/${widget.mediaList.length}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ForumVideoViewerPage extends StatefulWidget {
  const ForumVideoViewerPage({
    super.key,
    required this.post,
    this.media,
    this.initialPosition = Duration.zero,
  });

  final ForumPostCard post;
  final ForumMedia? media;
  final Duration initialPosition;

  @override
  State<ForumVideoViewerPage> createState() => _ForumVideoViewerPageState();
}

class _ForumVideoViewerPageState extends State<ForumVideoViewerPage> {
  final ForumApiService _service = ForumApiService.instance;
  VideoPlayerController? _controller;
  late ForumPostCard _post;
  double _speed = 1.0;
  bool _hasStartedPlayback = false;
  bool _shareLoading = false;

  ForumMedia? get _selectedMedia => widget.media ?? _post.primaryMedia;

  @override
  void initState() {
    super.initState();
    _post = widget.post;
    _init();
    if (_post.authorId.trim().isNotEmpty) {
      unawaited(_loadFollowState());
    }
    unawaited(_loadPostMeta());
  }

  ForumPostCard _mergeVideoPostDetail(
    ForumPostCard detail, {
    ForumPostCard? commentTreeMeta,
  }) {
    final fallbackShareCount = commentTreeMeta != null
        ? commentTreeMeta.shareCount
        : detail.shareCount > 0
        ? detail.shareCount
        : _post.shareCount;
    final treeCollectCount = commentTreeMeta?.collectCount ?? 0;
    final fallbackCollectCount = treeCollectCount > 0
        ? treeCollectCount
        : detail.collectCount > 0
        ? detail.collectCount
        : _post.collectCount;
    final treeCommentCount = commentTreeMeta?.commentCount ?? 0;
    final fallbackCommentCount = treeCommentCount > 0
        ? treeCommentCount
        : detail.commentCount > 0
        ? detail.commentCount
        : _post.commentCount;
    final treeLikeCount = commentTreeMeta?.likeCount ?? 0;
    final fallbackLikeCount = treeLikeCount > 0
        ? treeLikeCount
        : detail.likeCount > 0
        ? detail.likeCount
        : _post.likeCount;
    return detail.copyWith(
      shareCount: fallbackShareCount,
      collectCount: fallbackCollectCount,
      commentCount: fallbackCommentCount,
      likeCount: fallbackLikeCount,
    );
  }

  String _extractAuthorIdFromContent(String content) {
    final match = RegExp(r'@\[.*?\]\(uid:([^)]+)\)').firstMatch(content);
    return match?.group(1)?.trim() ?? '';
  }

  String get _resolvedAuthorId {
    final direct = _post.authorId.trim();
    if (direct.isNotEmpty) return direct;
    return _extractAuthorIdFromContent(_post.content);
  }

  Future<void> _loadPostMeta() async {
    final postId = _post.postId.trim();
    if (postId.isEmpty) return;
    try {
      final results = await Future.wait<dynamic>([
        _service.fetchPostDetail(postId),
        _service.fetchCommentTree(postId: postId, size: 1),
      ]);
      final detail = results[0] as ForumPostCard;
      final comments = results[1] as ForumCommentPage;
      if (!mounted) return;
      final merged = _mergeVideoPostDetail(
        detail,
        commentTreeMeta: comments.postMeta,
      );
      final authorId = merged.authorId.trim().isNotEmpty
          ? merged.authorId.trim()
          : _extractAuthorIdFromContent(merged.content);
      setState(() {
        _post = authorId.isEmpty ? merged : merged.copyWith(authorId: authorId);
      });
      await _loadFollowState();
    } catch (_) {}
  }

  Future<void> _refreshAfterEdit() async {
    final previousVideoUrl = _selectedMedia?.url.trim().isNotEmpty == true
        ? _selectedMedia!.url
        : _post.videoUrl;
    await _loadPostMeta();
    if (!mounted) return;
    final newVideoUrl = _selectedMedia?.url.trim().isNotEmpty == true
        ? _selectedMedia!.url
        : _post.videoUrl;
    if (newVideoUrl.isEmpty || newVideoUrl == previousVideoUrl) return;
    await _controller?.dispose();
    _controller = null;
    _hasStartedPlayback = false;
    await _init();
  }

  Future<bool> _ensureAuthorId() async {
    if (_resolvedAuthorId.isNotEmpty) {
      if (_post.authorId.trim().isEmpty) {
        setState(() {
          _post = _post.copyWith(authorId: _resolvedAuthorId);
        });
      }
      return true;
    }
    final postId = _post.postId.trim();
    if (postId.isEmpty) return false;
    try {
      final detail = await _service.fetchPostDetail(postId);
      if (!mounted) return false;
      setState(() {
        _post = _mergeVideoPostDetail(detail);
      });
      if (_resolvedAuthorId.isNotEmpty) {
        if (_post.authorId.trim().isEmpty) {
          setState(() {
            _post = _post.copyWith(authorId: _resolvedAuthorId);
          });
        }
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> _loadFollowState() async {
    final authorId = _resolvedAuthorId;
    if (_post.isMine || authorId.isEmpty) return;
    try {
      final relation = await _service.fetchRelationState(authorId);
      if (!mounted) return;
      setState(() {
        _post = _post.copyWith(
          authorId: _post.authorId.trim().isEmpty ? authorId : _post.authorId,
          isFollowed: relation.isFollowed,
        );
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final media = _selectedMedia;
    final url = media?.isVideo == true
        ? media!.url
        : (_post.videoUrl.isNotEmpty
              ? _post.videoUrl
              : _post.primaryMedia?.url ?? '');
    if (url.isEmpty) return;
    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    try {
      await controller.initialize();
      if (widget.initialPosition > Duration.zero) {
        final safePosition = widget.initialPosition > controller.value.duration
            ? controller.value.duration
            : widget.initialPosition;
        await controller.seekTo(safePosition);
      }
      await controller.setLooping(true);
      await controller.setPlaybackSpeed(_speed);
      await controller.play();
    } catch (_) {
      await controller.dispose();
      return;
    }
    if (!mounted) {
      await controller.dispose();
      return;
    }
    setState(() {
      _controller = controller;
      _hasStartedPlayback = true;
    });
  }

  Future<void> _closeWithResult() async {
    if (!mounted) return;
    Get.back(result: _post);
  }

  Future<void> _togglePlayback() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
    if (!mounted) return;
    setState(() {
      _hasStartedPlayback = true;
    });
  }

  int get _selectedMediaIndex {
    final selected = _selectedMedia;
    if (selected == null) return 0;
    final list = _post.displayMedia;
    final index = list.indexWhere(
      (item) => item.url == selected.url && item.type == selected.type,
    );
    return index >= 0 ? index : 0;
  }

  Future<void> _openAuthorProfile() async {
    if (!await _ensureAuthorId()) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to open profile')));
      return;
    }
    final authorId = _resolvedAuthorId;
    await Get.to(() => ForumUserProfilePage(userId: authorId));
    if (!mounted || _post.isMine) return;
    await _loadFollowState();
  }

  Future<void> _openPostDetail() async {
    final controller = _controller;
    final wasPlaying = controller?.value.isPlaying == true;
    final initialPosition = controller?.value.position ?? Duration.zero;
    await controller?.pause();
    final updatedPost = await Get.to<ForumPostCard>(
      () => ForumDetailPage(
        postId: _post.postId,
        initialPost: _post,
        initialMediaIndex: _selectedMediaIndex,
        initialVideoPosition: initialPosition,
      ),
    );
    if (!mounted) return;
    if (updatedPost != null) {
      setState(() {
        _post = updatedPost;
      });
    }
    if (wasPlaying && controller != null && controller.value.isInitialized) {
      try {
        await controller.play();
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _hasStartedPlayback = true;
    });
  }

  Future<void> _toggleFollow() async {
    if (_post.isMine) return;
    if (!await _ensureAuthorId()) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to follow user')));
      return;
    }
    final authorId = _resolvedAuthorId;
    final previous = _post;
    final nextFollow = !_post.isFollowed;
    Object? requestError;
    setState(() {
      _post = _post.copyWith(isFollowed: nextFollow);
    });
    try {
      if (nextFollow) {
        await _service.followUser(authorId);
      } else {
        await _service.unfollowUser(authorId);
      }
    } catch (error) {
      requestError = error;
    }

    ForumUserRelationState? relation;
    try {
      relation = await _service.fetchRelationState(authorId);
    } catch (_) {
      relation = null;
    }

    if (!mounted) return;
    if (relation != null) {
      setState(() {
        _post = previous.copyWith(isFollowed: relation!.isFollowed);
      });
      return;
    }

    setState(() {
      _post = previous;
    });
    if (requestError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(requestError.toString())));
    }
  }

  Future<void> _toggleLike() async {
    final previous = _post;
    final next = !_post.isLiked;
    setState(() {
      _post = _post.copyWith(
        isLiked: next,
        likeCount: next
            ? _post.likeCount + 1
            : (_post.likeCount - 1).clamp(0, 1 << 30),
      );
    });
    try {
      await _service.toggleLike(
        objectType: 'POST',
        objectId: _post.postId,
        liked: previous.isLiked,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _post = previous;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _toggleCollect() async {
    final previous = _post;
    final next = !_post.isCollected;
    setState(() {
      _post = _post.copyWith(
        isCollected: next,
        collectCount: next
            ? _post.collectCount + 1
            : (_post.collectCount - 1).clamp(0, 1 << 30),
      );
    });
    try {
      await _service.toggleCollect(
        postId: _post.postId,
        collected: previous.isCollected,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _post = previous;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _submitComment({
    required String content,
    List<XFile> imageFiles = const [],
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty && imageFiles.isEmpty) return;

    final mediaList = <ForumMedia>[];
    for (final item in imageFiles) {
      final metrics = await _readForumImageRequestMetrics(item.path);
      final url = await _service.uploadForumImage(item.path);
      mediaList.add(
        ForumMedia(
          type: 'IMAGE',
          url: url,
          thumbUrl: url,
          ratioWidth: metrics.ratioWidth,
          ratioHeight: metrics.ratioHeight,
          durationSeconds: 0,
          width: metrics.width,
          height: metrics.height,
        ),
      );
    }

    await _service.createComment(
      postId: _post.postId,
      content: trimmed,
      mediaList: mediaList,
    );
    if (!mounted) return;
    setState(() {
      _post = _post.copyWith(commentCount: _post.commentCount + 1);
    });
  }

  Future<void> _showCommentInput() async {
    await AppBottomSheet.show<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColor.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (sheetContext) {
        return _ForumCommentComposerSheet(
          service: _service,
          hintText: 'Make a comment',
          onSubmit: (content, imageFiles) =>
              _submitComment(content: content, imageFiles: imageFiles),
        );
      },
    );
  }

  void _showCenterToast(String message) {
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: IgnorePointer(
          child: SafeArea(
            child: Align(
              alignment: const Alignment(0, -0.12),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(entry);
    Future.delayed(const Duration(milliseconds: 1200), () {
      entry.remove();
    });
  }

  Future<void> _showShareSheet() async {
    if (_shareLoading) return;
    setState(() {
      _shareLoading = true;
    });
    List<ForumMentionUser> contacts = const [];
    try {
      contacts = await _service.fetchRecentInteractionFriends(limit: 8);
    } catch (_) {
      try {
        contacts = await _service.searchMentions('');
      } catch (_) {
        contacts = const [];
      }
    }
    if (!mounted) return;
    setState(() {
      _shareLoading = false;
    });
    final post = _post;
    await AppBottomSheet.show<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      barrierColor: AppColor.overlay,
      builder: (sheetContext) {
        final navigator = Navigator.of(sheetContext);
        final recentFriends = contacts.take(5).toList(growable: false);
        return _ForumShareSheet(
          post: post,
          recentFriends: recentFriends,
          onFriendsTap: () async {
            navigator.pop();
            await _showFriendsShareSheet(post);
          },
          onRecentFriendTap: (friend) async {
            navigator.pop();
            await _sharePostToFriend(post, friend);
          },
          onFacebookTap: () async {
            await _service.recordShare(postId: post.postId, type: 'facebook');
            if (!mounted) return;
            navigator.pop();
          },
          onPinterestTap: () async {
            await _service.recordShare(postId: post.postId, type: 'pinterest');
            if (!mounted) return;
            navigator.pop();
          },
          onXTap: () async {
            await _service.recordShare(postId: post.postId, type: 'x');
            if (!mounted) return;
            navigator.pop();
          },
          onCopyLinkTap: () async {
            final result = await ClipboardUtil.copyText(
              post.resolvedShareLink,
              context: context,
            );
            if (!mounted) return;
            if (result == ClipboardCopyResult.success) {
              navigator.pop();
              _showCenterToast('Link copied');
            } else if (result == ClipboardCopyResult.empty) {
              _showCenterToast('No link to copy');
            }
          },
          onReportTap: _forumIsCurrentPostAuthor(post)
              ? null
              : () {
                  navigator.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Report submitted')),
                  );
                },
          onMoreTap: () async {
            final result = await ClipboardUtil.copyText(
              post.resolvedShareLink,
              context: context,
            );
            if (!mounted) return;
            if (result == ClipboardCopyResult.success) {
              await _service.recordShare(postId: post.postId, type: 'more');
              if (!mounted) return;
              navigator.pop();
              _showCenterToast('Link copied');
            } else if (result == ClipboardCopyResult.empty) {
              _showCenterToast('No link to copy');
            }
          },
          onEditTap: _forumIsCurrentPostAuthor(post)
              ? () async {
                  navigator.pop();
                  final refreshed = await _forumNavigateToPostEditor(post);
                  if (!mounted || refreshed != true) return;
                  await _refreshAfterEdit();
                }
              : null,
          onDeleteTap: _forumIsCurrentPostAuthor(post)
              ? () async {
                  final shouldDelete =
                      await _forumShowDeletePostConfirmDialog(context);
                  if (shouldDelete != true) return;
                  await _service.deletePost(post.postId);
                  if (!mounted) return;
                  await _forumFinishPostDeleted(context, navigator);
                }
              : null,
        );
      },
    );
  }

  Future<void> _showFriendsShareSheet(ForumPostCard post) async {
    await AppBottomSheet.show<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColor.overlay,
      builder: (sheetContext) {
        final navigator = Navigator.of(sheetContext);
        return _ForumFriendsShareSheet(
          service: _service,
          onSelect: (friend) async {
            navigator.pop();
            await _sharePostToFriend(post, friend);
          },
        );
      },
    );
  }

  Future<void> _sharePostToFriend(
    ForumPostCard post,
    ForumMentionUser friend,
  ) async {
    try {
      final peerId = int.tryParse(friend.userId);
      if (peerId == null) return;
      await MessageApiService.instance.sendShareMessage(
        targetConsumerId: peerId,
        msgType: 6,
        refId: post.postId,
      );
      if (mounted) {
        Get.snackbar('Success', 'Shared to ${friend.displayName}');
      }
    } catch (e) {
      if (mounted) {
        Get.snackbar('Error', e.toString());
      }
    }
  }

  Future<void> _saveVideoToAlbum() async {
    final media = _selectedMedia;
    final url = media?.isVideo == true
        ? media!.url
        : (_post.videoUrl.isNotEmpty
              ? _post.videoUrl
              : _post.primaryMedia?.url ?? '');
    if (url.isEmpty) return;
    try {
      final tempDir = await getTemporaryDirectory();
      final filePath =
          '${tempDir.path}/forum_video_${DateTime.now().millisecondsSinceEpoch}.mp4';
      await Dio().download(url, filePath);
      await ImageGallerySaverPlus.saveFile(filePath);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Saved to Album')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Save failed')));
    }
  }

  Future<void> _showVideoActionSheet() async {
    await AppBottomSheet.show<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _ForumMediaActionSheet(
        children: [
          _ForumMediaActionCard(
            iconAsset: 'assets/images/forum/forum_media_speed.svg',
            title: 'Speed',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final speed in const [0.75, 1.0, 1.25, 1.5, 2.0, 3.0])
                  GestureDetector(
                    onTap: () async {
                      final navigator = Navigator.of(context);
                      _speed = speed;
                      await _controller?.setPlaybackSpeed(speed);
                      if (!mounted) return;
                      navigator.pop();
                      setState(() {});
                    },
                    child: Padding(
                      padding: EdgeInsets.only(left: 10),
                      child: Text(
                        speed.toStringAsFixed(
                          speed == speed.roundToDouble() ? 1 : 2,
                        ),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: speed == _speed
                              ? AppColor.mainColor
                              : AppColor.textSecondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _ForumMediaActionCard(
            iconAsset: 'assets/images/forum/forum_media_save.svg',
            title: 'Save to Album',
            onTap: () async {
              Navigator.of(context).pop();
              await _saveVideoToAlbum();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAuthorTapArea() {
    return GestureDetector(
      onTap: _openAuthorProfile,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          ClipOval(
            child: ForumNetworkImage(
              imageUrl: _post.authorAvatar,
              width: 34,
              height: 34,
              radius: 17,
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              _post.authorName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFollowButton() {
    final currentUserId = _forumCurrentUserId();
    final authorId = _resolvedAuthorId;
    if (_post.isMine ||
        (currentUserId.isNotEmpty &&
            authorId.isNotEmpty &&
            authorId == currentUserId)) {
      return const SizedBox.shrink();
    }
    return GestureDetector(
      onTap: _toggleFollow,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 26,
        padding: EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: _post.isFollowed ? Colors.white : AppColor.mainColor,
          borderRadius: BorderRadius.circular(49),
          border: _post.isFollowed ? Border.all(color: AppColor.border) : null,
        ),
        alignment: Alignment.center,
        child: Text(
          _post.isFollowed ? 'Following' : 'Follow',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: _post.isFollowed ? const Color(0xFF333333) : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildVideoBackButton() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.only(left: 12),
            child: GestureDetector(
              onTap: _closeWithResult,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: const AppBackIcon(color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _resolveVideoAspectRatio({Size? videoSize}) {
    if (videoSize != null && videoSize.width > 0 && videoSize.height > 0) {
      return videoSize.width / videoSize.height;
    }
    return _selectedMedia?.aspectRatio ?? (16 / 9);
  }

  Widget _buildCenteredFullWidthVideo({
    required double screenWidth,
    required Widget child,
    Size? videoSize,
  }) {
    final aspectRatio = _resolveVideoAspectRatio(videoSize: videoSize);
    final displayHeight = screenWidth / aspectRatio;
    return Center(
      child: SizedBox(
        width: screenWidth,
        height: displayHeight,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = _selectedMedia;
    final posterUrl = media?.displayUrl ?? '';
    final controller = _controller;
    final isControllerReady = controller?.value.isInitialized == true;
    final isPlaying = controller?.value.isPlaying == true;
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: Color(0xFF222222),
      body: Stack(
        children: [
          if (topInset > 0)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: topInset,
              child: const ColoredBox(color: Color(0xFF222222)),
            ),
          EdgeSwipeBackWrapper(
            edgeWidth: 40,
            triggerDistance: 60,
            excludeBottomHeight: 160 + bottomInset,
            onBackRequested: _closeWithResult,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final screenWidth = constraints.maxWidth;
                        final videoSize = isControllerReady
                            ? controller!.value.size
                            : null;
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            if (posterUrl.isNotEmpty &&
                                !(isControllerReady && _hasStartedPlayback))
                              _buildCenteredFullWidthVideo(
                                screenWidth: screenWidth,
                                videoSize: videoSize,
                                child: ForumNetworkImage(
                                  imageUrl: posterUrl,
                                  width: screenWidth,
                                  height: screenWidth /
                                      _resolveVideoAspectRatio(
                                        videoSize: videoSize,
                                      ),
                                  radius: 0,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            if (isControllerReady && _hasStartedPlayback)
                              _buildCenteredFullWidthVideo(
                                screenWidth: screenWidth,
                                videoSize: videoSize,
                                child: VideoPlayer(controller!),
                              ),
                            if (!isPlaying)
                              IgnorePointer(
                                child: Center(
                                  child: SvgPicture.asset(
                                    'assets/images/forum/forum_video_play.svg',
                                    width: 50,
                                    height: 50,
                                  ),
                                ),
                              ),
                            Positioned.fill(
                              child: GestureDetector(
                                onTap: _togglePlayback,
                                onLongPress: _showVideoActionSheet,
                                behavior: HitTestBehavior.opaque,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 79 + bottomInset,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: _buildAuthorTapArea()),
                            _buildFollowButton(),
                          ],
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: _openPostDetail,
                          behavior: HitTestBehavior.opaque,
                          child: ForumRichText(
                            text: _post.content.isNotEmpty
                                ? _post.content
                                : _post.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.2,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                            topicStyle: TextStyle(
                              fontSize: 14,
                              height: 1.2,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF8BB8FF),
                            ),
                            mentionStyle: TextStyle(
                              fontSize: 14,
                              height: 1.2,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF8BB8FF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    color: Colors.black,
                    padding: EdgeInsets.fromLTRB(8, 11, 8, bottomInset),
                    child: Row(
                      children: [
                        _ForumVideoStatAction(
                          asset:
                              'assets/images/figma_sync/forum_detail_comment.svg',
                          label: _post.commentCount > 0
                              ? _post.commentCount.toString()
                              : '',
                          onTap: _showCommentInput,
                        ),
                        _ForumVideoStatAction(
                          asset:
                              'assets/images/figma_sync/forum_detail_like.svg',
                          activeAsset:
                              'assets/images/figma_sync/forum_detail_like_filled.svg',
                          active: _post.isLiked,
                          label: _post.likeCount.toString(),
                          onTap: _toggleLike,
                        ),
                        _ForumVideoStatAction(
                          asset:
                              'assets/images/figma_sync/forum_detail_save.svg',
                          activeAsset:
                              'assets/images/figma_sync/forum_detail_collect_filled.svg',
                          active: _post.isCollected,
                          label: _post.collectCount.toString(),
                          onTap: _toggleCollect,
                        ),
                        _ForumVideoStatAction(
                          asset:
                              'assets/images/figma_sync/forum_detail_repost.svg',
                          label: _post.shareCount.toString(),
                          loading: _shareLoading,
                          onTap: _showShareSheet,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildVideoBackButton(),
        ],
      ),
    );
  }
}

enum ForumMembersPageMode { likes, saves }

class ForumMembersPage extends StatefulWidget {
  const ForumMembersPage({
    super.key,
    required this.postId,
    required this.title,
    required this.mode,
  });

  final String postId;
  final String title;
  final ForumMembersPageMode mode;

  @override
  State<ForumMembersPage> createState() => _ForumMembersPageState();
}

class _ForumMembersPageState extends State<ForumMembersPage> {
  final ScrollController _scrollController = ScrollController();
  final ForumApiService _service = ForumApiService.instance;

  List<ForumMentionUser> _users = const [];
  String _cursor = '';
  bool _hasMore = true;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _load(refresh: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 240) {
      _load();
    }
  }

  Future<void> _load({bool refresh = false}) async {
    if (_loading && !refresh) return;
    if (!refresh && !_hasMore) return;
    setState(() {
      _loading = true;
      if (refresh) _error = null;
    });
    try {
      final page = widget.mode == ForumMembersPageMode.likes
          ? await _service.fetchLikeUsers(
              postId: widget.postId,
              cursor: refresh ? '' : _cursor,
            )
          : await _service.fetchCollectUsers(
              postId: widget.postId,
              cursor: refresh ? '' : _cursor,
            );
      if (!mounted) return;
      setState(() {
        _loading = false;
        _cursor = page.nextCursor;
        _hasMore = page.hasMore;
        _users = refresh ? page.users : [..._users, ...page.users];
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColor.surface,
        elevation: 0,
        title: Text(widget.title),
      ),
      body: _error != null && _users.isEmpty
          ? Center(child: Text(_error!))
          : ListView.separated(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(14, 12, 14, 28),
              itemBuilder: (context, index) {
                if (index >= _users.length) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }
                final user = _users[index];
                return Row(
                  children: [
                    ClipOval(
                      child: ForumNetworkImage(
                        imageUrl: user.avatar,
                        width: 44,
                        height: 44,
                        radius: 22,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        user.displayName,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textPrimary,
                        ),
                      ),
                    ),
                  ],
                );
              },
              separatorBuilder: (_, separatorIndex) => Divider(height: 24),
              itemCount:
                  _users.length + (_loading && _users.isNotEmpty ? 1 : 0),
            ),
    );
  }
}

class ForumSearchPage extends StatefulWidget {
  const ForumSearchPage({super.key, this.initialKeyword = ''});

  final String initialKeyword;

  @override
  State<ForumSearchPage> createState() => _ForumSearchPageState();
}

enum ForumSearchSort { recommended, newest, mostLiked }

class _ForumSearchPageState extends State<ForumSearchPage> {
  final ForumApiService _service = ForumApiService.instance;
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;

  List<String> _hotWords = const [];
  List<ForumPostCard> _results = const [];
  String _sessionId = '';
  String _cursor = '';
  bool _hasMore = true;
  int _estimatedCount = 0;
  ForumSearchSort _sort = ForumSearchSort.recommended;
  bool _showSortMenu = false;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (widget.initialKeyword.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _applyKeyword(widget.initialKeyword);
      });
    } else {
      _loadSearchLanding();
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 260) {
      _performSearch();
    }
  }

  String get _sortApiValue {
    switch (_sort) {
      case ForumSearchSort.recommended:
        return 'recommended';
      case ForumSearchSort.newest:
        return 'newest';
      case ForumSearchSort.mostLiked:
        return 'most_liked';
    }
  }

  String get _sortLabel {
    switch (_sort) {
      case ForumSearchSort.recommended:
        return 'Recommended';
      case ForumSearchSort.newest:
        return 'Newest';
      case ForumSearchSort.mostLiked:
        return 'Most Liked';
    }
  }

  Future<void> _loadSearchLanding() async {
    try {
      final hotWords = await _service.fetchSearchTrendingWords();
      if (!mounted) return;
      setState(() {
        _hotWords = hotWords
            .map((item) => item.keyword)
            .where((item) => item.isNotEmpty)
            .toList(growable: false);
        _results = const [];
        _error = null;
      });
      if (_hotWords.isEmpty) {
        final topics = await _service.fetchTopics(limit: 20);
        if (!mounted) return;
        setState(() {
          _hotWords = topics
              .map((item) => item.displayName)
              .where((item) => item.isNotEmpty)
              .toList(growable: false);
        });
      }
    } catch (_) {
      final topics = await _service.fetchTopics(limit: 20);
      if (!mounted) return;
      setState(() {
        _hotWords = topics
            .map((item) => item.displayName)
            .where((item) => item.isNotEmpty)
            .toList(growable: false);
        _results = const [];
      });
    }
  }

  void _scheduleSearch(String keyword) {
    _searchDebounce?.cancel();
    if (keyword.trim().isEmpty) {
      setState(() {
        _results = const [];
        _sessionId = '';
        _cursor = '';
        _hasMore = true;
        _estimatedCount = 0;
        _error = null;
      });
      unawaited(_loadSearchLanding());
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      _performSearch(reset: true);
    });
  }

  Future<void> _applyKeyword(String keyword) async {
    _controller
      ..text = keyword
      ..selection = TextSelection.collapsed(offset: keyword.length);
    await _performSearch(reset: true);
  }

  Future<void> _performSearch({bool reset = false}) async {
    final keyword = _controller.text.trim();
    if (keyword.isEmpty || (_loading && !reset) || (!_hasMore && !reset)) {
      return;
    }
    setState(() {
      _loading = true;
      if (reset) _error = null;
    });
    try {
      final page = await _service.searchForumPosts(
        query: keyword,
        sort: _sortApiValue,
        cursor: reset ? '' : _cursor,
        sessionId: reset ? '' : _sessionId,
        limit: 20,
        includeFacets: reset,
      );
      if (!mounted) return;
      setState(() {
        _sessionId = page.sessionId;
        _cursor = page.nextCursor;
        _hasMore = page.hasMore;
        _estimatedCount = page.facetCounts.isNotEmpty
            ? page.facetCounts.values.fold<int>(0, (sum, item) => sum + item)
            : (reset ? page.items.length : _results.length + page.items.length);
        _results = reset ? page.items : [..._results, ...page.items];
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  void _replaceSearchPost(ForumPostCard nextPost) {
    setState(() {
      _results = _results
          .map((item) => item.postId == nextPost.postId ? nextPost : item)
          .toList(growable: false);
    });
  }

  Future<void> _toggleSearchPostLike(ForumPostCard post) async {
    final next = !post.isLiked;
    final updated = post.copyWith(
      isLiked: next,
      likeCount: next
          ? post.likeCount + 1
          : (post.likeCount - 1).clamp(0, 1 << 30),
    );
    _replaceSearchPost(updated);
    try {
      await _service.toggleLike(
        objectType: 'POST',
        objectId: post.postId,
        liked: post.isLiked,
      );
    } catch (error) {
      if (!mounted) return;
      _replaceSearchPost(post);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              color: AppColor.surface,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: Get.back,
                          borderRadius: BorderRadius.circular(18),
                          child: Padding(
                            padding: EdgeInsets.all(8),
                            child: const AppBackIcon(size: 18),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 36,
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppColor.surfaceSoft,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _controller,
                                    autofocus: true,
                                    textAlign: TextAlign.left,
                                    textAlignVertical: TextAlignVertical.center,
                                    onChanged: _scheduleSearch,
                                    onSubmitted: (_) =>
                                        _performSearch(reset: true),
                                    decoration: InputDecoration(
                                      border: InputBorder.none,
                                      hintText: 'Search topic or keyword',
                                      isCollapsed: true,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _performSearch(reset: true),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              'Search',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColor.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_controller.text.trim().isNotEmpty &&
                      !(_loading && _results.isEmpty) &&
                      _error == null &&
                      _results.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.fromLTRB(12, 12, 12, 8),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${_estimatedCount > 0 ? _estimatedCount : _results.length} results found',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColor.textMuted,
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _showSortMenu = !_showSortMenu;
                                  });
                                },
                                child: Row(
                                  children: [
                                    Text(
                                      _sortLabel,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColor.textPrimary,
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    const _ForumSvgIcon(
                                      'assets/images/forum/forum_search_sort_arrow.svg',
                                      size: 12,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (_showSortMenu)
                            Positioned(
                              top: 20,
                              right: 0,
                              child: Container(
                                width: 160,
                                decoration: BoxDecoration(
                                  color: AppColor.surface,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.12,
                                      ),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    for (final item in ForumSearchSort.values)
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _sort = item;
                                            _showSortMenu = false;
                                          });
                                          _performSearch(reset: true);
                                        },
                                        child: SizedBox(
                                          height: 40,
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16,
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    switch (item) {
                                                      ForumSearchSort
                                                          .recommended =>
                                                        'Recommended',
                                                      ForumSearchSort.newest =>
                                                        'Newest',
                                                      ForumSearchSort
                                                          .mostLiked =>
                                                        'Most Liked',
                                                    },
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      color:
                                                          AppColor.textPrimary,
                                                    ),
                                                  ),
                                                ),
                                                if (item == _sort)
                                                  const _ForumSvgIcon(
                                                    'assets/images/forum/forum_search_sort_check.svg',
                                                    size: 14,
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (_controller.text.trim().isEmpty)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(14, 18, 14, 0),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _hotWords
                          .map(
                            (word) => GestureDetector(
                              onTap: () => _applyKeyword(word),
                              child: _ForumTopicChip(label: word),
                            ),
                          )
                          .toList(growable: false),
                    ),
                  ),
                ),
              )
            else if (_loading && _results.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: 20),
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (_error != null && _results.isEmpty)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text(_error!),
                  ),
                ),
              )
            else if (_results.isEmpty)
              const Expanded(
                child: ForumSectionEmpty(
                  message: 'No results found. Please try again later.',
                ),
              )
            else
              Expanded(
                child: MasonryGridView.count(
                  controller: _scrollController,
                  crossAxisCount: 2,
                  mainAxisSpacing: 5,
                  crossAxisSpacing: 5,
                  padding: EdgeInsets.fromLTRB(5, 0, 5, 24),
                  itemCount: _results.length + (_loading ? 2 : 0),
                  itemBuilder: (context, index) {
                    if (index >= _results.length) {
                      return Container(
                        height: 140,
                        decoration: BoxDecoration(
                          color: AppColor.placeholder,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    }
                    final post = _results[index];
                    return ForumPostCardTile(
                      post: post,
                      onAuthorTap: () {
                        if (post.authorId.isEmpty) return;
                        Get.to(
                          () => ForumUserProfilePage(userId: post.authorId),
                        );
                      },
                      onLikeTap: () => _toggleSearchPostLike(post),
                      onTap: () async {
                        final result = await openForumPost(post);
                        if (!mounted) return;
                        if (isContentDeletedResult(result)) {
                          await _performSearch(reset: true);
                        }
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ForumDraftsPage extends StatefulWidget {
  const ForumDraftsPage({super.key});

  @override
  State<ForumDraftsPage> createState() => _ForumDraftsPageState();
}

class _ForumDraftsPageState extends State<ForumDraftsPage> {
  final ForumApiService _service = ForumApiService.instance;
  final ScrollController _scrollController = ScrollController();

  List<ForumPostCard> _items = const [];
  String _cursor = '';
  bool _hasMore = true;
  bool _loading = true;
  String? _error;
  bool _shouldRefreshParent = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _load(refresh: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 240) {
      _load();
    }
  }

  Future<void> _load({bool refresh = false}) async {
    if (_loading && !refresh) return;
    if (!refresh && !_hasMore) return;
    setState(() {
      _loading = true;
      if (refresh) _error = null;
    });
    try {
      final page = await _service.fetchDrafts(
        cursor: refresh ? '' : _cursor,
        pageSize: 20,
      );
      if (!mounted) return;
      setState(() {
        _loading = false;
        _cursor = page.nextCursor;
        _hasMore = page.hasMore;
        _items = refresh ? page.list : [..._items, ...page.list];
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Get.back(result: _shouldRefreshParent);
      },
      child: Scaffold(
        backgroundColor: AppColor.pageBackground,
        appBar: AppBar(
          backgroundColor: AppColor.surface,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Get.back(result: _shouldRefreshParent),
            icon: const AppBackIcon(),
          ),
          title: Text('Drafts'),
        ),
        body: _error != null && _items.isEmpty
            ? Center(child: Text(_error!))
            : MasonryGridView.count(
                controller: _scrollController,
                crossAxisCount: 2,
                mainAxisSpacing: 5,
                crossAxisSpacing: 5,
                padding: EdgeInsets.fromLTRB(5, 12, 5, 24),
                itemCount:
                    _items.length + (_loading && _items.isNotEmpty ? 2 : 0),
                itemBuilder: (context, index) {
                  if (index >= _items.length) {
                    return Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppColor.surfaceSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    );
                  }
                  final item = _items[index];
                  return ForumPostCardTile(
                    post: item,
                    onTap: () async {
                      final result = await Get.to<bool>(
                        () => ForumPublishPage(draftId: item.postId),
                      );
                      if (result == true) {
                        _shouldRefreshParent = true;
                        await _load(refresh: true);
                      }
                    },
                  );
                },
              ),
      ),
    );
  }
}

class ForumUserProfilePage extends StatefulWidget {
  const ForumUserProfilePage({super.key, required this.userId});

  final String userId;

  @override
  State<ForumUserProfilePage> createState() => _ForumUserProfilePageState();
}

class _ForumUserProfilePageState extends State<ForumUserProfilePage> {
  final ForumApiService _service = ForumApiService.instance;
  final ScrollController _scrollController = ScrollController();
  final _ideasBundle = _ForumFeedBundle();
  final _postsBundle = _ForumFeedBundle();
  final _savesBundle = _ForumFeedBundle();
  final String _currentUserId = _forumCurrentUserId();

  ForumUserProfileSummary? _summary;
  ForumExpSummary? _selfExpSummary;
  bool _loadingSummary = true;
  String? _summaryError;
  int _tabIndex = 0;

  _ForumFeedBundle get _activeBundle {
    switch (_tabIndex) {
      case 0:
        return _ideasBundle;
      case 1:
        return _postsBundle;
      case 2:
        return _savesBundle;
      default:
        return _ideasBundle;
    }
  }

  bool get _isCurrentUser =>
      widget.userId.trim().isEmpty ||
      (_currentUserId.isNotEmpty && widget.userId == _currentUserId);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadSummary();
    _loadFeed(refresh: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 240) {
      _loadFeed();
    }
  }

  Future<void> _loadSummary() async {
    try {
      final summary = await _service.fetchUserProfileSummary(widget.userId);
      ForumUserRelationState? relation;
      ForumExpSummary? expSummary;
      if (_isCurrentUser) {
        try {
          expSummary = await _service.fetchMyExpSummary();
        } catch (_) {
          expSummary = null;
        }
      } else {
        try {
          relation = await _service.fetchRelationState(widget.userId);
        } catch (_) {
          relation = null;
        }
      }
      if (!mounted) return;
      setState(() {
        _selfExpSummary = expSummary;
        _summary = relation == null
            ? summary
            : ForumUserProfileSummary(
                username: summary.username,
                avatar: summary.avatar,
                bio: summary.bio,
                location: summary.location,
                gender: summary.gender,
                age: summary.age,
                followers: summary.followers,
                following: summary.following,
                relation: relation.isFollowed ? 'FOLLOWING' : 'NONE',
                link: summary.link,
              );
        _loadingSummary = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _summaryError = error.toString();
        _loadingSummary = false;
      });
    }
  }

  Future<void> _loadFeed({bool refresh = false}) async {
    final bundle = _activeBundle;
    if (bundle.loading && !refresh) return;
    if (!refresh && !bundle.hasMore) return;
    setState(() {
      bundle.loading = true;
      if (refresh) bundle.error = null;
    });
    try {
      late final ForumFeedPage page;
      switch (_tabIndex) {
        case 0:
          page = await _service.fetchUserIdeas(
            userId: widget.userId,
            sessionId: refresh ? '' : bundle.sessionId,
            cursor: refresh ? '' : bundle.cursor,
            pageSize: 20,
            refresh: refresh,
          );
          break;
        case 1:
          page = await _service.fetchUserPosts(
            userId: widget.userId,
            sessionId: refresh ? '' : bundle.sessionId,
            cursor: refresh ? '' : bundle.cursor,
            pageSize: 20,
            refresh: refresh,
          );
          break;
        case 2:
        default:
          page = await _service.fetchUserCollections(
            userId: widget.userId,
            cursor: refresh ? '' : bundle.cursor,
            limit: 20,
            pageSize: 20,
          );
          break;
      }
      if (!mounted) return;
      setState(() {
        bundle.loading = false;
        bundle.sessionId = refresh
            ? page.sessionId
            : (page.sessionId.isNotEmpty ? page.sessionId : bundle.sessionId);
        bundle.cursor = page.nextCursor;
        bundle.hasMore = page.hasMore;
        bundle.error = null;
        bundle.items = refresh ? page.list : [...bundle.items, ...page.list];
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        bundle.loading = false;
        bundle.error = error.toString();
      });
    }
  }

  Future<void> _toggleFollow() async {
    final summary = _summary;
    if (summary == null) return;
    final next = !summary.isFollowed;
    setState(() {
      _summary = ForumUserProfileSummary(
        username: summary.username,
        avatar: summary.avatar,
        bio: summary.bio,
        location: summary.location,
        gender: summary.gender,
        age: summary.age,
        followers: next
            ? summary.followers + 1
            : (summary.followers - 1).clamp(0, 1 << 30),
        following: summary.following,
        relation: next ? 'FOLLOWING' : 'NONE',
        link: summary.link,
      );
    });
    try {
      if (next) {
        await _service.followUser(widget.userId);
      } else {
        await _service.unfollowUser(widget.userId);
      }
      final latestSummary = await _service.fetchUserProfileSummary(
        widget.userId,
      );
      ForumUserRelationState? latestRelation;
      try {
        latestRelation = await _service.fetchRelationState(widget.userId);
      } catch (_) {
        latestRelation = null;
      }
      if (!mounted) return;
      setState(() {
        _summary = latestRelation == null
            ? latestSummary
            : ForumUserProfileSummary(
                username: latestSummary.username,
                avatar: latestSummary.avatar,
                bio: latestSummary.bio,
                location: latestSummary.location,
                gender: latestSummary.gender,
                age: latestSummary.age,
                followers: latestSummary.followers,
                following: latestSummary.following,
                relation: latestRelation.isFollowed ? 'FOLLOWING' : 'NONE',
                link: latestSummary.link,
              );
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _summary = summary;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  void _switchTab(int index) {
    if (_tabIndex == index) return;
    setState(() {
      _tabIndex = index;
    });
    if (_activeBundle.items.isEmpty) {
      unawaited(_loadFeed(refresh: true));
    }
  }

  void _replaceProfilePost(ForumPostCard nextPost) {
    List<ForumPostCard> replace(List<ForumPostCard> source) {
      return source
          .map((item) => item.postId == nextPost.postId ? nextPost : item)
          .toList(growable: false);
    }

    setState(() {
      _ideasBundle.items = replace(_ideasBundle.items);
      _postsBundle.items = replace(_postsBundle.items);
      _savesBundle.items = replace(_savesBundle.items);
    });
  }

  Future<void> _toggleProfilePostLike(ForumPostCard post) async {
    final next = !post.isLiked;
    final updated = post.copyWith(
      isLiked: next,
      likeCount: next
          ? post.likeCount + 1
          : (post.likeCount - 1).clamp(0, 1 << 30),
    );
    _replaceProfilePost(updated);
    try {
      await _service.toggleLike(
        objectType: 'POST',
        objectId: post.postId,
        liked: post.isLiked,
      );
    } catch (error) {
      if (!mounted) return;
      _replaceProfilePost(post);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Widget _buildSummary() {
    final summary = _summary;
    if (_loadingSummary) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (summary == null) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 60),
        child: Center(child: Text(_summaryError ?? 'Unable to load profile')),
      );
    }
    final hasGenderBadge = _ForumGenderBadge.hasIcon(summary.gender);
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 头像
          ClipOval(
            child: ForumNetworkImage(
              imageUrl: summary.avatar,
              width: 68,
              height: 68,
              radius: 34,
            ),
          ),
          SizedBox(height: 16),
          // 用户名
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  summary.username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: AppColor.textPrimary,
                    letterSpacing: -0.33,
                  ),
                ),
              ),
              if ((_selfExpSummary?.levelNo ?? 0) > 0) ...[
                SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    Get.to(() => const ForumLevelSystemPage());
                  },
                  behavior: HitTestBehavior.opaque,
                  child: _ForumLevelBadge(
                    level: _selfExpSummary!.levelNo,
                    tierIconUrl: _selfExpSummary!.tierIconUrl,
                  ),
                ),
              ],
            ],
          ),
          // 简介
          if (summary.bio.isNotEmpty) ...[
            SizedBox(height: 10),
            Text(
              summary.bio,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColor.textSecondary,
                letterSpacing: -0.33,
              ),
            ),
          ],
          // 位置 + 性别/年龄
          if (summary.location.isNotEmpty ||
              hasGenderBadge ||
              summary.age > 0) ...[
            SizedBox(height: 10),
            Row(
              children: [
                if (summary.location.isNotEmpty)
                  Text(
                    summary.location,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColor.textPrimary,
                      letterSpacing: -0.33,
                    ),
                  ),
                if (summary.location.isNotEmpty &&
                    (hasGenderBadge || summary.age > 0))
                  SizedBox(width: 10),
                if (hasGenderBadge)
                  _ForumGenderBadge(gender: summary.gender, age: summary.age),
                if (summary.age > 0 && !hasGenderBadge) ...[
                  Text(
                    '${summary.age}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColor.textSecondary,
                      letterSpacing: -0.33,
                    ),
                  ),
                ],
              ],
            ),
          ],
          SizedBox(height: 16),
          // Followers/Following + Follow/Message 按钮
          Row(
            children: [
              _ForumProfileStat(
                value: summary.followers.toString(),
                label: 'Followers',
                onTap: () {
                  Get.to(
                    () => MineFollowListPage(
                      mode: MineFollowListMode.followers,
                      consumerId: _isCurrentUser ? '' : widget.userId,
                    ),
                  );
                },
              ),
              SizedBox(width: 12),
              SizedBox(
                height: 41,
                child: VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: AppColor.divider,
                ),
              ),
              SizedBox(width: 12),
              _ForumProfileStat(
                value: summary.following.toString(),
                label: 'Following',
                onTap: () {
                  Get.to(
                    () => MineFollowListPage(
                      mode: MineFollowListMode.following,
                      consumerId: _isCurrentUser ? '' : widget.userId,
                    ),
                  );
                },
              ),
              const Spacer(),
              if (!_isCurrentUser) ...[
                // Follow 按钮
                GestureDetector(
                  onTap: _toggleFollow,
                  child: Container(
                    width: 79,
                    height: 26,
                    decoration: BoxDecoration(
                      color: summary.isFollowed
                          ? AppColor.surface
                          : AppColor.mainColor,
                      borderRadius: BorderRadius.circular(49),
                      border: summary.isFollowed
                          ? Border.all(color: AppColor.textPrimary)
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      summary.isFollowed ? 'Following' : 'Follow',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: summary.isFollowed
                            ? AppColor.textPrimary
                            : Colors.white,
                        letterSpacing: -0.33,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                // Message 按钮
                GestureDetector(
                  onTap: () => _openChat(summary),
                  child: Container(
                    height: 26,
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.5),
                      border: Border.all(color: AppColor.textPrimary),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Message',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColor.textPrimary,
                        letterSpacing: -0.33,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _openChat(ForumUserProfileSummary summary) async {
    final peerId = int.tryParse(widget.userId);
    if (peerId == null) return;

    try {
      // 创建或获取会话
      final conversationId = await MessageApiService.instance
          .getOrCreateConversation(peerId);

      if (!mounted) return;
      Get.to(
        () => MessageChatPage(
          conversation: MessageConversationData(
            name: summary.username,
            handle: '@${summary.username.toLowerCase().replaceAll(' ', '.')}',
            preview: '',
            timeLabel: '',
            avatarLabel: summary.username.isNotEmpty
                ? summary.username
                      .substring(0, summary.username.length.clamp(0, 2))
                      .toUpperCase()
                : 'EC',
            avatarColors: const [Color(0xFFE7C2A6), Color(0xFFCF8F72)],
            unreadCount: 0,
            isMuted: false,
            messages: const [],
            conversationId: conversationId,
            peerConsumerId: peerId,
            peerAvatar: summary.avatar,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Get.snackbar('Error', e.toString());
    }
  }

  Widget _buildFeed() {
    final bundle = _activeBundle;
    if (bundle.loading && bundle.items.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (bundle.error != null && bundle.items.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: Text(bundle.error!)),
      );
    }
    if (bundle.items.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: ForumSectionEmpty(message: 'No posts yet'),
      );
    }
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(5, 8, 5, 24),
      sliver: SliverMasonryGrid.count(
        crossAxisCount: 2,
        mainAxisSpacing: 5,
        crossAxisSpacing: 5,
        childCount: bundle.items.length + (bundle.loading ? 2 : 0),
        itemBuilder: (context, index) {
          if (index >= bundle.items.length) {
            return Container(
              height: 140,
              decoration: BoxDecoration(
                color: AppColor.placeholder,
                borderRadius: BorderRadius.circular(8),
              ),
            );
          }
          final post = bundle.items[index];
          return ForumPostCardTile(
            post: post,
            onAuthorTap: () {
              if (post.authorId.isEmpty) return;
              Get.to(() => ForumUserProfilePage(userId: post.authorId));
            },
            onLikeTap: () => _toggleProfilePostLike(post),
            onTap: () async {
              if (_tabIndex == 0) {
                final result = await openSolutionDetail(post.postId);
                if (!mounted) return;
                if (isContentDeletedResult(result)) {
                  unawaited(_loadFeed(refresh: true));
                }
                return;
              }
              final result = await openForumPost(post);
              if (!mounted) return;
              if (isContentDeletedResult(result)) {
                unawaited(_loadFeed(refresh: true));
              }
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.surface,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(
                height: 54,
                child: Row(
                  children: [
                    InkWell(
                      onTap: Get.back,
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: const AppBackIcon(size: 18),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        // 分享用户主页
                        final link = _summary?.link ?? '';
                        if (link.isNotEmpty) {
                          Clipboard.setData(ClipboardData(text: link));
                          Get.snackbar('Copied', 'Link copied to clipboard');
                        }
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: SvgPicture.asset(
                          'assets/images/figma_sync/forum_detail_repost.svg',
                          width: 24,
                          height: 24,
                          colorFilter: ColorFilter.mode(
                            AppColor.textPrimary,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(child: _buildSummary()),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 24),
                child: SizedBox(
                  height: 26,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 5,
                        right: 5,
                        bottom: 0,
                        child: Divider(height: 1, color: AppColor.divider),
                      ),
                      Row(
                        children: [
                          SizedBox(width: 18),
                          _ForumDetailTab(
                            label: 'Ideas',
                            selected: _tabIndex == 0,
                            onTap: () => _switchTab(0),
                          ),
                          SizedBox(width: 24),
                          _ForumDetailTab(
                            label: 'Posts',
                            selected: _tabIndex == 1,
                            onTap: () => _switchTab(1),
                          ),
                          SizedBox(width: 24),
                          _ForumDetailTab(
                            label: 'Saves',
                            selected: _tabIndex == 2,
                            onTap: () => _switchTab(2),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _buildFeed(),
          ],
        ),
      ),
    );
  }
}

class _ForumPinnedTabBarDelegate extends SliverPersistentHeaderDelegate {
  const _ForumPinnedTabBarDelegate({
    required this.extent,
    required this.pinned,
    required this.child,
  });

  final double extent;
  final bool pinned;
  final Widget child;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(
      height: extent,
      width: double.infinity,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _ForumPinnedTabBarDelegate oldDelegate) {
    return extent != oldDelegate.extent ||
        pinned != oldDelegate.pinned ||
        child != oldDelegate.child;
  }
}

class _ForumFeedBundle {
  List<ForumPostCard> items = const [];
  String sessionId = '';
  String cursor = '';
  bool hasMore = true;
  bool loading = false;
  String? error;
}

class _ForumTopTab extends StatelessWidget {
  const _ForumTopTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: selected ? AppColor.textPrimary : AppColor.textMuted,
            ),
          ),
          SizedBox(height: 3),
          Container(
            width: 16,
            height: 2,
            margin: EdgeInsets.only(left: label == 'Explore' ? 16 : 22),
            decoration: BoxDecoration(
              color: selected ? AppColor.mainColor : Colors.transparent,
              borderRadius: BorderRadius.circular(34),
            ),
          ),
        ],
      ),
    );
  }
}

class _ForumDetailUserListRow extends StatelessWidget {
  const _ForumDetailUserListRow({required this.user, this.onTap});

  final ForumMentionUser user;
  final VoidCallback? onTap;

  static const double _horizontalPadding = 12;
  static const double _avatarSize = 30;
  static const double _avatarGap = 12;
  static const double rowHeight = 58;

  static double get dividerIndent =>
      _horizontalPadding + _avatarSize + _avatarGap + 1;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: rowHeight,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
          child: Row(
            children: [
              ClipOval(
                child: ForumNetworkImage(
                  imageUrl: user.avatar,
                  width: _avatarSize,
                  height: _avatarSize,
                  radius: _avatarSize / 2,
                ),
              ),
              SizedBox(width: _avatarGap),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          height: 17 / 14,
                          fontWeight: FontWeight.w500,
                          color: AppColor.specTextTitleBody,
                        ),
                      ),
                    ),
                    if (user.subtitle.isNotEmpty) ...[
                      SizedBox(width: 6),
                      Text(
                        user.subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          height: 14 / 12,
                          fontWeight: FontWeight.w400,
                          color: AppColor.specTextSecondaryContent,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ForumDetailTab extends StatelessWidget {
  const _ForumDetailTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              height: 14 / 12,
              color: selected
                  ? AppColor.specTextTitleBody
                  : AppColor.specTextSecondaryContent,
              fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
              letterSpacing: -0.33,
            ),
          ),
          SizedBox(height: 4),
          Container(
            width: 20,
            height: 2,
            decoration: BoxDecoration(
              color: selected ? AppColor.mainColor : Colors.transparent,
              borderRadius: BorderRadius.circular(47),
            ),
          ),
        ],
      ),
    );
  }
}

class _ForumProfileStat extends StatelessWidget {
  const _ForumProfileStat({
    required this.value,
    required this.label,
    this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColor.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(fontSize: 14, color: AppColor.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ForumGenderBadge extends StatelessWidget {
  const _ForumGenderBadge({required this.gender, required this.age});

  final String gender;
  final int age;

  static bool hasIcon(String gender) => _assetFor(gender) != null;

  static String? _assetFor(String gender) {
    final normalized = gender.trim().toLowerCase();
    return switch (normalized) {
      'male' => 'figma_sync/mine_male.svg',
      'female' => 'figma_sync/mine_female.svg',
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final normalized = gender.trim().toLowerCase();
    final assetName = _assetFor(gender);
    if (assetName == null) {
      return const SizedBox.shrink();
    }
    final isMale = normalized == 'male';
    final genderColor = isMale
        ? const Color(0xFF5BE6FF)
        : const Color(0xFFFF79AF);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: AppColor.surfaceMuted,
        borderRadius: BorderRadius.circular(15),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/images/$assetName',
            width: isMale ? 9 : 7,
            height: isMale ? 9 : 11,
            fit: BoxFit.contain,
          ),
          if (age > 0) ...[
            const SizedBox(width: 4),
            Text(
              '$age',
              style: TextStyle(
                fontSize: 10,
                height: 1,
                fontWeight: FontWeight.w500,
                color: genderColor,
                letterSpacing: -0.33,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ForumBannerGrid extends StatelessWidget {
  const _ForumBannerGrid({required this.banners});

  final List<ForumBanner> banners;

  /// 根据banner的type字段处理点击跳转
  void _onBannerTap(BuildContext context, ForumBanner banner) {
    switch (banner.type.toUpperCase()) {
      case 'POINT':
        // 跳转到积分页面
        Get.to(() => const MyPointsPage());
        break;
      case 'ABOUT_US':
        // 跳转到About us页面
        Get.to(() => const AboutUsPage());
        break;
      case 'ACTIVITY':
        // 根据route跳转到指定的webview页面
        if (banner.route.isNotEmpty) {
          Get.to(() => WebPage(url: banner.route, title: banner.title));
        }
        break;
      default:
        // 默认使用linkUrl跳转webview
        if (banner.linkUrl.isNotEmpty) {
          Get.to(() => WebPage(url: banner.linkUrl, title: banner.title));
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = banners.take(4).toList(growable: false);
    if (items.isEmpty) {
      return const ForumSectionEmpty(
        message: 'No banners available',
        padding: EdgeInsets.symmetric(vertical: 20),
      );
    }
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      final left = items[i];
      final right = i + 1 < items.length ? items[i + 1] : null;
      rows.add(
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _onBannerTap(context, left),
                child: ForumNetworkImage(
                  imageUrl: left.imageUrl,
                  height: 90,
                  radius: 4,
                ),
              ),
            ),
            SizedBox(width: 5),
            Expanded(
              child: right == null
                  ? SizedBox(height: 90)
                  : GestureDetector(
                      onTap: () => _onBannerTap(context, right),
                      child: ForumNetworkImage(
                        imageUrl: right.imageUrl,
                        height: 90,
                        radius: 4,
                      ),
                    ),
            ),
          ],
        ),
      );
      if (i + 2 < items.length) {
        rows.add(SizedBox(height: 12));
      }
    }
    return Column(children: rows);
  }
}

class _ForumTopicChip extends StatelessWidget {
  const _ForumTopicChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      padding: EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Color(0xFFE8E8E8), width: 0.5),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColor.textPrimary,
        ),
      ),
    );
  }
}

class _ForumMediaActionSheet extends StatelessWidget {
  const _ForumMediaActionSheet({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: BoxDecoration(
        color: AppColor.surfaceSoft,
        borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            bottomInset > 0 ? bottomInset : 12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 16,
                child: Center(
                  child: Container(
                    width: 36,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColor.textMuted,
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
              ),
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: 10),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ForumMediaActionCard extends StatelessWidget {
  const _ForumMediaActionCard({
    required this.iconAsset,
    required this.title,
    this.onTap,
    this.trailing,
  });

  final String iconAsset;
  final String title;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final child = Container(
      width: double.infinity,
      height: 50,
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          _ForumSvgIcon(iconAsset, size: 26),
          SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColor.textPrimary,
            ),
          ),
          const Spacer(),
          trailing ?? const SizedBox.shrink(),
        ],
      ),
    );

    if (onTap == null) return child;
    return GestureDetector(onTap: onTap, child: child);
  }
}

class _ForumVideoStatAction extends StatelessWidget {
  const _ForumVideoStatAction({
    required this.asset,
    required this.label,
    this.onTap,
    this.activeAsset,
    this.active = false,
    this.loading = false,
  });

  final String asset;
  final String label;
  final VoidCallback? onTap;
  final String? activeAsset;
  final bool active;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: loading ? null : onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading)
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Padding(
                    padding: EdgeInsets.all(3),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                )
              else
                _ForumSvgIcon(
                  active && activeAsset != null ? activeAsset! : asset,
                  size: 24,
                  color: Colors.white,
                ),
              if (label.isNotEmpty) ...[
                SizedBox(width: 4),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ForumAvatarAction extends StatelessWidget {
  const _ForumAvatarAction({
    required this.label,
    required this.imageUrl,
    required this.onTap,
  });

  final String label;
  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipOval(
            child: ForumNetworkImage(
              imageUrl: imageUrl,
              width: 50,
              height: 50,
              radius: 25,
            ),
          ),
          SizedBox(height: 6),
          SizedBox(
            width: 58,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                height: 1.2,
                fontWeight: FontWeight.w500,
                color: AppColor.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ForumSocialAction extends StatelessWidget {
  const _ForumSocialAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.backgroundColor,
  });

  final String label;
  final Widget icon;
  final VoidCallback onTap;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: backgroundColor ?? AppColor.surfaceSoft,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: icon,
          ),
          SizedBox(height: 6),
          SizedBox(
            width: 58,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                height: 1.2,
                fontWeight: FontWeight.w500,
                color: AppColor.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ForumSvgIcon extends StatelessWidget {
  const _ForumSvgIcon(this.asset, {required this.size, this.color});

  final String asset;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      colorFilter: color == null
          ? null
          : ColorFilter.mode(color!, BlendMode.srcIn),
    );
  }
}

bool _forumIsCurrentPostAuthor(ForumPostCard post) {
  return isCurrentUserContent(
    authorId: post.authorId,
    isMine: post.isMine,
  );
}

bool _forumIsSolutionPost(ForumPostCard post) {
  return isSolutionOrIdeaContent(
    contentType: post.contentType,
    link: post.link,
  );
}

Future<bool> _forumNavigateToPostEditor(ForumPostCard post) async {
  if (_forumIsSolutionPost(post)) {
    return await Get.to<bool>(
          () => SolutionPublishPage(solutionId: post.postId),
        ) ==
        true;
  }
  return await Get.to<bool>(
        () => ForumPublishPage(
          initialPost: post,
          postId: post.postId,
        ),
      ) ==
      true;
}

Future<void> _forumFinishPostDeleted(
  BuildContext context,
  NavigatorState shareSheetNavigator,
) async {
  if (shareSheetNavigator.canPop()) {
    shareSheetNavigator.pop();
  }
  await Future<void>.delayed(Duration.zero);
  if (!context.mounted) return;
  Get.back(result: kContentDeleted);
}

Future<bool?> _forumShowDeletePostConfirmDialog(BuildContext context) {
  return AppBottomSheet.show<bool>(
    context: context,
    backgroundColor: AppColor.surface,
    padBottomSafeArea: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (dialogContext) {
      return ColoredBox(
        color: AppColor.surface,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 18, 0, 0),
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Delete this post?',
                style: TextStyle(fontSize: 16, color: AppColor.textPrimary),
              ),
              SizedBox(height: 10),
              Text(
                'This action cannot be undone.',
                style: TextStyle(fontSize: 13, color: AppColor.textSecondary),
              ),
              SizedBox(height: 18),
              Divider(height: 1, color: AppColor.border),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.of(dialogContext).pop(false),
                      child: SizedBox(
                        height: 44,
                        child: Center(
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColor.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.of(dialogContext).pop(true),
                      child: SizedBox(
                        height: 44,
                        child: Center(
                          child: Text(
                            'Delete',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColor.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      );
    },
  );
}

String _forumCurrentUserId() => currentConsumerUserId();

int mathMax(int a, int b) => a > b ? a : b;

/// 等级标识组件（Figma 设计: 花朵图标 + Lv.xx 文字, #e17100 fs=12）
class _ForumLevelBadge extends StatelessWidget {
  const _ForumLevelBadge({required this.level, this.tierIconUrl = ''});

  final int level;
  final String tierIconUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 16,
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tierIconUrl.isNotEmpty)
            tierIconUrl.toLowerCase().endsWith('.svg')
                ? SvgPicture.asset(
                    'assets/images/forum/forum_level_flower.svg',
                    width: 16,
                    height: 16,
                    fit: BoxFit.contain,
                  )
                : CachedNetworkImage(
                    imageUrl: AppImageUrl.networkUrl(tierIconUrl),
                    width: 16,
                    height: 16,
                    fit: BoxFit.contain,
                    errorWidget: (context, url, error) =>
                        SizedBox(width: 16, height: 16),
                    placeholder: (context, url) =>
                        SizedBox(width: 16, height: 16),
                  )
          else
            SvgPicture.asset(
              'assets/images/forum/forum_level_flower.svg',
              width: 16,
              height: 16,
              fit: BoxFit.contain,
            ),
          SizedBox(width: 2),
          Text(
            'Lv.$level',
            style: TextStyle(fontSize: 12, color: Color(0xFFE17100)),
          ),
        ],
      ),
    );
  }
}
