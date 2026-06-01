import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/forum/forum_api_service.dart';
import 'package:eclife/pages/forum/forum_models.dart';
import 'package:eclife/pages/forum/forum_page.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_network_image.dart';
import 'package:eclife/pages/solution/solution_publish_page.dart';

/// Figma `个人中心/草稿` (982:2254) — icons via `exportAsync` → figma_sync/drafts/
class DraftsPage extends StatefulWidget {
  const DraftsPage({super.key});

  @override
  State<DraftsPage> createState() => _DraftsPageState();
}

class _DraftsDesign {
  static const double designWidth = 375;
  static const double designHeaderHeight = 118;
  static const double designStatusBarHeight = 44;
  static const double designTabBarHeight = 26;

  // Figma 浅色稿精确色值（982:2254 / 1039:3367）
  static const Color _lightPageBg = Color(0xFFF5F5F5);
  static const Color _lightHeaderBg = Color(0xFFFFFFFF);
  static const Color _lightCardBg = Color(0xFFFFFFFF);
  static const Color _lightTabText = Color(0xFF333333);
  static const Color _lightCardTitle = Color(0xFF333333);
  static const Color _lightDateText = Color(0xFF777777);
  static const Color _lightNavTitle = Color(0xFF000000);
  static const Color _lightStatusTime = Color(0xFF000000);
  static const Color _lightAccent = Color(0xFFE45B3A);

  static bool get _isDark => AppColor.isDark();

  static Color get pageBackground =>
      _isDark ? AppColor.surfaceMuted : _lightPageBg;
  static Color get headerBackground =>
      _isDark ? AppColor.surface : _lightHeaderBg;
  static Color get cardBackground => _isDark ? AppColor.surface : _lightCardBg;
  static Color get tabText => _isDark ? AppColor.textPrimary : _lightTabText;
  static Color get cardTitleText =>
      _isDark ? AppColor.textPrimary : _lightCardTitle;
  static Color get dateText => _isDark ? AppColor.textSecondary : _lightDateText;
  static Color get navTitleText =>
      _isDark ? AppColor.textPrimary : _lightNavTitle;
  static Color get statusTimeText =>
      _isDark ? AppColor.textPrimary : _lightStatusTime;
  static Color get accent => _isDark ? AppColor.primary : _lightAccent;

  /// 浅色模式保留 exportAsync SVG 原色；暗黑模式统一着色。
  static bool get tintIcons => _isDark;
  static Color get iconTint => AppColor.textPrimary;
}

/// Figma 导出 SVG；浅色不染色，暗黑用 [ColorFilter]。
class _DraftsSvgIcon extends StatelessWidget {
  const _DraftsSvgIcon({
    required this.asset,
    required this.width,
    required this.height,
    this.fit = BoxFit.contain,
  });

  final String asset;
  final double width;
  final double height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      colorFilter: _DraftsDesign.tintIcons
          ? ColorFilter.mode(_DraftsDesign.iconTint, BlendMode.srcIn)
          : null,
    );
  }
}

class _DraftsAssets {
  static const String _base = 'assets/images/figma_sync/drafts';
  static const back = '$_base/drafts_back.svg';
  static const line = '$_base/drafts_line_21.svg';
  static const trash = '$_base/drafts_trash.svg';
  static const statusCell = '$_base/drafts_status_cell.svg';
  static const statusWifi = '$_base/drafts_status_wifi.svg';
  static const statusBattery = '$_base/drafts_status_battery.svg';
}

const String _draftsPostFallbackImage = 'assets/images/message_post_card.png';
const String _draftsArticleFallbackImage = 'assets/images/message_article_card.png';

class _DraftsPageState extends State<DraftsPage> {
  final ForumApiService _forumService = ForumApiService.instance;
  int _selectedTabIndex = 0;
  bool _loading = true;
  String? _error;
  List<_DraftListItemData> _items = const [];
  final Set<String> _deletingDraftIds = <String>{};

  @override
  void initState() {
    super.initState();
    _loadDrafts();
  }

