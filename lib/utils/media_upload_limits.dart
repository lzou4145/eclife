import 'dart:io';

import 'package:video_player/video_player.dart';

/// 发帖 / 创建 Idea 等媒体上传限制。
class MediaUploadLimits {
  MediaUploadLimits._();

  static const int maxImageBytes = 10 * 1024 * 1024;
  static const int maxVideoBytes = 100 * 1024 * 1024;
  static const Duration maxVideoDuration = Duration(minutes: 5);

  static const String imageTooLargeMessage =
      'Each image must be smaller than 10 MB.';
  static const String videoTooLargeMessage =
      'Video must be smaller than 100 MB.';
  static const String videoTooLongMessage =
      'Video must be shorter than 5 minutes.';

  static Future<int?> _fileSizeInBytes(String path) async {
    final file = File(path);
    if (!await file.exists()) return null;
    return file.length();
  }

  static Future<String?> validateImagePath(String path) async {
    final size = await _fileSizeInBytes(path);
    if (size == null) {
      return 'Image file not found.';
    }
    if (size >= maxImageBytes) {
      return imageTooLargeMessage;
    }
    return null;
  }

  static Future<String?> validateVideoPath(String path) async {
    final size = await _fileSizeInBytes(path);
    if (size == null) {
      return 'Video file not found.';
    }
    if (size >= maxVideoBytes) {
      return videoTooLargeMessage;
    }

    VideoPlayerController? controller;
    try {
      controller = VideoPlayerController.file(File(path));
      await controller.initialize();
      if (controller.value.duration >= maxVideoDuration) {
        return videoTooLongMessage;
      }
    } finally {
      await controller?.dispose();
    }
    return null;
  }

  static Future<List<String>> filterValidImagePaths(
    Iterable<String> paths, {
    void Function(String message)? onRejected,
  }) async {
    final valid = <String>[];
    var rejected = 0;
    for (final path in paths) {
      final error = await validateImagePath(path);
      if (error == null) {
        valid.add(path);
      } else {
        rejected++;
      }
    }
    if (rejected > 0) {
      onRejected?.call(
        rejected == 1
            ? '1 image exceeded 10 MB and was skipped.'
            : '$rejected images exceeded 10 MB and were skipped.',
      );
    }
    return valid;
  }
}
