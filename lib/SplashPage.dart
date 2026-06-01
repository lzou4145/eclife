import 'dart:async';
import 'package:eclife/common/App.dart';
import 'package:eclife/common/push_service.dart';
import 'package:eclife/pages/auth/auth_page.dart';
import 'package:eclife/pages/GuidePage.dart';
import 'package:eclife/pages/main/main_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/**
 * 引导页
 */
class SplashPage extends StatefulWidget {
  @override
  _SplashPageState createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<double> _animation;
  late AnimationController _countdownController;

  @override
  void initState() {
    _logoController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500),
    );

    _animation = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(curve: Curves.easeInOutBack, parent: _logoController),
    );

    _animation.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _logoController.reverse();
      } else if (status == AnimationStatus.dismissed) {
        _logoController.forward();
      }
    });
    _logoController.forward();

    _countdownController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 4),
    );
    _countdownController.forward();

    // 3秒后跳转到下一个页面
    Future.delayed(Duration(seconds: 3), () {
      // 使用 Navigator 跳转

      // 如果你使用 GetX，可以用：

      nextPage();
      // Get.offAllNamed('/nextPage');
    });

    super.initState();
  }

  @override
  void dispose() {
    _logoController.dispose();
    _countdownController.dispose();
    super.dispose();
  }

  void nextPage() {
    if (App.isSkipGuide()) {
      if (App.isLogin()) {
        Get.off(() => const MainPage());
        Future.microtask(PushService.handlePendingOpen);
      } else {
        Get.off(() => AuthPage());
      }
    } else {
      Get.off(() => GuidePage());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PopScope(
        canPop: false,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.white, // 白色背景
          child: Center(
            child: Image.asset(
              'assets/images/logo.png', // 替换为你的图片路径

              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}

void nextPage(context) {}
