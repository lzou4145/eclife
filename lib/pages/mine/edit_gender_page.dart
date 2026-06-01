import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';

class EditGenderPage extends StatefulWidget {
  final String initialValue;

  const EditGenderPage({super.key, required this.initialValue});

  @override
  State<EditGenderPage> createState() => _EditGenderPageState();
}

class _EditGenderPageState extends State<EditGenderPage> {
  static Color get _primaryTextColor => AppColor.textPrimary;
  static const Color _accentColor = Color(0xFFE45B3A);
  static Color get _dividerColor => AppColor.border;

  late int _selectedIndex;
  bool _saving = false;

  final List<String> _options = const ['Male', 'Female', 'Private'];

  @override
  void initState() {
    super.initState();
    final normalized = widget.initialValue.toLowerCase();
    _selectedIndex = normalized == 'male'
        ? 0
        : normalized == 'private' || normalized == 'prefer_not_to_say'
        ? 2
        : 1;
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
    });
    try {
      final value = _selectedIndex == 0
          ? 'male'
          : _selectedIndex == 2
          ? 'prefer_not_to_say'
          : 'female';
      await MineApiService.instance.updateGender(value);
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
                padding: EdgeInsets.only(bottom: s(24)),
                child: Column(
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
                                'Edit Gender',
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
                                    color: _accentColor,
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
                        height: s(153),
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
                        child: Column(
                          children: List.generate(
                            _options.length,
                            (index) => _GenderRow(
                              label: _options[index],
                              showDivider: index < _options.length - 1,
                              selected: index == _selectedIndex,
                              scale: scale,
                              onTap: () {
                                setState(() {
                                  _selectedIndex = index;
                                });
                              },
                            ),
                          ),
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

class _GenderRow extends StatelessWidget {
  final String label;
  final bool showDivider;
  final bool selected;
  final double scale;
  final VoidCallback onTap;

  const _GenderRow({
    required this.label,
    required this.showDivider,
    required this.selected,
    required this.scale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 51 * scale,
        width: double.infinity,
        child: Stack(
          children: [
            Positioned(
              left: 16 * scale,
              top: 17 * scale,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14 * scale,
                  height: 17 / 14,
                  fontWeight: FontWeight.w600,
                  color: _EditGenderPageState._primaryTextColor,
                  letterSpacing: -0.33 * scale,
                ),
              ),
            ),
            if (selected)
              Positioned(
                right: 16 * scale,
                top: 16.5 * scale,
                width: 18 * scale,
                height: 18 * scale,
                child: SvgPicture.asset(
                  'assets/images/edit_gender_check.svg',
                  width: 18 * scale,
                  height: 18 * scale,
                  fit: BoxFit.contain,
                ),
              ),
            if (showDivider)
              Positioned(
                left: 16 * scale,
                right: 16 * scale,
                bottom: 0,
                child: Container(
                  height: 1,
                  color: _EditGenderPageState._dividerColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
