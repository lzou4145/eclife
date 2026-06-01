import 'dart:async';

import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/pages/auth/mail_login_page.dart';
import 'package:eclife/pages/home/home_page.dart';
import 'package:flutter/material.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/common/VImage.dart';
import 'package:get/get.dart';
import 'package:eclife/common/app_color.dart';

class ResetPasswordSuccessPage extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _ResetPasswordSuccessPageState();
  }
}

class _ResetPasswordSuccessPageState extends State<ResetPasswordSuccessPage> {
  @override
  void initState() {
    super.initState();
    // _startCountdown();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.surface,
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
                fontWeight: FontWeight.w500,
                color: AppColor.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          H(63),
          Center(
            child: Text(
              "Modified successfully!",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w400,
                color: AppColor.textPrimary,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          H(50),
          Center(child: VImage("register_success_bg", width: 182, height: 123)),
          H(47),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: SmartButton(
              text: "Back to log in",
              radius: 34,
              padding: EdgeInsets.all(0),
              onPressed: () => backToLogin(),
              width: double.infinity,
              height: 46,
              fontSize: 18,
              textColor: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void backToLogin() {
    Get.offAll(MailLoginPage());
  }
}
