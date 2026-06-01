import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/AuthController.dart';
import 'package:eclife/pages/auth/register_success_page.dart';
import 'package:eclife/pages/auth/username_rule_dialog.dart';
import 'package:eclife/widget/CustomAppBar.dart';
import 'package:eclife/widget/CustomCheckbox.dart';
import 'package:eclife/widget/SimpleTextField.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eclife/pages/auth/model/login_resp.dart';
import 'package:eclife/common/App.dart';

class RegisterPageStep3 extends StatefulWidget {
  String? email;
  String? registerToken;

  RegisterPageStep3({super.key, this.email, this.registerToken});

  @override
  State<StatefulWidget> createState() {
    return _RegisterPageState3();
  }
}

class _RegisterPageState3 extends State<RegisterPageStep3> {
  TextEditingController usernameController = TextEditingController(text: "");
  TextEditingController inviteController = TextEditingController(text: "");
  TextEditingController passwordController = TextEditingController(text: "");
  late AuthController controller;

  @override
  void initState() {
    super.initState();
    print("registerToken: ${widget.registerToken}, email: ${widget.email}");
    // usernameController.text = widget.email;
    controller = AuthController((data, path) {
      if (data is LoginResp) {
        print("result: ${data.result?.accessToken}");
        App.loginSuccess(data.result?.accessToken ?? "");
        Get.to(RegisterSuccessPage());
      }
    });
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   if (!mounted) return;
    //   UsernameRuleDialog.show(context: context);
    // });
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
          H(57),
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
                    text: 'Username',
                    style: TextStyle(
                      color: AppColor
                          .textPrimary /*, decoration: TextDecoration.underline*/,
                    ),
                  ),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: VImage(
                        'register_username_tips',
                        width: 16,
                        height: 16,
                        onTap: () =>
                            UsernameRuleDialog.show(context: context),
                      ),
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
              controller: usernameController,
              enabled: true,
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
          H(12),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 22),
            child: Text(
              "Invitation code",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight(500),
                color: AppColor.textPrimary,
              ),
            ),
          ),
          H(6),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 22),
            child: SimpleTextField(
              editingController: inviteController,
              borderColor: AppColor.colorCCC,
              borderWidth: 1,
              radius: 22,
              hint: 'Optional',
              inDense: false,
              textAlign: TextAlign.center,
            ),
          ),
          H(12),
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
                maxLength: 12,
                onChanged: (value) {
                  controller.onPasswordChanged(value);
                },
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
          H(10),
          Row(
            children: [
              W(19),
              Obx(
                () => CustomCheckbox(
                  value: controller.lengthChecked.value,
                  width: 14,
                  height: 14,
                  onChanged: (value) {
                    setState(() {
                      controller.lengthChecked.value = value ?? false;
                    });
                  },
                  uncheckedImage: 'checkbox_unchecked',
                  checkedImage: 'checkbox_checked',
                ),
              ),
              W(6),
              Text(
                "It must consist of 6 to 12 characters.",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight(400),
                  color: AppColor.textPrimary,
                  height: 1.2,
                ),
              ),
            ],
          ),
          H(6),
          Row(
            children: [
              W(19),
              Obx(
                () => CustomCheckbox(
                  value: controller.numberChecked.value,
                  width: 14,
                  height: 14,
                  onChanged: (value) {
                    setState(() {
                      controller.numberChecked.value = value ?? false;
                    });
                  },
                  uncheckedImage: 'checkbox_unchecked',
                  checkedImage: 'checkbox_checked',
                ),
              ),
              W(6),
              Text(
                "At least one number.",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight(400),
                  color: AppColor.textPrimary,
                  height: 1.2,
                ),
              ),
            ],
          ),
          H(6),
          Row(
            children: [
              W(19),
              Obx(
                () => CustomCheckbox(
                  value: controller.letterChecked.value,
                  width: 14,
                  height: 14,
                  onChanged: (value) {
                    setState(() {
                      controller.letterChecked.value = value ?? false;
                    });
                  },
                  uncheckedImage: 'checkbox_unchecked',
                  checkedImage: 'checkbox_checked',
                ),
              ),
              W(6),
              Text(
                "At least one letter.",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight(400),
                  color: AppColor.textPrimary,
                  height: 1.2,
                ),
              ),
            ],
          ),
          Spacer(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: SmartButton(
              text: "Done",
              radius: 34,
              padding: EdgeInsets.all(0),
              onPressed: () => controller.registerDone(
                widget.email,
                widget.registerToken,
                usernameController.text,
                inviteController.text,
              ),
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
}
