import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/point_rules_page.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';

enum PointsRecordTab { income, expenditure }

class PointsDetailsPage extends StatefulWidget {
  final PointsRecordTab initialTab;

  const PointsDetailsPage({
    super.key,
    this.initialTab = PointsRecordTab.expenditure,
  });

  @override
  State<PointsDetailsPage> createState() => _PointsDetailsPageState();
}

class _PointsDetailsPageState extends State<PointsDetailsPage> {
  static Color get _pageBackground => AppColor.surfaceSoft;
  static Color get _surface => AppColor.surface;
  static Color get _secondaryText => AppColor.textSecondary;
  static Color get _divider => AppColor.divider;

  static const int _minPageSize = 10;
  static const int _maxPageSize = 50;

  late PointsRecordTab _activeTab;
  bool _loading = true;
  String? _error;
  int _availablePoints = 3000;
  int _pageSize = _minPageSize;
  int? _pendingPageSize;

  // Income tab pagination
  int _incomeTotal = 0;
  int _incomeCurrentPage = 1;
  List<_PointsIncomeRecord> _incomeRecords = const [];

  // Expenditure tab pagination
  int _expenseTotal = 0;
  int _expenseCurrentPage = 1;
  List<_PointsExpenditureRecord> _expenditureRecords = const [];

  int get _currentTotal =>
      _activeTab == PointsRecordTab.income ? _incomeTotal : _expenseTotal;
  int get _currentPage => _activeTab == PointsRecordTab.income
      ? _incomeCurrentPage
      : _expenseCurrentPage;
  int get _totalPages => (_currentTotal / _pageSize).ceil().clamp(1, 999);

  double _rowHeightForTab(double scale, PointsRecordTab tab) {
    if (tab == PointsRecordTab.income) {
      return (12 + 10 + 44) * scale;
    }
    return (13 + 12 + 44) * scale;
  }

  int _pageSizeForViewport(double viewportHeight, double scale, PointsRecordTab tab) {
    final fixedAboveList =
        (92 + 12 + 93 + 8 + 32 + 12 + 50 + 1) * scale;
    const paginationBlock = (10 + 6 + 22 + 10) * 1.0;
    final listViewport =
        viewportHeight - fixedAboveList - paginationBlock * scale;
    if (listViewport <= 0) {
      return _minPageSize;
    }
    final count = (listViewport / _rowHeightForTab(scale, tab)).floor();
    return count.clamp(_minPageSize, _maxPageSize);
  }

