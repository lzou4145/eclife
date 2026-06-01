import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/RoundedCornerWidget.dart';
import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/category_controller.dart';
import 'package:eclife/pages/category/model/CategoryFirstResp.dart';
import 'package:eclife/pages/category/model/CategorySecondResp.dart';
import 'package:eclife/pages/product/model/FeaturedListResp.dart';
import 'package:eclife/pages/product/product_list_item.dart';
import 'package:eclife/pages/product/product_search_page.dart';
import 'package:eclife/widget/CustomAppBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';

class CategoryPage extends StatefulWidget {
  ShopCategoryFirstVO category;
  CategoryPage({super.key, required this.category});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  late CategoryController _categoryController;
  final GlobalKey _priceMenuKey = GlobalKey();
  final GlobalKey _colorMenuKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _categoryController = CategoryController();
    print('widget.category.id: ${widget.category.id}'); //first id
    _categoryController.selectedFirstCategoryId = widget.category.id ?? '';
    _categoryController.load = () {
      _categoryController.getSkusBySecondCategory();
    };
    _categoryController.getCategorySecond(widget.category.id ?? '');
    // _categoryController.getTagItemListByTagCode('product_color');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.surface,
      appBar: CustomAppBar(
        centerTitle: '${widget.category.name}',
        showBottomDivider: false,
        rightButton: GestureDetector(
          onTap: () {
            Get.to(ProductSearchPage());
          },
          child: VImage('ic_search_24_24', width: 24, height: 24),
        ),
      ),
      body: buildChild(),
    );
  }

  Widget buildChild() {
    return Container(
      // color: AppColor.pageBackground,
      child: Obx(
        () => Column(
          children: [
            buildCategoryList(),
            H(12),
            Row(
              children: [
                W(20),
                SmartButton(
                  key: _priceMenuKey,
                  text: 'Price',
                  height: 15,
                  backgroundColor: AppColor.colorTransparent,
                  drawableRight: VImage(
                    _categoryController.priceSort.value == '2'
                        ? 'ic_price_high_to_low'
                        : 'ic_price_low_to_high',
                    width: 10,
                    height: 10,
                  ),
                  drawablePadding: 2,
                  fontSize: 14,
                  fontWeight: FontWeight(400),
                  textColor: AppColor.primary,
                  onPressed: () async {
                    showPriceMenu();
                  },
                ),
                W(50),
                SmartButton(
                  key: _colorMenuKey,
                  text: 'Color',
                  height: 15,
                  drawableRight: VImage(
                    'ic_color_arrow',
                    width: 10,
                    height: 10,
                  ),
                  drawablePadding: 2,
                  backgroundColor: AppColor.colorTransparent,
                  fontSize: 14,
                  fontWeight: FontWeight(400),
                  textColor: AppColor.textSecondary,
                  onPressed: () async {
                    showColorMenu();
                  },
                ),
              ],
            ),
            H(4),
            D(color: AppColor.divider),
            Expanded(
              child:
                  _categoryController.refresher?.build(buildProductList()) ??
                  SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCategoryList() {
    return SizedBox(
      height: 100,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: ListView.separated(
          separatorBuilder: (context, index) => W(14),
          scrollDirection: Axis.horizontal,
          itemCount: _categoryController.categorySecondList.length,
          itemBuilder: (context, index) {
            return buildCategoryListItem(
              _categoryController.categorySecondList[index],
            );
          },
        ),
      ),
    );
  }

  Widget buildCategoryListItem(ShopCategorySecondVO category) {
    return Container(
      width: 66,
      height: 100,
      padding: EdgeInsets.only(top: 4),
      child: GestureDetector(
        onTap: () {
          _categoryController.switchSecondCategory(category.id ?? '');
        },
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,

              decoration: BoxDecoration(
                color: AppColor.surface,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFA9A9A9).withOpacity(0.5),
                    offset: const Offset(0, 2),
                    blurRadius: 4,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: CachedNetworkImage(
                  imageUrl: category.image ?? '',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    width: 60,
                    height: 60,
                    color: AppColor.placeholder,
                  ),
                  errorWidget: (context, url, error) => Container(
                    width: 60,
                    height: 60,
                    color: AppColor.placeholder,
                  ),
                ),
              ),
            ),
            H(9),
            Text(
              category.name ?? '',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight(400),
                color: AppColor.color333333,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildProductList() {
    print('buildProductList');
    return MasonryGridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 11,
      crossAxisSpacing: 11,
      padding: EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 12),
      itemCount: _categoryController.totalSize.value,
      itemBuilder: (context, index) {
        return SizedBox(
          height: 234, // 固定高度
          child: ProductListItem(
            model:
                _categoryController.refresher?.data?[index] ?? ShopSkuCardVO(),
          ),
        );
      },
    );
  }

  void showPriceMenu() async {
    final RenderBox button =
        _priceMenuKey.currentContext?.findRenderObject() as RenderBox;
    final Offset offset = button.localToGlobal(Offset.zero);
    // print('offset: $offset, button.size.height: ${button.size.height}, button.size.width: ${button.size.width}');
    final result = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        offset.dx, // left
        offset.dy + button.size.height, // top（按钮下方）
        offset.dx + button.size.width, // right
        offset.dy, // bottom
      ),
      elevation: 0, // 去掉阴影
      color: AppColor.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero, // 去掉圆角
      ),
      items: [
        PopupMenuItem<String>(
          value: '0',
          child: Text(
            'Default',
            style: TextStyle(
              fontSize: 14,
              fontWeight: const FontWeight(400),
              color: (_categoryController.priceSort.value == '0'
                  ? AppColor.primary
                  : AppColor.color333333),
            ),
          ),
        ),
        PopupMenuItem<String>(
          value: '1',
          child: Text(
            'Low to High',
            style: TextStyle(
              fontSize: 14,
              fontWeight: const FontWeight(400),
              color: (_categoryController.priceSort.value == '1'
                  ? AppColor.primary
                  : AppColor.color333333),
            ),
          ),
        ),
        PopupMenuItem<String>(
          value: '2',
          child: Text(
            'High to Low',
            style: TextStyle(
              fontSize: 14,
              fontWeight: const FontWeight(400),
              color: (_categoryController.priceSort.value == '2'
                  ? AppColor.primary
                  : AppColor.color333333),
            ),
          ),
        ),
      ],
    );

    print('result: $result');
    _categoryController.changePriceSort(result);
  }

  void showColorMenu() async {
    if (_categoryController.colorTagItemList.isEmpty) {
      print('colorTagItemList is empty');
      return;
    }
    final RenderBox button =
        _colorMenuKey.currentContext?.findRenderObject() as RenderBox;
    final Offset offset = button.localToGlobal(Offset.zero);

    final result = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        offset.dx, // left
        offset.dy + button.size.height, // top（按钮下方）
        offset.dx + button.size.width, // right
        offset.dy, // bottom
      ),
      elevation: 0, // 去掉阴影
      color: AppColor.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero, // 去掉圆角
      ),
      constraints: BoxConstraints(maxHeight: 400),
      items: _categoryController.colorTagItemList.map((item) {
        final isSelected = _categoryController.selectedColorId == item.id;
        return PopupMenuItem<String>(
          value: item.id,
          child: Text(
            item.labelEn ?? '',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: isSelected ? AppColor.primary : AppColor.color333333,
            ),
          ),
        );
      }).toList(),
    );
    print('result: $result');
    _categoryController.changeColor(result);
  }
}