  Future<void> _loadDrafts() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final mineDrafts = _selectedTabIndex == 0
          ? await MineApiService.instance.fetchDrafts(
              type: 'IDEA',
              showLoading: false,
            )
          : null;
      final postDrafts = _selectedTabIndex == 1
          ? await _forumService.fetchDrafts(pageSize: 50)
          : null;
      if (!mounted) return;
      setState(() {
        if (_selectedTabIndex == 0) {
          _items = (mineDrafts!.list as List<dynamic>)
              .map<_DraftListItemData>(
                (item) => _DraftListItemData.fromContentCardItem(item),
              )
              .toList(growable: false);
        } else {
          _items = postDrafts!.list
              .map<_DraftListItemData>(
                (item) => _DraftListItemData.fromForumPostCard(item),
              )
              .toList(growable: false);
        }
        _loading = false;
      });
    } catch (error) {
      logMineError(error);
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _openDraft(_DraftListItemData item) async {
    final draftId = item.draftId.trim();
    if (draftId.isEmpty) return;
    try {
      late final Widget page;
      if (_selectedTabIndex == 0) {
        page = SolutionPublishPage(draftId: draftId);
      } else {
        page = ForumPublishPage(draftId: draftId);
      }
      final refreshed = await Get.to<bool>(() => page);
      if (refreshed == true) {
        await _loadDrafts();
      }
    } catch (error) {
      if (!mounted) return;
      Get.snackbar(
        'Error',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _deleteDraft(_DraftListItemData item) async {
    final draftId = item.draftId.trim();
    if (draftId.isEmpty || _deletingDraftIds.contains(draftId)) return;
    if (!item.canDelete) {
      Get.snackbar(
        'Notice',
        'Idea drafts cannot be deleted from this page right now.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    setState(() {
      _deletingDraftIds.add(draftId);
    });
    try {
      await _forumService.deletePost(draftId);
      if (!mounted) return;
      setState(() {
        _items = List<_DraftListItemData>.from(_items)
          ..removeWhere((draft) => draft.draftId == draftId);
        _deletingDraftIds.remove(draftId);
      });
      Get.snackbar(
        'Success',
        'Draft deleted.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _deletingDraftIds.remove(draftId);
      });
      Get.snackbar(
        'Error',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _DraftsDesign.pageBackground,
      body: SafeArea(
        top: false,
        bottom: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double scale = width / _DraftsDesign.designWidth;
            double s(double value) => value * scale;
            final double headerHeight = s(_DraftsDesign.designHeaderHeight);
            final double bodyMinHeight =
                constraints.maxHeight - headerHeight - s(5);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DraftsHeader(
                  scale: scale,
                  selectedTabIndex: _selectedTabIndex,
                  onBack: Get.back,
                  onIdeasTap: () {
                    setState(() => _selectedTabIndex = 0);
                    _loadDrafts();
                  },
                  onPostsTap: () {
                    setState(() => _selectedTabIndex = 1);
                    _loadDrafts();
                  },
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadDrafts,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(s(5), s(5), s(5), s(12)),
                      children: [
                        if (_loading)
                          SizedBox(
                            height: bodyMinHeight,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: _DraftsDesign.accent,
                              ),
                            ),
                          )
                        else if (_error != null)
                          SizedBox(
                            height: bodyMinHeight,
                            child: Center(child: Text(_error!)),
                          )
                        else if (_items.isEmpty)
                          SizedBox(
                            height: bodyMinHeight,
                            child: Center(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 32),
                                child: Text(
                                  "You don't have any saved drafts at the moment.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: s(14),
                                    color: _DraftsDesign.dateText,
                                    height: 20 / 14,
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          MasonryGridView.count(
                            crossAxisCount: 2,
                            mainAxisSpacing: s(5),
                            crossAxisSpacing: s(5),
                            shrinkWrap: true,
                            primary: false,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _items.length,
                            itemBuilder: (context, index) {
                              final item = _items[index];
                              return _DraftItemCard(
                                item: item,
                                isDeleting: _deletingDraftIds.contains(
                                  item.draftId.trim(),
                                ),
                                onTap: () => _openDraft(item),
                                onDelete: () => _deleteDraft(item),
                              );
                            },
                          ),
                        SizedBox(height: s(20)),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DraftsHeader extends StatelessWidget {
  const _DraftsHeader({
    required this.scale,
    required this.selectedTabIndex,
    required this.onBack,
    required this.onIdeasTap,
    required this.onPostsTap,
  });

  final double scale;
  final int selectedTabIndex;
  final VoidCallback onBack;
  final VoidCallback onIdeasTap;
  final VoidCallback onPostsTap;

  double s(double value) => value * scale;

  String _statusTime() {
    final now = DateTime.now();
    final hour = now.hour;
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: s(_DraftsDesign.designHeaderHeight),
      color: _DraftsDesign.headerBackground,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: s(_DraftsDesign.designStatusBarHeight),
            child: Padding(
              padding: EdgeInsets.fromLTRB(s(21), s(8), s(14), 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: s(56),
                    child: Text(
                      _statusTime(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: s(15),
                        fontWeight: FontWeight.w700,
                        color: _DraftsDesign.statusTimeText,
                        letterSpacing: -0.3333 * scale,
                        height: 1.2,
                      ),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: s(68),
                    height: s(16),
                    child: Stack(
                      children: [
                        Positioned(
                          right: 0,
                          top: s(2),
                          child: _DraftsSvgIcon(
                            asset: _DraftsAssets.statusBattery,
                            width: s(25),
                            height: s(12),
                          ),
                        ),
                        Positioned(
                          right: s(29),
                          top: 0,
                          child: _DraftsSvgIcon(
                            asset: _DraftsAssets.statusWifi,
                            width: s(21),
                            height: s(15),
                          ),
                        ),
                        Positioned(
                          right: s(50),
                          top: s(2),
                          child: _DraftsSvgIcon(
                            asset: _DraftsAssets.statusCell,
                            width: s(18),
                            height: s(12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: s(12),
            top: s(56),
            width: s(24),
            height: s(24),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onBack,
              child: _DraftsSvgIcon(
                asset: _DraftsAssets.back,
                width: s(24),
                height: s(24),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: s(60),
            child: Center(
              child: Text(
                'Drafts',
                style: TextStyle(
                  fontSize: s(14),
                  height: 17 / 14,
                  fontWeight: FontWeight.w600,
                  color: _DraftsDesign.navTitleText,
                  letterSpacing: -0.3333 * scale,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: s(_DraftsDesign.designTabBarHeight),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: s(5),
                  right: s(5),
                  bottom: 0,
                  child: _DraftsSvgIcon(
                    asset: _DraftsAssets.line,
                    width: s(365),
                    height: 1,
                    fit: BoxFit.fill,
                  ),
                ),
                Positioned(
                  left: s(18),
                  top: 0,
                  child: _DraftTab(
                    label: 'Ideas',
                    selected: selectedTabIndex == 0,
                    scale: scale,
                    onTap: onIdeasTap,
                  ),
                ),
                Positioned(
                  left: s(76),
                  top: 0,
                  child: _DraftTab(
                    label: 'Posts',
                    selected: selectedTabIndex == 1,
                    scale: scale,
                    onTap: onPostsTap,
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

class _DraftItemCard extends StatelessWidget {
  const _DraftItemCard({
    required this.item,
    required this.isDeleting,
    required this.onTap,
    required this.onDelete,
  });

  final _DraftListItemData item;
  final bool isDeleting;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double cardWidth = constraints.maxWidth;
        final double designScale = cardWidth / 180;
        double s(double value) => value * designScale;

        final String fallbackAsset = item.contentType.toUpperCase() == 'FORUM'
            ? _draftsPostFallbackImage
            : _draftsArticleFallbackImage;
        final String coverUrl = item.coverUrl.trim();
        final double mediaHeight = _resolveMediaHeight(
          cardWidth: cardWidth,
          coverWidth: item.coverWidth,
          coverHeight: item.coverHeight,
          scale: designScale,
        );
        final BorderRadius topRadius = BorderRadius.vertical(
          top: Radius.circular(s(8)),
        );

        return ClipRRect(
          borderRadius: BorderRadius.circular(s(8)),
          child: Material(
            color: _DraftsDesign.cardBackground,
            child: InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: topRadius,
                    child: SizedBox(
                      width: double.infinity,
                      height: mediaHeight,
                      child: coverUrl.isNotEmpty
                          ? AppNetworkImage(
                              imageUrl: coverUrl,
                              width: double.infinity,
                              height: mediaHeight,
                              fit: BoxFit.cover,
                              errorWidget: Image.asset(
                                fallbackAsset,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Image.asset(fallbackAsset, fit: BoxFit.cover),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(s(10), s(10), s(10), 0),
                    child: Text(
                      item.title.trim().isEmpty ? 'Untitled' : item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: s(14),
                        height: 17 / 14,
                        fontWeight: FontWeight.w500,
                        color: _DraftsDesign.cardTitleText,
                        letterSpacing: -0.33 * designScale,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(s(10), s(6), s(10), s(4)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: s(2)),
                            child: Text(
                              _formatDraftDate(item.createTime),
                              style: TextStyle(
                                fontSize: s(12),
                                height: 1,
                                fontWeight: FontWeight.w400,
                                color: _DraftsDesign.dateText,
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: item.canDelete && !isDeleting
                              ? onDelete
                              : null,
                          child: item.canDelete
                              ? SizedBox(
                                  width: s(24),
                                  height: s(24),
                                  child: Center(
                                    child: isDeleting
                                        ? SizedBox(
                                            width: s(14),
                                            height: s(14),
                                            child: CircularProgressIndicator(
                                              strokeWidth: 1.6,
                                              color: _DraftsDesign.accent,
                                            ),
                                          )
                                        : _DraftsSvgIcon(
                                            asset: _DraftsAssets.trash,
                                            width: s(16),
                                            height: s(16),
                                          ),
                                  ),
                                )
                              : SizedBox(width: s(24), height: s(24)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DraftListItemData {
  const _DraftListItemData({
    required this.draftId,
    required this.title,
    required this.createTime,
    required this.contentType,
    required this.coverUrl,
    required this.coverWidth,
    required this.coverHeight,
    required this.canDelete,
    this.forumDraft,
  });

  final String draftId;
  final String title;
  final String createTime;
  final String contentType;
  final String coverUrl;
  final String coverWidth;
  final String coverHeight;
  final bool canDelete;
  final ForumPostCard? forumDraft;

  factory _DraftListItemData.fromContentCardItem(ContentCardItem item) {
    return _DraftListItemData(
      draftId: item.bizId,
      title: item.title,
      createTime: item.createTime,
      contentType: item.contentType,
      coverUrl: item.cover.url,
      coverWidth: item.cover.width,
      coverHeight: item.cover.height,
      canDelete: false,
    );
  }

  factory _DraftListItemData.fromForumPostCard(ForumPostCard item) {
    final media = item.primaryMedia;
    return _DraftListItemData(
      draftId: item.postId,
      title: item.title,
      createTime: item.createdAt,
      contentType: item.contentType,
      coverUrl: media?.displayUrl ?? '',
      coverWidth:
          media?.ratioWidth.toString() ?? media?.width.toString() ?? '0',
      coverHeight:
          media?.ratioHeight.toString() ?? media?.height.toString() ?? '0',
      canDelete: true,
      forumDraft: item,
    );
  }
}

double _resolveMediaHeight({
  required double cardWidth,
  required String coverWidth,
  required String coverHeight,
  required double scale,
}) {
  final rawWidth = double.tryParse(coverWidth);
  final rawHeight = double.tryParse(coverHeight);
  final minHeight = 135 * scale;
  final maxHeight = 240 * scale;
  if (rawWidth != null && rawWidth > 0 && rawHeight != null && rawHeight > 0) {
    return ((cardWidth * rawHeight / rawWidth).clamp(
      minHeight,
      maxHeight,
    )).toDouble();
  }
  return maxHeight;
}

String _formatDraftDate(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return '';
  final direct = RegExp(r'^\d{4}-\d{2}-\d{2}').firstMatch(trimmed);
  if (direct != null) {
    return direct.group(0)!;
  }
  return trimmed;
}

class _DraftTab extends StatelessWidget {
  const _DraftTab({
    required this.label,
    required this.selected,
    required this.scale,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14 * scale,
              height: 17 / 14,
              fontWeight: FontWeight.w500,
              color: _DraftsDesign.tabText,
              letterSpacing: -0.3333 * scale,
            ),
          ),
          SizedBox(height: 6 * scale),
          Container(
            width: 26 * scale,
            height: 2 * scale,
            decoration: BoxDecoration(
              color: selected ? _DraftsDesign.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(22 * scale),
            ),
          ),
        ],
      ),
    );
  }
}
