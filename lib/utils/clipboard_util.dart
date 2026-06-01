import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

enum ClipboardCopyResult {
  success,
  empty,
  failed,
}

/// 剪贴板写入工具：复制分享链接等文本。
class ClipboardUtil {
  ClipboardUtil._();

  static Future<ClipboardCopyResult> copyText(
    String text, {
    BuildContext? context,
  }) async {
    final value = text.trim();
    if (value.isEmpty) {
      return ClipboardCopyResult.empty;
    }

    try {
      await Clipboard.setData(ClipboardData(text: value));
      return ClipboardCopyResult.success;
    } on PlatformException {
      if (context != null && context.mounted) {
        await _promptOpenSettings(context);
      }
      return ClipboardCopyResult.failed;
    } catch (_) {
      return ClipboardCopyResult.failed;
    }
  }

  static Future<void> _promptOpenSettings(
    BuildContext context, {
    String message =
        'Unable to copy to clipboard. Please check app permissions in Settings.',
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                openAppSettings();
              },
              child: const Text('Settings'),
            ),
          ],
        );
      },
    );
  }
}
