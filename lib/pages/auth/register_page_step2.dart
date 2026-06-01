import 'dart:async';

import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/TS.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/AuthController.dart';
import 'package:eclife/extension/Extension.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/WebPage.dart';
import 'package:eclife/pages/auth/register_page_step3.dart';
import 'package:eclife/widget/varification_code_input.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:eclife/widget/CustomAppBar.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:get/utils.dart';

class RegisterPageStep2 extends StatefulWidget {
  String email;

  RegisterPageStep2({super.key, required this.email});

  @override
  State<StatefulWidget> createState() {
    return _RegisterPageState();
  }
}

class _RegisterPageState extends State<RegisterPageStep2> {
  late AuthController controller;

  TextEditingController emailController = TextEditingController(text: "");

  int _remainingSeconds = 0;
  Timer? _timer;
  String code = "";

  @override
  void initState() {
    super.initState();
    controller = AuthController((data, path) {
      if (data is BaseResp) {
        if (path.contains('sendVerificationCodeForRegister')) {
          _startCountdown();
        } else if (path.contains('validVerificationCodeForRegister')) {
          Get.to(RegisterPageStep3(email: widget.email));
        }
      }
    });
    // Step1 已调用 getCodeFromEmail，此处不要再发一次，只开启倒计时
    _startCountdown();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              "Verification code",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight(500),
                color: AppColor.textPrimary,
                height: 1.2,
              ),
              textAlign: TextAlign.left,
            ),
          ),
          H(6),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 22),
            child: Text.rich(
              textAlign: TextAlign.start,
              TextSpan(
                text: 'Enter the code sent to  ',
                style: TextStyle(
                  color: AppColor.color666,
                  fontSize: 14,
                  height: 1.5,
                ),
                children: [
                  TextSpan(
                    text: widget.email,
                    style: TextStyle(color: AppColor.textPrimary),
                  ),
                  TextSpan(text: ' to reset your password. '),
                ],
              ),
            ),
          ),

          H(34),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 22),
            child: EnhancedVerificationCodeInput(
              codeLength: 6,
              onCompleted: (value) {
                print(value);
                code = value;
                next();
              },
              boxSize: 46,
            ),
          ),
          H(9),

          Align(
            alignment: Alignment.centerRight, // 右对齐
            child: Padding(
              padding: EdgeInsets.only(right: 22),
              child: _remainingSeconds > 0
                  ? Text(
                      "Sent($_remainingSeconds)",
                      style: TS(16, AppColor.textSecondary),
                    )
                  : GestureDetector(
                      child: Text(
                        "Resend code",
                        style: TS(16, AppColor.primary),
                      ),
                      onTap: () => reSendCode(),
                    ),
            ),
          ),

          Spacer(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: SmartButton(
              text: "Continue",
              radius: 34,
              padding: EdgeInsets.all(0),
              onPressed: () => next(),
              width: double.infinity,
              height: 46,
              fontSize: 18,
              textColor: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          H(56),
        ],
      ),
    );
  }

  void sendCode() {
    var email = emailController.text;
    print(email);
    if (email.isEmpty) {
      Fluttertoast.showToast(msg: "please input you email");
      return;
    }
    if (!email.isValidEmail) {
      Fluttertoast.showToast(msg: "invalid email format");
      return;
    }
  }

  void _startCountdown() {
    if (_timer != null) {
      return;
    }
    _remainingSeconds = 60;
    setState(() {});
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer?.cancel();
        _timer = null;
        countdownFinished();
      }
    });
  }

  void countdownFinished() {
    // reSendCode();
  }

  void reSendCode() {
    // _startCountdown();
    controller.getCodeFromEmail(widget.email, BaseResp());
  }

  void next() {
    controller.verifyEmailCode(widget.email, code);
    // Get.to(RegisterPageStep3(email: widget.email));
  }
}
