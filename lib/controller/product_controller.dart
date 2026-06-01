

import 'package:eclife/common/Refresher.dart';
import 'package:eclife/controller/BaseController.dart';
import 'package:eclife/controller/cart_controller.dart';
import 'package:eclife/network/Api.dart';
import 'package:eclife/pages/model/TagItemResp.dart';
import 'package:eclife/pages/product/model/FeaturedListResp.dart';
import 'package:eclife/pages/product/model/ProductDetailResp.dart';
import 'package:eclife/pages/product/model/ProductReviceSummaryResp.dart';
import 'package:eclife/pages/product/model/ProductReviewDetailResp.dart';
import 'package:eclife/pages/product/model/ProductSearchResultResp.dart';
import 'package:eclife/pages/product/model/TrendingListResp.dart';
import 'package:eclife/pages/product/select_color_bottom_sheet.dart';
import 'package:eclife/pages/product/show_evaluation_bottom_sheet.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/utils/bottom_sheet_util.dart';
import 'package:eclife/pages/product/show_parameters_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eclife/main.dart' show navigatorKey;
import 'package:eclife/pages/product/product_external_detail_page.dart';
import 'package:eclife/pages/product/product_detail_page.dart';

class ProductController extends BaseController {

  CartController cartController = Get.find<CartController>();
  var productDetail = ProductDetailResp().obs;
  // var productExternalDetail = ProductDetailResp().obs;
  var selectedColor = ShopSkuColorOptionVO().obs;
  var reviewSummary = ProductReviceSummaryResp().obs;
  var reviews = ProductReviewDetailResp().obs;
  var relatedProductList = <ShopSkuCardVO>[].obs;
  var priceSort = '0'.obs;
  List<CbTagItem> colorTagItemList = [];
  String? selectedColorId;
  String? keyword;

  Function(dynamic, String)? callback;
  ProductController({this.callback});

  void getProductDetail(String skuCode) {
    sendReq(Api.getProductDetail(skuCode), ProductDetailResp());
  }

  void getProductExternalDetail(String skuCode) {
    sendReq(Api.getProductExternalDetail(skuCode), ProductDetailResp());
  }

  void changePriceSort(String? priceSort) {
    if (priceSort != null && priceSort != this.priceSort.value) {
      this.priceSort.value = priceSort;
      refresher?.mode = Mode.refresh;
      page = 1;
      searchProducts();
    }
  }

  void changeColor(String? colorId) {
    if (colorId != null && colorId != selectedColorId) {
      selectedColorId = colorId;
      refresher?.mode = Mode.refresh;
      page = 1;
      searchProducts();
    }
  }

  void getTagItemListByTagCode(String tagCode) {
    sendReq(Api.getTagItemListByTagCode(), TagItemResp(), queryParameters: {'tagCode': 'product_color'});
  }

  void search(String keyword) {
    this.keyword = keyword;
    if (keyword.isEmpty == true) {
      return;
    }
    refresher?.mode = Mode.refresh;
    page = 1;
    searchProducts();
  }

  void searchProducts() {
    if (keyword?.isEmpty == true) {
      print('no keyword');
      return;
    }
    Map<String, dynamic> data = {};
    data['keyword'] = keyword;
    data['colorTagId'] = selectedColorId;
    data['priceSort'] = priceSort.value == '2' ? 'HIGH_TO_LOW' : 'LOW_TO_HIGH';
    data['pageNo'] = page;
    data['pageSize'] = 10;
    sendReq(Api.searchProducts(), ProductSearchResultResp(), queryParameters: data);
  }

  void likeProduct() {
    print('likeProduct');
  }

  void showColorSheet() {
    print('selectColor');

    // List<ShopSkuColorOptionVO> colorOptions = [];
    // ShopSkuColorOptionVO vo0 = ShopSkuColorOptionVO();
    // vo0.colorName = 'All234234234234';
    // vo0.skuId = '0';
    // colorOptions.add(vo0);
    // ShopSkuColorOptionVO vo1 = ShopSkuColorOptionVO();
    // vo1.colorName = 'Allsdfsf';
    // vo1.skuId = '1';
    // colorOptions.add(vo1);
    // ShopSkuColorOptionVO vo2 = ShopSkuColorOptionVO();
    // vo2.colorName = 'All234234';
    // vo2.skuId = '2';
    // colorOptions.add(vo2);
    // ShopSkuColorOptionVO vo3 = ShopSkuColorOptionVO();
    // vo3.colorName = 'Allsdfsafsdf';
    // vo3.skuId = '3';
    // colorOptions.add(vo3);
    // productDetail.value.result?.colorOptions = colorOptions;

    AppBottomSheet.showGet(
      SelectColorBottomSheet(
        colorOptions: productDetail.value.result?.colorOptions,
        currentColor: selectedColor.value,
        productController: this,
      ),
      enableDrag: false,
      bottomSafeAreaColor: AppColor.surface,
    );
  }

