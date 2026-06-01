import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/forum/forum_page.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/widget/app_network_image.dart';

enum MineFollowListMode { followers, following }

class MineFollowListPage extends StatefulWidget {
  const MineFollowListPage({
    super.key,
    required this.mode,
    this.consumerId = '',
  });

  final MineFollowListMode mode;
  final String consumerId;

  @override
  State<MineFollowListPage> createState() => _MineFollowListPageState();
}

class _MineFollowListPageState extends State<MineFollowListPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<FollowUserItem> _items = const [];
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  int _pageNo = 1;
  int _pages = 1;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadPage(refresh: true);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 240) {
      _loadPage();
    }
  }

  Future<void> _loadPage({bool refresh = false}) async {
    if (_loadingMore && !refresh) return;
    if (!refresh && _pageNo >= _pages) return;
    setState(() {
      if (refresh) {
        _loading = true;
        _error = null;
      } else {
        _loadingMore = true;
      }
    });
    try {
      final nextPage = refresh ? 1 : _pageNo + 1;
      final page = widget.mode == MineFollowListMode.following
          ? await MineApiService.instance.fetchFollowingUsers(
              consumerId: widget.consumerId,
              search: _searchController.text.trim(),
              pageNo: nextPage,
              pageSize: 20,
              showLoading: false,
            )
          : await MineApiService.instance.fetchFollowerUsers(
              consumerId: widget.consumerId,
              search: _searchController.text.trim(),
              pageNo: nextPage,
              pageSize: 20,
              showLoading: false,
            );
      if (!mounted) return;
      setState(() {
        _items = refresh ? page.records : [..._items, ...page.records];
        _pageNo = page.current;
        _pages = page.pages == 0 ? 1 : page.pages;
        _loading = false;
        _loadingMore = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.mode == MineFollowListMode.following
        ? 'Following'
        : 'Followers';
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColor.surface,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColor.textPrimary,
        leading: IconButton(
          onPressed: Get.back,
          icon: const AppBackIcon(),
        ),
        title: Text(
          title,
          style: MinePageStyles.pageTitle(MinePageStyles.scaleOf(context)),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
            child: TextField(
              controller: _searchController,
              onSubmitted: (_) => _loadPage(refresh: true),
              style: TextStyle(fontSize: 14, color: AppColor.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: Icon(Icons.search, color: AppColor.textMuted),
                prefixIconColor: AppColor.textMuted,
                hintStyle: TextStyle(color: AppColor.textMuted),
                filled: true,
                fillColor: AppColor.surfaceMuted,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? Center(child: CircularProgressIndicator(strokeWidth: 2))
                : _error != null && _items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(_error!),
                    ),
                  )
                : _items.isEmpty
                ? Center(
                    child: Text(
                      'No users found',
                      style: TextStyle(fontSize: 14, color: AppColor.textMuted),
                    ),
                  )
                : ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
                    itemCount: _items.length + (_loadingMore ? 1 : 0),
                    separatorBuilder: (context, index) =>
                        Divider(height: 1, color: AppColor.divider),
                    itemBuilder: (context, index) {
                      if (index >= _items.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      }
                      final item = _items[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: AppNetworkImage.circle(
                          imageUrl: item.avatar,
                          size: 44,
                          errorWidget: Container(
                            width: 44,
                            height: 44,
                            color: AppColor.placeholder,
                          ),
                        ),
                        title: Text(
                          item.nickname,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColor.textPrimary,
                          ),
                        ),
                        subtitle: item.bio.isEmpty
                            ? null
                            : Text(
                                item.bio,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColor.textSecondary,
                                ),
                              ),
                        onTap: item.consumerId.isEmpty
                            ? null
                            : () => Get.to(
                                () => ForumUserProfilePage(
                                  userId: item.consumerId,
                                ),
                              ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
