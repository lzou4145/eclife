import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';

import 'package:eclife/common/app_color.dart';
import 'package:eclife/pages/forum/forum_api_service.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/forum/forum_page.dart';
import 'package:eclife/pages/mine/edit_profile_page.dart';
import 'package:eclife/pages/cart/cart_home_page.dart';
import 'package:eclife/pages/mine/mine_follow_list_page.dart';
import 'package:eclife/pages/mine/my_points_page.dart';
import 'package:eclife/pages/mine/my_qr_code_page.dart';
import 'package:eclife/pages/mine/scan_qr_page.dart';
import 'package:eclife/pages/mine/settings_page.dart';
import 'package:eclife/pages/mine/drafts_page.dart';
import 'package:eclife/pages/solution/solution_detail_page.dart';
import 'package:eclife/utils/content_owner_util.dart';

class MinePage extends StatefulWidget {
  const MinePage({super.key});

  @override
  State<MinePage> createState() => _MinePageState();
}

class _MinePageState extends State<MinePage> {
  static const int _pageSize = 20;
  static Color get _primaryTextColor => AppColor.textPrimary;
  static Color get _secondaryTextColor => AppColor.textSecondary;
  static const Color _accentColor = Color(0xFFE45B3A);
  static Color get _statCardColor => AppColor.surfaceSoft;
  static Color get _badgeColor => AppColor.surfaceSoft;
  static Color get _dividerColor => AppColor.divider;

  int _selectedTabIndex = 0;
  bool _loading = true;
  bool _switchingTab = false;
  bool _loadingMore = false;
  String? _error;
  ProfileSummary? _summary;
  List<ContentCardItem> _contentItems = const [];
  String _contentSessionId = '';
  String _contentCursor = '';
  bool _contentHasMore = true;
  final ScrollController _scrollController = ScrollController();

