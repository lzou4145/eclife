import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:photo_view/photo_view.dart';

/// 全屏图片查看：左右滑动切换，上下拖拽返回；网络图走缓存，其它按资源或本地文件。
class ImageViewerPage extends StatefulWidget {
  const ImageViewerPage({
    super.key,
    required this.images,
    this.initialIndex = 0,
  });

  final List<String> images;
  final int initialIndex;

  /// 与 [ForumImageViewerPage] 一致：用 [showGeneralDialog] + 不透明 barrier，
  /// 内容层透明，避免 Get 路由过渡与底层页面叠影。
  static Future<void> open({
    required BuildContext context,
    required List<String> images,
    int initialIndex = 0,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'ImageViewer',
      barrierColor: Colors.black,
      transitionDuration: Duration.zero,
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          child,
      pageBuilder: (context, animation, secondaryAnimation) {
        return ImageViewerPage(images: images, initialIndex: initialIndex);
      },
    );
  }

  @override
  State<ImageViewerPage> createState() => _ImageViewerPageState();
}

class _ImageViewerPageState extends State<ImageViewerPage> {
  static const double _dismissDragThreshold = 72;

  late final PageController _pageController;
  late final PhotoViewScaleStateController _scaleStateController =
      PhotoViewScaleStateController();
  late final int _initialPage;
  late int _currentIndex;
  bool _closing = false;
  Offset _dragOffset = Offset.zero;
  Offset? _dragStartPosition;
  bool _dismissDragActive = false;
  int _activePointerCount = 0;
  bool _suppressTapClose = false;
  bool _hadMultiTouchThisGesture = false;

  void _scheduleResetTapCloseSuppression() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _activePointerCount > 0) return;
      _suppressTapClose = false;
      _hadMultiTouchThisGesture = false;
    });
  }

  void _closeViewer() {
    if (_closing || !mounted) return;
    setState(() => _closing = true);
    Navigator.of(context).pop();
  }

  bool get _canDragToDismiss =>
      _scaleStateController.scaleState == PhotoViewScaleState.initial;

  void _resetDismissDrag() {
    _dismissDragActive = false;
    _dragOffset = Offset.zero;
    _dragStartPosition = null;
  }

  void _handleDismissPointerDown(PointerDownEvent event) {
    _activePointerCount++;
    if (_activePointerCount > 1) {
      _hadMultiTouchThisGesture = true;
      _suppressTapClose = true;
    }
    if (!_canDragToDismiss) return;
    _dragStartPosition = event.position;
  }

  void _handleDismissPointerMove(PointerMoveEvent event) {
    if (!_canDragToDismiss || _dragStartPosition == null) return;
    final delta = event.position - _dragStartPosition!;
    if (!_dismissDragActive) {
      if (delta.distance < 8) return;
      // 仅垂直方向触发关闭，水平滑动留给 PageView 切图。
      if (delta.dy.abs() <= delta.dx.abs()) return;
      _dismissDragActive = true;
    }
    setState(() {
      _dragOffset = Offset(0, delta.dy);
    });
  }

  void _handleDismissPointerUp(PointerUpEvent event) {
    if (_activePointerCount > 0) {
      _activePointerCount--;
    }
    if (_activePointerCount == 0 && _suppressTapClose) {
      _scheduleResetTapCloseSuppression();
    }
    if (!_dismissDragActive) {
      _dragStartPosition = null;
      return;
    }
    if (_dragOffset.dy.abs() >= _dismissDragThreshold) {
      _closeViewer();
      return;
    }
    setState(_resetDismissDrag);
  }

  void _handleDismissPointerCancel(PointerCancelEvent event) {
    if (_activePointerCount > 0) {
      _activePointerCount--;
    }
    if (_activePointerCount == 0 && _suppressTapClose) {
      _scheduleResetTapCloseSuppression();
    }
    if (_dismissDragActive) {
      setState(_resetDismissDrag);
    } else {
      _dragStartPosition = null;
    }
  }

  void _handlePhotoTapUp(
    BuildContext context,
    TapUpDetails details,
    PhotoViewControllerValue controllerValue,
  ) {
    if (_suppressTapClose || _activePointerCount > 0) return;
    _closeViewer();
  }

  void _handlePhotoScaleEnd(
    BuildContext context,
    ScaleEndDetails details,
    PhotoViewControllerValue controllerValue,
  ) {
    if (!_hadMultiTouchThisGesture) return;
    _suppressTapClose = true;
    _scheduleResetTapCloseSuppression();
  }

  static ImageProvider _imageProvider(String raw) {
    final s = raw.trim();
    final lower = s.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return CachedNetworkImageProvider(s);
    }
    return AssetImage(s);
  }

  @override
  void initState() {
    super.initState();
    final n = widget.images.length;
    _initialPage = n == 0 ? 0 : widget.initialIndex.clamp(0, n - 1);
    _currentIndex = _initialPage;
    _pageController = PageController(initialPage: _initialPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scaleStateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_closing) {
      return const Material(color: Colors.black, child: SizedBox.expand());
    }

    final viewportSize = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final dragProgress = (_dragOffset.dy.abs() / 280).clamp(0.0, 1.0);
    final backdropOpacity = (1.0 - dragProgress * 0.85).clamp(0.15, 1.0);

    return Material(
      color: Colors.black.withValues(alpha: backdropOpacity),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.images.isEmpty)
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _closeViewer,
              child: const SizedBox.expand(),
            )
          else
            Listener(
              onPointerDown: _handleDismissPointerDown,
              onPointerMove: _handleDismissPointerMove,
              onPointerUp: _handleDismissPointerUp,
              onPointerCancel: _handleDismissPointerCancel,
              child: Transform.translate(
                offset: _dragOffset,
                child: AbsorbPointer(
                  absorbing: _dismissDragActive,
                  child: SizedBox(
                    width: viewportSize.width,
                    height: viewportSize.height,
                    child: PageView.builder(
                      controller: _pageController,
                      physics: _dismissDragActive
                          ? const NeverScrollableScrollPhysics()
                          : const PageScrollPhysics(),
                      onPageChanged: (index) {
                        setState(() {
                          _currentIndex = index;
                          _resetDismissDrag();
                        });
                      },
                      itemCount: widget.images.length,
                      itemBuilder: (context, index) {
                        return PhotoView(
                          imageProvider: _imageProvider(widget.images[index]),
                          scaleStateController: index == _currentIndex
                              ? _scaleStateController
                              : null,
                          customSize: viewportSize,
                          initialScale: PhotoViewComputedScale.contained,
                          minScale: PhotoViewComputedScale.contained,
                          maxScale: PhotoViewComputedScale.covered * 2.5,
                          basePosition: Alignment.center,
                          backgroundDecoration: const BoxDecoration(
                            color: Colors.black,
                          ),
                          filterQuality: FilterQuality.high,
                          onTapUp: _handlePhotoTapUp,
                          onScaleEnd: _handlePhotoScaleEnd,
                          errorBuilder: (context, error, stackTrace) =>
                              const Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: Colors.white54,
                              size: 48,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          if (widget.images.length > 1)
            Positioned(
              top: topInset + 12,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${_currentIndex + 1}/${widget.images.length}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            top: topInset + 4,
            left: 4,
            child: _backButton(context),
          ),
        ],
      ),
    );
  }

  Widget _backButton(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _closeViewer,
        child: const SizedBox(
          width: 36,
          height: 36,
          child: const AppBackIcon(color: Colors.white, size: 22),
        ),
      ),
    );
  }
}
