import 'package:eclife/base/NetworkManager.dart';
import 'package:eclife/controller/BaseController.dart';
import 'package:eclife/controller/coupon_controller.dart';
import 'package:eclife/network/Api.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/cart/CouponSelectBottomSheet.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/utils/bottom_sheet_util.dart';
import 'package:eclife/pages/cart/model/CartItemsResp.dart';
import 'package:eclife/pages/cart/model/CouponModel.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';


class CartController extends BaseController {

  var cartPageVO = CartPageVO().obs;
  var cbAllChecked = false.obs;
  var totalAmount = 0.00.obs;
  var subtotal = 0.00.obs;
  var discount = 0.00.obs;
  var shipping = 0.00.obs;
  var couponList = <CartCouponValidationResult>[].obs;
  var selectedCoupon = CartCouponValidationResult().obs;

  CartController();

  void getCartItems() {
    sendReq(Api.getCartItems(), CartItemsResp());
  }

  void getCartSummary() {
    sendReq(Api.getCartItemsSummary(), CartItemsResp());
  }

  void updateCheckStatus(String id, int isChecked) {
    sendReq(Api.setCartItemChecked(id), BaseResp(), queryParameters: {'isChecked': isChecked}, callback: CheckCallback(id, isChecked));
  }

  void updateAllCheckStatus(int isChecked) {
    sendReq(Api.setCartItemsChecked(), BaseResp(), queryParameters: {'isChecked': isChecked}, callback: CheckCallback(null, isChecked));
  }

  void syncAllCheckStatus() { //只更新UI
    if (cartPageVO.value.items?.isNotEmpty == true) {
      cbAllChecked.value = cartPageVO.value.items?.every((element) => element.isChecked == 1) ?? false;
    } else {
      cbAllChecked.value = false;
    }
  }

  void getCartItemsCount() {
    sendReq(Api.getCartItemsCount(), CartCountResp());
  }

  void updateCartItemQuantity(String id, int step) { //加减数量
    sendReq(Api.setCartItemQuantity(id), CartCountResp(), queryParameters: {'step': step}, callback: UpdateCartItemQuantityCallback(id, step));
  }

  void addCartItem(String sku, int quantity) {
    sendReq(Api.addCartItem(), CartAddItemResp(), data: {'sku': sku, 'quantity': quantity, 'isChecked': 1});
  }

  void deleteCartItem(CbEclifeSkuCart? item) {
    sendReq(Api.deleteCartItem(item?.id ?? ''), BaseResp(), callback: DeleteCartItemCallback(item));
  }
  
  void deleteCartItems() {
    sendReq(Api.deleteCartItems(), BaseResp(), callback: DeleteCartItemCallback(null));
  }

  void showCouponSelectBottomSheet() {
    getCoupons();
    AppBottomSheet.showGet(
      CouponSelectBottomSheet(),
      bottomSafeAreaColor: AppColor.surface,
    );
  }

  void getCoupons() {
    List<String> checkedIds = cartPageVO.value.items
    ?.where((item) => item.isChecked == 1)
    .map((item) => item.id ?? '')
    .toList() ?? [];
    sendReq(Api.getUsableCoupons(), CouponUsableResp(), data: {'cartItemIds': checkedIds});
  }

  void onRedeemCouponSuccess() {
    print('onRedeemCouponSuccess');
    getCoupons();
  }

  void clearSelectedCoupon() {
    selectedCoupon.value = CartCouponValidationResult();
  }

  void selectCoupon(CartCouponValidationResult? coupon) {
    if (coupon?.couponId == selectedCoupon.value.couponId) {
      selectedCoupon.value = CartCouponValidationResult();
    } else {
      selectedCoupon.value = coupon ?? CartCouponValidationResult();
    }
    cartCouponPreview(); 
  }

  void cartCouponPreview() {
    List<String> cartItemIds = cartPageVO.value.items
    ?.where((item) => item.isChecked == 1)
    .map((item) => item.id ?? '')
    .toList() ?? [];
    List<String>? couponIds = selectedCoupon.value.couponId?.isNotEmpty == true
    ? [selectedCoupon.value.couponId!]
    : null;
    print('cartCouponPreview couponIds: ${selectedCoupon.value.couponId}');
    var data = {
      'cartItemIds': cartItemIds,
      'couponIds': couponIds,
    };
    sendReq(Api.getCouponPreview(), CouponPreviewResp(), data: data);
  }

