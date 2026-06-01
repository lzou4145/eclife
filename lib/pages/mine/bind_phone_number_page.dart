import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:eclife/utils/bottom_sheet_util.dart';

class BindPhoneNumberPage extends StatefulWidget {
  const BindPhoneNumberPage({super.key});

  static Color get _pageBackgroundColor => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _titleColor => AppColor.textPrimary;
  static Color get _labelColor => AppColor.textSecondary;
  static Color get _hintColor => AppColor.textMuted;
  static Color get _subtitleColor => AppColor.textSecondary;

  @override
  State<BindPhoneNumberPage> createState() => _BindPhoneNumberPageState();
}

class _BindPhoneNumberPageState extends State<BindPhoneNumberPage> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  List<PhoneCodeOption> _phoneCodes = const <PhoneCodeOption>[];
  PhoneCodeOption? _selectedPhoneCode;
  bool _loadingPhoneCodes = false;
  bool _sending = false;
  bool _binding = false;

  @override
  void initState() {
    super.initState();
    _loadPhoneCodes();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _loadPhoneCodes() async {
    setState(() {
      _loadingPhoneCodes = true;
    });
    try {
      final options = await MineApiService.instance.fetchPhoneCodes(limit: 200, showLoading: false);
      if (!mounted) return;
      setState(() {
        _phoneCodes = options;
        _selectedPhoneCode = _pickDefaultPhoneCode(options);
      });
    } catch (error) {
      logMineError(error);
      if (mounted) {
        Get.snackbar('Error', 'Unable to load phone codes');
      }
    } finally {
      if (mounted) {
        setState(() {
          _loadingPhoneCodes = false;
        });
      }
    }
  }

  PhoneCodeOption? _pickDefaultPhoneCode(List<PhoneCodeOption> options) {
    if (options.isEmpty) return null;
    for (final option in options) {
      if (option.iso2.toUpperCase() == 'US') return option;
    }
    for (final option in options) {
      if (option.displayPhoneCode == '+1') return option;
    }
    return options.first;
  }

  String? _buildPhoneE164() {
    final selected = _selectedPhoneCode;
    final localNumber = _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (selected == null || localNumber.isEmpty) return null;
    final phoneCode = selected.phoneCode.replaceAll(RegExp(r'[^0-9]'), '');
    if (phoneCode.isEmpty) return null;
    return '+$phoneCode$localNumber';
  }

  Future<void> _showPhoneCodePicker() async {
    if (_loadingPhoneCodes) return;
    if (_phoneCodes.isEmpty) {
      await _loadPhoneCodes();
      if (!mounted || _phoneCodes.isEmpty) return;
    }
    final selected = await AppBottomSheet.show<PhoneCodeOption>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return _PhoneCodePickerSheet(
          options: _phoneCodes,
          selected: _selectedPhoneCode,
        );
      },
    );
    if (selected == null || !mounted) return;
    setState(() {
      _selectedPhoneCode = selected;
    });
  }

  Future<void> _sendCode() async {
    final phoneE164 = _buildPhoneE164();
    if (phoneE164 == null || _sending) return;
    setState(() {
      _sending = true;
    });
    try {
      await MineApiService.instance.sendBindPhoneCode(phoneE164, showLoading: false);
      if (mounted) {
        Get.snackbar('Success', 'Verification code sent');
      }
    } catch (error) {
      logMineError(error);
      if (mounted) {
        Get.snackbar('Error', error.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          _sending = false;
        });
      }
    }
  }

  Future<void> _bindPhone() async {
    final phoneE164 = _buildPhoneE164();
    if (_binding || phoneE164 == null) return;
    setState(() {
      _binding = true;
    });
    try {
      await MineApiService.instance.bindPhone(
        phoneE164: phoneE164,
        verifyCode: _codeController.text.trim(),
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
          _binding = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BindPhoneNumberPage._pageBackgroundColor,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final scale = width / 375;
            double s(double value) => value * scale;
            final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
            final selectedPhoneCode = _selectedPhoneCode;
            final phoneCodeLabel = selectedPhoneCode?.displayPhoneCode ?? '+1';

            return SizedBox(
              width: width,
              height: constraints.maxHeight,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      color: BindPhoneNumberPage._pageBackgroundColor,
                    ),
                  ),
                  Container(
                    width: width,
                    height: s(92),
                    color: BindPhoneNumberPage._surfaceColor,
                    child: Stack(
                      children: [
                        Positioned(
                          left: s(12),
                          top: s(50),
                          width: s(24),
                          height: s(24),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: Get.back,
                            child: AppBackIcon(size: s(24)),
                          ),
                        ),
                        Positioned(
                          top: s(54),
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Text(
                              'Bind Phone Number',
                              style: MinePageStyles.pageTitle(scale),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(height: 1, color: AppColor.divider),
                        ),
                      ],
                    ),
                  ),
                  Positioned.fill(
                    top: s(92),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        s(16),
                        s(24),
                        s(16),
                        keyboardInset + s(24),
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - s(116),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: s(64),
                              height: s(64),
                              decoration: BoxDecoration(
                                color: AppColor.surfaceMuted,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: SvgPicture.asset(
                                'assets/images/bind_phone_icon.svg',
                                width: s(31.995),
                                height: s(31.995),
                                fit: BoxFit.contain,
                              ),
                            ),
                            SizedBox(height: s(16)),
                            SizedBox(
                              width: s(278),
                              child: Text(
                                'Link your phone number for enhanced\nsecurity and easier login access.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: s(14),
                                  height: 20 / 14,
                                  fontWeight: FontWeight.w400,
                                  color: BindPhoneNumberPage._subtitleColor,
                                ),
                              ),
                            ),
                            SizedBox(height: s(48)),
                            _FieldLabel(scale: scale, text: 'Phone Number'),
                            SizedBox(height: s(4)),
                            Row(
                              children: [
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _showPhoneCodePicker,
                                  child: Container(
                                    width: s(72),
                                    height: s(48),
                                    decoration: BoxDecoration(
                                      color: AppColor.surfaceMuted,
                                      borderRadius: BorderRadius.circular(
                                        s(14),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        if (_loadingPhoneCodes)
                                          SizedBox(
                                            width: s(14),
                                            height: s(14),
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColor.textMuted,
                                            ),
                                          )
                                        else
                                          Text(
                                            phoneCodeLabel,
                                            style: TextStyle(
                                              fontSize: s(14),
                                              height: 20 / 14,
                                              fontWeight: FontWeight.w400,
                                              color: BindPhoneNumberPage
                                                  ._labelColor,
                                            ),
                                          ),
                                        SizedBox(width: s(4)),
                                        SvgPicture.asset(
                                          'assets/images/bind_phone_chevron.svg',
                                          width: s(14),
                                          height: s(14),
                                          fit: BoxFit.contain,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(width: s(12)),
                                Expanded(
                                  child: Container(
                                    height: s(48),
                                    decoration: BoxDecoration(
                                      color: AppColor.surfaceMuted,
                                      borderRadius: BorderRadius.circular(
                                        s(14),
                                      ),
                                    ),
                                    alignment: Alignment.centerLeft,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: s(16),
                                    ),
                                    child: TextField(
                                      controller: _phoneController,
                                      keyboardType: TextInputType.phone,
                                      decoration: InputDecoration(
                                        border: InputBorder.none,
                                        hintText: '(555) 000-0000',
                                        hintStyle: TextStyle(
                                          fontSize: s(14),
                                          height: 17 / 14,
                                          fontWeight: FontWeight.w400,
                                          color: BindPhoneNumberPage._hintColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: s(16)),
                            _FieldLabel(
                              scale: scale,
                              text: 'Verification Code',
                            ),
                            SizedBox(height: s(4)),
                            SizedBox(
                              height: s(48),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: AppColor.surfaceMuted,
                                        borderRadius: BorderRadius.circular(
                                          s(14),
                                        ),
                                      ),
                                      alignment: Alignment.centerLeft,
                                      padding: EdgeInsets.only(
                                        left: s(16),
                                        right: s(128),
                                      ),
                                      child: TextField(
                                        controller: _codeController,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          border: InputBorder.none,
                                          hintText: 'Enter 6-digit code',
                                          hintStyle: TextStyle(
                                            fontSize: s(14),
                                            height: 17 / 14,
                                            fontWeight: FontWeight.w400,
                                            color:
                                                BindPhoneNumberPage._hintColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    top: s(8),
                                    width: s(88),
                                    height: s(32),
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: _sendCode,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            s(10),
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          _sending ? 'Sending' : 'Send Code',
                                          style: TextStyle(
                                            fontSize: s(12),
                                            height: 16 / 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColor.textMuted,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: s(60)),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _bindPhone,
                              child: Container(
                                width: double.infinity,
                                height: s(48),
                                decoration: BoxDecoration(
                                  color: _binding
                                      ? AppColor.textMuted
                                      : AppColor.primary,
                                  borderRadius: BorderRadius.circular(s(14)),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _binding ? 'Binding...' : 'Bind Phone Number',
                                  style: TextStyle(
                                    fontSize: s(16),
                                    height: 24 / 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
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
}

class _FieldLabel extends StatelessWidget {
  final double scale;
  final String text;

  const _FieldLabel({required this.scale, required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14 * scale,
          height: 20 / 14,
          fontWeight: FontWeight.w400,
          color: BindPhoneNumberPage._labelColor,
        ),
      ),
    );
  }
}

class _PhoneCodePickerSheet extends StatelessWidget {
  const _PhoneCodePickerSheet({required this.options, required this.selected});

  final List<PhoneCodeOption> options;
  final PhoneCodeOption? selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppColor.divider,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Select Country Code',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: BindPhoneNumberPage._titleColor,
            ),
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: AppColor.divider),
          Expanded(
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: options.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: AppColor.divider,
              ),
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = selected?.countryId == option.countryId;
                return ListTile(
                  onTap: () => Navigator.of(context).pop(option),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 2,
                  ),
                  title: Text(
                    option.countryName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColor.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    option.iso2.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      color: BindPhoneNumberPage._subtitleColor,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        option.displayPhoneCode,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: BindPhoneNumberPage._labelColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        size: 18,
                        color: isSelected
                            ? AppColor.primary
                            : AppColor.textMuted,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
