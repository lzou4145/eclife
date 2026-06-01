import 'package:eclife/common/App.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/apple_sign_in_service.dart';
import 'package:eclife/common/google_signin_service.dart';
import 'package:eclife/common/push_service.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/AuthController.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/WebPage.dart';
import 'package:eclife/pages/auth/mail_login_page.dart';
import 'package:eclife/pages/auth/model/login_resp.dart';
import 'package:eclife/pages/auth/register_page_step1.dart';
import 'package:eclife/pages/auth/register_page_step3.dart';
import 'package:eclife/pages/main/main_page.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:eclife/common/SmartButton.dart';
import 'package:flutter/gestures.dart';
import 'package:get/route_manager.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthPage extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _AuthPageState();
  }
}

class _AuthPageState extends State<AuthPage> {
  TextEditingController usernameController = TextEditingController();
  TextEditingController verificationController = TextEditingController();
  FocusNode usernameNode = FocusNode();
  FocusNode verificationNode = FocusNode();
  AuthController authcontroller = AuthController((data, path) {
    if (data is LoginResp) {
      if (data.result?.registered == true) {
        App.loginSuccess(data.result?.accessToken ?? "");
        PushService.handlePendingOpen();
        Get.to(MainPage());
      } else {
        Get.to(RegisterPageStep3(registerToken: data.result?.registerToken));
      }
    } else if (data is BaseResp) {
      // print("content: ${data.message}");
      if (path.contains('termsOfConditionsApp')) {
        Get.to(WebPage(content: data.message, title: "Terms & Service"));
      } else if (path.contains('privacyAndSecurityApp')) {
        Get.to(WebPage(content: data.message, title: "Privacy Policy"));
      }
    }
  });

  GoogleSignInAccount? _user;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  @override
  Widget build(BuildContext context) {
    print("defaultTargetPlatform: $defaultTargetPlatform");
    return Scaffold(
      backgroundColor: Colors.transparent, // 设置透明背景
      // appBar: CAppBar(bgColor: Colors.white),
      body: Stack(
        children: [
          Image.asset(
            "assets/images/login_bg_1.png",
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),

          Column(
            children: [
              Expanded(
                child: Container(
                  // color: Colors.red,
                  child: Center(child: Text('')),
                ),
              ),
              Container(
                width: double.infinity, // 让容器占满宽度
                padding: EdgeInsets.symmetric(horizontal: 44), // 左右边距各44
                child: Text(
                  'Create an account to get started on your good life journey.  ',
                  textAlign: TextAlign.center, // 多行居中
                  style: TextStyle(
                    color: Colors.white, // 白色字体
                    fontSize: 14, // 字体14
                    fontWeight: FontWeight.w500, // medium字重（500）
                    height: 1.5, // 行高，让多行文本更易读
                  ),
                ),
              ),
              H(12),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 22),
                child: GestureDetector(
                  child: VImage('login_google'),
                  onTap: () => loginWithGoogle(),
                ),
              ),
              if (defaultTargetPlatform != TargetPlatform.android) ...[
                H(12),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 22),
                  child: GestureDetector(
                    child: VImage('login_apple'),
                    onTap: () => loginWithApple(),
                  ),
                ),
              ],
              // Padding(
              //   padding: EdgeInsets.symmetric(horizontal: 22),
              //   child: Image.asset(
              //     'assets/images/login_google.png',
              //     width: double.infinity,
              //     fit: BoxFit.contain,
              //   ),
              // ),
              // H(12),
              // Padding(
              //   padding: EdgeInsets.symmetric(horizontal: 22),
              //   child: Image.asset(
              //     'assets/images/login_apple.png',
              //     width: double.infinity,
              //     fit: BoxFit.contain,
              //   ),
              // ),
              H(18),
              Center(
                child: Text(
                  'Or',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
              H(18),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 22),
                child: GestureDetector(
                  child: VImage('login_with_email'),
                  onTap: () => createWithEmail(),
                ),
              ),
              H(25),
              Center(
                child: SmartButton(
                  text: "Already have an account?",
                  width: 240,
                  height: 14,
                  textColor: Colors.white,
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
                padding: EdgeInsets.symmetric(horizontal: 50),
                child: Text.rich(
                  textAlign: TextAlign.center,
                  TextSpan(
                    text: 'By continuing, you agree to Eclife’s ',
                    style: TextStyle(
                      color: Colors.white,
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

              H(46),
            ],
          ),
        ],
      ),
    );
  }

  void createWithEmail() {
    Get.to(RegisterPageStep1());
  }

  void agreement() {
    authcontroller.getPolicy('termsOfConditionsApp');
    // Get.to(WebPage(url: "https://www.baidu.com", title: "Terms & Service",));
  }

  void privacy() {
    authcontroller.getPolicy('privacyAndSecurityApp');
    // Get.to(WebPage(url: "https://www.baidu.com", title: "Privacy Policy",));
  }

  void login() {
    Get.to(MailLoginPage());
  }

  void loginWithGoogle() {
    _handleSignIn();
  }

  Future<void> loginWithApple() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final tokens = await AppleSignInService.requestTokens();
      if (!mounted) return;
      if (tokens == null) {
        debugPrint('[AppleSignIn] UI(AuthPage): no credential, skip API');
        return;
      }
      authcontroller.loginWithApple(
        tokens.identityToken,
        authorizationCode: tokens.authorizationCode,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// 检查登录状态
  Future<void> _checkLoginStatus() async {
    final isSignedIn = await GoogleSignInService.isSignedIn();
    if (isSignedIn) {
      final user = await GoogleSignInService.signInSilently();
      setState(() {
        _user = user;
      });
    }
  }

  /// 处理登录
  Future<void> _handleSignIn() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = await GoogleSignInService.signIn();
      if (user != null) {
        print("user: ${user.displayName} (${user.email})");
        setState(() {
          _user = user;
        });

        // 获取 ID Token 并发送到后端
        final idToken = await GoogleSignInService.getIdToken();
        if (idToken != null) {
          await _sendTokenToBackend(idToken);
        } else {
          // Fluttertoast.showToast(msg: "idToken is null");
          print("idToken is null");
        }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('login success！')));
      } else {
        print("login failed");
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 发送 token 到后端验证
  Future<void> _sendTokenToBackend(String idToken) async {
    // 这里实现你的后端验证逻辑
    // 示例：
    // final response = await http.post(
    //   Uri.parse('https://your-api.com/auth/google'),
    //   headers: {'Content-Type': 'application/json'},
    //   body: jsonEncode({'idToken': idToken}),
    // );
    // Fluttertoast.showToast(msg: "idToken: $idToken");
    debugPrint('发送 ID Token 到后端: ${idToken.length}');
    authcontroller.loginWithGoogle(idToken);
    printLong("idToken: $idToken");
  }

  void printLong(String s, {int maxChars = 800}) {
    for (var i = 0; i < s.length; i += maxChars) {
      final e = (i + maxChars < s.length) ? i + maxChars : s.length;
      print(s.substring(i, e));
    }
  }

  /// 处理登出
  Future<void> _handleSignOut() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await GoogleSignInService.signOut();
      setState(() {
        _user = null;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('sign out success')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
