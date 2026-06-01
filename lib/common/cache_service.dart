import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:path_provider/path_provider.dart';

class CacheService {
  CacheService._();

  static Future<int> calculateAppCacheBytes() async {
    final tempDir = await getTemporaryDirectory();
    return _directorySize(tempDir);
  }

  static Future<int> clearAppCache() async {
    final before = await calculateAppCacheBytes();

    try {
      final tempDir = await getTemporaryDirectory();
      if (await tempDir.exists()) {
        await _clearDirectory(tempDir);
      }
    } catch (_) {
      // Ignore temp clear failures and continue clearing image/network caches.
    }

    try {
      imageCache.clear();
      imageCache.clearLiveImages();
    } catch (_) {
      // Ignore in case image cache is unavailable.
    }

    final after = await calculateAppCacheBytes();
    return before > after ? before - after : before;
  }

  static Future<void> _clearDirectory(Directory directory) async {
    final entities = directory.listSync(recursive: false, followLinks: false);
    for (final entity in entities) {
      try {
        if (entity is File) {
          await entity.delete();
        } else if (entity is Directory) {
          await entity.delete(recursive: true);
        } else if (entity is Link) {
          await entity.delete();
        }
      } catch (_) {
        // Ignore files currently in use.
      }
    }
  }

  static Future<int> _directorySize(Directory directory) async {
    if (!await directory.exists()) return 0;
    int total = 0;
    try {
      await for (final entity in directory.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          try {
            total += await entity.length();
          } catch (_) {
            // Ignore unreadable files.
          }
        }
      }
    } catch (_) {
      return total;
    }
    return total;
  }

  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 MB';
    const units = ['B', 'KB', 'MB', 'GB'];
    double value = bytes.toDouble();
    int unitIndex = 0;
    while (value >= 1024 && unitIndex < units.length - 1) {
      value /= 1024;
      unitIndex++;
    }
    final digits = unitIndex >= 2 ? 1 : 0;
    return '${value.toStringAsFixed(digits)} ${units[unitIndex]}';
  }
}
