import 'dart:io';

import 'package:eclife/common/apns_ios.dart';
import 'package:eclife/common/device_info_utils.dart';
import 'package:eclife/common/fcm_android.dart';
import 'package:eclife/common/push_service.dart';
import 'package:eclife/controller/BaseController.dart';
import 'package:eclife/network/Api.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/auth/model/login_resp.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

class LoginController extends BaseController {
  Function(dynamic)? callback;

  var showPassword = false.obs;
  var deviceId = "no device id".obs;

  LoginController(this.callback);

  void togglePassword() {
    showPassword.value = !showPassword.value;
  }

  Future<void> login(String email, String password) async {
    if (email.isEmpty) {
      Fluttertoast.showToast(msg: "please input your email");
      return;
    }
    if (password.isEmpty) {
      Fluttertoast.showToast(msg: "please input your password");
      return;
    }
    String deviceId = await DeviceInfoUtils.getDeviceId();

    var data = {
      "username": email,
      "password": password,
      ...PushService.loginPushFields(deviceId),
    };
    print('login data: $data');
    sendReq(Api.loginWithEmail(), LoginResp(), data: data);
  }

  @override
  void onReqSuccess<T>(T t, int code, String msg, String path) {
    print('onReqSuccess');
    callback?.call(t);
  }

  @override
  void onReqError(int code, String msg) {
    print('onReqError: $msg');
    Fluttertoast.showToast(msg: msg);
  }
}