  void showParametersSheet() {
    AppBottomSheet.showGet(
      ShowParametersBottomSheet(productDetail: productDetail.value.result),
      enableDrag: false,
      bottomSafeAreaColor: AppColor.surface,
    );
  }

  void showEvaluationSheet() {
    AppBottomSheet.showGet(
      ShowEvaluationBottomSheet(
        productDetail: productDetail.value.result,
        productController: this,
      ),
      enableDrag: false,
      bottomSafeAreaColor: AppColor.surface,
    );
  }

  void getReviewSummary(String skuCode) {
    sendReq(Api.getReviewSummary(skuCode), ProductReviceSummaryResp());
  }

  void getReviews(String skuCode) {
    sendReq(Api.getReviews(skuCode), ProductReviewDetailResp());
  }

  void getRelatedProductList(String skuCode) {
    sendReq(Api.getRelatedProductList(skuCode), TrendingListResp());
  }

  

  void confirmColor(ShopSkuColorOptionVO? color) {
    selectedColor.value = color ?? ShopSkuColorOptionVO();
    Get.back();
  }

  void addToCart() {
    cartController.addCartItem(productDetail.value.result?.sku ?? '', 1);
  }

  /// 不依赖 [ProductController] 实例，避免列表里每个 [ProductListItem] 都 `new` 一个 Controller。
  static void openSkuDetail(ShopSkuCardVO? model, {BuildContext? context}) {
    final sku = model?.sku?.trim() ?? '';
    if (sku.isEmpty) {
      debugPrint('openSkuDetail: sku is empty');
      return;
    }

    final isExternal = model?.skuType == 3;
    final routeName = '/sku-detail/$sku';
    final page = () => isExternal
        ? ProductExternalDetailPage(skuCode: sku)
        : ProductDetailPage(skuCode: sku);

    // 已在商品详情页时（含关联商品）用 off 替换，避免 Get 重复路由导致跳转无效
    final current = Get.currentRoute;
    final onProductDetail =
        current.startsWith('/sku-detail/') ||
        current.contains('ProductDetailPage') ||
        current.contains('ProductExternalDetailPage');

    if (onProductDetail) {
      Get.off(page, routeName: routeName);
    } else {
      Get.to(page, routeName: routeName, preventDuplicates: false);
    }
  }

  void gotoProductDetailPage(ShopSkuCardVO? model, {BuildContext? context}) =>
      openSkuDetail(model, context: context);

  @override
  void onReqSuccess<T>(T t, int code, String message, String path) {
    // callback?.call(t, path);
    if (t is ProductDetailResp) {
      // if (t.result?.images?.isNotEmpty == true) {
      //   t.result?.images?.add(t.result!.images!.first);
      //   t.result?.images?.add(t.result!.images!.first);
      //   t.result?.images?.add(t.result!.images!.first);
      // }
      if (path.contains('recommend-detail')) {
        productDetail.value = t;
      } else {
        productDetail.value = t;
        // productDetail.value.result?.colorName = '123';
        selectedColor.value = ProductDetailResp.getDefaultColor(productDetail.value.result?.colorOptions) ?? ShopSkuColorOptionVO();
      }
    } else if (t is ProductReviceSummaryResp) {
      reviewSummary.value = t;
    } else if (t is ProductReviewDetailResp) {
      reviews.value = t;
      refresher?.load(t.result?.records);
      totalSize.value = refresher?.data?.length ?? 0;
      totalSize.refresh(); 
    } else if (t is FeaturedListResp) {
      refresher?.load(t.result?.records);
      totalSize.value = refresher?.data?.length ?? 0;
      totalSize.refresh(); 
    } else if (t is ProductSearchResultResp) {
      refresher?.load(t.result?.records);
      totalSize.value = refresher?.data?.length ?? 0;
      totalSize.refresh();
    } else if (t is TrendingListResp) {
      if (path.contains('relatedProductList')) {
        relatedProductList.value = t.result ?? [];
        print('relatedProductList: ${relatedProductList.length}');
      }
    } else if (t is TagItemResp) {
      colorTagItemList = t.result ?? [];
    }
  }
}