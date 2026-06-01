import 'dart:async';

import 'package:flutter/material.dart';

class EdgeSwipeBackWrapper extends StatefulWidget {
  const EdgeSwipeBackWrapper({
    super.key,
    required this.child,
    required this.onBackRequested,
    this.edgeWidth = 24,
    this.triggerDistance = 80,
    this.excludeBottomHeight = 0,
  });

  final Widget child;
  final FutureOr<void> Function() onBackRequested;
  final double edgeWidth;
  final double triggerDistance;
  final double excludeBottomHeight;

  @override
  State<EdgeSwipeBackWrapper> createState() => _EdgeSwipeBackWrapperState();
}

class _EdgeSwipeBackWrapperState extends State<EdgeSwipeBackWrapper> {
  bool _tracking = false;
  bool _handling = false;
  double _distance = 0;

  void _reset() {
    if (!_tracking && _distance == 0) return;
    setState(() {
      _tracking = false;
      _distance = 0;
    });
  }

  Future<void> _triggerBack() async {
    if (_handling) return;
    _handling = true;
    try {
      await widget.onBackRequested();
    } finally {
      if (mounted) {
        _handling = false;
        _reset();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        Positioned(
          left: 0,
          top: 0,
          bottom: widget.excludeBottomHeight,
          width: widget.edgeWidth,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: (details) {
              if (details.globalPosition.dx > widget.edgeWidth) return;
              setState(() {
                _tracking = true;
                _distance = 0;
              });
            },
            onHorizontalDragUpdate: (details) {
              if (!_tracking) return;
              final delta = details.primaryDelta ?? 0;
              if (delta > 0) {
                _distance += delta;
              }
            },
            onHorizontalDragEnd: (details) {
              if (!_tracking) return;
              final velocity = details.velocity.pixelsPerSecond.dx;
              if (_distance >= widget.triggerDistance || velocity > 600) {
                unawaited(_triggerBack());
              } else {
                _reset();
              }
            },
            onHorizontalDragCancel: _reset,
          ),
        ),
      ],
    );
  }
}
