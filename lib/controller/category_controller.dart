import 'package:eclife/common/Refresher.dart';
import 'package:eclife/controller/BaseController.dart';
import 'package:eclife/network/Api.dart';
import 'package:eclife/pages/category/model/CategoryFirstResp.dart';
import 'package:eclife/pages/category/model/CategorySecondResp.dart';
import 'package:eclife/pages/model/TagItemResp.dart';
import 'package:eclife/pages/product/model/FeaturedListResp.dart';
import 'package:get/get.dart';

class CategoryController extends BaseController {

  RxList<ShopCategorySecondVO> categorySecondList = RxList<ShopCategorySecondVO>();
  var priceSort = '0'.obs;
  List<CbTagItem> colorTagItemList = [];
  String? selectedColorId;
  String? selectedFirstCategoryId;
  String? selectedSecondCategoryId;

  CategoryController(): super() {
    refresher?.enablePullUp = true;
  }

  void switchSecondCategory(String secondCategoryId) {
    selectedSecondCategoryId = secondCategoryId;
    refresher?.mode = Mode.refresh;
    page = 1;
    getSkusBySecondCategory();
  }

  void changePriceSort(String? priceSort) {
    if (priceSort != null && priceSort != this.priceSort.value) {
      this.priceSort.value = priceSort;
      refresher?.mode = Mode.refresh;
      page = 1;
      getSkusBySecondCategory();
    }
  }

  void changeColor(String? colorId) {
    if (colorId != null && colorId != selectedColorId) {
      selectedColorId = colorId;
      refresher?.mode = Mode.refresh;
      page = 1;
      getSkusBySecondCategory();
    }
  }

  void getCategoryFirst() {
    sendReq(Api.getCategoryFirst(), CategoryFirstResp());
  }
  void getCategorySecond(String firstCategoryId) {
    sendReq(Api.getCategorySecond(), CategorySecondResp(), queryParameters: {'firstId': firstCategoryId});
  }

  // void getTagItemListByTagCode(String tagCode) {
  //   sendReq(Api.getTagItemListByTagCode(), TagItemResp(), queryParameters: {'tagCode': 'product_color'});
  // }

  void getSkusBySecondCategory() {
    Map<String, dynamic> data = {};
    if (selectedSecondCategoryId?.isNotEmpty == true) {
      data['secondId'] = selectedSecondCategoryId;
    } else {
      print('no second category selected');
      return;
    }
    data['colorTagId'] = selectedColorId;
    data['priceSort'] = priceSort.value == '2' ? 'HIGH_TO_LOW' : 'LOW_TO_HIGH';
    data['pageNo'] = page;
    data['pageSize'] = 10;
    sendReq(Api.getSkusBySecondCategory(), FeaturedListResp(), queryParameters: data);
  }

  void getSkusByFirstCategory() {
    sendReq(Api.getSkusByFirstCategory(), FeaturedListResp());
  }

  void getProductColorsBySecondCategory() {
    sendReq(Api.getProductColorsBySecondCategory(), TagItemResp(), queryParameters: {'secondId': selectedSecondCategoryId ?? ''});
  }

  @override
  void onReqSuccess<T>(T t, int code, String message, String path) {
    if (t is CategorySecondResp) {
      categorySecondList.value = t.result ?? [];
      selectedSecondCategoryId = t.result?.firstOrNull?.id ?? '';
      getProductColorsBySecondCategory();
      getSkusBySecondCategory();
    } else if (t is TagItemResp) {
      colorTagItemList = t.result ?? [];
      // if (colorTagItemList.isEmpty) {
      //   CbTagItem item0 = CbTagItem();
      //   item0.tagId = '0';
      //   item0.labelEn = 'All';
      //   colorTagItemList.add(item0);
      //   CbTagItem item1 = CbTagItem();
      //   item1.tagId = '1';
      //   item1.labelEn = 'Red';
      //   colorTagItemList.add(item1);
      //   CbTagItem item2 = CbTagItem();
      //   item2.tagId = '2';
      //   item2.labelEn = 'Blue';
      //   colorTagItemList.add(item2);
      // }
    } else if (t is FeaturedListResp) {
      // print('t.result?.records: ${t.result?.records}');
      refresher?.load(t.result?.records ?? []);
      ShopSkuCardVO vo = refresher?.data?.firstOrNull ?? ShopSkuCardVO();
      print('${vo.price}');
      totalSize.value = refresher?.data?.length ?? 0;
      totalSize.refresh();
    }
  }
}