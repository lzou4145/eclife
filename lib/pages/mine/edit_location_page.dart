import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/choose_location_page.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';

class EditLocationPage extends StatefulWidget {
  final String initialLocation;
  final bool initialShowLocation;

  const EditLocationPage({
    super.key,
    required this.initialLocation,
    required this.initialShowLocation,
  });

  @override
  State<EditLocationPage> createState() => _EditLocationPageState();
}

class _EditLocationPageState extends State<EditLocationPage> {
  static Color get _primaryTextColor => AppColor.textPrimary;
  static Color get _secondaryTextColor => AppColor.textSecondary;
  static const Color _disabledAccentColor = Color(0x80E45B3A);
  static Color get _dividerColor => AppColor.border;
  static Color get _switchTrackColor => AppColor.border;

  bool _showLocationOnProfile = false;
  String? _selectedLocation;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _showLocationOnProfile = widget.initialShowLocation;
    _selectedLocation = widget.initialLocation.isNotEmpty
        ? widget.initialLocation
        : null;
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

            return SizedBox(
              width: width,
              height: constraints.maxHeight,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: s(48),
                    right: 0,
                    child: Container(height: 1, color: _dividerColor),
                  ),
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
                  Positioned(
                    top: s(16),
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Text(
                        'Edit Location',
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
                            color: _selectedLocation == null
                                ? _disabledAccentColor
                                : AppColor.primary,
                            letterSpacing: -0.33 * scale,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: s(12),
                    top: s(112),
                    width: s(351),
                    height: s(51),
                    child: _LocationCard(
                      scale: scale,
                      child: Stack(
                        children: [
                          Positioned(
                            left: s(16),
                            top: s(16.5),
                            child: Text(
                              'Location',
                              style: TextStyle(
                                fontSize: s(14),
                                height: 17 / 14,
                                fontWeight: FontWeight.w600,
                                color: _primaryTextColor,
                                letterSpacing: -0.33 * scale,
                              ),
                            ),
                          ),
                          Positioned(
                            right: s(34),
                            top: s(16.5),
                            child: Text(
                              _selectedLocation ?? 'Select',
                              style: TextStyle(
                                fontSize: s(14),
                                height: 17 / 14,
                                fontWeight: FontWeight.w600,
                                color: _secondaryTextColor,
                                letterSpacing: -0.33 * scale,
                              ),
                            ),
                          ),
                          Positioned(
                            right: s(16),
                            top: s(17.5),
                            width: s(16),
                            height: s(16),
                            child: Image.asset(
                              'assets/images/ic_right_arrow_gray_16_16.png',
                              width: s(16),
                              height: s(16),
                              fit: BoxFit.contain,
                            ),
                          ),
                          Positioned.fill(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _openChooseLocation,
                              child: const SizedBox.shrink(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: s(12),
                    top: s(183),
                    width: s(351),
                    height: s(51),
                    child: _LocationCard(
                      scale: scale,
                      child: Stack(
                        children: [
                          Positioned(
                            left: s(16),
                            top: s(16.5),
                            child: Text(
                              'Show location on profile',
                              style: TextStyle(
                                fontSize: s(14),
                                height: 17 / 14,
                                fontWeight: FontWeight.w600,
                                color: _primaryTextColor,
                                letterSpacing: -0.33 * scale,
                              ),
                            ),
                          ),
                          Positioned(
                            right: s(16),
                            top: s(13),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                setState(() {
                                  _showLocationOnProfile =
                                      !_showLocationOnProfile;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                width: s(42),
                                height: s(24),
                                padding: EdgeInsets.all(s(1)),
                                decoration: BoxDecoration(
                                  color: _showLocationOnProfile
                                      ? const Color(0xFFE45B3A)
                                      : _switchTrackColor,
                                  borderRadius: BorderRadius.circular(s(12)),
                                ),
                                child: Align(
                                  alignment: _showLocationOnProfile
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: Container(
                                    width: s(22),
                                    height: s(22),
                                    decoration: BoxDecoration(
                                      color: AppColor.surface,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _openChooseLocation() async {
    final result = await Get.to<String?>(
      () => ChooseLocationPage(initialValue: _selectedLocation),
    );
    if (result != null && mounted) {
      setState(() {
        _selectedLocation = result;
      });
    }
  }

  Future<void> _save() async {
    if (_selectedLocation == null || _saving) return;
    final parts = _selectedLocation!
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
    final country = parts.isNotEmpty ? parts.first : _selectedLocation!;
    final city = parts.length >= 2 ? parts.last : '';
    final state = parts.length >= 3 ? parts[1] : '';
    setState(() {
      _saving = true;
    });
    try {
      await MineApiService.instance.updateLocation(
        country: country,
        state: state,
        city: city,
        showOnProfile: _showLocationOnProfile,
        showLoading: false,
      );
      if (!mounted) return;
      Get.back(result: true);
    } catch (error) {
      logMineError(error);
      if (mounted) {
        Get.snackbar('Error', error.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }
}

class _LocationCard extends StatelessWidget {
  final double scale;
  final Widget child;

  const _LocationCard({required this.scale, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 351 * scale,
      height: 51 * scale,
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(10 * scale),
        boxShadow: [
          BoxShadow(
            color: AppColor.shadow,
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: child,
    );
  }
}
