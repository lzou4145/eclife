import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';

class EditBirthDatePage extends StatefulWidget {
  final String initialBirth;
  final bool initialShowAge;

  const EditBirthDatePage({
    super.key,
    required this.initialBirth,
    required this.initialShowAge,
  });

  @override
  State<EditBirthDatePage> createState() => _EditBirthDatePageState();
}

class _EditBirthDatePageState extends State<EditBirthDatePage> {
  static Color get _pageTextColor => AppColor.textPrimary;
  static Color get _calendarTextColor => AppColor.textPrimary;
  static Color get _secondaryTextColor => AppColor.textSecondary;
  static Color get _weakTextColor => AppColor.textMuted;
  static Color get _accentColor => AppColor.primary;
  static const Color _disabledAccentColor = Color(0x80E45B3A);
  static Color get _dividerColor => AppColor.divider;
  static Color get _switchTrackColor => AppColor.border;
  static Color get _overlayColor => AppColor.overlay;
  static Color get _popupColor => AppColor.surface;
  static const int _minYear = 1900;
  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const List<String> _weekLabels = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  bool _showAgeInfo = false;
  bool _showDatePicker = false;
  bool _showYearMonthPicker = false;
  late DateTime _displayedMonth;
  late DateTime _selectedDate;
  late PageController _monthPageController;
  late final ScrollController _yearScrollController;
  String? _savedBirthDate;
  bool _saving = false;
  // 当前日期，用于限制不能选择未来日期作为生日
  final DateTime _today = DateTime.now();
  // 年份选择器中临时选中的年月
  late int _pickerYear;
  late int _pickerMonth;

  @override
  void initState() {
    super.initState();
    _showAgeInfo = widget.initialShowAge;
    final fallbackDate = DateTime(_today.year, _today.month, _today.day);
    final parsedInitialDate = _parseBirthDate(widget.initialBirth);
    final initialDate = _clampBirthDate(parsedInitialDate ?? fallbackDate);
    _displayedMonth = DateTime(initialDate.year, initialDate.month);
    _selectedDate = initialDate;
    _savedBirthDate = parsedInitialDate == null
        ? null
        : _formatSelectedDate(initialDate);
    _pickerYear = _displayedMonth.year;
    _pickerMonth = _displayedMonth.month;
    _monthPageController = PageController(
      initialPage: _pageForMonth(_displayedMonth),
    );
    _yearScrollController = ScrollController();
  }