  void _schedulePageSizeUpdate(int nextPageSize) {
    if (nextPageSize == _pageSize) {
      _pendingPageSize = null;
      return;
    }
    if (_pendingPageSize == nextPageSize) {
      return;
    }
    _pendingPageSize = nextPageSize;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _pendingPageSize != nextPageSize) {
        return;
      }
      _pendingPageSize = null;
      final previousPage = _currentPage;
      setState(() {
        _pageSize = nextPageSize;
        _loading = true;
        _error = null;
      });
      final targetPage = previousPage.clamp(
        1,
        (_currentTotal / nextPageSize).ceil().clamp(1, 999),
      );
      await _goToPage(targetPage, force: true);
    });
  }

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final available = await MineApiService.instance.fetchAvailablePoints(showLoading: false);
      final income = await MineApiService.instance.fetchPointsLedger(
        type: 'INCOME',
        pageNo: 1,
        pageSize: _pageSize,
        showLoading: false,
      );
      final expense = await MineApiService.instance.fetchPointsLedger(
        type: 'EXPENSE',
        pageNo: 1,
        pageSize: _pageSize,
        showLoading: false,
      );
      if (!mounted) return;
      setState(() {
        _availablePoints = available;
        _incomeRecords = income.records.map(_mapIncome).toList();
        _incomeTotal = income.total;
        _incomeCurrentPage = 1;
        _expenditureRecords = expense.records.map(_mapExpense).toList();
        _expenseTotal = expense.total;
        _expenseCurrentPage = 1;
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

  Future<void> _goToPage(int page, {bool force = false}) async {
    if (page < 1 || page > _totalPages) return;
    if (!force && page == _currentPage) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final type = _activeTab == PointsRecordTab.income ? 'INCOME' : 'EXPENSE';
      final result = await MineApiService.instance.fetchPointsLedger(
        type: type,
        pageNo: page,
        pageSize: _pageSize,
        showLoading: false,
      );
      if (!mounted) return;
      setState(() {
        if (_activeTab == PointsRecordTab.income) {
          _incomeRecords = result.records.map(_mapIncome).toList();
          _incomeTotal = result.total;
          _incomeCurrentPage = page;
        } else {
          _expenditureRecords = result.records.map(_mapExpense).toList();
          _expenseTotal = result.total;
          _expenseCurrentPage = page;
        }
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

  _PointsIncomeRecord _mapIncome(PointsLedgerItem item) {
    final occur = item.occurTime.split(' ');
    final expire = item.expireAt.split(' ');
    return _PointsIncomeRecord(
      title: item.behaviorDesc,
      date: occur.isNotEmpty ? occur.first : item.occurTime,
      time: occur.length > 1 ? occur.last : '',
      expiryDate: expire.isNotEmpty ? expire.first : '',
      expiryTime: expire.length > 1 ? expire.last : '',
      amount: item.delta,
    );
  }

  _PointsExpenditureRecord _mapExpense(PointsLedgerItem item) {
    final occur = item.occurTime.split(' ');
    return _PointsExpenditureRecord(
      title: item.behaviorDesc,
      date: occur.isNotEmpty ? occur.first : item.occurTime,
      time: occur.length > 1 ? occur.last : '',
      amount: item.delta,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double scale = width / 375;
            double s(double value) => value * scale;
            final targetPageSize = _pageSizeForViewport(
              constraints.maxHeight,
              scale,
              _activeTab,
            );
            _schedulePageSizeUpdate(targetPageSize);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(scale: scale),
                SizedBox(height: s(12)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: s(12)),
                  child: _PointsBalanceBanner(
                    scale: scale,
                    points: _availablePoints.toString(),
                  ),
                ),
                SizedBox(height: s(8)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: s(12)),
                  child: Text(
                    'Points valid for 12 months from acquisition; non-recoverable after expiration',
                    style: TextStyle(
                      fontSize: s(12),
                      height: 16 / 12,
                      fontWeight: FontWeight.w400,
                      color: _secondaryText,
                    ),
                  ),
                ),
                SizedBox(height: s(12)),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(s(12), 0, s(12), s(12)),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(s(12)),
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            height: s(50),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _TabButton(
                                    scale: scale,
                                    title: 'Income',
                                    selected:
                                        _activeTab == PointsRecordTab.income,
                                    onTap: () {
                                      if (_activeTab == PointsRecordTab.income) {
                                        return;
                                      }
                                      setState(() {
                                        _activeTab = PointsRecordTab.income;
                                      });
                                      _schedulePageSizeUpdate(
                                        _pageSizeForViewport(
                                          constraints.maxHeight,
                                          scale,
                                          PointsRecordTab.income,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                Expanded(
                                  child: _TabButton(
                                    scale: scale,
                                    title: 'Expenditure',
                                    selected: _activeTab ==
                                        PointsRecordTab.expenditure,
                                    onTap: () {
                                      if (_activeTab ==
                                          PointsRecordTab.expenditure) {
                                        return;
                                      }
                                      setState(() {
                                        _activeTab =
                                            PointsRecordTab.expenditure;
                                      });
                                      _schedulePageSizeUpdate(
                                        _pageSizeForViewport(
                                          constraints.maxHeight,
                                          scale,
                                          PointsRecordTab.expenditure,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.symmetric(horizontal: s(10)),
                            height: 1,
                            color: _divider,
                          ),
                          Expanded(
                            child: _loading
                                ? Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2 * scale,
                                    ),
                                  )
                                : _error != null
                                ? Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(s(16)),
                                      child: Text(
                                        _error!,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: s(12),
                                          color: Colors.redAccent,
                                        ),
                                      ),
                                    ),
                                  )
                                : SingleChildScrollView(
                                    physics: const ClampingScrollPhysics(),
                                    child: _activeTab == PointsRecordTab.income
                                        ? _IncomeList(
                                            scale: scale,
                                            records: _incomeRecords,
                                          )
                                        : _ExpenditureList(
                                            scale: scale,
                                            records: _expenditureRecords,
                                          ),
                                  ),
                          ),
                          if (_activeTab == PointsRecordTab.income)
                            _Pagination(
                              scale: scale,
                              total: _incomeTotal,
                              currentPage: _incomeCurrentPage,
                              totalPages: _totalPages,
                              onPageChanged: _goToPage,
                            )
                          else
                            _Pagination(
                              scale: scale,
                              total: _expenseTotal,
                              currentPage: _expenseCurrentPage,
                              totalPages: _totalPages,
                              onPageChanged: _goToPage,
                            ),
                          SizedBox(height: s(10)),
                        ],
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

class _Header extends StatelessWidget {
  final double scale;

  const _Header({required this.scale});

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Container(
      width: double.infinity,
      height: s(92),
      color: _PointsDetailsPageState._surface,
      child: Stack(
        children: [
          Positioned(
            left: s(12),
            top: s(50),
            width: s(24),
            height: s(24),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: Get.back,
              child: const AppBackIcon(),
            ),
          ),
          Positioned(
            right: s(12),
            top: s(52),
            width: s(20),
            height: s(20),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                Get.to(() => const PointRulesPage());
              },
              child: SvgPicture.asset(
                'assets/images/points_rules.svg',
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: s(54),
            child: Center(
              child: Text(
                'Points Details',
                style: MinePageStyles.pageTitle(scale),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Divider(height: 1, thickness: 1, color: AppColor.divider),
          ),
        ],
      ),
    );
  }
}

class _PointsBalanceBanner extends StatelessWidget {
  final double scale;
  final String points;

  const _PointsBalanceBanner({required this.scale, required this.points});

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Container(
      width: double.infinity,
      height: s(93),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(s(12)),
        gradient: const LinearGradient(
          begin: Alignment(-0.92, -0.25),
          end: Alignment(1.1, 0.35),
          colors: [
            Color.fromRGBO(228, 91, 58, 0.91),
            Color.fromRGBO(228, 91, 58, 0.67),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: s(24),
            top: s(12),
            child: Text(
              'Points Balance',
              style: TextStyle(
                fontSize: s(14),
                height: 17 / 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: -0.33 * scale,
              ),
            ),
          ),
          Positioned(
            left: s(24),
            top: s(35),
            child: Text(
              points,
              style: TextStyle(
                fontSize: s(36),
                height: 43 / 36,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: -0.33 * scale,
              ),
            ),
          ),
          Positioned(
            right: s(4),
            top: s(-2),
            width: s(136),
            height: s(134),
            child: IgnorePointer(
              child: Image.asset(
                'assets/images/points_coin.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final double scale;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({
    required this.scale,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14 * scale,
            height: 20 / 14,
            fontWeight: FontWeight.w400,
            color: selected ? AppColor.textPrimary : AppColor.textMuted,
          ),
        ),
      ),
    );
  }
}

class _IncomeList extends StatelessWidget {
  final double scale;
  final List<_PointsIncomeRecord> records;

  const _IncomeList({required this.scale, required this.records});

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Column(
      children: [
        for (int i = 0; i < records.length; i++) ...[
          Padding(
            padding: EdgeInsets.fromLTRB(s(10), s(12), s(10), s(10)),
            child: _IncomeRecordTile(scale: scale, record: records[i]),
          ),
          if (i != records.length - 1)
            Container(
              margin: EdgeInsets.symmetric(horizontal: s(10)),
              height: 1,
              color: AppColor.divider,
            ),
        ],
      ],
    );
  }
}

class _IncomeRecordTile extends StatelessWidget {
  final double scale;
  final _PointsIncomeRecord record;

  const _IncomeRecordTile({required this.scale, required this.record});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44 * scale,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title,
                  style: TextStyle(
                    fontSize: 14 * scale,
                    height: 17 / 14,
                    fontWeight: FontWeight.w400,
                    color: AppColor.textPrimary,
                    letterSpacing: -0.33 * scale,
                  ),
                ),
                SizedBox(height: 4 * scale),
                Row(
                  children: [
                    Text(
                      '${record.date} ${record.time}',
                      style: TextStyle(
                        fontSize: 12 * scale,
                        height: 14 / 12,
                        fontWeight: FontWeight.w400,
                        color: AppColor.textSecondary,
                        letterSpacing: -0.33 * scale,
                      ),
                    ),
                    SizedBox(width: 13 * scale),
                    Expanded(
                      child: Text(
                        'Valid until ${record.expiryDate} ${record.expiryTime}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12 * scale,
                          height: 14 / 12,
                          fontWeight: FontWeight.w400,
                          color: AppColor.textSecondary,
                          letterSpacing: -0.33 * scale,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 8 * scale),
          Padding(
            padding: EdgeInsets.only(top: 2 * scale),
            child: Text(
              record.amount,
              style: TextStyle(
                fontSize: 20 * scale,
                height: 24 / 20,
                fontWeight: FontWeight.w400,
                color: AppColor.textPrimary,
                letterSpacing: -0.33 * scale,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenditureList extends StatelessWidget {
  final double scale;
  final List<_PointsExpenditureRecord> records;

  const _ExpenditureList({required this.scale, required this.records});

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Column(
      children: [
        for (int i = 0; i < records.length; i++) ...[
          Padding(
            padding: EdgeInsets.fromLTRB(s(10), s(13), s(10), s(12)),
            child: _ExpenditureRecordTile(scale: scale, record: records[i]),
          ),
          if (i != records.length - 1)
            Container(
              margin: EdgeInsets.symmetric(horizontal: s(10)),
              height: 1,
              color: AppColor.divider,
            ),
        ],
      ],
    );
  }
}

class _ExpenditureRecordTile extends StatelessWidget {
  final double scale;
  final _PointsExpenditureRecord record;

  const _ExpenditureRecordTile({required this.scale, required this.record});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44 * scale,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title,
                  style: TextStyle(
                    fontSize: 14 * scale,
                    height: 17 / 14,
                    fontWeight: FontWeight.w400,
                    color: AppColor.textPrimary,
                    letterSpacing: -0.33 * scale,
                  ),
                ),
                SizedBox(height: 4 * scale),
                Text(
                  '${record.date} ${record.time}',
                  style: TextStyle(
                    fontSize: 12 * scale,
                    height: 14 / 12,
                    fontWeight: FontWeight.w400,
                    color: AppColor.textSecondary,
                    letterSpacing: -0.33 * scale,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8 * scale),
          Padding(
            padding: EdgeInsets.only(top: 1 * scale),
            child: Text(
              record.amount,
              style: TextStyle(
                fontSize: 20 * scale,
                height: 24 / 20,
                fontWeight: FontWeight.w400,
                color: AppColor.textPrimary,
                letterSpacing: -0.33 * scale,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pagination extends StatelessWidget {
  final double scale;
  final int total;
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  const _Pagination({
    required this.scale,
    required this.total,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  List<int?> _buildPageNumbers() {
    // Returns page numbers to display; null represents an ellipsis.
    if (totalPages <= 5) {
      return List.generate(totalPages, (i) => i + 1);
    }
    final pages = <int?>{};
    pages.add(1);
    pages.add(totalPages);
    for (int i = currentPage - 1; i <= currentPage + 1; i++) {
      if (i >= 1 && i <= totalPages) pages.add(i);
    }
    final sorted = pages.toList()..sort();
    final result = <int?>[];
    for (int i = 0; i < sorted.length; i++) {
      if (i > 0 && sorted[i]! - sorted[i - 1]! > 1) {
        result.add(null); // ellipsis
      }
      result.add(sorted[i]);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    final pages = _buildPageNumbers();
    final bool canPrev = currentPage > 1;
    final bool canNext = currentPage < totalPages;

    return Padding(
      padding: EdgeInsets.only(top: s(10), bottom: s(6)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Total $total',
            style: TextStyle(
              fontSize: s(12),
              height: 14 / 12,
              fontWeight: FontWeight.w400,
              color: AppColor.textButton,
            ),
          ),
          SizedBox(width: s(10)),
          _PageNavButton(
            scale: scale,
            enabled: canPrev,
            icon: Icons.chevron_left_rounded,
            onTap: () => onPageChanged(currentPage - 1),
          ),
          // Page numbers
          for (final page in pages) ...[
            SizedBox(width: s(4)),
            if (page == null)
              _PageCircle(
                scale: scale,
                child: Text(
                  '•••',
                  style: TextStyle(
                    fontSize: s(8),
                    height: 10 / 8,
                    color: AppColor.textButton,
                  ),
                ),
              )
            else
              GestureDetector(
                onTap: page != currentPage ? () => onPageChanged(page) : null,
                child: _NumberCircle(
                  scale: scale,
                  label: '$page',
                  active: page == currentPage,
                ),
              ),
          ],
          SizedBox(width: s(4)),
          _PageNavButton(
            scale: scale,
            enabled: canNext,
            icon: Icons.chevron_right_rounded,
            onTap: () => onPageChanged(currentPage + 1),
          ),
        ],
      ),
    );
  }
}

class _PageNavButton extends StatelessWidget {
  const _PageNavButton({
    required this.scale,
    required this.enabled,
    required this.icon,
    required this.onTap,
  });

  final double scale;
  final bool enabled;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = enabled ? AppColor.textButton : AppColor.textMuted;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 22 * scale,
        height: 22 * scale,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColor.border),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 18 * scale, color: color),
      ),
    );
  }
}

class _PageCircle extends StatelessWidget {
  final double scale;
  final Widget child;

  const _PageCircle({required this.scale, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22 * scale,
      height: 22 * scale,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColor.border),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

class _NumberCircle extends StatelessWidget {
  final double scale;
  final String label;
  final bool active;

  const _NumberCircle({
    required this.scale,
    required this.label,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22 * scale,
      height: 22 * scale,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? const Color(0xFFF7B3A8) : AppColor.surfaceSoft,
        border: active ? null : Border.all(color: AppColor.border),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12 * scale,
          height: 14 / 12,
          fontWeight: FontWeight.w400,
          color: active ? Colors.white : AppColor.textButton,
        ),
      ),
    );
  }
}

class _PointsIncomeRecord {
  final String title;
  final String date;
  final String time;
  final String expiryDate;
  final String expiryTime;
  final String amount;

  const _PointsIncomeRecord({
    required this.title,
    required this.date,
    required this.time,
    required this.expiryDate,
    required this.expiryTime,
    required this.amount,
  });
}

class _PointsExpenditureRecord {
  final String title;
  final String date;
  final String time;
  final String amount;

  const _PointsExpenditureRecord({
    required this.title,
    required this.date,
    required this.time,
    required this.amount,
  });
}
