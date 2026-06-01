import 'package:eclife/common/app_color.dart';
import 'package:eclife/utils/bottom_sheet_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/pages/mine/my_qr_code_page.dart';
import 'package:eclife/widget/app_back_icon.dart';

class ScanQrPage extends StatefulWidget {
  const ScanQrPage({super.key});

  @override
  State<ScanQrPage> createState() => _ScanQrPageState();
}

class _ScanQrPageState extends State<ScanQrPage> with WidgetsBindingObserver {
  final MobileScannerController _scannerController = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  final ImagePicker _imagePicker = ImagePicker();

  bool _handlingResult = false;
  String? _lastScannedValue;

  _QrLoginPayload? _parseQrLoginPayload(String raw) {
    Uri? uri = Uri.tryParse(raw);
    if (uri == null || !uri.hasQuery) {
      uri = Uri.tryParse('https://placeholder.local$raw');
    }
    if (uri == null) return null;

    final type = uri.queryParameters['type']?.trim() ?? '';
    final sceneId = uri.queryParameters['scene']?.trim() ?? '';
    final ts = uri.queryParameters['ts']?.trim() ?? '';
    final nonce = uri.queryParameters['nonce']?.trim() ?? '';
    final v = uri.queryParameters['v']?.trim() ?? '';
    final sig = uri.queryParameters['sig']?.trim() ?? '';

    if (type.toLowerCase() != 'login' ||
        sceneId.isEmpty ||
        ts.isEmpty ||
        nonce.isEmpty ||
        v.isEmpty ||
        sig.isEmpty) {
      return null;
    }

    return _QrLoginPayload(
      sceneId: sceneId,
      type: type,
      ts: ts,
      nonce: nonce,
      v: v,
      sig: sig,
      rawValue: raw,
    );
  }

