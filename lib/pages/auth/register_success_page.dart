import 'dart:async';

import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/pages/home/home_page.dart';
import 'package:eclife/pages/main/main_page.dart';
import 'package:flutter/material.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/common/VImage.dart';
import 'package:get/get.dart';
import 'package:eclife/common/app_color.dart';

class RegisterSuccessPage extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _RegisterSuccessPageState();
  }
}

class _RegisterSuccessPageState extends State<RegisterSuccessPage> {
  int _remainingSeconds = 5;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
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
          H(63),
          Center(
            child: Text(
              "Register successfully!",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight(400),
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
              text: "Let’s start!($_remainingSeconds)",
              radius: 34,
              padding: EdgeInsets.all(0),
              onPressed: () => start(),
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

  void _startCountdown() {
    if (_timer != null) {
      return;
    }
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        start();
      }
    });
  }

  void start() {
    _timer?.cancel();
    _timer = null;
    Get.offAll(MainPage());
  }
}
