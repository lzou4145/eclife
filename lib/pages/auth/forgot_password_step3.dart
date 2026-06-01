import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/AuthController.dart';
import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/auth/reset_password_success_page.dart';
import 'package:eclife/widget/CustomCheckbox.dart';
import 'package:eclife/widget/SimpleTextField.dart';
import 'package:flutter/material.dart';
import 'package:eclife/widget/CustomAppBar.dart';
import 'package:get/get.dart';

class ForgotPasswordStep3 extends StatefulWidget {
  final String email;

  const ForgotPasswordStep3({super.key, required this.email});

  @override
  State<StatefulWidget> createState() => _ForgotPasswordStep3State();
}

class _ForgotPasswordStep3State extends State<ForgotPasswordStep3> {
  late AuthController controller;
  TextEditingController passwordController = TextEditingController(text: "");
  TextEditingController passwordAgainController = TextEditingController(
    text: "",
  );

  @override
  void initState() {
    super.initState();
    controller = AuthController((data, path) {
      if (data is BaseResp) {
        Get.to(ResetPasswordSuccessPage());
      }
    });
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
                    text: 'New password',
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
                    borderSide: BorderSide(color: AppColor.colorCCC, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    // 聚焦状态（可选）
                    borderRadius: BorderRadius.circular(23),
                    borderSide: BorderSide(
                      color: AppColor.colorCCC,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
          H(0),
          Row(
            children: [
              W(22),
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
              W(22),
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
              W(22),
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
                    text: 'Re-enter new password',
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
            child: SimpleTextField(
              editingController: passwordAgainController,
              borderColor: AppColor.colorCCC,
              borderWidth: 1,
              radius: 23,
              hint: '',
              obscureText: true,
            ),
          ),
          H(58),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: SmartButton(
              text: "Done",
              radius: 34,
              padding: const EdgeInsets.all(0),
              onPressed: () => controller.resetPasswordDone(
                widget.email,
                passwordController.text,
                passwordAgainController.text,
              ),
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
}
