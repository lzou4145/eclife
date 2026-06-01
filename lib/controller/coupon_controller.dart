import 'package:eclife/controller/BaseController.dart';
import 'package:eclife/controller/cart_controller.dart';
import 'package:eclife/network/Api.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/cart/model/CouponModel.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';


class CouponController extends BaseController {
  
  void getCartCoupons(List<String> cartItemIds) {
    var data = {
      'cartItemIds': cartItemIds,
    };
    sendReq(Api.getUsableCoupons(), CartCouponUsableResponse(), data: data);
  }

  void redeemCoupon(String code) {
    if (code.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter coupon code', gravity: ToastGravity.TOP);
      return;
    }
//     5CDERZ7SF2
// BWP5XSWYU6
    var data = {
      'code': code, //'5CDERZ7SF2', //todo
    };
    sendReq(Api.redeemCoupon(), BaseResp(), data: data);
  }

  @override
  void onReqSuccess<T>(T t, int code, String msg, String path) {
    print('onReqSuccess');
    if (t is BaseResp) {
      if (path.contains(Api.redeemCoupon().path)) {
        print('兑换优惠券成功');
        var cartController = Get.find<CartController>();
        cartController.onRedeemCouponSuccess();
      }
    }
  }

  @override
  void onReqError(int code, String msg) {
    print('onReqError');
    if (code == 409) {
      Fluttertoast.showToast(msg: msg, gravity: ToastGravity.TOP);
    }
  }
}