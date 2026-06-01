import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:eclife/pages/mine/edit_bio_page.dart';
import 'package:eclife/pages/mine/edit_birth_date_page.dart';
import 'package:eclife/pages/mine/edit_gender_page.dart';
import 'package:eclife/pages/mine/edit_location_page.dart';
import 'package:eclife/pages/mine/edit_phone_page.dart';
import 'package:eclife/pages/mine/edit_username_page.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, this.initialProfile});

  final ProfileInfo? initialProfile;

  static const double _designWidth = 375;
  static const double _designHeight = 734;

  static Color get _primaryTextColor => AppColor.textPrimary;
  static Color get _secondaryTextColor => AppColor.textSecondary;
  static Color get _hintTextColor => AppColor.colorAAAAAA;
  static Color get _dividerColor => AppColor.border;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  ProfileInfo? _profile;
  bool _loading = true;
  bool _uploadingAvatar = false;
  String? _error;
  bool _hasUpdated = false;
  String? _localAvatarPath;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialProfile;
    if (initial != null) {
      _profile = initial;
      _loading = false;
    }
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final isInitialLoad = _profile == null;
    if (isInitialLoad) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final profile = await MineApiService.instance.fetchProfileInfo(showLoading: false);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _loading = false;
      });
    } catch (error) {
      logMineError(error);
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _openPage(Widget page) async {
    final result = await Get.to(() => page);
    if (result == true) {
      _hasUpdated = true;
      _loadProfile();
    }
  }

  Future<bool> _requestPhotoPermission() async {
    PermissionStatus status;
    if (GetPlatform.isAndroid) {
      status = await Permission.photos.status;
      if (!status.isGranted) {
        status = await Permission.photos.request();
      }
      if (!status.isGranted) {
        status = await Permission.storage.status;
        if (!status.isGranted) {
          status = await Permission.storage.request();
        }
      }
    } else {
      status = await Permission.photos.status;
      if (!status.isGranted) {
        status = await Permission.photos.request();
      }
    }
    if (status.isPermanentlyDenied) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enable photo library access in Settings'),
          ),
        );
        openAppSettings();
      }
      return false;
    }
    return status.isGranted;
  }

  Future<void> _pickAndUploadAvatar() async {
    final hasPermission = await _requestPhotoPermission();
    if (!hasPermission || !mounted) return;

    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null || !mounted) return;

    try {
      setState(() {
        _localAvatarPath = image.path;
        _uploadingAvatar = true;
      });
      final imageUrl = await MineApiService.instance.uploadAvatar(image.path);
      final previousAvatar = _profile?.avatar ?? '';
      await MineApiService.instance.updateAvatar(imageUrl);
      await CachedNetworkImage.evictFromCache(imageUrl);
      if (previousAvatar.isNotEmpty) {
        await CachedNetworkImage.evictFromCache(previousAvatar);
      }
      if (!mounted) return;
      setState(() {
        _profile = (_profile ?? ProfileInfo.fromMap(const {})).copyWith(
          avatar: imageUrl,
        );
        _hasUpdated = true;
        _localAvatarPath = null;
      });
      await _loadProfile();
      if (!mounted) return;
      setState(() {
        _uploadingAvatar = false;
      });
    } catch (error) {
      logMineError(error);
      if (mounted) {
        setState(() {
          _uploadingAvatar = false;
          _localAvatarPath = null;
        });
        Get.snackbar('Error', error.toString());
      }
    }
  }

  void _closePage() {
    Get.back(
      result: _hasUpdated
          ? <String, dynamic>{'updated': true, 'avatar': _profile?.avatar ?? ''}
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasUpdated,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _closePage();
      },
      child: Scaffold(
        backgroundColor: AppColor.pageBackground,
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              final double scale = width / EditProfilePage._designWidth;
              double s(double value) => value * scale;
              final profile = _profile;
              final showInitialLoading = profile == null && _loading;

              if (showInitialLoading) {
                return _buildLoadingView(width: width, scale: scale, s: s);
              }

              return RefreshIndicator(
                onRefresh: _loadProfile,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  child: SizedBox(
                    width: width,
                    height: s(EditProfilePage._designHeight),
                    child: Stack(
                      children: [
                        Positioned(
                          left: 0,
                          top: s(48),
                          width: width,
                          child: Container(
                            height: 1,
                            color: EditProfilePage._dividerColor,
                          ),
                        ),
                        Positioned(
                          left: s(12),
                          top: s(12),
                          width: s(24),
                          height: s(24),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _closePage,
                            child: AppBackIcon(size: s(24)),
                          ),
                        ),
                        Positioned(
                          top: s(16),
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Text(
                              'Edit Profile',
                              style: MinePageStyles.pageTitle(scale),
                            ),
                          ),
                        ),
                        Positioned(
                          left: s(142),
                          top: s(80),
                          width: s(90),
                          height: s(90),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _pickAndUploadAvatar,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ClipOval(
                                  child: _localAvatarPath != null
                                      ? Image.file(
                                          File(_localAvatarPath!),
                                          width: s(90),
                                          height: s(90),
                                          fit: BoxFit.cover,
                                        )
                                      : (profile?.avatar.isNotEmpty == true)
                                      ? CachedNetworkImage(
                                          key: ValueKey(profile!.avatar),
                                          imageUrl: profile.avatar,
                                          width: s(90),
                                          height: s(90),
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) =>
                                              Image.asset(
                                                'assets/images/edit_profile_avatar.png',
                                                width: s(90),
                                                height: s(90),
                                                fit: BoxFit.cover,
                                              ),
                                          errorWidget: (context, url, error) =>
                                              Image.asset(
                                                'assets/images/edit_profile_avatar.png',
                                                width: s(90),
                                                height: s(90),
                                                fit: BoxFit.cover,
                                              ),
                                        )
                                      : Image.asset(
                                          'assets/images/edit_profile_avatar.png',
                                          width: s(90),
                                          height: s(90),
                                          fit: BoxFit.cover,
                                        ),
                                ),
                                if (_uploadingAvatar)
                                  Positioned.fill(
                                    child: Container(
                                      color: Colors.black.withValues(
                                        alpha: 0.18,
                                      ),
                                      alignment: Alignment.center,
                                      child: const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  left: s(66),
                                  top: s(66),
                                  width: s(24),
                                  height: s(24),
                                  child: SvgPicture.asset(
                                    'assets/images/edit_profile_camera.svg',
                                    width: s(24),
                                    height: s(24),
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: s(12),
                          top: s(200),
                          width: s(351),
                          height: s(102),
                          child: _buildCard(
                            scale: scale,
                            height: 102,
                            children: [
                              _EditProfileItem(
                                label: 'Username',
                                value: profile?.username.isNotEmpty == true
                                    ? profile!.username
                                    : '',
                                valueColor: EditProfilePage._primaryTextColor,
                                valueWidth: 121,
                                showChevron: true,
                                showDivider: true,
                                onTap: () {
                                  _openPage(
                                    EditUsernamePage(
                                      initialValue: profile?.username ?? '',
                                    ),
                                  );
                                },
                              ),
                              _EditProfileItem(
                                label: 'Bio',
                                value: profile?.bio.isNotEmpty == true
                                    ? profile!.bio
                                    : '',
                                valueColor: profile?.bio.isNotEmpty == true
                                    ? EditProfilePage._primaryTextColor
                                    : EditProfilePage._secondaryTextColor,
                                valueWidth: 140,
                                showChevron: true,
                                showDivider: false,
                                onTap: () {
                                  _openPage(
                                    EditBioPage(
                                      initialValue: profile?.bio ?? '',
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: s(12),
                          top: s(330),
                          child: Text(
                            'Private Information',
                            style: TextStyle(
                              fontSize: s(14),
                              height: 17 / 14,
                              fontWeight: FontWeight.w600,
                              color: EditProfilePage._primaryTextColor,
                              letterSpacing: -0.33 * scale,
                            ),
                          ),
                        ),
                        Positioned(
                          left: s(12),
                          top: s(355),
                          child: Text(
                            'We will keep the following information confidential.',
                            style: TextStyle(
                              fontSize: s(12),
                              height: 14 / 12,
                              fontWeight: FontWeight.w600,
                              color: EditProfilePage._hintTextColor,
                              letterSpacing: -0.33 * scale,
                            ),
                          ),
                        ),
                        Positioned(
                          left: s(12),
                          top: s(377),
                          width: s(351),
                          height: s(255),
                          child: _buildCard(
                            scale: scale,
                            height: 255,
                            children: [
                              _EditProfileItem(
                                label: 'Email',
                                value: profile?.email.isNotEmpty == true
                                    ? profile!.email
                                    : '',
                                valueColor: profile?.email.isNotEmpty == true
                                    ? EditProfilePage._primaryTextColor
                                    : EditProfilePage._secondaryTextColor,
                                valueWidth: 160,
                                showDivider: true,
                              ),
                              _EditProfileItem(
                                label: 'Gender',
                                value: profile?.gender.isNotEmpty == true
                                    ? _formatGender(profile!.gender)
                                    : 'Select',
                                valueColor: profile?.gender.isNotEmpty == true
                                    ? EditProfilePage._primaryTextColor
                                    : EditProfilePage._secondaryTextColor,
                                valueWidth: 48,
                                showChevron: true,
                                showDivider: true,
                                onTap: () {
                                  _openPage(
                                    EditGenderPage(
                                      initialValue: profile?.gender ?? 'female',
                                    ),
                                  );
                                },
                              ),
                              _EditProfileItem(
                                label: 'Phone Number',
                                value: profile?.phone.isNotEmpty == true
                                    ? profile!.phone
                                    : 'Enter',
                                valueColor: profile?.phone.isNotEmpty == true
                                    ? EditProfilePage._primaryTextColor
                                    : EditProfilePage._secondaryTextColor,
                                valueWidth: 36,
                                showChevron: true,
                                showDivider: true,
                                onTap: () {
                                  _openPage(
                                    EditPhonePage(
                                      initialValue: profile?.phone ?? '',
                                    ),
                                  );
                                },
                              ),
                              _EditProfileItem(
                                label: 'Birth Date',
                                value: profile?.birth.isNotEmpty == true
                                    ? profile!.birth
                                    : 'Select',
                                valueColor: profile?.birth.isNotEmpty == true
                                    ? EditProfilePage._primaryTextColor
                                    : EditProfilePage._secondaryTextColor,
                                valueWidth: 42,
                                showChevron: true,
                                showDivider: true,
                                onTap: () {
                                  _openPage(
                                    EditBirthDatePage(
                                      initialBirth: profile?.birth ?? '',
                                      initialShowAge:
                                          profile?.showBirth ?? false,
                                    ),
                                  );
                                },
                              ),
                              _EditProfileItem(
                                label: 'Region',
                                value: profile?.location.isNotEmpty == true
                                    ? profile!.location
                                    : 'Select',
                                valueColor: profile?.location.isNotEmpty == true
                                    ? EditProfilePage._primaryTextColor
                                    : EditProfilePage._secondaryTextColor,
                                valueWidth: 42,
                                showChevron: true,
                                onTap: () {
                                  _openPage(
                                    EditLocationPage(
                                      initialLocation: profile?.location ?? '',
                                      initialShowLocation:
                                          profile?.showLocation ?? false,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        if (!_loading && _error != null)
                          Positioned(
                            left: s(12),
                            right: s(12),
                            top: s(650),
                            child: Text(
                              _error!,
                              style: TextStyle(
                                fontSize: s(12),
                                color: Colors.redAccent,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingView({
    required double width,
    required double scale,
    required double Function(double) s,
  }) {
    return SizedBox(
      width: width,
      height: s(EditProfilePage._designHeight),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: s(48),
            width: width,
            child: Container(
              height: 1,
              color: EditProfilePage._dividerColor,
            ),
          ),
          Positioned(
            left: s(12),
            top: s(12),
            width: s(24),
            height: s(24),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _closePage,
              child: AppBackIcon(size: s(24)),
            ),
          ),
          Positioned(
            top: s(16),
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'Edit Profile',
                style: MinePageStyles.pageTitle(scale),
              ),
            ),
          ),
          const Positioned.fill(
            child: Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required double scale,
    required double height,
    required List<_EditProfileItem> children,
  }) {
    return Container(
      height: height * scale,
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
      child: Column(
        children: children.map((item) => item.copyWith(scale)).toList(),
      ),
    );
  }

  String _formatGender(String value) {
    final normalized = value.trim().toLowerCase();
    switch (normalized) {
      case 'male':
        return 'Male';
      case 'female':
        return 'Female';
      case 'private':
      case 'prefer_not_to_say':
        return 'Private';
      default:
        if (value.isEmpty) return value;
        return value[0].toUpperCase() + value.substring(1).toLowerCase();
    }
  }
}

class _EditProfileItem extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final double valueWidth;
  final bool showChevron;
  final bool showDivider;
  final double scale;
  final VoidCallback? onTap;

  const _EditProfileItem({
    required this.label,
    required this.value,
    required this.valueColor,
    this.valueWidth = 160,
    this.showChevron = false,
    this.showDivider = false,
    this.scale = 1,
    this.onTap,
  });

  _EditProfileItem copyWith(double scale) {
    return _EditProfileItem(
      label: label,
      value: value,
      valueColor: valueColor,
      valueWidth: valueWidth,
      showChevron: showChevron,
      showDivider: showDivider,
      scale: scale,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        height: 51 * scale,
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
                  color: EditProfilePage._secondaryTextColor,
                  letterSpacing: -0.33 * scale,
                ),
              ),
            ),
            Positioned(
              right: 34 * scale,
              top: 17 * scale,
              child: SizedBox(
                width: valueWidth * scale,
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 14 * scale,
                    height: 17 / 14,
                    fontWeight: FontWeight.w600,
                    color: valueColor,
                    letterSpacing: -0.33 * scale,
                  ),
                ),
              ),
            ),
            if (showChevron)
              Positioned(
                right: 16 * scale,
                top: 17 * scale,
                width: 16 * scale,
                height: 16 * scale,
                child: Image.asset(
                  'assets/images/ic_right_arrow_gray_16_16.png',
                  width: 16 * scale,
                  height: 16 * scale,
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
                  color: EditProfilePage._dividerColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
