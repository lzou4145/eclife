import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/AuthController.dart';
import 'package:eclife/extension/Extension.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/WebPage.dart';
import 'package:eclife/pages/auth/mail_login_page.dart';
import 'package:eclife/pages/auth/register_page_step2.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:eclife/widget/CustomAppBar.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:get/utils.dart';

class RegisterPageStep1 extends StatefulWidget {
  const RegisterPageStep1({super.key});

  @override
  State<StatefulWidget> createState() {
    return _RegisterPageState();
  }
}

class _RegisterPageState extends State<RegisterPageStep1> {
  // late final TextEditingController emailController;
  late final AuthController authcontroller;

  @override
  void initState() {
    super.initState();

    authcontroller = AuthController((data, path) {
      if (data is BaseResp) {
        // print("content: ${data.message}");
        if (path.contains('termsOfConditionsApp')) {
          Get.to(WebPage(content: data.message, title: "Terms & Service"));
        } else if (path.contains('privacyAndSecurityApp')) {
          Get.to(WebPage(content: data.message, title: "Privacy Policy"));
        } else if (path.contains('sendVerificationCodeForRegister')) {
          Get.to(
            RegisterPageStep2(
              email: authcontroller.emailController?.text ?? "",
            ),
          );
        }
      }
    });
    authcontroller.emailController = TextEditingController(text: "");
  }

  @override
  void dispose() {
    authcontroller.emailController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // print('当前主题: ${Theme.of(context).inputDecorationTheme}');
    // print('边框颜色: ${Theme.of(context).inputDecorationTheme.border?.borderSide.color}');

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColor.surface,
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(backgroundColor: AppColor.colorTransparent),
      body: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          H(66),
          Center(child: VImage('register_title', width: 163, height: 35)),
          H(9),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 44),
            child: Text(
              "Create an account to get started on your good life journey.  ",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight(500),
                color: AppColor.textPrimary,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          H(78),
          Padding(
            padding: EdgeInsetsGeometry.only(left: 22),
            child: Text(
              "E-mail",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight(500),
                color: AppColor.textPrimary,
                height: 1.2,
              ),
              textAlign: TextAlign.left,
            ),
          ),
          H(22),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 22),
            child: TextField(
              controller: authcontroller.emailController,
              decoration: InputDecoration(
                hintText: 'Your Email',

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
          H(9),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 44),
            child: Container(
              child: Text(
                "For the security of your account, we need to send a verification code to your e-mail address.",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight(400),
                  color: AppColor.textPrimary,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          H(60),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: SmartButton(
              text: "Send code",
              radius: 34,
              padding: EdgeInsets.all(0),
              onPressed: () => sendCode(),
              width: double.infinity,
              height: 46,
              fontSize: 18,
              textColor: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          Spacer(),
          Center(
            child: SmartButton(
              text: "Already have an account?",
              width: 240,
              height: 14,
              textColor: AppColor.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              backgroundColor: Colors.transparent,
              onPressed: () => login(),
              drawableRight: Image.asset(
                "assets/images/login_log_in.png",
                width: 43,
                height: 13,
              ),
              drawablePadding: 8,
            ),
          ),
          H(12),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 44),
            child: Text.rich(
              textAlign: TextAlign.center,
              TextSpan(
                text: 'By continuing, you agree to Eclife’s ',
                style: TextStyle(
                  color: AppColor.textPrimary,
                  fontSize: 12,
                  height: 1.5,
                ),
                children: [
                  TextSpan(
                    text: 'Terms & Service',
                    style: TextStyle(
                      color: AppColor
                          .primary /*, decoration: TextDecoration.underline*/,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        print('点击了用户协议');
                        agreement();
                      },
                  ),
                  TextSpan(text: ' and '),
                  TextSpan(
                    text: 'Privacy Policy',
                    style: TextStyle(color: AppColor.primary),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        print('点击了隐私政策');
                        privacy();
                      },
                  ),
                ],
              ),
            ),
          ),
          H(56),
        ],
      ),
    );
  }

  void sendCode() {
    var email = authcontroller.emailController?.text ?? "";
    print(email);
    if (email.isEmpty) {
      Fluttertoast.showToast(msg: "please input you email");
      return;
    }
    if (!email.isValidEmail) {
      Fluttertoast.showToast(msg: "invalid email format");
      return;
    }
    authcontroller.getCodeFromEmail(email, BaseResp());
    // Get.to(RegisterPageStep2(email: email,));
  }

  void agreement() {
    authcontroller.getPolicy('termsOfConditionsApp');
  }

  void privacy() {
    authcontroller.getPolicy('privacyAndSecurityApp');
  }

  void login() {
    Get.to(MailLoginPage());
  }
}
