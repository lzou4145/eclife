import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Figma「无图发帖」封面四种风格（180×241），发布时随机其一。
enum ForumTextCoverStyle {
  greenBlob,
  lavenderNoise,
  parchment,
  icyCaps,
}

class ForumTextCoverGenerator {
  ForumTextCoverGenerator._();

  /// 复用 RNG，避免连续发帖时 `Random()` 因毫秒级种子相同而抽到同一风格。
  static final math.Random _styleRandom = math.Random();

  static const Color _greenBlobCenter = Color(0xFFEAF6DF);
  static const Color _greenBlobEdge = Color(0xFFC8F0B9);
  static const Color _parchmentBase = Color(0xFFF0E0C5);
  static const Color _icyCapsBase = Color(0xFFB8E4F2);

  static const double designWidth = 180;
  static const double designHeight = 241;
  static const double outputWidth = 1080;
  static const double outputHeight = 1448;

  static double get _scale => outputWidth / designWidth;

  static Future<Uint8List> generatePngBytes(String rawText) async {
    final text = _normalizeText(rawText);
    final style = ForumTextCoverStyle
        .values[_styleRandom.nextInt(ForumTextCoverStyle.values.length)];
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, outputWidth, outputHeight),
    );

    switch (style) {
      case ForumTextCoverStyle.greenBlob:
        await _paintGreenBlobStyle(canvas, text);
      case ForumTextCoverStyle.lavenderNoise:
        await _paintLavenderNoiseStyle(canvas, text);
      case ForumTextCoverStyle.parchment:
        await _paintParchmentStyle(canvas, text);
      case ForumTextCoverStyle.icyCaps:
        _paintIcyCapsStyle(canvas, text);
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      outputWidth.toInt(),
      outputHeight.toInt(),
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) {
      throw StateError('Failed to encode text cover image.');
    }
    return byteData.buffer.asUint8List();
  }

  static String _normalizeText(String rawText) {
    final normalized = rawText
        .trim()
        .replaceAll('\n', ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
    return normalized.isEmpty ? 'EClife Post' : normalized;
  }

  static Future<void> _paintGreenBlobStyle(Canvas canvas, String text) async {
    final rect = Rect.fromLTWH(0, 0, outputWidth, outputHeight);
    final center = Offset(rect.width / 2, rect.height * 0.532);
    final radius = rect.width * 0.55;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          const [_greenBlobCenter, _greenBlobEdge],
          [0, 0.95311],
        ),
    );

    await _paintSvgAsset(
      canvas,
      'assets/images/forum/text_cover/style1_frame.svg',
      Rect.fromLTWH(8 * _scale, 13 * _scale, 162 * _scale, 214 * _scale),
    );

    _paintBodyText(
      canvas,
      text,
      left: 18 * _scale,
      top: 22 * _scale,
      maxWidth: 145 * _scale,
      style: const TextStyle(
        fontSize: 24,
        height: 1,
        fontWeight: FontWeight.w900,
        color: Color(0xFF333333),
      ),
    );
  }

  static Future<void> _paintLavenderNoiseStyle(
    Canvas canvas,
    String text,
  ) async {
    final rect = Rect.fromLTWH(0, 0, outputWidth, outputHeight);
    canvas.drawRect(rect, Paint()..color = const Color(0xFFF2E5FF));

    final noise = await _loadUiImage(
      'assets/images/forum/text_cover/style2_noise.png',
    );
    _paintImageCover(
      canvas,
      noise,
      rect,
      opacity: 0.3,
    );
    noise.dispose();

    _paintBodyText(
      canvas,
      text,
      left: 17 * _scale,
      top: 22 * _scale,
      maxWidth: 145 * _scale,
      style: const TextStyle(
        fontSize: 24,
        height: 1,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.96,
        color: Color(0xFF333333),
      ),
    );
  }

  static Future<void> _paintParchmentStyle(Canvas canvas, String text) async {
    final rect = Rect.fromLTWH(0, 0, outputWidth, outputHeight);
    canvas.drawRect(rect, Paint()..color = _parchmentBase);
    final paper = await _loadUiImage(
      'assets/images/forum/text_cover/style3_paper.png',
    );
    _paintImageCover(canvas, paper, rect);
    paper.dispose();

    _paintBodyText(
      canvas,
      text,
      left: 17 * _scale,
      top: 22 * _scale,
      maxWidth: 145 * _scale,
      style: const TextStyle(
        fontSize: 24,
        height: 1,
        fontWeight: FontWeight.w600,
        fontStyle: FontStyle.normal,
        fontFamily: 'serif',
        color: Color(0xFF333333),
      ),
    );
  }

  static void _paintIcyCapsStyle(Canvas canvas, String text) {
    final rect = Rect.fromLTWH(0, 0, outputWidth, outputHeight);
    canvas.drawRect(rect, Paint()..color = _icyCapsBase);

    final display = text.toUpperCase();
    final style = TextStyle(
      fontSize: 24 * _scale,
      height: 1,
      letterSpacing: 0.96 * _scale,
      fontFamily: 'serif',
      color: const Color(0xFF333333),
    );
    final painter = TextPainter(
      text: TextSpan(text: display, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 8,
      ellipsis: '...',
    )..layout(maxWidth: 145 * _scale);
    painter.paint(
      canvas,
      Offset(17 * _scale, 22 * _scale),
    );
  }

  static void _paintBodyText(
    Canvas canvas,
    String text, {
    required double left,
    required double top,
    required double maxWidth,
    required TextStyle style,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(fontSize: style.fontSize! * _scale),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 8,
      ellipsis: '...',
    )..layout(maxWidth: maxWidth);
    painter.paint(canvas, Offset(left, top));
  }

  static Future<void> _paintSvgAsset(
    Canvas canvas,
    String asset,
    Rect dest,
  ) async {
    final pictureInfo = await vg.loadPicture(SvgAssetLoader(asset), null);
    final picture = pictureInfo.picture;
    final scaleX = dest.width / pictureInfo.size.width;
    final scaleY = dest.height / pictureInfo.size.height;
    canvas.save();
    canvas.translate(dest.left, dest.top);
    canvas.scale(scaleX, scaleY);
    canvas.drawPicture(picture);
    canvas.restore();
    picture.dispose();
  }

  /// 等比裁剪铺满，避免旋转/拉伸后在上下或左右露出色边。
  static void _paintImageCover(
    Canvas canvas,
    ui.Image image,
    Rect dest, {
    double opacity = 1,
  }) {
    final imageAspect = image.width / image.height;
    final destAspect = dest.width / dest.height;
    final Rect srcRect;
    if (imageAspect > destAspect) {
      final srcWidth = image.height * destAspect;
      final srcLeft = (image.width - srcWidth) / 2;
      srcRect = Rect.fromLTWH(srcLeft, 0, srcWidth, image.height.toDouble());
    } else {
      final srcHeight = image.width / destAspect;
      final srcTop = (image.height - srcHeight) / 2;
      srcRect = Rect.fromLTWH(0, srcTop, image.width.toDouble(), srcHeight);
    }
    canvas.drawImageRect(
      image,
      srcRect,
      dest,
      Paint()..color = Colors.white.withValues(alpha: opacity),
    );
  }

  static Future<ui.Image> _loadUiImage(String asset) async {
    final data = await rootBundle.load(asset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    return frame.image;
  }
}
