import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/AuthController.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/auth/forgot_password_step2.dart';
import 'package:flutter/material.dart';
import 'package:eclife/widget/CustomAppBar.dart';
import 'package:get/get.dart';

class ForgotPasswordStep1 extends StatefulWidget {
  const ForgotPasswordStep1({super.key});

  @override
  State<StatefulWidget> createState() {
    return _ForgotPasswordStep1State();
  }
}

class _ForgotPasswordStep1State extends State<ForgotPasswordStep1> {
  TextEditingController emailController = TextEditingController(text: "");

  AuthController controller = AuthController((data, path) {});

  @override
  Widget build(BuildContext context) {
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
          Center(
            child: VImage('forgot_password_title', width: 268, height: 29),
          ),
          H(20),
          Center(
            child: Text(
              "Welcome to EClife",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight(500),
                color: AppColor.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          H(84),
          Padding(
            padding: EdgeInsetsGeometry.only(left: 22),
            child: Text(
              "E-mail",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight(500),
                color: AppColor.textPrimary,
              ),
              textAlign: TextAlign.left,
            ),
          ),
          H(22),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 22),
            child: TextField(
              controller: emailController,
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
          Spacer(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: SmartButton(
              text: "Send code",
              radius: 34,
              padding: EdgeInsets.all(0),
              onPressed: () =>
                  controller.gotoForgotPasswordStep2(emailController.text),
              width: double.infinity,
              height: 46,
              fontSize: 18,
              textColor: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          H(114),
        ],
      ),
    );
  }
}
