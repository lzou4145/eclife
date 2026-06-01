import 'package:eclife/common/App.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:get/get.dart';
import 'package:eclife/common/push_service.dart';
import 'package:eclife/pages/main/main_page.dart';
import 'package:eclife/pages/auth/auth_page.dart';
import 'package:eclife/pages/GuidePage.dart';


class AnimationPage extends StatefulWidget {
  const AnimationPage({super.key, this.onCompleted});

  final VoidCallback? onCompleted;

  @override
  State<AnimationPage> createState() => _AnimationPageState();
}

class _AnimationPageState extends State<AnimationPage> {
  static const int _startFrame = 0;
  static const int _endFrame = 107;
  static const int _fps = 24;

  Timer? _timer;
  int _currentFrame = _startFrame;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(milliseconds: 1000 ~/ _fps),
      (_) {
        if (!mounted) return;
        if (_currentFrame >= _endFrame) {
          nextPage();
          setState(() {
            _currentFrame = _startFrame;
          });
          return;
        }

        setState(() {
          _currentFrame++;
        });
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _frameAsset(int index) {
    final frame = index.toString().padLeft(5, '0');
    return 'assets/images/animation/out_$frame.png';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox.expand(
        child: Image.asset(
          _frameAsset(_currentFrame),
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
      ),
    );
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
}