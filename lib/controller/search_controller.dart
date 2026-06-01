

import 'dart:async';

import 'package:eclife/base/NetworkManager.dart';
import 'package:eclife/controller/BaseController.dart';
import 'package:eclife/network/Api.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/search/model/SearchOverallResultResp.dart';
import 'package:eclife/pages/search/model/SearchSuggestResp.dart';
import 'package:eclife/pages/search/model/TrendingWordResp.dart';
import 'package:eclife/pages/search/search_overall_page.dart';
import 'package:eclife/utils/SpUtil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SearchAllController extends BaseController {

  late TextEditingController historyEditingController;
  late TextEditingController overallEditingController;
  var searchHistory = <String>[].obs;
  var trendingWordList = <TrendingWordVO>[].obs;
  var counts = CountsVO().obs;
  var keyword = ''.obs;
  var suggestions = <AppSearchSuggestVO>[].obs;
  Timer? _debounceTimer;
  var sortOverallType = 'RECOMMENDED'.obs;
  var itemType = 'ALL'.obs;

  SearchAllController() {
    searchHistory.value = SpUtil.getStringList('search_history').reversed.toList();
  //  trendingWordList.value = mockData.map((json) => TrendingWordVO.fromJson(json)).toList();
  }

  void gotoSearchPage(String keyword) {
    Get.to(() => SearchOverallPage(keyword: keyword));
  }

  void clearSearchHistory() {
    SpUtil.remove('search_history');
    searchHistory.clear();
    // List<String> list = SpUtil.getStringList('search_history');
    // print('search_history: $list');
    // SpUtil.putFixedStringList('search_history', '123', 10);
  }

  @override
  void onReqSuccess<T>(T t, int code, String msg, String path) {
    if (t is TrendingWordResp) {
      trendingWordList.value = t.result ?? [];
      print('trendingWordList: ${trendingWordList.value}');
    } else if (t is SearchSuggestResp) {
      suggestions.value = t.result ?? [];
      print('suggestions: ${suggestions.value}');
    } else if (t is SearchOverallResultResp) {
      if (t.result?.facets?.counts != null) {
        print('save counts: ${t.result?.facets?.counts}');
        counts.value = t.result?.facets?.counts ?? CountsVO();
      }
      refresher?.load(t.result?.items ?? []);
      totalSize.value = refresher?.data?.length ?? 0;
      totalSize.refresh();
      print('totalSize: ${totalSize.value}');
    }
  }

  void getTrendingWord() {
    sendReq(Api.getTrendingWord(), TrendingWordResp(), data: {'page': page, 'pageSize': 20});
  }

  void onSearchChanged(String value) {
    keyword.value = value;
    
    // 取消之前的定时器
    _debounceTimer?.cancel();
    
    // 设置新的定时器
    _debounceTimer = Timer(Duration(milliseconds: 700), () {
      _fetchSuggestions();
    });
  }
  
  void _fetchSuggestions() {
    if (keyword.value.isEmpty) {
      suggestions.clear();
      return;
    }
    
    print('请求联想: ${keyword.value}');
    var data = {
      'q': keyword.value,
      'limit': 10
    };
    sendReq(Api.getSearchSuggest(), SearchSuggestResp(), data: data);
  }

  void switchOverallSortType(String type) {
    sortOverallType.value = type;
    onRefresh();
  }

  String getOverallSortTypeText() {
    if (sortOverallType.value == 'RECOMMENDED') {
      return 'Recommended';
    } else if (sortOverallType.value == 'NEWEST') {
      return 'Newest';
    } else if (sortOverallType.value == 'MOST_LIKED') {
      return 'Most Liked';
    } else {
      return '';
    }
  }

  void getSearchOverallResult() {
    var data = {
      'q': overallEditingController.text, //keyword.value,
      'type':  itemType.value,
      'sort': sortOverallType.value,
      'page': page,
      'limit': 20,
      'includeFacets': page == 1 ? true : false,
    };
    sendReq(Api.getSearchOverallResult(), SearchOverallResultResp(), data: data);
  }

  void onTabChanged(int index) {
    switch (index) {
      case 0:
        itemType.value = 'ALL';
        break;
      case 1:
        itemType.value = 'IDEAS';
        break;
      case 2:
        itemType.value = 'POSTS';
        break;
      case 3:
        itemType.value = 'USERS';
        break;
      default:
        itemType.value = 'ALL';
        break;
    }
    onRefresh();
  }

  void doSearch() {
    String q = overallEditingController.text;
    SpUtil.putFixedStringList('search_history', q, 10);
    searchHistory.value = SpUtil.getStringList('search_history').reversed.toList();
    onRefresh();
  }

  void followSolutionAuthor(AppSearchDynamicResultVO? item) {
    print('followSolutionAuthor: ${item?.isFollowing}');
    final userId = item?.author?.userId ?? item?.id;
    if ((userId ?? '').isEmpty) return;
    if (item?.isFollowing == true) {
      sendReq(Api.unfollowUser(userId), BaseResp(), 
        callback: _FollowCallback(item: item, currentIsFollow: true, r: totalSize));
    } else {
      sendReq(Api.followUser(userId), BaseResp(), 
        callback: _FollowCallback(item: item, currentIsFollow: false, r: totalSize));
    }
  }

  int getCountOfItemType() {
    if (itemType.value == 'ALL') {
      return counts.value.ALL ?? 0;
    } else if (itemType.value == 'IDEAS') {
      return counts.value.IDEAS ?? 0;
    } else if (itemType.value == 'POSTS') {
      return counts.value.POSTS ?? 0;
    } else if (itemType.value == 'USERS') {
      return counts.value.USERS ?? 0;
    }
    return 0;
  }
}

class _FollowCallback extends NetworkCallback {

  final AppSearchDynamicResultVO? item;
  final bool currentIsFollow;
  var r = 0.obs;

  _FollowCallback({this.item, required this.currentIsFollow, required this.r});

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
     if (currentIsFollow) {
      print('unfollow success');
      item?.isFollowing = false;
    } else {
      print('follow success');
      item?.isFollowing = true;
    }
    r.refresh();
  }

}