  Future<void> _handleQrLoginFlow(_QrLoginPayload payload) async {
    try {
      await MineApiService.instance.scanQrLoginScene(
        sceneId: payload.sceneId,
        type: payload.type,
        ts: payload.ts,
        nonce: payload.nonce,
        v: payload.v,
        sig: payload.sig,
        showLoading: false,
      );
    } catch (error) {
      if (mounted) {
        Get.snackbar('Error', error.toString());
      }
      return;
    }
    if (!mounted) return;

    await AppBottomSheet.show<void>(
      context: context,
      backgroundColor: Colors.transparent,
      padBottomSafeArea: false,
      builder: (context) {
        return AppBottomSheet.floatingCard(
          context: context,
          backgroundColor: AppColor.surface,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '确认登录',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '检测到网页登录二维码，是否确认本次登录？',
                  style: TextStyle(
                    fontSize: 14,
                    height: 20 / 14,
                    color: AppColor.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColor.surfaceMuted,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    payload.rawValue,
                    style: TextStyle(
                      fontSize: 12,
                      height: 18 / 12,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          side: BorderSide(color: AppColor.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text('取消'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          try {
                            await MineApiService.instance.confirmQrLoginScene(
                              sceneId: payload.sceneId,
                              type: payload.type,
                              ts: payload.ts,
                              nonce: payload.nonce,
                              v: payload.v,
                              sig: payload.sig,
                              showLoading: false,
                            );
                            if (context.mounted) {
                              Navigator.of(context).pop();
                            }
                            if (mounted) {
                              Get.snackbar('Success', '登录确认成功');
                              Get.back();
                            }
                          } catch (error) {
                            if (mounted) {
                              Get.snackbar('Error', error.toString());
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: const Color(0xFFE45B3A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text('确认登录'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scannerController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_scannerController.value.hasCameraPermission) {
      return;
    }
    switch (state) {
      case AppLifecycleState.resumed:
        _scannerController.start();
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        _scannerController.stop();
    }
  }

  Future<void> _handleCapture(BarcodeCapture capture) async {
    if (_handlingResult) {
      return;
    }
    final String? value = capture.barcodes
        .map((barcode) => barcode.rawValue)
        .firstWhere(
          (value) => value != null && value.trim().isNotEmpty,
          orElse: () => null,
        );
    if (value == null) {
      return;
    }

    _handlingResult = true;
    _lastScannedValue = value;
    await _scannerController.stop();
    if (!mounted) {
      return;
    }

    final loginPayload = _parseQrLoginPayload(value);
    if (loginPayload != null) {
      await _handleQrLoginFlow(loginPayload);
      _handlingResult = false;
      if (mounted) {
        await _scannerController.start();
        setState(() {});
      }
      return;
    }

    await AppBottomSheet.show<void>(
      context: context,
      backgroundColor: Colors.transparent,
      padBottomSafeArea: false,
      builder: (context) {
        return AppBottomSheet.floatingCard(
          context: context,
          backgroundColor: AppColor.surface,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '扫描结果',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColor.surfaceMuted,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      height: 20 / 14,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: value));
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          side: BorderSide(color: AppColor.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text('复制'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: const Color(0xFFE45B3A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text('继续扫描'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    _handlingResult = false;
    if (mounted) {
      await _scannerController.start();
      setState(() {});
    }
  }

  Future<void> _pickFromAlbum() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
    );
    if (image == null) {
      return;
    }

    final BarcodeCapture? result = await _scannerController.analyzeImage(
      image.path,
    );
    if (!mounted) {
      return;
    }
    if (result == null || result.barcodes.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('未识别到二维码，请换一张图片试试')));
      return;
    }
    await _handleCapture(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: _scannerController,
              fit: BoxFit.cover,
              onDetect: _handleCapture,
              errorBuilder: (context, error) {
                return Container(
                  color: Colors.black,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Unable to open camera: ${error.errorDetails?.message ?? 'Please check camera permissions'}',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                );
              },
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double width = constraints.maxWidth;
                  final double scale = width / 375;
                  double s(double value) => value * scale;
                  final double scanSize = width - 123;
                  final double scanLeft = (width - scanSize) / 2;
                  const double scanTop = 224;
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _ScanMaskPainter(
                              scanRect: Rect.fromLTWH(
                                scanLeft,
                                scanTop,
                                scanSize,
                                scanSize,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        top: 12,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: Get.back,
                          child: const AppBackIcon(color: Colors.white),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: s(14),
                        child: Center(
                          child: Text(
                            'Scan QR Code',
                            style: MinePageStyles.pageTitle(
                              scale,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: scanLeft,
                        top: scanTop,
                        child: _ScanFrame(size: scanSize),
                      ),
                      Positioned(
                        left: 50,
                        bottom: 98,
                        child: _ScanActionButton(
                          onTap: () {
                            Get.to(() => const MyQrCodePage());
                          },
                          icon: SvgPicture.asset(
                            'assets/images/mine_qr_code_button.svg',
                            width: 50,
                            height: 50,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 50,
                        bottom: 98,
                        child: _ScanActionButton(
                          onTap: _pickFromAlbum,
                          icon: SvgPicture.asset(
                            'assets/images/mine_qr_album_icon.svg',
                            width: 50,
                            height: 50,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      if (_lastScannedValue != null)
                        Positioned(
                          left: 24,
                          right: 24,
                          bottom: 176,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.38),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              _lastScannedValue!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanActionButton extends StatelessWidget {
  const _ScanActionButton({required this.onTap, required this.icon});

  final VoidCallback onTap;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(width: 50, height: 50, child: icon),
    );
  }
}

class _QrLoginPayload {
  const _QrLoginPayload({
    required this.sceneId,
    required this.type,
    required this.ts,
    required this.nonce,
    required this.v,
    required this.sig,
    required this.rawValue,
  });

  final String sceneId;
  final String type;
  final String ts;
  final String nonce;
  final String v;
  final String sig;
  final String rawValue;
}

class _ScanMaskPainter extends CustomPainter {
  const _ScanMaskPainter({required this.scanRect});

  final Rect scanRect;

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPath = Path()..addRect(Offset.zero & size);
    final holePath = Path()
      ..addRRect(RRect.fromRectAndRadius(scanRect, const Radius.circular(6)));
    final path = Path.combine(PathOperation.difference, overlayPath, holePath);
    canvas.drawPath(
      path,
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );
  }

  @override
  bool shouldRepaint(covariant _ScanMaskPainter oldDelegate) {
    return oldDelegate.scanRect != scanRect;
  }
}

class _ScanFrame extends StatelessWidget {
  const _ScanFrame({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    const double cornerLength = 29;
    const double stroke = 4;

    Widget corner({
      required Alignment alignment,
      required BorderRadius radius,
      required bool top,
      required bool left,
    }) {
      return Align(
        alignment: alignment,
        child: SizedBox(
          width: cornerLength,
          height: cornerLength,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border(
                top: top
                    ? BorderSide(color: Colors.white, width: stroke)
                    : BorderSide.none,
                left: left
                    ? BorderSide(color: Colors.white, width: stroke)
                    : BorderSide.none,
                right: !left
                    ? BorderSide(color: Colors.white, width: stroke)
                    : BorderSide.none,
                bottom: !top
                    ? BorderSide(color: Colors.white, width: stroke)
                    : BorderSide.none,
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          corner(
            alignment: Alignment.topLeft,
            radius: const BorderRadius.only(topLeft: Radius.circular(6)),
            top: true,
            left: true,
          ),
          corner(
            alignment: Alignment.topRight,
            radius: const BorderRadius.only(topRight: Radius.circular(6)),
            top: true,
            left: false,
          ),
          corner(
            alignment: Alignment.bottomLeft,
            radius: const BorderRadius.only(bottomLeft: Radius.circular(6)),
            top: false,
            left: true,
          ),
          corner(
            alignment: Alignment.bottomRight,
            radius: const BorderRadius.only(bottomRight: Radius.circular(6)),
            top: false,
            left: false,
          ),
        ],
      ),
    );
  }
}
