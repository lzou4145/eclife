import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/pages/solution/model/SolutionDetailResp.dart';
import 'package:flutter/material.dart';

class SolutionDetailItem extends StatelessWidget {
  final SolutionDetail? solutionDetail;
  final VoidCallback? onTap;

  const SolutionDetailItem({super.key, this.solutionDetail, this.onTap});

  static String _orEmpty(String? value) {
    final s = value?.trim();
    if (s == null || s.isEmpty || s == 'null') return '';
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final detail = solutionDetail;
    // 详情未返回前 id 为空，避免 name/description/publishTime 显示 "null"
    if (detail == null || _orEmpty(detail.id).isEmpty) {
      return const SizedBox.shrink();
    }

    final name = _orEmpty(detail.name);
    final description = _orEmpty(detail.description);
    final publishTime = _orEmpty(detail.publishTime);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColor.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          H(12),
          Text(
            description,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColor.textPrimary,
              height: 1.5,
            ),
            maxLines: 6,
            overflow: TextOverflow.ellipsis,
          ),
          H(12),
          Text(
            publishTime,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColor.textSecondary,
            ),
          ),
          H(12),
        ],
      ),
    );
  }
}
