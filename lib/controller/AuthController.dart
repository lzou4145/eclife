import 'package:eclife/base/NetworkManager.dart';
import 'package:eclife/common/apns_ios.dart';
import 'package:eclife/common/device_info_utils.dart';
import 'package:eclife/common/push_service.dart';
import 'package:eclife/controller/BaseController.dart';
import 'package:eclife/network/Api.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/auth/account_exists_dialog.dart';
import 'package:eclife/pages/auth/forgot_password_step2.dart';
import 'package:eclife/pages/auth/model/login_resp.dart';
import 'package:eclife/pages/auth/username_rule_dialog.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:eclife/pages/auth/mail_login_page.dart';

class AuthController extends BaseController with NetworkCallback {
  /// Username: 3–20 chars, `[a-zA-Z0-9_.]`, must not start with digit or `.`, no same char ×3.
  static final RegExp _usernameOk = RegExp(r'^[a-zA-Z_][a-zA-Z0-9_.]{2,19}$');
  static final RegExp _usernameTriple = RegExp(r'(.)\1{2}');

  Function(dynamic, String)? callback;
  var showPassword = false.obs;
  var password = "";
  var lengthChecked = false.obs;
  var numberChecked = false.obs;
  var letterChecked = false.obs;
  TextEditingController? emailController;

  AuthController(this.callback);

  void togglePassword() {
    showPassword.value = !showPassword.value;
  }

  void onPasswordChanged(String password) {
    this.password = password;
    if (password.length >= 6 && password.length <= 12) {
      lengthChecked.value = true;
    } else {
      lengthChecked.value = false;
    }
    if (password.contains(RegExp(r'[0-9]'))) {
      numberChecked.value = true;
    } else {
      numberChecked.value = false;
    }
    if (password.contains(RegExp(r'[a-z]'))) {
      letterChecked.value = true;
    } else {
      letterChecked.value = false;
    }
  }

  Future<void> getCodeFromEmail(String email, model) async {
    sendReq(Api.getCodeFromEmail(), model, data: {'email': email});
  }

  void getPolicy(String code) {
    sendReq(
      Api.getPolicy(),
      BaseResp(),
      data: {'code': code},
      queryParameters: {'code': code},
    );
  }

  void verifyEmailCode(String email, String code) {
    sendReq(
      Api.verifyEmailCode(),
      BaseResp(),
      data: {'email': email, 'code': code},
    );
  }

  void registerDone(
    String? email,
    String? registerToken,
    String username,
    String inviteCode,
  ) async {
    // if (email?.isEmpty) {
    //   Fluttertoast.showToast(msg: "wrong email");
    //   return;
    // }
    final u = username.trim();
    if (!checkUsername(u)) {
      Fluttertoast.showToast(
        msg: u.isEmpty
            ? 'please input your username'
            : 'Username does not meet the rules',
      );
      return;
    }
    // Get.to(RegisterSuccessPage());
    // return; //todo
    if (lengthChecked.value && numberChecked.value && letterChecked.value) {
      String deviceId = await DeviceInfoUtils.getDeviceId();
      if (email != null) {
        sendReq(
          Api.registerWithEmail(),
          LoginResp(),
          data: {
            'email': email,
            'username': u,
            'inviteCode': inviteCode,
            'password': password,
            ...PushService.loginPushFields(deviceId),
          },
        );
      } else {
        sendReq(
          Api.registerWith3rd(),
          LoginResp(),
          data: {
            'registerToken': registerToken,
            'username': u,
            'inviteCode': inviteCode,
            'password': password,
            ...PushService.loginPushFields(deviceId),
          },
        );
      }
    }
  }

  bool checkUsername(String username) {
    final u = username.trim();
    return _usernameOk.hasMatch(u) && !_usernameTriple.hasMatch(u);
  }

