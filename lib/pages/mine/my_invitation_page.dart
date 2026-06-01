import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/invitation_rules_page.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';

class MyInvitationPage extends StatefulWidget {
  const MyInvitationPage({super.key});

  @override
  State<MyInvitationPage> createState() => _MyInvitationPageState();
}

class _MyInvitationPageState extends State<MyInvitationPage> {
  static Color get _pageBackgroundColor => AppColor.surfaceSoft;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _primaryTextColor => AppColor.textPrimary;
  static Color get _subtleTextColor => AppColor.textSecondary;
  static const Color _accentColor = Color(0xFFE45B3A);

  final TextEditingController _inviteCodeController = TextEditingController();
  InviteOverview? _overview;
  List<InviteRecord> _records = const [];
  bool _loading = true;
  bool _binding = false;
  String? _error;

  bool get _canBind =>
      !_binding &&
      (_overview?.canFillInviteCode ?? false) &&
      _inviteCodeController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _inviteCodeController.addListener(_handleInviteCodeChanged);
    _loadData();
  }

  @override
  void dispose() {
    _inviteCodeController.removeListener(_handleInviteCodeChanged);
    _inviteCodeController.dispose();
    super.dispose();
  }

  void _handleInviteCodeChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final overview = await MineApiService.instance.fetchInviteOverview(showLoading: false);
      final page = await MineApiService.instance.fetchInviteRecords(showLoading: false);
      if (!mounted) return;
      setState(() {
        _overview = overview;
        _records = page.records;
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

  @override
  Widget build(BuildContext context) {
    final hasRecords = _records.isNotEmpty;
    return Scaffold(
      backgroundColor: _pageBackgroundColor,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double scale = width / 375;
            double s(double value) => value * scale;

            return MineFixedHeaderScrollPage(
              title: 'My Invitation',
              scale: scale,
              viewportHeight: constraints.maxHeight,
              headerBackgroundColor: _surfaceColor,
              onRefresh: _loadData,
              scrollPadding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              body: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      s(12),
                      s(12),
                      s(12),
                      0,
                    ),
                    child: _buildInviteCodeCard(scale),
                  ),
                  if (_error != null)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        s(12),
                        s(12),
                        s(12),
                        0,
                      ),
                      child: Text(
                        _error!,
                        style: TextStyle(
                          fontSize: s(12),
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      s(12),
                      s(12),
                      s(12),
                      s(34),
                    ),
                    child: _loading
                        ? Center(child: CircularProgressIndicator())
                        : hasRecords
                        ? _buildRecordsContent(scale)
                        : _buildEmptyContent(scale),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInviteCodeCard(double scale) {
    double s(double value) => value * scale;
    return Container(
      width: double.infinity,
      height: s(121),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(s(12)),
        gradient: const LinearGradient(
          begin: Alignment(-0.62, -0.92),
          end: Alignment(1.0, 0.72),
          colors: [Color(0xFFC562FF), Color(0xFF6246FF)],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(s(10), s(13), s(10), 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My invitation code',
              style: TextStyle(
                fontSize: s(14),
                height: 17 / 14,
                fontWeight: FontWeight.w400,
                color: Colors.white,
                letterSpacing: -0.33 * scale,
              ),
            ),
            SizedBox(height: s(7)),
            Row(
              children: [
                Text(
                  _overview?.inviteCode ?? 'K6S220',
                  style: TextStyle(
                    fontSize: s(20),
                    height: 24 / 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: -0.33 * scale,
                  ),
                ),
                SizedBox(width: s(5)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    await Clipboard.setData(
                      ClipboardData(text: _overview?.inviteCode ?? ''),
                    );
                  },
                  child: Padding(
                    padding: EdgeInsets.only(top: s(1)),
                    child: SvgPicture.asset(
                      'assets/images/invitation_copy.svg',
                      width: s(24),
                      height: s(24),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: s(6)),
            Text(
              'Use the invitation code to invite your friends to register and jointly start a wonderful experience.',
              style: TextStyle(
                fontSize: s(12),
                height: 14 / 12,
                fontWeight: FontWeight.w400,
                color: Colors.white,
                letterSpacing: -0.33 * scale,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordsContent(double scale) {
    double s(double value) => value * scale;
    return Column(
      children: [
        SizedBox(
          height: s(109),
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: _surfaceColor,
                    borderRadius: BorderRadius.circular(s(12)),
                  ),
                ),
              ),
              Positioned(
                left: s(8),
                top: s(14),
                child: Text(
                  'Enter invitation code',
                  style: TextStyle(
                    fontSize: s(14),
                    height: 17 / 14,
                    fontWeight: FontWeight.w400,
                    color: _primaryTextColor,
                    letterSpacing: -0.33 * scale,
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: s(14),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    Get.to(() => const InvitationRulesPage());
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: s(8)),
                    child: Text(
                      'Invitation code rules',
                      style: TextStyle(
                        fontSize: s(12),
                        height: 14 / 12,
                        fontWeight: FontWeight.w400,
                        color: _accentColor,
                        letterSpacing: -0.33 * scale,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: s(8),
                top: s(41),
                width: s(232),
                height: s(30),
                child: TextField(
                  controller: _inviteCodeController,
                  style: TextStyle(
                    fontSize: s(12),
                    fontWeight: FontWeight.w400,
                    color: _primaryTextColor,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: s(12),
                      vertical: s(7),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(s(27)),
                      borderSide: BorderSide(
                        color: AppColor.textMuted,
                        width: 1,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(s(27)),
                      borderSide: BorderSide(
                        color: AppColor.textMuted,
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(s(27)),
                      borderSide: BorderSide(
                        color: Color(0xFFE45B3A),
                        width: 1,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: s(10),
                top: s(42),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _canBind
                      ? () {
                          Get.snackbar(
                            'Notice',
                            '请提供正确的邀请码绑定接口文档地址后，我再把真实绑定请求接上。',
                          );
                        }
                      : null,
                  child: Container(
                    width: s(94),
                    height: s(30),
                    decoration: BoxDecoration(
                      color: _canBind ? _accentColor : AppColor.textMuted,
                      borderRadius: BorderRadius.circular(s(15)),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _binding ? 'Binding...' : 'Bound',
                      style: TextStyle(fontSize: s(12), color: Colors.white),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: s(8),
                bottom: s(12),
                child: Text(
                  (_overview?.canFillInviteCode ?? false)
                      ? 'You can bind an invitation code.'
                      : 'This account cannot bind another invitation code.',
                  style: TextStyle(fontSize: s(12), color: _subtleTextColor),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: s(12)),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: _surfaceColor,
            borderRadius: BorderRadius.circular(s(12)),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(s(12), s(12), s(12), s(8)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Invitation Records',
                  style: TextStyle(
                    fontSize: s(14),
                    fontWeight: FontWeight.w600,
                    color: _primaryTextColor,
                  ),
                ),
                SizedBox(height: s(8)),
                ..._records.map(
                  (record) => Padding(
                    padding: EdgeInsets.only(bottom: s(10)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            maskInviteUsername(record.username),
                            style: TextStyle(
                              fontSize: s(12),
                              color: _primaryTextColor,
                            ),
                          ),
                        ),
                        Text(
                          record.inviteTime,
                          style: TextStyle(
                            fontSize: s(12),
                            color: _subtleTextColor,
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
    );
  }

  Widget _buildEmptyContent(double scale) {
    double s(double value) => value * scale;
    return Column(
      children: [
        _buildRecordsContent(scale),
        SizedBox(height: s(12)),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: s(36)),
          decoration: BoxDecoration(
            color: _surfaceColor,
            borderRadius: BorderRadius.circular(s(12)),
          ),
          child: Column(
            children: [
              SvgPicture.asset(
                'assets/images/invitation_empty.svg',
                width: s(64),
                height: s(64),
              ),
              SizedBox(height: s(12)),
              Text(
                'Currently, there are no invitation records.\nYou are welcome to send out invitations now!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: s(12), color: _subtleTextColor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
