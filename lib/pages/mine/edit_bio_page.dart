import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';

class EditBioPage extends StatefulWidget {
  final String initialValue;

  const EditBioPage({super.key, required this.initialValue});

  @override
  State<EditBioPage> createState() => _EditBioPageState();
}

class _EditBioPageState extends State<EditBioPage> {
  static Color get _primaryTextColor => AppColor.textPrimary;
  static Color get _secondaryTextColor => AppColor.textSecondary;
  static const Color _disabledAccentColor = Color(0x80E45B3A);
  static Color get _dividerColor => AppColor.border;

  late final TextEditingController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _controller.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSave =>
      !_saving && _controller.text.trim() != widget.initialValue.trim();

  Future<void> _save() async {
    if (!_canSave) return;
    setState(() {
      _saving = true;
    });
    try {
      await MineApiService.instance.updateBio(_controller.text.trim());
      if (!mounted) return;
      Get.back(result: true);
    } catch (error) {
      logMineError(error);
      Get.snackbar('Error', error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double scale = width / 375;
            double s(double value) => value * scale;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom + s(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: s(48),
                      child: Stack(
                        children: [
                          Positioned(
                            left: s(12),
                            top: s(12),
                            width: s(24),
                            height: s(24),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: Get.back,
                              child: AppBackIcon(size: s(24)),
                            ),
                          ),
                          Positioned.fill(
                            child: Center(
                              child: Text(
                                'Edit Bio',
                                style: MinePageStyles.pageTitle(scale),
                              ),
                            ),
                          ),
                          Positioned(
                            right: s(20),
                            top: s(12),
                            height: s(24),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _save,
                              child: Center(
                                child: Text(
                                  _saving ? 'Saving...' : 'Save',
                                  style: TextStyle(
                                    fontSize: s(14),
                                    height: 17 / 14,
                                    fontWeight: FontWeight.w600,
                                    color: _canSave
                                        ? const Color(0xFFE45B3A)
                                        : _disabledAccentColor,
                                    letterSpacing: -0.33 * scale,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(height: 1, color: _dividerColor),
                    SizedBox(height: s(20)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: s(12)),
                      child: Container(
                        width: s(351),
                        height: s(156),
                        decoration: BoxDecoration(
                          color: AppColor.surface,
                          borderRadius: BorderRadius.circular(s(10)),
                          boxShadow: [
                            BoxShadow(
                              color: AppColor.shadow,
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              left: s(16),
                              top: s(12),
                              right: s(16),
                              bottom: s(34),
                              child: TextField(
                                controller: _controller,
                                maxLength: 200,
                                maxLines: null,
                                expands: true,
                                textAlignVertical: TextAlignVertical.top,
                                buildCounter:
                                    (
                                      context, {
                                      required currentLength,
                                      required isFocused,
                                      maxLength,
                                    }) {
                                      return const SizedBox.shrink();
                                    },
                                style: TextStyle(
                                  fontSize: s(14),
                                  height: 17 / 14,
                                  fontWeight: FontWeight.w400,
                                  color: _primaryTextColor,
                                  letterSpacing: -0.33 * scale,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Tell us about yourself',
                                  hintStyle: TextStyle(
                                    fontSize: s(14),
                                    height: 17 / 14,
                                    fontWeight: FontWeight.w600,
                                    color: _secondaryTextColor,
                                    letterSpacing: -0.33 * scale,
                                  ),
                                  border: InputBorder.none,
                                  isCollapsed: true,
                                  contentPadding: EdgeInsets.zero,
                                  counterText: '',
                                ),
                              ),
                            ),
                            Positioned(
                              right: s(16),
                              bottom: s(10),
                              child: Text(
                                '${_controller.text.length}/200',
                                style: TextStyle(
                                  fontSize: s(12),
                                  height: 14 / 12,
                                  fontWeight: FontWeight.w400,
                                  color: _secondaryTextColor,
                                  letterSpacing: -0.33 * scale,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: s(20)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: s(12)),
                      child: Text(
                        'A unique bio helps you attract more followers and like-minded friends.',
                        style: TextStyle(
                          fontSize: s(14),
                          height: 17 / 14,
                          fontWeight: FontWeight.w400,
                          color: _secondaryTextColor,
                          letterSpacing: -0.33 * scale,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