  @override
  void dispose() {
    _monthPageController.dispose();
    _yearScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double scale = width / 375;
            final double canvasHeight =
                constraints.maxHeight > sStatic(734, scale)
                ? constraints.maxHeight
                : sStatic(734, scale);

            return SizedBox(
              width: width,
              height: canvasHeight,
              child: Stack(
                children: [
                  _buildBasePage(scale),
                  if (_showDatePicker) _buildDatePickerOverlay(scale),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  static double sStatic(double value, double scale) => value * scale;

  Widget _buildBasePage(double scale) {
    double s(double value) => value * scale;

    return Stack(
      children: [
        Positioned(
          left: 0,
          top: s(48),
          right: 0,
          child: Container(height: 1, color: _dividerColor),
        ),
        Positioned(
          left: s(12),
          top: s(12),
          width: s(24),
          height: s(24),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: Get.back,
            child: AppBackIcon(size: s(24)),
          ),
        ),
        Positioned(
          top: s(16),
          left: 0,
          right: 0,
          child: Center(
            child: Text(
              'Edit Birth Date',
              style: MinePageStyles.pageTitle(scale),
            ),
          ),
        ),
        Positioned(
          right: s(20),
          top: s(12),
          height: s(24),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _save,
            child: Center(
              child: Text(
                _saving ? 'Saving...' : 'Save',
                style: TextStyle(
                  fontSize: s(14),
                  height: 17 / 14,
                  fontWeight: FontWeight.w600,
                  color: _savedBirthDate == null
                      ? _disabledAccentColor
                      : _accentColor,
                  letterSpacing: -0.33 * scale,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: s(12),
          top: s(112),
          width: s(351),
          height: s(51),
          child: _FormCard(
            scale: scale,
            child: Stack(
              children: [
                Positioned(
                  left: s(16),
                  top: s(17),
                  child: Text(
                    'Birth Date',
                    style: TextStyle(
                      fontSize: s(14),
                      height: 17 / 14,
                      fontWeight: FontWeight.w600,
                      color: _pageTextColor,
                      letterSpacing: -0.33 * scale,
                    ),
                  ),
                ),
                Positioned(
                  right: s(34),
                  top: s(17),
                  child: Text(
                    _savedBirthDate ?? 'Select',
                    style: TextStyle(
                      fontSize: s(14),
                      height: 17 / 14,
                      fontWeight: FontWeight.w600,
                      color: _secondaryTextColor,
                      letterSpacing: -0.33 * scale,
                    ),
                  ),
                ),
                Positioned(
                  right: s(16),
                  top: s(17),
                  width: s(16),
                  height: s(16),
                  child: Image.asset(
                    'assets/images/ic_right_arrow_gray_16_16.png',
                    width: s(16),
                    height: s(16),
                    fit: BoxFit.contain,
                  ),
                ),
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() {
                        _showDatePicker = true;
                      });
                    },
                    child: const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: s(12),
          top: s(183),
          width: s(351),
          height: s(51),
          child: _FormCard(
            scale: scale,
            child: Stack(
              children: [
                Positioned(
                  left: s(16),
                  top: s(17),
                  child: Text(
                    'Show age info on profile',
                    style: TextStyle(
                      fontSize: s(14),
                      height: 17 / 14,
                      fontWeight: FontWeight.w600,
                      color: _pageTextColor,
                      letterSpacing: -0.33 * scale,
                    ),
                  ),
                ),
                Positioned(
                  right: s(16),
                  top: s(13.5),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() {
                        _showAgeInfo = !_showAgeInfo;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: s(42),
                      height: s(24),
                      padding: EdgeInsets.all(s(1)),
                      decoration: BoxDecoration(
                        color: _showAgeInfo ? _accentColor : _switchTrackColor,
                        borderRadius: BorderRadius.circular(s(12)),
                      ),
                      child: Align(
                        alignment: _showAgeInfo
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          width: s(22),
                          height: s(22),
                          decoration: BoxDecoration(
                            color: AppColor.surface,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePickerOverlay(double scale) {
    double s(double value) => value * scale;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _showDatePicker = false;
              });
            },
            child: Container(color: _overlayColor),
          ),
        ),
        Positioned(
          left: s(26),
          top: s(158),
          width: s(322),
          height: s(461),
          child: Container(
            decoration: BoxDecoration(
              color: _popupColor,
              borderRadius: BorderRadius.circular(s(16)),
            ),
            padding: EdgeInsets.fromLTRB(s(8), s(24), s(8), s(24)),
            child: Column(
              children: [
                Text(
                  'Select Date',
                  style: TextStyle(
                    fontSize: s(18),
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: _calendarTextColor,
                  ),
                ),
                SizedBox(height: s(24)),
                SizedBox(
                  width: s(282),
                  height: s(32),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _MonthNavButton(
                        scale: scale,
                        alignment: Alignment.centerLeft,
                        icon: 'assets/images/calendar_nav_back.svg',
                        onTap: _goToPreviousMonth,
                      ),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _openYearMonthPicker,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: s(40)),
                          child: Container(
                            padding: EdgeInsets.fromLTRB(
                              s(8),
                              s(5),
                              s(8),
                              s(5),
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(s(12)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _formatMonthYear(_displayedMonth),
                                  style: TextStyle(
                                    fontSize: s(14),
                                    height: 1.3,
                                    fontWeight: FontWeight.w600,
                                    color: _calendarTextColor,
                                  ),
                                ),
                                SizedBox(width: s(4)),
                                Icon(
                                  _showYearMonthPicker
                                      ? Icons.arrow_drop_up
                                      : Icons.arrow_drop_down,
                                  size: s(16),
                                  color: _calendarTextColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      _MonthNavButton(
                        scale: scale,
                        alignment: Alignment.centerRight,
                        icon: 'assets/images/calendar_nav_forward.svg',
                        onTap: _goToNextMonth,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: s(12)),
                if (_showYearMonthPicker)
                  _buildYearMonthPickerContent(scale)
                else
                  Container(
                    width: s(306),
                    height: s(256),
                    decoration: BoxDecoration(
                      color: _popupColor,
                      borderRadius: BorderRadius.circular(s(12)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(top: s(8)),
                      child: Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: s(12)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: _weekLabels
                                  .map(
                                    (day) => SizedBox(
                                      width: s(30),
                                      child: Text(
                                        day,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: s(12),
                                          height: 1.3,
                                          fontWeight: FontWeight.w600,
                                          color: _calendarTextColor,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                          SizedBox(height: s(20)),
                          Expanded(
                            child: GestureDetector(
                              onHorizontalDragEnd: (details) {
                                if (details.primaryVelocity == null) return;
                                if (details.primaryVelocity! < -50) {
                                  _goToNextMonth();
                                } else if (details.primaryVelocity! > 50) {
                                  _goToPreviousMonth();
                                }
                              },
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: s(12),
                                ),
                                child: PageView.builder(
                                  controller: _monthPageController,
                                  itemCount: _maxMonthPage + 1,
                                  onPageChanged: (page) {
                                    final month = _monthForPage(page);
                                    _setDisplayedMonth(month);
                                  },
                                  itemBuilder: (context, page) {
                                    final DateTime month = _monthForPage(page);
                                    final rows = _buildCalendarRows(month);
                                    return LayoutBuilder(
                                      builder: (context, constraints) {
                                        final int rowCount = rows.length;
                                        final double availableHeight =
                                            constraints.maxHeight;
                                        final double desiredGap = s(12);
                                        final double dayBoxSize = rowCount > 1
                                            ? (availableHeight -
                                                      desiredGap *
                                                          (rowCount - 1)) /
                                                  rowCount
                                            : availableHeight;
                                        final double effectiveDaySize =
                                            dayBoxSize.clamp(s(24), s(30));
                                        final double rowGap = rowCount > 1
                                            ? ((availableHeight -
                                                          effectiveDaySize *
                                                              rowCount) /
                                                      (rowCount - 1))
                                                  .clamp(0.0, desiredGap)
                                            : 0;

                                        return Column(
                                          children: List.generate(
                                            rows.length,
                                            (rowIndex) => Padding(
                                              padding: EdgeInsets.only(
                                                bottom:
                                                    rowIndex == rows.length - 1
                                                    ? 0
                                                    : rowGap,
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: rows[rowIndex]
                                                    .map(
                                                      (day) => _CalendarDay(
                                                        day: day.day,
                                                        month: day.month,
                                                        year: day.year,
                                                        inMonth: day.inMonth,
                                                        disabled:
                                                            DateTime(
                                                              day.year,
                                                              day.month,
                                                              day.day,
                                                            ).isAfter(
                                                              DateTime(
                                                                _today.year,
                                                                _today.month,
                                                                _today.day,
                                                              ),
                                                            ),
                                                        selected: _isSameDate(
                                                          _selectedDate,
                                                          DateTime(
                                                            day.year,
                                                            day.month,
                                                            day.day,
                                                          ),
                                                        ),
                                                        highlighted: false,
                                                        scale: scale,
                                                        size: effectiveDaySize,
                                                        onTap:
                                                            day.inMonth &&
                                                                !DateTime(
                                                                  day.year,
                                                                  day.month,
                                                                  day.day,
                                                                ).isAfter(
                                                                  DateTime(
                                                                    _today.year,
                                                                    _today
                                                                        .month,
                                                                    _today.day,
                                                                  ),
                                                                )
                                                            ? () {
                                                                setState(() {
                                                                  _selectedDate =
                                                                      DateTime(
                                                                        day.year,
                                                                        day.month,
                                                                        day.day,
                                                                      );
                                                                });
                                                              }
                                                            : null,
                                                      ),
                                                    )
                                                    .toList(),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const Spacer(),
                SizedBox(
                  width: s(282),
                  height: s(42),
                  child: Row(
                    children: [
                      SizedBox(
                        width: s(133),
                        child: TextButton(
                          onPressed: () {
                            setState(() {
                              _showDatePicker = false;
                            });
                          },
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: s(14),
                              height: 1.3,
                              fontWeight: FontWeight.w600,
                              color: _accentColor,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: s(16)),
                      SizedBox(
                        width: s(133),
                        height: s(42),
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _savedBirthDate = _formatSelectedDate(
                                _selectedDate,
                              );
                              _showDatePicker = false;
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _accentColor,
                            foregroundColor: _popupColor,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(s(8)),
                            ),
                          ),
                          child: Text(
                            'Save',
                            style: TextStyle(
                              fontSize: s(14),
                              height: 1.3,
                              fontWeight: FontWeight.w600,
                              color: _popupColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _openYearMonthPicker() {
    setState(() {
      _pickerYear = _displayedMonth.year;
      _pickerMonth = _displayedMonth.month;
      _showYearMonthPicker = !_showYearMonthPicker;
    });
    if (_showYearMonthPicker) {
      // 滚动到当前选中年份的位置
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_yearScrollController.hasClients) {
          final int currentYearIndex = _today.year - _pickerYear;
          final double offset = (currentYearIndex * 44.0) - 88.0;
          _yearScrollController.jumpTo(
            offset.clamp(0.0, _yearScrollController.position.maxScrollExtent),
          );
        }
      });
    }
  }

  void _applyYearMonthSelection({
    required int year,
    required int month,
    required bool closePicker,
  }) {
    final targetDate = _dateWithClampedDay(year, month, _selectedDate.day);
    final targetMonth = DateTime(targetDate.year, targetDate.month);
    final int targetPage = _pageForMonth(targetMonth);
    _setMonthPage(targetPage);
    setState(() {
      _pickerYear = targetMonth.year;
      _pickerMonth = targetMonth.month;
      _displayedMonth = targetMonth;
      _selectedDate = targetDate;
      if (closePicker) {
        _showYearMonthPicker = false;
      }
    });
  }

  void _setMonthPage(int page) {
    final safePage = page.clamp(0, _maxMonthPage).toInt();
    if (_monthPageController.hasClients) {
      _monthPageController.jumpToPage(safePage);
      return;
    }
    _monthPageController.dispose();
    _monthPageController = PageController(initialPage: safePage);
  }

  void _setDisplayedMonth(DateTime month) {
    setState(() {
      _displayedMonth = month;
      _pickerYear = month.year;
      _pickerMonth = month.month;
      _selectedDate = _dateWithClampedDay(
        month.year,
        month.month,
        _selectedDate.day,
      );
    });
  }

  Widget _buildYearMonthPickerContent(double scale) {
    double s(double value) => value * scale;
    // 年份范围：1900 到当前年份
    final int minYear = 1900;
    final int maxYear = _today.year;
    final int yearCount = maxYear - minYear + 1;

    return SizedBox(
      width: s(306),
      height: s(256),
      child: Column(
        children: [
          // 年份选择列表
          SizedBox(
            height: s(160),
            child: ListView.builder(
              controller: _yearScrollController,
              itemCount: yearCount,
              itemExtent: 44,
              itemBuilder: (context, index) {
                final int year = maxYear - index;
                final bool isSelected = year == _pickerYear;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    final int safeMonth =
                        year == _today.year && _pickerMonth > _today.month
                        ? _today.month
                        : _pickerMonth;
                    _applyYearMonthSelection(
                      year: year,
                      month: safeMonth,
                      closePicker: false,
                    );
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: isSelected
                        ? BoxDecoration(
                            color: _accentColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(s(8)),
                          )
                        : null,
                    child: Text(
                      '$year',
                      style: TextStyle(
                        fontSize: s(16),
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: isSelected ? _accentColor : _calendarTextColor,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: s(12)),
          // 月份网格
          SizedBox(
            height: s(72),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                mainAxisSpacing: s(8),
                crossAxisSpacing: s(4),
                childAspectRatio: 1.6,
              ),
              itemCount: 12,
              itemBuilder: (context, index) {
                final int month = index + 1;
                final bool isSelected = month == _pickerMonth;
                // 如果选的是当前年份，不能选未来月份
                final bool disabled =
                    _pickerYear == _today.year && month > _today.month;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: disabled
                      ? null
                      : () {
                          _applyYearMonthSelection(
                            year: _pickerYear,
                            month: month,
                            closePicker: true,
                          );
                        },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? _accentColor : null,
                      borderRadius: BorderRadius.circular(s(6)),
                    ),
                    child: Text(
                      _monthNames[index].substring(0, 3),
                      style: TextStyle(
                        fontSize: s(12),
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: disabled
                            ? _weakTextColor
                            : isSelected
                            ? _popupColor
                            : _calendarTextColor,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _goToPreviousMonth() {
    final currentPage = _monthPageController.hasClients
        ? _monthPageController.page?.round() ?? _pageForMonth(_displayedMonth)
        : _pageForMonth(_displayedMonth);
    if (currentPage <= 0) return;
    if (!_monthPageController.hasClients) {
      final targetPage = currentPage - 1;
      _setMonthPage(targetPage);
      _setDisplayedMonth(_monthForPage(targetPage));
      return;
    }
    _monthPageController.previousPage(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  void _goToNextMonth() {
    final currentPage = _monthPageController.hasClients
        ? _monthPageController.page?.round() ?? _pageForMonth(_displayedMonth)
        : _pageForMonth(_displayedMonth);
    if (currentPage >= _maxMonthPage) return;
    if (!_monthPageController.hasClients) {
      final targetPage = currentPage + 1;
      _setMonthPage(targetPage);
      _setDisplayedMonth(_monthForPage(targetPage));
      return;
    }
    _monthPageController.nextPage(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  DateTime _monthForPage(int page) {
    return DateTime(_minYear, page + 1);
  }

  int get _maxMonthPage => (_today.year - _minYear) * 12 + _today.month - 1;

  int _pageForMonth(DateTime month) {
    final page = (month.year - _minYear) * 12 + month.month - 1;
    if (page < 0) return 0;
    if (page > _maxMonthPage) return _maxMonthPage;
    return page;
  }

  String _formatMonthYear(DateTime date) {
    return '${_monthNames[date.month - 1]} ${date.year}';
  }

  String _formatSelectedDate(DateTime date) {
    return '${_monthNames[date.month - 1]} ${date.day}, ${date.year}';
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  DateTime? _parseBirthDate(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;

    final parsed = DateTime.tryParse(trimmed);
    if (parsed != null) {
      return DateTime(parsed.year, parsed.month, parsed.day);
    }

    final numericYmd = RegExp(
      r'^(\d{4})[./](\d{1,2})[./](\d{1,2})$',
    ).firstMatch(trimmed);
    if (numericYmd != null) {
      return _validDate(
        int.parse(numericYmd.group(1)!),
        int.parse(numericYmd.group(2)!),
        int.parse(numericYmd.group(3)!),
      );
    }

    final numericMdy = RegExp(
      r'^(\d{1,2})[./-](\d{1,2})[./-](\d{4})$',
    ).firstMatch(trimmed);
    if (numericMdy != null) {
      return _validDate(
        int.parse(numericMdy.group(3)!),
        int.parse(numericMdy.group(1)!),
        int.parse(numericMdy.group(2)!),
      );
    }

    final parts = trimmed
        .replaceAll(',', ' ')
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.length == 3) {
      final monthIndex = _monthNames.indexWhere((month) {
        final lowerMonth = month.toLowerCase();
        final lowerPart = parts[0].toLowerCase();
        return lowerMonth == lowerPart ||
            lowerMonth.substring(0, 3) == lowerPart;
      });
      final day = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (monthIndex >= 0 && day != null && year != null) {
        return _validDate(year, monthIndex + 1, day);
      }
    }

    return null;
  }

  DateTime? _validDate(int year, int month, int day) {
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }

  DateTime _dateWithClampedDay(int year, int month, int preferredDay) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final safeDay = preferredDay.clamp(1, daysInMonth).toInt();
    return _clampBirthDate(DateTime(year, month, safeDay));
  }

  DateTime _clampBirthDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final minDate = DateTime(_minYear, 1, 1);
    final maxDate = DateTime(_today.year, _today.month, _today.day);
    if (normalized.isBefore(minDate)) return minDate;
    if (normalized.isAfter(maxDate)) return maxDate;
    return normalized;
  }

  List<List<_DayCell>> _buildCalendarRows(DateTime month) {
    final DateTime firstDay = DateTime(month.year, month.month, 1);
    final DateTime nextMonth = DateTime(month.year, month.month + 1, 1);
    final int daysInMonth = nextMonth.subtract(const Duration(days: 1)).day;
    final int leadingDays = firstDay.weekday % 7;
    final DateTime startDate = firstDay.subtract(Duration(days: leadingDays));

    final List<_DayCell> days = List.generate(35, (index) {
      final DateTime date = startDate.add(Duration(days: index));
      return _DayCell(
        day: date.day,
        month: date.month,
        year: date.year,
        inMonth: date.month == month.month,
        selected: false,
        highlighted: false,
      );
    });

    final rows = <List<_DayCell>>[];
    for (int i = 0; i < days.length; i += 7) {
      rows.add(days.sublist(i, i + 7));
    }

    if (daysInMonth + leadingDays > 35) {
      final extraDays = List.generate(7, (index) {
        final date = startDate.add(Duration(days: 35 + index));
        return _DayCell(
          day: date.day,
          month: date.month,
          year: date.year,
          inMonth: date.month == month.month,
          selected: false,
          highlighted: false,
        );
      });
      rows.add(extraDays);
    }

    return rows;
  }

  Future<void> _save() async {
    if (_savedBirthDate == null || _saving) return;
    setState(() {
      _saving = true;
    });
    try {
      final apiBirthday =
          '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
      await MineApiService.instance.updateBirthday(
        birthday: apiBirthday,
        showAgeOnProfile: _showAgeInfo,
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
          _saving = false;
        });
      }
    }
  }
}

class _FormCard extends StatelessWidget {
  final double scale;
  final Widget child;

  const _FormCard({required this.scale, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 351 * scale,
      height: 51 * scale,
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(10 * scale),
        boxShadow: [
          BoxShadow(
            color: AppColor.shadow,
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _MonthNavButton extends StatelessWidget {
  final double scale;
  final Alignment alignment;
  final String icon;
  final VoidCallback onTap;

  const _MonthNavButton({
    required this.scale,
    required this.alignment,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 32 * scale,
          height: 32 * scale,
          child: Stack(
            children: [
              Positioned.fill(
                child: SvgPicture.asset(
                  'assets/images/calendar_nav_bg.svg',
                  width: 32 * scale,
                  height: 32 * scale,
                  fit: BoxFit.contain,
                ),
              ),
              Positioned(
                left: 4 * scale,
                top: 4 * scale,
                width: 24 * scale,
                height: 24 * scale,
                child: SvgPicture.asset(
                  icon,
                  width: 24 * scale,
                  height: 24 * scale,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  final int day;
  final int month;
  final int year;
  final bool inMonth;
  final bool selected;
  final bool highlighted;
  final bool disabled;
  final double scale;
  final double size;
  final VoidCallback? onTap;

  const _CalendarDay({
    required this.day,
    required this.month,
    required this.year,
    required this.inMonth,
    required this.selected,
    required this.highlighted,
    this.disabled = false,
    required this.scale,
    required this.size,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color textColor;
    Color? background;
    if (!inMonth || disabled) {
      textColor = _EditBirthDatePageState._weakTextColor.withValues(alpha: 0.5);
    } else if (selected) {
      textColor = _EditBirthDatePageState._popupColor;
      background = _EditBirthDatePageState._accentColor;
    } else if (highlighted) {
      textColor = _EditBirthDatePageState._pageTextColor;
      background = _EditBirthDatePageState._popupColor;
    } else {
      textColor = _EditBirthDatePageState._calendarTextColor;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8 * scale),
        ),
        alignment: Alignment.center,
        child: Text(
          '$day',
          style: TextStyle(
            fontSize: size >= 28 * scale ? 12 * scale : 11 * scale,
            height: 1.3,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _DayCell {
  final int day;
  final int month;
  final int year;
  final bool inMonth;
  final bool selected;
  final bool highlighted;

  const _DayCell({
    required this.day,
    required this.month,
    required this.year,
    this.inMonth = true,
    this.selected = false,
    this.highlighted = false,
  });
}
