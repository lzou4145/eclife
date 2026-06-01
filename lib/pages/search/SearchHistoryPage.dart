import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/search_controller.dart';
import 'package:eclife/pages/search/SearchAppBar.dart';
import 'package:eclife/pages/search/model/SearchSuggestResp.dart';
import 'package:eclife/pages/search/model/TrendingWordResp.dart';
import 'package:eclife/widget/SimpleTextField.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:html/parser.dart' as parser;

class SearchHistoryPage extends StatefulWidget {
  const SearchHistoryPage({super.key});

  @override
  State<SearchHistoryPage> createState() {
    return _SearchHistoryPageState();
  }
}

class _SearchHistoryPageState extends State<SearchHistoryPage> {
  late SearchAllController _controller;

  @override
  void initState() {
    super.initState();

    _controller = SearchAllController();
    _controller.historyEditingController = TextEditingController();
    _controller.getTrendingWord();
    Get.put<SearchAllController>(_controller);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.surface,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSearchHeader(),
          Expanded(child: Obx(() => _buildBody())),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_controller.suggestions.isEmpty) {
      return _buildHistory();
    } else {
      return _buildSuggestions();
    }
  }

  Widget _buildHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDiscover(),
        H(20),
        Expanded(child: _buildTrendingTopics()),
      ],
    );
  }

  Widget _buildSuggestions() {
    return ListView.builder(
      padding: EdgeInsets.only(left: 12, right: 12, top: 0),
      itemBuilder: (context, index) => GestureDetector(
        onTap: () => _controller.gotoSearchPage(
          _controller.suggestions[index].rawKey ?? '',
        ),
        child: SearchSuggestItem(searchSuggest: _controller.suggestions[index]),
      ),

      itemCount: _controller.suggestions.length,
    );
  }

  Widget _buildSearchHeader() {
    return SearchAppBar(
      editingController: _controller.historyEditingController,
      onSearchChanged: (value) => _controller.onSearchChanged(value),
      onSearchPressed: (value) => _controller.gotoSearchPage(value),
    );
  }

  Widget _buildDiscover() {
    return Padding(
      padding: EdgeInsets.only(left: 12, right: 12, top: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              VImage('search_history', width: 16, height: 16),
              W(6),
              Text(
                'Search History',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textPrimary,
                ),
              ),
              Spacer(),
              GestureDetector(
                onTap: () => _controller.clearSearchHistory(),
                child: VImage('search_clear', width: 16, height: 16),
              ),
              W(6),
            ],
          ),
          H(12),
          Wrap(
            spacing: 14, // 水平间距
            runSpacing: 10,
            children: [
              ..._controller.searchHistory.map(
                (item) => GestureDetector(
                  onTap: () => _controller.gotoSearchPage(item),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColor.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColor.border, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.border,
                          blurRadius: 3,
                          spreadRadius: 0,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrendingTopics() {
    return Container(
      // color: Colors.red,
      width: double.infinity,
      padding: EdgeInsets.only(left: 12, right: 12, top: 0),
      height: 50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              VImage('search_trending_topics', width: 16, height: 16),
              W(6),
              Text(
                'Trending Topics',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textPrimary,
                ),
              ),
            ],
          ),
          H(12),
          Container(
            decoration: BoxDecoration(
              color: AppColor.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColor.border, width: 1),
              boxShadow: [
                BoxShadow(
                  color: AppColor.border,
                  blurRadius: 3,
                  spreadRadius: 0,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Obx(
              () => ListView.separated(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () => _controller.gotoSearchPage(
                    _controller.trendingWordList[index].keyword ?? '',
                  ),
                  child: TrendingWordItem(
                    trendingWord: _controller.trendingWordList[index],
                    index: index,
                  ),
                ),
                separatorBuilder: (context, index) => D(),
                itemCount: _controller.trendingWordList.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TrendingWordItem extends StatelessWidget {
  final TrendingWordVO? trendingWord;
  final int index;

  const TrendingWordItem({super.key, this.trendingWord, this.index = 0});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Container(
            width: 50,
            padding: EdgeInsets.only(right: 18),
            alignment: Alignment.centerRight,
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColor.primary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              trendingWord?.keyword ?? '',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColor.textPrimary,
              ),
            ),
          ),
          if (index <= 2) VImage('search_hot', width: 37, height: 15),
          W(13),
        ],
      ),
    );
  }
}

class SearchSuggestItem extends StatelessWidget {
  final AppSearchSuggestVO? searchSuggest;
  const SearchSuggestItem({super.key, this.searchSuggest});

  @override
  Widget build(BuildContext context) {
    // final document = parser.parse(searchSuggest?.highlightKey ?? '');
    // final body = document.body?.text ?? '';
    return Container(
      // color: Colors.red,
      height: 41,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
      alignment: Alignment.centerLeft,
      child: Text(
        searchSuggest?.rawKey ?? '',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColor.textPrimary,
        ),
      ),
    );
  }
}
