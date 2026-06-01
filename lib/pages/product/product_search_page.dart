import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/VLDImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/product_controller.dart';
import 'package:eclife/pages/product/model/FeaturedListResp.dart';
import 'package:eclife/pages/product/product_list_item.dart';
import 'package:eclife/widget/CartWidget.dart';
import 'package:eclife/widget/SimpleTextField.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';

class ProductSearchPage extends StatefulWidget {
  final String? keyword;

  const ProductSearchPage({super.key, this.keyword});

  @override
  State<StatefulWidget> createState() {
    return _ProductSearchPageState();
  }
}

class _ProductSearchPageState extends State<ProductSearchPage> {
  late ProductController _productController;
  late TextEditingController _editingController;
  final GlobalKey _priceMenuKey = GlobalKey();
  final GlobalKey _colorMenuKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _editingController = TextEditingController();
    _productController = ProductController();
    _productController.load = () {
      _productController.searchProducts();
    };
    _productController.getTagItemListByTagCode('product_color');
    if (widget.keyword?.isNotEmpty == true) {
      _editingController.text = widget.keyword!;
      _productController.search(widget.keyword!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.surface,
      body: Column(
        children: [
          buildHeader(),
          H(14),
          Row(
            children: [
              W(20),
              SmartButton(
                key: _priceMenuKey,
                text: 'Price',
                height: 15,
                backgroundColor: AppColor.colorTransparent,
                drawableRight: VImage(
                  _productController.priceSort.value == '2'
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
                drawableRight: VImage('ic_color_arrow', width: 10, height: 10),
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
          Expanded(
            child: Obx(
              () =>
                  _productController.refresher?.build(buildProductList()) ??
                  SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      height: 96,
      // color: Colors.red,
      child: Column(
        children: [
          H(60),
          Row(
            children: [
              W(12),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const AppBackIcon(),
              ),
              W(10),
              Expanded(
                child: Container(
                  height: 30,
                  padding: EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: AppColor.surfaceSoft, // Background color
                    borderRadius: BorderRadius.circular(15), // Border radius
                  ),
                  child: Center(
                    child: SimpleTextField(
                      editingController: _editingController,
                      onSubmitted: (p0) => _productController.search(p0),
                      textInputAction: TextInputAction.search,
                      borderColor: Colors.transparent,
                      borderWidth: 1,
                      radius: 15,
                      hint: 'Search',
                    ),
                  ),
                ),
              ),
              W(10),
              CartWidget(),
              W(17),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildProductList() {
    if (_productController.totalSize.value == 0) {
      return Center(
        child: Text(
          'No result found',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColor.textPrimary,
          ),
        ),
      );
    }
    return MasonryGridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 11,
      crossAxisSpacing: 11,
      padding: EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 12),
      itemCount: _productController.totalSize.value,
      itemBuilder: (context, index) {
        return SizedBox(
          height: 234, // 固定高度
          child: ProductListItem(
            model:
                _productController.refresher?.data?[index] ?? ShopSkuCardVO(),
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
              color: (_productController.priceSort.value == '0'
                  ? AppColor.primary
                  : AppColor.textPrimary),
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
              color: (_productController.priceSort.value == '1'
                  ? AppColor.primary
                  : AppColor.textPrimary),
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
              color: (_productController.priceSort.value == '2'
                  ? AppColor.primary
                  : AppColor.color333333),
            ),
          ),
        ),
      ],
    );

    print('result: $result');
    _productController.changePriceSort(result);
  }

  void showColorMenu() async {
    if (_productController.colorTagItemList.isEmpty) {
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
      color: AppColor.specTopBottom,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero, // 去掉圆角
      ),
      constraints: BoxConstraints(maxHeight: 400),
      items: _productController.colorTagItemList.map((item) {
        final isSelected = _productController.selectedColorId == item.id;
        return PopupMenuItem<String>(
          value: item.id,
          child: Text(
            item.labelEn ?? '',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: isSelected ? AppColor.primary : AppColor.textPrimary,
            ),
          ),
        );
      }).toList(),
    );
    print('result: $result');
    _productController.changeColor(result);
  }
}