  @override
  void onReqSuccess<T>(T t, int code, String message, String path) {
    if (t is CartItemsResp) {
      if (path.contains('app/cart/items/summary')) {
        cartPageVO.value.totalQuantity = t.result?.totalQuantity ?? 0;
        cartPageVO.value.checkedQuantity = t.result?.checkedQuantity ?? 0;
        cartPageVO.value.checkedTotalAmount = t.result?.checkedTotalAmount ?? 0;
        cartPageVO.value.checkedTotalLinedAmount = t.result?.checkedTotalLinedAmount ?? 0;
        cartPageVO.value.checkedTotalDiscount = t.result?.checkedTotalDiscount ?? 0;
        cartPageVO.value.checkedShipping = t.result?.checkedShipping ?? 0;
        print('getCartSummary onReqSuccess: ${cartPageVO.value.toJson()}');
        cartPageVO.refresh();
      } else if (path.contains('app/cart/items')) {
        cartPageVO.value = t.result ?? CartPageVO();
        syncAllCheckStatus();
      }
      print('${cartPageVO.value.checkedQuantity}');
      subtotal.value = cartPageVO.value.checkedTotalLinedAmount ?? 0.00;
      discount.value = cartPageVO.value.checkedTotalDiscount ?? 0.00;
      shipping.value = cartPageVO.value.checkedShipping ?? 0.00;
      totalAmount.value = cartPageVO.value.checkedTotalAmount ?? 0.00;
      clearSelectedCoupon();
    } else if (t is CartCountResp) {
      if (path.contains('app/cart/items/count')) {
        //todo: 获取购物车商品数量（角标显示）
      }
    } else if (t is CartAddItemResp) {
      Fluttertoast.showToast(msg: 'Add to cart success');
      getCartSummary();
    } else if (t is CouponUsableResp) {
      t.result?.usableCoupons?.forEach((element) => element.isUsable = true);
      t.result?.unusableCoupons?.forEach((element) => element.isUsable = false);
      couponList.value = (t.result?.usableCoupons ?? []) + (t.result?.unusableCoupons ?? []);
      // print('getCoupons onReqSuccess: ${t.result?.toJson()}');
    } else if (t is CouponPreviewResp) {
      print('cartCouponPreview onReqSuccess: ${t.result?.toJson()}');
      subtotal.value = t.result?.baseAmount ?? 0.00;
      discount.value = t.result?.discount ?? 0.00;
      shipping.value = 0.00;
      totalAmount.value = t.result?.payableAmount ?? 0.00;
    }
  }
}

/** Callback */
class CheckCallback implements NetworkCallback {

  String? id; //如果id为空，则表示更新全选/全不选
  int? isToBeChecked;
  CartController cartController = Get.find<CartController>();

  CheckCallback(this.id, this.isToBeChecked);

  void onReqSuccess<T>(T model, int code, String msg, String path) {
    if (id != null) {
      cartController.cartPageVO.value.items?.firstWhereOrNull((element) => element.id == id)?.isChecked = isToBeChecked;
      cartController.cartPageVO.refresh();
      cartController.syncAllCheckStatus();
    } else {
      cartController.cbAllChecked.value = isToBeChecked == 1;
      cartController.cartPageVO.value.items?.forEach((element) => element.isChecked = isToBeChecked);
      cartController.cartPageVO.refresh();
    }
    cartController.getCartSummary();
  }

  void onReqError(int code, String msg) {
    print('onReqError');
  }
  
  @override
  void onReqFinish() {
    
  }
  
  @override
  void onReqStart() {
    
  }
}

class UpdateCartItemQuantityCallback implements NetworkCallback {
  String? id;
  int? step;
  CartController cartController = Get.find<CartController>();
  UpdateCartItemQuantityCallback(this.id, this.step);
  
  @override
  void onReqError(int code, String msg) {}
  
  @override
  void onReqFinish() {}
  
  @override
  void onReqStart() {  }
  
  @override
  void onReqSuccess<T>(T t, int code, String msg, String path) {
    print('UpdateCartItemQuantityCallback onReqSuccess: $t');
    if (t is CartCountResp) {
      int number = t.result ?? 0;
      CbEclifeSkuCart? item = cartController.cartPageVO.value.items?.firstWhereOrNull((element) => element.id == id);
      if (item != null) {
        print('UpdateCartItemQuantityCallback onReqSuccess: $number');
        item.quantity = number;
        item.isChecked = 1;
        if (number == 0) {
          cartController.cartPageVO.value.items?.remove(item);
        }
      }
      cartController.cartPageVO.refresh();
      cartController.getCartSummary();
    }
  }
}

class DeleteCartItemCallback implements NetworkCallback {
  CbEclifeSkuCart? item; //为空就是删除所有
  CartController cartController = Get.find<CartController>();
  DeleteCartItemCallback(this.item) ;

  void onReqSuccess<T>(T model, int code, String msg, String path) {
    print('DeleteCartItemCallback onReqSuccess');
    if (item != null) {
      cartController.cartPageVO.value.items?.remove(item);
      cartController.cartPageVO.refresh();
      //todo: 删除购物车商品
    } else {
      //todo: 删除所有购物车商品
    }
    cartController.syncAllCheckStatus();
    cartController.getCartSummary();
  }

  void onReqError(int code, String msg) {
    print('DeleteCartItemCallback onReqError');
  }

  void onReqFinish() {
    print('DeleteCartItemCallback onReqFinish');
  }

  void onReqStart() {
    print('DeleteCartItemCallback onReqStart');
  }
}