  final List<String> _tabs = const ['Ideas', 'Posts', 'Saves', 'History'];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loading || _switchingTab) return;
    if (_scrollController.position.extentAfter < 240) {
      unawaited(_loadMoreTabItems());
    }
  }

  Future<void> _loadPage() async {
    final requestedTabIndex = _selectedTabIndex;
    setState(() {
      if (_summary == null) {
        _loading = true;
      } else {
        _switchingTab = true;
      }
      _loadingMore = false;
      _error = null;
    });
    try {
      final summary = await MineApiService.instance.fetchProfileSummary(
        showLoading: false,
      );
      final page = await _loadTabPage(requestedTabIndex, refresh: true);
      if (!mounted) return;
      if (requestedTabIndex != _selectedTabIndex) return;
      setState(() {
        _summary = summary;
        _contentItems = page.list;
        _contentSessionId = page.sessionId;
        _contentCursor = page.nextCursor;
        _contentHasMore = page.hasMore;
        _loading = false;
        _switchingTab = false;
      });
    } catch (error) {
      logMineError(error);
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
        _switchingTab = false;
      });
    }
  }

  Future<CursorContentPage> _loadTabPage(
    int index, {
    required bool refresh,
  }) async {
    final cursor = refresh ? '' : _contentCursor;
    final sessionId = refresh ? '' : _contentSessionId;
    switch (index) {
      case 0:
        return MineApiService.instance.fetchIdeas(
          sessionId: sessionId,
          cursor: cursor,
          pageSize: _pageSize,
          refresh: refresh,
          showLoading: false,
        );
      case 1:
        return MineApiService.instance.fetchPosts(
          sessionId: sessionId,
          cursor: cursor,
          pageSize: _pageSize,
          refresh: refresh,
          showLoading: false,
        );
      case 2:
        return MineApiService.instance.fetchCollections(
          cursor: cursor,
          limit: _pageSize,
          pageSize: _pageSize,
          showLoading: false,
        );
      case 3:
      default:
        return MineApiService.instance.fetchHistory(
          cursor: cursor,
          limit: _pageSize,
          pageSize: _pageSize,
          showLoading: false,
        );
    }
  }

  Future<void> _loadMoreTabItems() async {
    if (_loadingMore || !_contentHasMore || _contentItems.isEmpty) return;
    final requestedTabIndex = _selectedTabIndex;
    setState(() {
      _loadingMore = true;
      _error = null;
    });
    try {
      final page = await _loadTabPage(requestedTabIndex, refresh: false);
      if (!mounted) return;
      if (requestedTabIndex != _selectedTabIndex) return;
      setState(() {
        _contentItems = [..._contentItems, ...page.list];
        _contentSessionId = page.sessionId.isNotEmpty
            ? page.sessionId
            : _contentSessionId;
        _contentCursor = page.nextCursor;
        _contentHasMore = page.hasMore;
        _loadingMore = false;
      });
    } catch (error) {
      logMineError(error);
      if (!mounted) return;
      if (requestedTabIndex != _selectedTabIndex) return;
      setState(() {
        _error = error.toString();
        _loadingMore = false;
      });
    }
  }

  bool _canLikePostItem(ContentCardItem item) {
    if (item.bizId.isEmpty) return false;
    if (_selectedTabIndex == 1) return true;
    final contentType = item.contentType.toUpperCase();
    return contentType.contains('POST') || contentType.contains('FORUM');
  }

  void _replaceContentItem(ContentCardItem nextItem) {
    setState(() {
      _contentItems = _contentItems
          .map((item) => item.bizId == nextItem.bizId ? nextItem : item)
          .toList(growable: false);
    });
  }

  Future<void> _togglePostLike(ContentCardItem item) async {
    if (!_canLikePostItem(item)) return;
    final next = !item.isLiked;
    final updated = item.copyWith(
      isLiked: next,
      likeCount: next
          ? item.likeCount + 1
          : (item.likeCount - 1).clamp(0, 1 << 30),
    );
    _replaceContentItem(updated);
    try {
      await ForumApiService.instance.toggleLike(
        objectType: 'POST',
        objectId: item.bizId,
        liked: item.isLiked,
      );
    } catch (error) {
      if (!mounted) return;
      _replaceContentItem(item);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  List<_IdeaCardData> _buildCardData(List<ContentCardItem> items) {
    return List<_IdeaCardData>.generate(items.length, (index) {
      final item = items[index];
      final coverWidth = double.tryParse(item.cover.width) ?? 180;
      final coverHeight = double.tryParse(item.cover.height) ?? 180;
      final ratio = coverWidth > 0 && coverHeight > 0
          ? coverWidth / coverHeight
          : 1;
      final imageHeight = (180 / ratio.clamp(3 / 4, 4 / 3)).clamp(135.0, 240.0);
      return _IdeaCardData(
        item: item,
        height: imageHeight + 86,
        startColor: const Color(0xFFEDE7DE),
        endColor: const Color(0xFFCDBAA8),
        avatarColor: const Color(0xFFD1A78D),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final summary = _summary;
    final username = summary?.username.trim();
    final bio = summary?.bio.trim();
    final location = summary?.location.trim();
    final hasGenderBadge = _GenderBadge.hasIcon(summary?.gender);
    final cards = _buildCardData(_contentItems);
    return DecoratedBox(
      decoration: BoxDecoration(color: AppColor.surface),
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _loadPage,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildAvatar(summary?.avatar),
                          const Spacer(),
                          Row(
                            children: [
                              _TopActionIcon(
                                assetName: 'figma_mine_scan.svg',
                                onTap: _openScanPage,
                              ),
                              const SizedBox(width: 12),
                              _TopActionIcon(
                                assetName: 'figma_mine_share.svg',
                                flipHorizontal: true,
                                onTap: () async {
                                  final result = await Get.to<bool>(
                                    () => const MyQrCodePage(),
                                  );
                                  if (result == true) {
                                    await _loadPage();
                                  }
                                },
                              ),
                              const SizedBox(width: 12),
                              _TopActionIcon(
                                assetName: 'figma_mine_settings.svg',
                                onTap: _openSettings,
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (username?.isNotEmpty == true) ...[
                        const SizedBox(height: 16),
                        Text(
                          username!,
                          style: TextStyle(
                            fontSize: 20,
                            height: 1.2,
                            fontWeight: FontWeight.w500,
                            color: _primaryTextColor,
                            letterSpacing: -0.33,
                          ),
                        ),
                      ],
                      if (bio?.isNotEmpty == true) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            bio!,
                            style: TextStyle(
                              fontSize: 13,
                              height: 16 / 13,
                              fontWeight: FontWeight.w400,
                              color: _secondaryTextColor,
                              letterSpacing: -0.33,
                            ),
                          ),
                        ),
                      ],
                      if ((location?.isNotEmpty == true) ||
                          hasGenderBadge ||
                          (summary != null && summary.age > 0)) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            if (location?.isNotEmpty == true)
                              Flexible(
                                child: Text(
                                  location!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 17 / 14,
                                    fontWeight: FontWeight.w500,
                                    color: _primaryTextColor,
                                    letterSpacing: -0.33,
                                  ),
                                ),
                              ),
                            if (location?.isNotEmpty == true &&
                                (hasGenderBadge ||
                                    (summary != null && summary.age > 0)))
                              const SizedBox(width: 10),
                            if (hasGenderBadge)
                              _GenderBadge(
                                gender: summary?.gender,
                                age: summary?.age ?? 0,
                              ),
                            if (summary != null &&
                                summary.age > 0 &&
                                !hasGenderBadge) ...[
                              Text(
                                '${summary.age}',
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 16 / 13,
                                  fontWeight: FontWeight.w400,
                                  color: _secondaryTextColor,
                                  letterSpacing: -0.33,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                      if (summary != null) const SizedBox(height: 20),
                      Row(
                        children: [
                          if (summary != null)
                            _FollowStats(
                              followers: summary.followers.toString(),
                              following: summary.following.toString(),
                              onFollowersTap: () {
                                Get.to(
                                  () => const MineFollowListPage(
                                    mode: MineFollowListMode.followers,
                                  ),
                                );
                              },
                              onFollowingTap: () {
                                Get.to(
                                  () => const MineFollowListPage(
                                    mode: MineFollowListMode.following,
                                  ),
                                );
                              },
                            ),
                          const Spacer(),
                          OutlinedButton(
                            onPressed: () async {
                              final result = await Get.to<dynamic>(
                                () => EditProfilePage(
                                  initialProfile: _summary == null
                                      ? null
                                      : ProfileInfo.fromSummary(_summary!),
                                ),
                              );
                              if (result is Map &&
                                  result['updated'] == true &&
                                  _summary != null) {
                                final avatar = (result['avatar'] ?? '')
                                    .toString()
                                    .trim();
                                if (avatar.isNotEmpty) {
                                  setState(() {
                                    _summary = _summary!.copyWith(
                                      avatar: avatar,
                                    );
                                  });
                                }
                              }
                              if (result == true ||
                                  (result is Map &&
                                      result['updated'] == true)) {
                                await _loadPage();
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(93, 33),
                              maximumSize: const Size(93, 33),
                              padding: EdgeInsets.zero,
                              side: BorderSide(
                                color: _primaryTextColor,
                                width: 1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.5),
                              ),
                              foregroundColor: _primaryTextColor,
                            ),
                            child: Text(
                              'Edit Profile',
                              style: TextStyle(
                                fontSize: 12,
                                height: 14 / 12,
                                fontWeight: FontWeight.w400,
                                letterSpacing: -0.33,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (summary != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SummaryCard(
                            title: 'Points',
                            value: summary.pointSum.toString(),
                            onTap: () {
                              Get.to(() => const MyPointsPage());
                            },
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _SummaryCard(
                            title: 'Cart',
                            value: summary.cartSum.toString(),
                            onTap: () {
                              Get.to(() => CartHomePage());
                            },
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _SummaryCard(
                            title: 'Drafts',
                            value: summary.draftSum.toString(),
                            onTap: () async {
                              final result = await Get.to<bool>(
                                () => const DraftsPage(),
                              );
                              if (result == true) {
                                await _loadPage();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 26,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 5,
                        right: 5,
                        bottom: 0,
                        child: Container(height: 1, color: _dividerColor),
                      ),
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Row(
                            children: List.generate(
                              _tabs.length,
                              (index) => Padding(
                                padding: EdgeInsets.only(
                                  right: index == _tabs.length - 1 ? 0 : 22,
                                ),
                                child: _buildTabItem(index),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: _loading
                      ? const SizedBox.shrink()
                      : _contentItems.isEmpty
                      ? Padding(
                          padding: EdgeInsets.only(top: 48),
                          child: Center(
                            child: Text(
                              'No content yet',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.textMuted,
                              ),
                            ),
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final double itemWidth =
                                (constraints.maxWidth - 5) / 2;
                            return MasonryGridView.count(
                              crossAxisCount: 2,
                              mainAxisSpacing: 5,
                              crossAxisSpacing: 5,
                              shrinkWrap: true,
                              primary: false,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: cards.length,
                              itemBuilder: (context, index) {
                                return _IdeaCard(
                                  width: itemWidth,
                                  selectedTabIndex: _selectedTabIndex,
                                  data: cards[index],
                                  onLikeTap: _canLikePostItem(cards[index].item)
                                      ? () => _togglePostLike(cards[index].item)
                                      : null,
                                  onContentDeleted: _loadPage,
                                );
                              },
                            );
                          },
                        ),
                ),
                if (_switchingTab)
                  Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                if (_loadingMore)
                  Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                if (_loading)
                  Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                if (!_loading && _error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 0),
                    child: Text(
                      'Unable to load content. Please try again later.',
                      style: TextStyle(fontSize: 12, color: Colors.redAccent),
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(String? avatarUrl) {
    return GestureDetector(
      onTap: _openEditProfile,
      child: ClipOval(
        child: (avatarUrl ?? '').isNotEmpty
            ? CachedNetworkImage(
                key: ValueKey(avatarUrl),
                imageUrl: avatarUrl!,
                width: 68,
                height: 68,
                fit: BoxFit.cover,
                placeholder: (context, url) => _buildAvatarFallback(),
                errorWidget: (context, url, error) => _buildAvatarFallback(),
              )
            : _buildAvatarFallback(),
      ),
    );
  }

  Widget _buildAvatarFallback() {
    return Container(
      width: 68,
      height: 68,
      color: const Color(0xFFE8DED1),
      alignment: Alignment.center,
      child: Icon(
        CupertinoIcons.person_fill,
        color: Color(0xFF8D7A69),
        size: 28,
      ),
    );
  }

  void _openSettings() {
    Get.to(() => const SettingsPage())?.then((_) => _loadPage());
  }

  void _openEditProfile() async {
    final result = await Get.to<dynamic>(
      () => EditProfilePage(
        initialProfile: _summary == null
            ? null
            : ProfileInfo.fromSummary(_summary!),
      ),
    );
    if (result is Map && result['updated'] == true && _summary != null) {
      final avatar = (result['avatar'] ?? '').toString().trim();
      if (avatar.isNotEmpty) {
        setState(() {
          _summary = _summary!.copyWith(avatar: avatar);
        });
      }
    }
    if (result == true || (result is Map && result['updated'] == true)) {
      await _loadPage();
    }
  }

  void _openScanPage() {
    Get.to(() => const ScanQrPage())?.then((_) => _loadPage());
  }

  Widget _buildTabItem(int index) {
    final bool selected = index == _selectedTabIndex;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (_selectedTabIndex == index) return;
        setState(() {
          _selectedTabIndex = index;
        });
        _loadPage();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _tabs[index],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 17 / 14,
              fontWeight: FontWeight.w500,
              color: _primaryTextColor,
              letterSpacing: -0.33,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 26,
            height: 2,
            decoration: BoxDecoration(
              color: selected ? _accentColor : Colors.transparent,
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopActionIcon extends StatelessWidget {
  final String assetName;
  final VoidCallback? onTap;
  final bool flipHorizontal;

  const _TopActionIcon({
    required this.assetName,
    this.onTap,
    this.flipHorizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget icon = SvgPicture.asset(
      'assets/images/$assetName',
      width: 24,
      height: 24,
      fit: BoxFit.contain,
      colorFilter: ColorFilter.mode(
        _MinePageState._primaryTextColor,
        BlendMode.srcIn,
      ),
    );
    if (flipHorizontal) {
      icon = Transform.flip(flipX: true, child: icon);
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(width: 24, height: 24, child: icon),
    );
  }
}

class _GenderBadge extends StatelessWidget {
  final String? gender;
  final int age;

  const _GenderBadge({this.gender, required this.age});

  static bool hasIcon(String? gender) => _assetFor(gender) != null;

  static String? _assetFor(String? gender) {
    final normalized = (gender ?? '').trim().toLowerCase();
    return switch (normalized) {
      'male' => 'figma_sync/mine_male.svg',
      'female' => 'figma_sync/mine_female.svg',
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final normalized = (gender ?? '').trim().toLowerCase();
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
        color: _MinePageState._badgeColor,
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

class _FollowStats extends StatelessWidget {
  final String followers;
  final String following;
  final VoidCallback? onFollowersTap;
  final VoidCallback? onFollowingTap;

  const _FollowStats({
    required this.followers,
    required this.following,
    this.onFollowersTap,
    this.onFollowingTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 41,
      child: Row(
        children: [
          SizedBox(
            width: 63,
            child: _StatColumn(
              count: followers,
              label: 'Followers',
              onTap: onFollowersTap,
            ),
          ),
          const SizedBox(width: 12),
          Container(width: 1, height: 41, color: AppColor.divider),
          const SizedBox(width: 11),
          SizedBox(
            width: 63,
            child: _StatColumn(
              count: following,
              label: 'Following',
              onTap: onFollowingTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String count;
  final String label;
  final VoidCallback? onTap;

  const _StatColumn({required this.count, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 41,
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SizedBox(
                width: double.infinity,
                child: FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    count,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1,
                      fontWeight: FontWeight.w500,
                      color: _MinePageState._primaryTextColor,
                      letterSpacing: -0.33,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              bottom: 0,
              right: 0,
              child: SizedBox(
                width: double.infinity,
                child: FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1,
                      fontWeight: FontWeight.w400,
                      color: _MinePageState._secondaryTextColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback? onTap;

  const _SummaryCard({required this.title, required this.value, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 59,
        decoration: BoxDecoration(
          color: _MinePageState._statCardColor,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 6,
              top: 6,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  height: 14 / 12,
                  fontWeight: FontWeight.w500,
                  color: _MinePageState._primaryTextColor,
                  letterSpacing: -0.33,
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 25,
              child: Center(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    height: 24 / 20,
                    fontWeight: FontWeight.w500,
                    color: _MinePageState._primaryTextColor,
                    letterSpacing: -0.33,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 6,
              top: 8,
              child: Icon(
                CupertinoIcons.chevron_right_2,
                size: 10,
                color: _MinePageState._primaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IdeaCardData {
  final ContentCardItem item;
  final double height;
  final Color startColor;
  final Color endColor;
  final Color avatarColor;

  const _IdeaCardData({
    required this.item,
    required this.height,
    required this.startColor,
    required this.endColor,
    required this.avatarColor,
  });
}

class _IdeaCard extends StatelessWidget {
  final double width;
  final int selectedTabIndex;
  final _IdeaCardData data;
  final VoidCallback? onLikeTap;
  final Future<void> Function()? onContentDeleted;

  const _IdeaCard({
    required this.width,
    required this.selectedTabIndex,
    required this.data,
    this.onLikeTap,
    this.onContentDeleted,
  });

  @override
  Widget build(BuildContext context) {
    const double footerHeight = 86;
    final double imageHeight = data.height - footerHeight;

    return GestureDetector(
      onTap: data.item.bizId.isEmpty
          ? null
          : () => unawaited(_openDetail(data.item, selectedTabIndex)),
      child: Container(
        width: width,
        height: data.height,
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: AppColor.shadow,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
              child: data.item.cover.url.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: data.item.cover.url,
                      width: width,
                      height: imageHeight,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          _buildPlaceholder(imageHeight),
                      errorWidget: (context, url, error) =>
                          _buildPlaceholder(imageHeight),
                    )
                  : _buildPlaceholder(imageHeight),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 10, 9, 0),
              child: SizedBox(
                height: 34,
                child: Text(
                  data.item.title,
                  maxLines: 2,
                  overflow: TextOverflow.clip,
                  style: TextStyle(
                    fontSize: 14,
                    height: 17 / 14,
                    fontWeight: FontWeight.w500,
                    color: _MinePageState._primaryTextColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        ClipOval(
                          child: data.item.authorAvatar.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: data.item.authorAvatar,
                                  width: 18,
                                  height: 18,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) =>
                                      _buildAuthorFallback(),
                                  errorWidget: (context, url, error) =>
                                      _buildAuthorFallback(),
                                )
                              : _buildAuthorFallback(),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            data.item.authorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1,
                              fontWeight: FontWeight.w400,
                              color: _MinePageState._primaryTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onLikeTap ?? () {},
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 44,
                        minHeight: 32,
                      ),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _LikeIcon(active: data.item.isLiked),
                            const SizedBox(width: 2),
                            Text(
                              data.item.likeCount.toString(),
                              style: TextStyle(
                                fontSize: 12,
                                height: 1,
                                fontWeight: FontWeight.w400,
                                color: _MinePageState._primaryTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openDetail(ContentCardItem item, int selectedTabIndex) async {
    Object? result;
    if (selectedTabIndex == 0) {
      result = await openSolutionDetail(item.bizId);
    } else if (selectedTabIndex == 1) {
      result = await openForumPostById(item.bizId);
    } else {
      final contentType = item.contentType.toUpperCase();
      if (contentType.contains('SOLUTION') || contentType.contains('IDEA')) {
        result = await openSolutionDetail(item.bizId);
      } else {
        result = await openForumPostById(item.bizId);
      }
    }
    if (isContentDeletedResult(result)) {
      await onContentDeleted?.call();
    }
  }

  Widget _buildPlaceholder(double imageHeight) {
    return Container(
      width: width,
      height: imageHeight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [data.startColor, data.endColor],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Container(
              width: width * 0.42,
              margin: const EdgeInsets.only(top: 14, right: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Container(
              width: width * 0.65,
              height: imageHeight * 0.26,
              margin: const EdgeInsets.only(left: 10, bottom: 12),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthorFallback() {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: data.avatarColor,
        shape: BoxShape.circle,
      ),
      child: Icon(CupertinoIcons.person_fill, size: 10, color: Colors.white),
    );
  }
}

class _LikeIcon extends StatelessWidget {
  const _LikeIcon({this.active = false});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 18,
      child: SvgPicture.asset(
        active
            ? 'assets/images/forum/forum_detail_like_filled.svg'
            : 'assets/images/forum/forum_detail_like.svg',
        width: 18,
        height: 18,
        fit: BoxFit.contain,
        colorFilter: active
            ? null
            : ColorFilter.mode(AppColor.textPrimary, BlendMode.srcIn),
      ),
    );
  }
}
