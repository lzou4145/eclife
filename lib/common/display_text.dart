/// 清洗接口文本，避免非法 UTF-16（孤立 surrogate）导致 [Text] 布局崩溃。
String displayText(String? value, {String fallback = ''}) {
  if (value == null || value.isEmpty) return fallback;
  final units = value.codeUnits;
  if (units.isEmpty) return fallback;

  final buffer = StringBuffer();
  for (var i = 0; i < units.length; i++) {
    final unit = units[i];
    if (unit >= 0xD800 && unit <= 0xDBFF) {
      if (i + 1 < units.length) {
        final next = units[i + 1];
        if (next >= 0xDC00 && next <= 0xDFFF) {
          buffer.writeCharCode(unit);
          buffer.writeCharCode(next);
          i++;
          continue;
        }
      }
      buffer.write('\uFFFD');
    } else if (unit >= 0xDC00 && unit <= 0xDFFF) {
      buffer.write('\uFFFD');
    } else {
      buffer.writeCharCode(unit);
    }
  }
  return buffer.toString();
}

/// 将多个字段用 [separator] 拼接；null / 空串 / 仅空白 不参与。
String joinNonEmpty(
  Iterable<String?> parts, {
  String separator = ', ',
}) {
  final list = <String>[];
  for (final part in parts) {
    final text = part?.trim();
    if (text != null && text.isNotEmpty) {
      list.add(text);
    }
  }
  return list.join(separator);
}
