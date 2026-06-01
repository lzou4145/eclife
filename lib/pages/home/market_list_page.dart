import 'package:eclife/common/Refresher.dart';
import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/home_controller.dart' show HomeController;
import 'package:eclife/pages/home/home_tab_scroll_refresh.dart';
import 'package:eclife/pages/home/trending_list_item.dart';
import 'package:eclife/pages/product/category_list_item.dart';
import 'package:eclife/pages/product/product_list_item.dart';
import 'package:eclife/widget/CartWidget.dart';
import 'package:eclife/widget/SimpleTextField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';

class MarketListPage extends StatefulWidget {
  const MarketListPage({super.key});

  @override
  State<MarketListPage> createState() => _MarketListPageState();
}

class _MarketListPageState extends State<MarketListPage>
    implements IRefresher, HomeTabScrollRefresh {
  late HomeController _homeController;
  late TextEditingController _editingController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _editingController = TextEditingController();
    _homeController = HomeController();
    _homeController.refresher = Refresher(
      this,
      enablePullUp: false,
      scrollController: _scrollController,
    );
    _homeController.load = () {
      _homeController.getFeaturedList();
    };
    _homeController.getCategoryFirst();
    _homeController.getTrendingList();
    _homeController.getFeaturedList();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _editingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.surface,//Colors.white,
      body: 
      Column(children: [
        H(2),
        _buildSearchBar(),
        H(12),
        Expanded(child: 
          Obx(() =>
          _homeController.refresher?.build(
            _buildChildWidget()
          ) ?? SizedBox.shrink()
          ))
      ])
    );
  }

  Widget _buildChildWidget() {
    return CustomScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
              // Top Widget - Full width
              SliverToBoxAdapter(
                child: Container(
                  height: _homeController.marketHeaderHeight.value.toDouble(),
                  width: double.infinity,
                  // color: Colors.green,
                  child: Column(mainAxisSize: MainAxisSize.max, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(height: 244, child: _buildCategoryList()),
                    H(20),
                    _buildTrendingHeader(),
                    H(0),
                    _buildTrendingList(),
                    H(18),
                    Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: 
                      Text('Featured', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColor.color333333),),
                    ),
                    H(6),
                  ],)
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                sliver: SliverMasonryGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return ProductListItem(model: _homeController.refresher?.data?[index]);
                    },
                    childCount: _homeController.featuredListCount.value, // Number of items
                  ),
                  gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                  ),
                  
                  mainAxisSpacing: 11,
                  crossAxisSpacing:11,
                ),
              ),
            ],
          );
  }

  Widget _buildSearchBar() {
    return Row(children: [
      W(16),
      Expanded(child: 
        Stack(children: [
          Container(height: 34, 
            decoration: BoxDecoration(
              color: AppColor.surfaceSoft, // Background color
              borderRadius: BorderRadius.circular(17), // Border radius
            ),
            child: Center(child: SimpleTextField(editingController: _editingController, 
              onSubmitted: (p0) => _homeController.marketSearch(p0), textInputAction: TextInputAction.search,
              borderColor: Colors.transparent, borderWidth: 1, radius: 17, hint: 'Show all',)),
          ),
          Positioned(right: 2, top: 2, child: 
            GestureDetector(onTap: () => _homeController.marketSearch(_editingController.text),  child: 
              Container(width: 55, height: 30, decoration: 
                BoxDecoration(image: DecorationImage(image: AssetImage('assets/images/market_search.png'), fit: BoxFit.cover)), 
                child: Center(child: Text('Search', style: TextStyle(color: AppColor.colorWhite, fontSize: 12, fontWeight: FontWeight.bold))),
              )
            )
          )
        ]),
      ),
      CartWidget(),
    ]);
  }

  Widget _buildCategoryList() {
    // print('buildCategoryList.length: ${_homeController.categoryFirstList.length}');
    return Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: ListView.separated(
      separatorBuilder: (context, index) => W(20),
      scrollDirection: Axis.horizontal,
      itemCount: _homeController.categoryFirstList.length,
      itemBuilder: (context, index) {
        return CategoryListItem(category: _homeController.categoryFirstList[index]);
      },
    ));
  }

  Widget _buildTrendingHeader() {
    return Container(
      height: 36,
      padding: EdgeInsets.symmetric(horizontal: 16),
      width: double.infinity,
      child: Row(children: [
        Text('Trending', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColor.color333333),),
        Spacer(),
        SmartButton(text: 'Show all', textColor: AppColor.color333333, width: 72, height: 18, radius: 0, onPressed: () {_homeController.showAllTrendingList();}, backgroundColor: AppColor.colorTransparent,
          drawableRight: VImage('trending_ic_show_all', width: 12, height: 12), drawablePadding: 2)
      ],)
    );
  }

  Widget _buildTrendingList() {
    return ColoredBox(color: Colors.transparent, child: 
      Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        separatorBuilder: (context, index) => Column(children: [
          H(10),
          PD(105, 0, color: AppColor.colorEF),
          H(10),
        ],),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _homeController.trendingList.length,
        itemBuilder: (context, index) {
          return TrendingListItem(model: _homeController.trendingList[index]);
        },
      ))
    );
  }

  @override
  void onLoadMore() {}

  @override
  void onRefresh() {
    _homeController.refresher?.mode = Mode.refresh;
    _homeController.page = 1;
    _homeController.getCategoryFirst();
    _homeController.getTrendingList();
    _homeController.getFeaturedList();
  }

  @override
  void finishLoadMoreWithNoMoreData() {
    _homeController.refresher?.finish();
  }

  @override
  void scrollToTopAndRefresh() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _homeController.refresher?.requestRefresh();
    });
  }
}