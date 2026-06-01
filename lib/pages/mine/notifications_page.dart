import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  static Color get _pageBackgroundColor => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _titleColor => AppColor.textPrimary;
  static Color get _labelColor => AppColor.textSecondary;
  static Color get _rowTextColor => AppColor.textPrimary;
  static Color get _lineColor => AppColor.divider;
  static Color get _switchOffColor => AppColor.border;
  static const Color _switchOnColor = Color(0xFFE45B3A);

  NotificationSettings? _settings;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final settings = await MineApiService.instance
          .fetchNotificationSettings(showLoading: false);
      if (!mounted) return;
      setState(() {
        _settings = settings;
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

  Future<void> _updateSettings(NotificationSettings settings) async {
    setState(() {
      _settings = settings;
    });
    try {
      await MineApiService.instance.updateNotificationSettings(settings);
    } catch (error) {
      logMineError(error);
      Get.snackbar('Error', error.toString());
      _loadSettings();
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
            final double width = constraints.maxWidth;
            final double scale = width / 375;
            double s(double value) => value * scale;
            final settings = _settings;

            return MineFixedHeaderScrollPage(
              title: 'Notifications',
              scale: scale,
              viewportHeight: constraints.maxHeight,
              headerBackgroundColor: _surfaceColor,
              onRefresh: _loadSettings,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_loading)
                    Padding(
                      padding: EdgeInsets.only(top: s(32)),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else ...[
                    if (_error != null)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          s(16),
                          s(8),
                          s(16),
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
                    _SectionLabel(
                      scale: scale,
                      text: 'Engagement',
                      top: 16,
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        s(16),
                        s(6),
                        s(16),
                        0,
                      ),
                      child: _NotificationGroup(
                        scale: scale,
                        rows: [
                          _buildRow(
                            scale,
                            'Likes & Saves',
                            settings?.likeEnabled ?? false,
                            (value) => _updateSettings(
                              (settings ?? _emptySettings()).copyWith(
                                likeEnabled: value,
                              ),
                            ),
                          ),
                          _buildRow(
                            scale,
                            'Comments',
                            settings?.commentEnabled ?? false,
                            (value) => _updateSettings(
                              (settings ?? _emptySettings()).copyWith(
                                commentEnabled: value,
                              ),
                            ),
                          ),
                          _buildRow(
                            scale,
                            'Follows',
                            settings?.followEnabled ?? false,
                            (value) => _updateSettings(
                              (settings ?? _emptySettings()).copyWith(
                                followEnabled: value,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _SectionLabel(
                      scale: scale,
                      text: 'Chat',
                      top: 16,
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        s(16),
                        s(6),
                        s(16),
                        0,
                      ),
                      child: _NotificationGroup(
                        scale: scale,
                        rows: [
                          _buildRow(
                            scale,
                            'Private chat',
                            settings?.privateChatEnabled ?? false,
                            (value) => _updateSettings(
                              (settings ?? _emptySettings()).copyWith(
                                privateChatEnabled: value,
                              ),
                            ),
                          ),
                          _buildRow(
                            scale,
                            'Stranger',
                            settings?.strangerChatEnabled ?? false,
                            (value) => _updateSettings(
                              (settings ?? _emptySettings()).copyWith(
                                strangerChatEnabled: value,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _SectionLabel(
                      scale: scale,
                      text: 'Content',
                      top: 16,
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        s(16),
                        s(6),
                        s(16),
                        0,
                      ),
                      child: _NotificationGroup(
                        scale: scale,
                        rows: [
                          _buildRow(
                            scale,
                            'Content recommendation',
                            settings?.contentRecommendationEnabled ??
                                false,
                            (value) => _updateSettings(
                              (settings ?? _emptySettings()).copyWith(
                                contentRecommendationEnabled: value,
                              ),
                            ),
                          ),
                          _buildRow(
                            scale,
                            'Recommend users',
                            settings?.recommendUsersEnabled ?? false,
                            (value) => _updateSettings(
                              (settings ?? _emptySettings()).copyWith(
                                recommendUsersEnabled: value,
                              ),
                            ),
                          ),
                          _buildRow(
                            scale,
                            'Follow the author for updates',
                            settings?.followAuthorUpdatesEnabled ??
                                false,
                            (value) => _updateSettings(
                              (settings ?? _emptySettings()).copyWith(
                                followAuthorUpdatesEnabled: value,
                              ),
                            ),
                          ),
                          _buildRow(
                            scale,
                            'Event',
                            settings?.eventEnabled ?? false,
                            (value) => _updateSettings(
                              (settings ?? _emptySettings()).copyWith(
                                eventEnabled: value,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        s(16),
                        s(16),
                        s(16),
                        0,
                      ),
                      child: _NotificationGroup(
                        scale: scale,
                        rows: [
                          _buildRow(
                            scale,
                            'Order Status',
                            settings?.orderStatusEnabled ?? false,
                            (value) => _updateSettings(
                              (settings ?? _emptySettings()).copyWith(
                                orderStatusEnabled: value,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        s(16),
                        s(16),
                        s(16),
                        0,
                      ),
                      child: _NotificationGroup(
                        scale: scale,
                        rows: [
                          _buildRow(
                            scale,
                            'System Announcements',
                            settings?.systemAnnouncementsEnabled ??
                                false,
                            (value) => _updateSettings(
                              (settings ?? _emptySettings()).copyWith(
                                systemAnnouncementsEnabled: value,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: s(34)),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  NotificationSettings _emptySettings() {
    return NotificationSettings(
      pushEnabled: false,
      notifyEnabled: false,
      messageEnabled: false,
      likeEnabled: false,
      commentEnabled: false,
      followEnabled: false,
      privateChatEnabled: false,
      strangerChatEnabled: false,
      contentRecommendationEnabled: false,
      recommendUsersEnabled: false,
      followAuthorUpdatesEnabled: false,
      eventEnabled: false,
      orderStatusEnabled: false,
      systemAnnouncementsEnabled: false,
    );
  }

  _NotificationRow _buildRow(
    double scale,
    String title,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return _NotificationRow(
      scale: scale,
      title: title,
      value: value,
      onChanged: onChanged,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final double scale;
  final String text;
  final double top;

  const _SectionLabel({
    required this.scale,
    required this.text,
    required this.top,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16 * scale, top * scale, 16 * scale, 0),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12 * scale,
          height: 20 / 12,
          fontWeight: FontWeight.w500,
          color: _NotificationsPageState._labelColor,
        ),
      ),
    );
  }
}

class _NotificationGroup extends StatelessWidget {
  final double scale;
  final List<_NotificationRow> rows;

  const _NotificationGroup({required this.scale, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _NotificationsPageState._surfaceColor,
        borderRadius: BorderRadius.circular(16 * scale),
        boxShadow: [
          BoxShadow(
            color: AppColor.border,
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: AppColor.border,
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(rows.length * 2 - 1, (index) {
          if (index.isOdd) {
            return _NotificationDivider(scale: scale);
          }
          return rows[index ~/ 2];
        }),
      ),
    );
  }
}

class _NotificationDivider extends StatelessWidget {
  final double scale;

  const _NotificationDivider({required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 48 * scale, right: 49 * scale),
      height: 1,
      color: _NotificationsPageState._lineColor,
    );
  }
}

class _NotificationRow extends StatelessWidget {
  final double scale;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotificationRow({
    required this.scale,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52 * scale,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16 * scale),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14 * scale,
                  height: 20 / 14,
                  fontWeight: FontWeight.w400,
                  color: _NotificationsPageState._rowTextColor,
                ),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(!value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 42 * scale,
                height: 24 * scale,
                padding: EdgeInsets.all(1 * scale),
                decoration: BoxDecoration(
                  color: value
                      ? _NotificationsPageState._switchOnColor
                      : _NotificationsPageState._switchOffColor,
                  borderRadius: BorderRadius.circular(12 * scale),
                ),
                child: Align(
                  alignment: value
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    width: 22 * scale,
                    height: 22 * scale,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
