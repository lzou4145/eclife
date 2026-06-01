import 'package:eclife/common/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_svg/flutter_svg.dart';

final _exists = <String, bool>{};

Future<bool> _assetExists(String path) async {
  final c = _exists[path];
  if (c != null) return c;
  try {
    await rootBundle.load(path);
    return _exists[path] = true;
  } catch (_) {
    return _exists[path] = false;
  }
}

Future<String> _resolve(String name, bool dark) async {
  const p = 'assets/images/';
  if (!name.contains('.')) {
    final light = '$name.png', darkName = '$name@dark.png';
    return dark && await _assetExists('$p$darkName') ? darkName : light;
  }
  final parts = name.split('.');
  final ext = parts.last;
  final base = parts.sublist(0, parts.length - 1).join('.');
  final light = '$base.$ext', darkName = '$base@dark.$ext';
  return dark && await _assetExists('$p$darkName') ? darkName : light;
}

class VLDImage extends StatefulWidget {
  final String name;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Color? color;
  final void Function()? onTap;

  const VLDImage(
    this.name, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.color,
    this.onTap,
  });

  @override
  State<VLDImage> createState() => _VLDImageState();
}

class _VLDImageState extends State<VLDImage> {
  Future<String>? _future;
  String? _key;

  void _sync() {
    final dark = AppColor.isDark();
    final k = '${widget.name}|$dark';
    if (_key == k) return;
    _key = k;
    _future = _resolve(widget.name, dark);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant VLDImage old) {
    super.didUpdateWidget(old);
    // AppColor 非 InheritedWidget，换肤后依赖父级 rebuild 触发；name 不变时也要再 _sync
    _sync();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _future,
      builder: (_, s) {
        final file = s.data ??
            (widget.name.contains('.') ? widget.name : '${widget.name}.png');
        // print('file: $file');
        final path = 'assets/images/$file';
        final svg = file.toLowerCase().endsWith('.svg');
        Widget w = svg
            ? SvgPicture.asset(
                path,
                width: widget.width,
                height: widget.height,
                fit: widget.fit,
                colorFilter: widget.color == null
                    ? null
                    : ColorFilter.mode(widget.color!, BlendMode.srcIn),
              )
            : Image.asset(
                path,
                width: widget.width,
                height: widget.height,
                fit: widget.fit,
                color: widget.color,
              );
        if (widget.onTap != null) {
          w = GestureDetector(onTap: widget.onTap, child: w);
        }
        return w;
      },
    );
  }
}
