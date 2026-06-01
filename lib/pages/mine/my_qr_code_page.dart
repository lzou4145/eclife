import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/scan_qr_page.dart';
import 'package:eclife/widget/app_network_image.dart';

class MyQrCodePage extends StatefulWidget {
  const MyQrCodePage({super.key});

  @override
  State<MyQrCodePage> createState() => _MyQrCodePageState();
}

class _MyQrCodePageState extends State<MyQrCodePage> {
  final GlobalKey _cardKey = GlobalKey();
  QrCodeInfo? _info;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQr();
  }

  Future<void> _loadQr() async {
    try {
      final info = await MineApiService.instance.fetchMyQrCode(
        showLoading: false,
      );
      if (!mounted) return;
      setState(() {
        _info = info;
        _error = null;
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

  Future<bool> _requestPhotoPermission() async {
    PermissionStatus status;
    // Android 13+ uses Photos permission; older uses Storage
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
      status = await Permission.photosAddOnly.status;
      if (!status.isGranted) {
        status = await Permission.photosAddOnly.request();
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

  Future<void> _saveCardToGallery() async {
    final granted = await _requestPhotoPermission();
    if (!granted) return;

    try {
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) return;

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final result = await ImageGallerySaverPlus.saveImage(
        pngBytes,
        quality: 100,
        name: 'invitation_code_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (!mounted) return;
      final success = result['isSuccess'] == true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(success ? 'Saved to gallery' : 'Save failed')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/mine_qr_bg.png',
                fit: BoxFit.cover,
              ),
            ),
            SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double width = constraints.maxWidth;
                  final double scale = width / 375;
                  double s(double value) => value * scale;

                  return Stack(
                    children: [
                      Positioned(
                        left: s(12),
                        top: s(24),
                        width: s(24),
                        height: s(24),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: Get.back,
                          child: const AppBackIcon(),
                        ),
                      ),
                      Positioned(
                        left: s(74),
                        top: s(146),
                        width: s(227),
                        height: s(328),
                        child: _loading
                            ? _QrLoadingCard(scale: scale)
                            : RepaintBoundary(
                                key: _cardKey,
                                child: ColoredBox(
                                  color: AppColor.surface,
                                  child: Padding(
                                    padding: EdgeInsets.all(s(8)),
                                    child: Container(
                                      clipBehavior: Clip.antiAlias,
                                      decoration: BoxDecoration(
                                        color: AppColor.surface,
                                        borderRadius: BorderRadius.circular(
                                          s(18),
                                        ),
                                      ),
                                      child: Stack(
                                        children: [
                                          Positioned(
                                            left: 0,
                                            right: 0,
                                            top: s(10),
                                            child: Center(
                                              child: ClipOval(
                                                child:
                                                    (_info?.avatar.isNotEmpty ==
                                                        true)
                                                    ? AppNetworkImage(
                                                        imageUrl: _info!.avatar,
                                                        width: s(54),
                                                        height: s(54),
                                                        fit: BoxFit.cover,
                                                        isCircle: true,
                                                        errorWidget:
                                                            _QrAvatarPlaceholder(
                                                              size: s(54),
                                                            ),
                                                      )
                                                    : _QrAvatarPlaceholder(
                                                        size: s(54),
                                                      ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 0,
                                            right: 0,
                                            top: s(68),
                                            child: Center(
                                              child: Text(
                                                _info?.name ?? '',
                                                style: TextStyle(
                                                  fontSize: s(13),
                                                  height: 17 / 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColor.textPrimary,
                                                  letterSpacing: -0.33 * scale,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 0,
                                            right: 0,
                                            top: s(98),
                                            child: Center(
                                              child:
                                                  _info?.qrCode.isNotEmpty ==
                                                      true
                                                  ? AppNetworkImage(
                                                      imageUrl:
                                                          'https://api.qrserver.com/v1/create-qr-code/?size=180x180&data=${Uri.encodeComponent(_info!.qrCode)}',
                                                      width: s(156),
                                                      height: s(156),
                                                      fit: BoxFit.cover,
                                                      errorWidget:
                                                          _QrCodePlaceholder(
                                                            size: s(156),
                                                          ),
                                                    )
                                                  : _QrCodePlaceholder(
                                                      size: s(156),
                                                    ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 0,
                                            right: 0,
                                            top: s(260),
                                            child: Center(
                                              child: Text(
                                                'Invitation code',
                                                style: TextStyle(
                                                  fontSize: s(13),
                                                  height: 17 / 14,
                                                  fontWeight: FontWeight.w400,
                                                  color: AppColor.textPrimary,
                                                  letterSpacing: -0.33 * scale,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 0,
                                            right: 0,
                                            top: s(283),
                                            child: Center(
                                              child: Text(
                                                _info?.inviteCode ?? '',
                                                style: TextStyle(
                                                  fontSize: s(18),
                                                  height: 24 / 20,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColor.textPrimary,
                                                  letterSpacing: -0.33 * scale,
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (_error != null)
                                            Positioned(
                                              left: s(16),
                                              right: s(16),
                                              bottom: s(16),
                                              child: Text(
                                                _error!,
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: s(10),
                                                  color: Colors.redAccent,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                      Positioned(
                        left: s(72),
                        top: s(566),
                        width: s(50),
                        height: s(50),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            Get.to(() => const ScanQrPage());
                          },
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: SvgPicture.asset(
                                  'assets/images/mine_qr_button_bg.svg',
                                  fit: BoxFit.contain,
                                ),
                              ),
                              Positioned(
                                left: s(8),
                                top: s(8),
                                width: s(34),
                                height: s(34),
                                child: SvgPicture.asset(
                                  'assets/images/mine_qr_scan_icon.svg',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        right: s(72),
                        top: s(566),
                        width: s(50),
                        height: s(50),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _loading || _info == null
                              ? null
                              : _saveCardToGallery,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: SvgPicture.asset(
                                  'assets/images/mine_qr_button_bg.svg',
                                  fit: BoxFit.contain,
                                ),
                              ),
                              Positioned(
                                left: s(8),
                                top: s(8),
                                width: s(34),
                                height: s(34),
                                child: SvgPicture.asset(
                                  'assets/images/save_qr.svg',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QrLoadingCard extends StatelessWidget {
  const _QrLoadingCard({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;

    return ColoredBox(
      color: AppColor.surface,
      child: Padding(
        padding: EdgeInsets.all(s(8)),
        child: Container(
          decoration: BoxDecoration(
            color: AppColor.surface,
            borderRadius: BorderRadius.circular(s(18)),
          ),
          alignment: Alignment.center,
          child: const CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

class _QrAvatarPlaceholder extends StatelessWidget {
  const _QrAvatarPlaceholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColor.surfaceMuted,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.person, size: size * 0.52, color: AppColor.textMuted),
    );
  }
}

class _QrCodePlaceholder extends StatelessWidget {
  const _QrCodePlaceholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      color: AppColor.surfaceMuted,
      alignment: Alignment.center,
      child: Icon(
        Icons.qr_code_2_rounded,
        size: size * 0.42,
        color: AppColor.textMuted,
      ),
    );
  }
}
