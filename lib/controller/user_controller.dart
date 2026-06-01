import 'package:eclife/controller/BaseController.dart';
import 'package:eclife/network/Api.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:get/get.dart';

class UserController extends BaseController {

  var isFollowed = "".obs;

  @override
  void onReqSuccess<T>(T t, int code, String msg, String path) {
    if (t is BaseResp) {
      if (path.contains('/follow')) {
        print('followUser success');
        isFollowed.value = isFollowed.value == "1" ? "0" : "1";
      }
    }
  }


  void followUser(String? userId) {
    sendReq(Api.followUser(userId), BaseResp());
  }
  
}