import 'package:eclife/common/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';

class WriteReviewPage extends StatefulWidget {
  final String orderNumber;
  final String orderItemId;

  const WriteReviewPage({
    super.key,
    required this.orderNumber,
    required this.orderItemId,
  });

  @override
  State<WriteReviewPage> createState() => _WriteReviewPageState();
}

class _WriteReviewPageState extends State<WriteReviewPage> {
  final TextEditingController _controller = TextEditingController();
  int _rating = 0;
  bool _submitting = false;

  bool get _canSubmit =>
      _rating > 0 && _controller.text.trim().isNotEmpty && !_submitting;

  void _handleTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.surfaceMuted,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double scale = width / 375;
            double s(double value) => value * scale;
            final double bottomInset =
                MediaQuery.paddingOf(context).bottom +
                MediaQuery.viewInsetsOf(context).bottom;
            final double footerHeight = s(88) + bottomInset;

            return Stack(
              children: [
                Positioned.fill(child: Container(color: AppColor.surfaceMuted)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MinePageHeader(
                      title: 'Write Review',
                      scale: scale,
                      backgroundColor: AppColor.surface,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.only(bottom: footerHeight + s(20)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: s(144)),
                      Center(
                        child: Column(
                          children: [
                            Text(
                              'How was your experience?',
                              style: TextStyle(
                                fontSize: s(18),
                                height: 28 / 18,
                                fontWeight: FontWeight.w700,
                                color: AppColor.textPrimary,
                              ),
                            ),
                            SizedBox(height: s(18)),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(5, (index) {
                                final bool selected = index < _rating;
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _rating = index + 1;
                                    });
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: s(3.5),
                                    ),
                                    child: ColorFiltered(
                                      colorFilter: ColorFilter.mode(
                                        selected
                                            ? const Color(0xFFF59E0B)
                                            : AppColor.divider,
                                        BlendMode.srcIn,
                                      ),
                                      child: SvgPicture.asset(
                                        'assets/images/review_star_1.svg',
                                        width: s(22),
                                        height: s(22),
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: s(20)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: s(24)),
                        child: Text(
                          'Your Review',
                          style: TextStyle(
                            fontSize: s(14),
                            height: 20 / 14,
                            fontWeight: FontWeight.w700,
                            color: AppColor.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(height: s(12)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: s(24)),
                        child: Container(
                          height: s(160),
                          decoration: BoxDecoration(
                            color: AppColor.pageBackground,
                            borderRadius: BorderRadius.circular(s(16)),
                          ),
                          child: TextField(
                            controller: _controller,
                            maxLines: null,
                            expands: true,
                            style: TextStyle(
                              fontSize: s(16),
                              height: 26 / 16,
                              color: AppColor.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Tell us what you liked or disliked...',
                              hintStyle: TextStyle(
                                fontSize: s(16),
                                height: 26 / 16,
                                color: AppColor.textMuted,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.all(s(16)),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: s(40)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: s(24)),
                        child: Row(
                          children: [
                            Text(
                              'Add Photos',
                              style: TextStyle(
                                fontSize: s(14),
                                height: 20 / 14,
                                fontWeight: FontWeight.w700,
                                color: AppColor.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '0/5',
                              style: TextStyle(
                                fontSize: s(12),
                                height: 16 / 12,
                                fontWeight: FontWeight.w400,
                                color: AppColor.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: s(12)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: s(24)),
                        child: Container(
                          width: s(68),
                          height: s(68),
                          decoration: BoxDecoration(
                            color: AppColor.surfaceMuted,
                            borderRadius: BorderRadius.circular(s(14)),
                            border: Border.all(color: AppColor.border),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.asset(
                                'assets/images/review_add_photo.svg',
                                width: s(24),
                                height: s(24),
                                fit: BoxFit.contain,
                              ),
                              SizedBox(height: s(4)),
                              Text(
                                'ADD',
                                style: TextStyle(
                                  fontSize: s(10),
                                  height: 15 / 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.primary,
                                  letterSpacing: 0.25 * scale,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    color: AppColor.surface,
                    padding: EdgeInsets.fromLTRB(
                      s(16),
                      s(16),
                      s(16),
                      bottomInset + s(16),
                    ),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _canSubmit ? _submit : null,
                      child: Container(
                        height: s(56),
                        decoration: BoxDecoration(
                          color: _canSubmit
                              ? const Color(0xFFE45B3A)
                              : AppColor.border,
                          borderRadius: BorderRadius.circular(s(14)),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _submitting ? 'Submitting...' : 'Submit Review',
                          style: TextStyle(
                            fontSize: s(16),
                            height: 24 / 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() {
      _submitting = true;
    });
    try {
      await MineApiService.instance.submitReview(
        orderNumber: widget.orderNumber,
        orderItemId: widget.orderItemId,
        score: _rating,
        content: _controller.text.trim(),
      );
      if (!mounted) return;
      Get.back(result: true);
    } catch (error) {
      logMineError(error);
      if (mounted) {
        Get.snackbar('Error', error.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }
}