  void loginWithGoogle(String idToken) async {
    String deviceId = await DeviceInfoUtils.getDeviceId();
    sendReq(
      Api.loginWithGoogle(),
      LoginResp(),
      data: {'idToken': idToken, ...PushService.loginPushFields(deviceId)},
    );
  }

  /// [identityToken] 为 Apple 返回的 JWT。若后端字段名为 `idToken`，把下面 key 改成 `idToken` 即可。
  void loginWithApple(String identityToken, {String? authorizationCode}) async {
    String deviceId = await DeviceInfoUtils.getDeviceId();
    final hasCode =
        authorizationCode != null && authorizationCode.isNotEmpty;
    final api = Api.loginWithApple();
    debugPrint(
      '[AppleSignIn] POST ${api.path} idTokenLen=${identityToken.length} '
      'hasAuthCode=$hasCode deviceIdLen=${deviceId.length} '
      'apnsTokenLen=${ApnsIos.token?.length ?? 0}',
    );
    final body = <String, dynamic>{
      'identityToken': identityToken,
      'deviceId': deviceId,
      'apnsToken': ApnsIos.token,
      // ...PushService.loginPushFields(deviceId),
    };
    if (hasCode) {
      body['authorizationCode'] = authorizationCode;
    }
    sendReq(api, LoginResp(), data: body);
  }

  void gotoForgotPasswordStep2(String email) {
    if (email.isEmpty) {
      Fluttertoast.showToast(msg: "please input your email");
      return;
    }
    if (!email.isEmail) {
      Fluttertoast.showToast(msg: "invalid email format");
      return;
    }
    Get.to(ForgotPasswordStep2(email: email));
  }

  void getCodeForForgotPassword(String email) {
    sendReq(Api.getCodeForForgotPassword(), BaseResp(), data: {'email': email});
  }

  void verifyEmailCodeForForgotPassword(String email, String code) {
    if (!email.isEmail) {
      Fluttertoast.showToast(msg: "invalid email format");
      return;
    }
    if (code.length < 6) {
      Fluttertoast.showToast(msg: "please enter verification code");
      return;
    }
    sendReq(
      Api.verifyEmailCodeForResetPwd(),
      BaseResp(),
      data: {'email': email, 'code': code},
    );
  }

  void resetPasswordDone(
    String email,
    String password,
    String confirmpassword,
  ) {
    if (!email.isEmail) {
      Fluttertoast.showToast(msg: "invalid email format");
      return;
    }
    if (lengthChecked.value && numberChecked.value && letterChecked.value) {
      if (password != confirmpassword) {
        print(password);
        print(confirmpassword);
        Fluttertoast.showToast(msg: "passwords do not match");
        return;
      }
      sendReq(
        Api.resetPassword(),
        BaseResp(),
        data: {
          'username': email,
          'password': password,
          'confirmpassword': confirmpassword,
        },
      );
    }
  }

  void showUsernameRuleDialog() {
    final context = Get.context ?? Get.overlayContext;
    if (context != null) {
      UsernameRuleDialog.show(context: context);
    }
  }

  @override
  void onReqError(int code, String msg) {
    Fluttertoast.showToast(msg: msg);
    if (code == 501) {
      print('code: $code');
      final context = Get.context ?? Get.overlayContext;
      if (context != null) {
        AccountExistsDialog.show(
          context: context,
          email: emailController?.text ?? "",
          onLogin: () {
            if (Get.isDialogOpen ?? false) {
              Get.back();
            }
            Get.to(MailLoginPage());
          },
          onUseDifferentEmail: () {
            if (Get.isDialogOpen ?? false) {
              Get.back();
            }
            emailController?.text = "";
          },
        );
      }
    }
  }

  @override
  void onReqFinish() {
    print('onReqFinish');
  }

  @override
  void onReqStart() {
    print('onReqStart');
  }

  @override
  void onReqSuccess<T>(T t, int code, String msg, String path) {
    print('auth onReqSuccess： $path');
    callback?.call(t, path);
  }
}
