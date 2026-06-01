import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/apple_sign_in_service.dart';
import 'package:eclife/common/google_signin_service.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/push_service.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/constants/constant.dart';
import 'package:eclife/controller/AuthController.dart';
import 'package:eclife/controller/login_controller.dart';
import 'package:eclife/pages/auth/forgot_password_step1.dart';
import 'package:eclife/pages/auth/model/login_resp.dart';
import 'package:eclife/pages/auth/register_page_step3.dart';
import 'package:eclife/pages/main/main_page.dart';
import 'package:eclife/utils/SpUtil.dart';
import 'package:eclife/widget/CustomAppBar.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eclife/common/App.dart';

class MailLoginPage extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _MailLoginPageState();
  }
}

class _MailLoginPageState extends State<MailLoginPage> {
  /// Google / Apple 登录互斥，避免重复请求
  bool _oauthSigning = false;

  /// 与 [AuthPage] 一致：第三方登录成功后进主页或补注册资料
  late final AuthController _oauthAuth = AuthController((data, path) {
    if (data is! LoginResp) return;
    if (data.result?.registered == true) {
      App.loginSuccess(data.result?.accessToken ?? '');
      SpUtil.putString(Constant.KEY_TOKEN, data.result?.accessToken ?? '');
      PushService.handlePendingOpen();
      Get.offAll(MainPage());
    } else {
      Get.to(RegisterPageStep3(registerToken: data.result?.registerToken));
    }
  });

  final controller = LoginController((result) {
    final resp = result as LoginResp;
    print("result: ${resp.result?.accessToken}");
    App.loginSuccess(resp.result?.accessToken ?? "");
    SpUtil.putString(Constant.KEY_TOKEN, resp.result?.accessToken ?? "");
    PushService.handlePendingOpen();
    Get.offAll(MainPage());
  });

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColor.surface,
      extendBodyBehindAppBar: true,
      // CustomAppBar 默认已是 surface（7d6819d 暗黑模式）；透明才能让 body 里的图叠到状态栏/AppBar 区域
      appBar: CustomAppBar(backgroundColor: AppColor.colorTransparent),
      body: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          H(66),
          Center(child: VImage('login_title', width: 105, height: 35)),
          H(18),
          Center(
            child: Text(
              "Welcome to EClife",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight(500),
                color: AppColor.textPrimary,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          H(33),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 22),
            child: Text.rich(
              textAlign: TextAlign.start,
              TextSpan(
                text: '*',
                style: TextStyle(
                  color: AppColor.primary,
                  fontSize: 16,
                  fontWeight: FontWeight(500),
                ),
                children: [
                  TextSpan(
                    text: 'E-mail',
                    style: TextStyle(
                      color: AppColor
                          .textPrimary /*, decoration: TextDecoration.underline*/,
                    ),
                  ),
                ],
              ),
            ),
          ),
          H(6),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 22),
            child: TextField(
              controller: emailController,
              decoration: InputDecoration(
                hintText: '',

                enabledBorder: OutlineInputBorder(
                  // 普通状态
                  borderRadius: BorderRadius.circular(23),
                  borderSide: BorderSide(
                    color: AppColor.colorCCC, // 这里会生效
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  // 聚焦状态（可选）
                  borderRadius: BorderRadius.circular(23),
                  borderSide: BorderSide(
                    color: AppColor.colorCCC,
                    width: 1.5, // 聚焦时可以稍微加粗
                  ),
                ),
              ),
            ),
          ),
          H(14),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 22),
            child: Text.rich(
              textAlign: TextAlign.start,
              TextSpan(
                text: '*',
                style: TextStyle(
                  color: AppColor.primary,
                  fontSize: 16,
                  fontWeight: FontWeight(500),
                ),
                children: [
                  TextSpan(
                    text: 'Password',
                    style: TextStyle(
                      color: AppColor
                          .textPrimary /*, decoration: TextDecoration.underline*/,
                    ),
                  ),
                ],
              ),
            ),
          ),
          H(6),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 22),
            child: Obx(
              () => TextField(
                controller: passwordController,
                obscureText: !controller.showPassword.value,
                decoration: InputDecoration(
                  hintText: '',
                  suffixIcon: IconButton(
                    icon: VImage(
                      controller.showPassword.value
                          ? "login_eye_hide"
                          : "login_eye_show",
                      width: 26,
                      height: 26,
                    ),
                    onPressed: () {
                      controller.togglePassword();
                    },
                  ),
                  enabledBorder: OutlineInputBorder(
                    // 普通状态
                    borderRadius: BorderRadius.circular(23),
                    borderSide: BorderSide(
                      color: AppColor.colorCCC, // 这里会生效
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    // 聚焦状态（可选）
                    borderRadius: BorderRadius.circular(23),
                    borderSide: BorderSide(
                      color: AppColor.colorCCC,
                      width: 1.5, // 聚焦时可以稍微加粗
                    ),
                  ),
                ),
              ),
            ),
          ),
          H(14),
          Center(
            child: GestureDetector(
              child: Text(
                "Forgot Password?",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight(500),
                  color: AppColor.textPrimary,
                  decoration: TextDecoration.underline,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              onTap: () => forgotPassword(),
            ),
          ),
          H(47),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: SmartButton(
              text: "Done",
              radius: 34,
              padding: EdgeInsets.all(0),
              onPressed: () => done(),
              width: double.infinity,
              height: 46,
              textColor: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          H(26),
          Center(
            child: Text(
              'Or',
              style: TextStyle(fontSize: 16, color: AppColor.textPrimary),
            ),
          ),
          H(8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: GestureDetector(
              child: VImage('login_google_gray_border'),
              onTap: () => loginWithGoogle(),
            ),
          ),
          if (defaultTargetPlatform != TargetPlatform.android) ...[
            H(12),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 22),
              child: GestureDetector(
                child: VImage('login_apple_gray_border'),
                onTap: () => loginWithApple(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void forgotPassword() {
    Get.to(ForgotPasswordStep1());
  }

  void done() {
    print('done');
    controller.login(emailController.text, passwordController.text);
  }

  Future<void> loginWithGoogle() async {
    if (_oauthSigning) return;
    setState(() => _oauthSigning = true);
    try {
      final user = await GoogleSignInService.signIn();
      if (!mounted || user == null) return;
      final idToken = await GoogleSignInService.getIdToken();
      if (!mounted) return;
      if (idToken == null || idToken.isEmpty) {
        debugPrint('[MailLogin] Google: idToken null or empty');
        return;
      }
      debugPrint('[MailLogin] Google: idToken len ${idToken.length}');
      _oauthAuth.loginWithGoogle(idToken);
    } finally {
      if (mounted) setState(() => _oauthSigning = false);
    }
  }

  Future<void> loginWithApple() async {
    if (_oauthSigning) return;
    setState(() => _oauthSigning = true);
    try {
      final tokens = await AppleSignInService.requestTokens();
      if (!mounted) return;
      if (tokens == null) {
        debugPrint('[AppleSignIn] UI(MailLogin): no credential, skip API');
        return;
      }
      _oauthAuth.loginWithApple(
        tokens.identityToken,
        authorizationCode: tokens.authorizationCode,
      );
    } finally {
      if (mounted) setState(() => _oauthSigning = false);
    }
  }
}
