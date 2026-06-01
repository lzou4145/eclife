import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';

class EditUsernamePage extends StatefulWidget {
  final String initialValue;

  const EditUsernamePage({super.key, required this.initialValue});

  @override
  State<EditUsernamePage> createState() => _EditUsernamePageState();
}

class _EditUsernamePageState extends State<EditUsernamePage> {
  static Color get _primaryTextColor => AppColor.textPrimary;
  static Color get _secondaryTextColor => AppColor.textSecondary;
  static const Color _accentColor = Color(0xFFE45B3A);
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
      !_saving &&
      _controller.text.trim().isNotEmpty &&
      _controller.text.trim() != widget.initialValue.trim();

  Future<void> _save() async {
    if (!_canSave) return;
    setState(() {
      _saving = true;
    });
    try {
      await MineApiService.instance.updateNickname(_controller.text.trim(), showLoading: false);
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
                                'Edit Username',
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
                                        ? _accentColor
                                        : _accentColor.withValues(alpha: 0.5),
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
                        height: s(51),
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
                        padding: EdgeInsets.symmetric(horizontal: s(16)),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                maxLength: 20,
                                buildCounter:
                                    (
                                      context, {
                                      required currentLength,
                                      required isFocused,
                                      maxLength,
                                    }) {
                                      return const SizedBox.shrink();
                                    },
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[a-zA-Z0-9_.]'),
                                  ),
                                ],
                                style: TextStyle(
                                  fontSize: s(14),
                                  height: 17 / 14,
                                  fontWeight: FontWeight.w400,
                                  color: _primaryTextColor,
                                  letterSpacing: -0.33 * scale,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  counterText: '',
                                ),
                              ),
                            ),
                            SizedBox(width: s(12)),
                            Text(
                              '${_controller.text.length}/20',
                              style: TextStyle(
                                fontSize: s(12),
                                height: 14 / 12,
                                fontWeight: FontWeight.w400,
                                color: _secondaryTextColor,
                                letterSpacing: -0.33 * scale,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: s(12)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: s(12)),
                      child: Text(
                        '• Length: 3-20 characters\n'
                        '• Characters: Letters (a-z), numbers (0-9),\n'
                        '  underscores (_), and periods (.)\n'
                        '• Unique: Your nickname must be one-of-a-kind\n'
                        '• No spaces or special characters (@, #, -, etc.)\n'
                        '• No impersonation of others, brands, or "official"\n'
                        '  accounts\n'
                        '• No offensive language or hate speech\n'
                        '• No excessive repetition (e.g., "aaa", "___", "ooo")\n'
                        '• Cannot start with a number or period',
                        style: TextStyle(
                          fontSize: s(14),
                          height: 24 / 14,
                          fontWeight: FontWeight.w400,
                          color: _secondaryTextColor,
                          letterSpacing: -0.1 * scale,
                        ),
                      ),
                    ),
                    SizedBox(height: s(14)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: s(12)),
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: s(14),
                            height: 17 / 14,
                            fontWeight: FontWeight.w400,
                            color: _secondaryTextColor,
                            letterSpacing: -0.33 * scale,
                          ),
                          children: [
                            const TextSpan(
                              text: 'You can change your nickname once every ',
                            ),
                            TextSpan(
                              text: '30',
                              style: TextStyle(
                                fontSize: s(14),
                                height: 17 / 14,
                                fontWeight: FontWeight.w700,
                                color: _secondaryTextColor,
                                letterSpacing: -0.33 * scale,
                              ),
                            ),
                            const TextSpan(text: ' days. Choose wisely!'),
                          ],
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
