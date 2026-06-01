import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/help_center_detail_page.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  static Color get _pageBackgroundColor => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _titleColor => AppColor.color333333;
  static Color get _inactiveTabColor => AppColor.colorAAAAAA;
  static const Color _accentColor = Color(0xFFE45B3A);

  List<HelpCategory> _categories = const [];
  List<HelpQuestion> _questions = const [];
  String? _selectedCategoryId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final categories = await MineApiService.instance.fetchHelpCategories(showLoading: false);
      final firstId = categories.isNotEmpty ? categories.first.id : null;
      final questions = firstId == null
          ? const <HelpQuestion>[]
          : await MineApiService.instance.fetchHelpQuestions(firstId, showLoading: false);
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _selectedCategoryId = firstId;
        _questions = questions;
        _loading = false;
      });
    } catch (error) {
      logMineError(error);
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _selectCategory(String id) async {
    setState(() {
      _selectedCategoryId = id;
      _loading = true;
      _error = null;
    });
    try {
      final questions = await MineApiService.instance.fetchHelpQuestions(id, showLoading: false);
      if (!mounted) return;
      setState(() {
        _questions = questions;
        _loading = false;
      });
    } catch (error) {
      logMineError(error);
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _openQuestion(HelpQuestion question) async {
    try {
      final detail = await MineApiService.instance.fetchHelpQuestionDetail(
        question.id,
      );
      if (!mounted) return;
      Get.to(
        () => HelpCenterDetailPage(
          title: detail.question,
          content: detail.answerText.isEmpty
              ? 'No details yet.'
              : detail.answerText,
        ),
      );
    } catch (error) {
      logMineError(error);
      Get.snackbar('Error', error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackgroundColor,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final scale = width / 375;
            double s(double value) => value * scale;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MinePageHeader(
                  title: 'Help Center',
                  scale: scale,
                  backgroundColor: _surfaceColor,
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadCategories,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(s(12), s(14), s(12), s(12)),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _surfaceColor,
                          borderRadius: BorderRadius.circular(s(12)),
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              height: s(40),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                padding: EdgeInsets.fromLTRB(
                                  s(12),
                                  s(12),
                                  s(12),
                                  0,
                                ),
                                child: Row(
                                  children: _categories.map((tab) {
                                    final selected =
                                        tab.id == _selectedCategoryId;
                                    return GestureDetector(
                                      onTap: () => _selectCategory(tab.id),
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          right: s(16),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              tab.name,
                                              style: TextStyle(
                                                fontSize: s(14),
                                                height: 17 / 14,
                                                fontWeight: FontWeight.w600,
                                                color: selected
                                                    ? _titleColor
                                                    : _inactiveTabColor,
                                                letterSpacing: -0.33 * scale,
                                              ),
                                            ),
                                            SizedBox(height: s(1)),
                                            Container(
                                              width: selected ? s(57) : 0,
                                              height: s(2),
                                              decoration: BoxDecoration(
                                                color: selected
                                                    ? _accentColor
                                                    : Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  s(15),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                            Expanded(
                              child: _loading
                                  ? const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : _error != null
                                  ? Center(
                                      child: Text(
                                        _error!,
                                        style: TextStyle(
                                          fontSize: s(12),
                                          color: Colors.redAccent,
                                        ),
                                      ),
                                    )
                                  : ListView.separated(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(
                                        parent: BouncingScrollPhysics(),
                                      ),
                                      padding: EdgeInsets.only(top: s(10)),
                                      itemCount: _questions.length,
                                      separatorBuilder: (context, index) =>
                                          const SizedBox(height: 0),
                                      itemBuilder: (context, index) {
                                        final title =
                                            _questions[index].question;
                                        return GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () => _openQuestion(
                                            _questions[index],
                                          ),
                                          child: SizedBox(
                                            height: s(44),
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: s(12),
                                              ),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      title,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: s(14),
                                                        height: 18 / 14,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: AppColor
                                                            .textPrimary,
                                                      ),
                                                    ),
                                                  ),
                                                  Image.asset(
                                                    'assets/images/ic_right_arrow_gray_16_16.png',
                                                    width: s(16),
                                                    height: s(16),
                                                    fit: BoxFit.contain,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ],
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
}
