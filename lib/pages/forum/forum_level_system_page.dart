import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/pages/forum/forum_api_service.dart';
import 'package:eclife/pages/forum/forum_models.dart';
import 'package:eclife/pages/mine/my_points_page.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:eclife/common/app_image_url.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

/// Figma `论坛/等级` (901:2153) — assets from `exportAsync` → figma_sync/level/
class ForumLevelSystemPage extends StatefulWidget {
  const ForumLevelSystemPage({super.key});

  @override
  State<ForumLevelSystemPage> createState() => _ForumLevelSystemPageState();
}

class _LevelDesign {
  static const Color pageBg = Colors.white;
  static const Color border = Color(0x1A000000);
  static const Color textPrimary = Color(0xFF0A0A0A);
  static const Color textSecondary = Color(0xFF4A5565);
  static const Color textMuted = Color(0xFF6A7282);
  static const Color textTierBenefit = Color(0xFF364153);
  static const Color textNoviceDash = Color(0xFF333333);
  static const Color textEssentialRemark = Color(0xFF777777);
  static const Color xpBadgeBg = Color(0xFFECEEF2);
  static const Color xpBadgeText = Color(0xFF030213);
  static const Color progressBg = Color(0xFFEEEEEE);
  static const Color progressFill = Color(0xFFE45B3A);
  static const Color progressTrack = Color(0x33030213);
  static const Color completedCardBg = Color(0xFFF0FDF4);
  static const Color completedCardBorder = Color(0xFFB9F8CF);
  static const Color completedCircle = Color(0xFF00C950);
  static const Color completedBadge = Color(0xFF00A63E);
  static const Color taskCircle = Color.fromRGBO(238, 238, 238, 0.9333333333);
  static const Color accent = Color(0xFFE45B3A);
}

class _LevelAssets {
  static const String _base = 'assets/images/figma_sync/level';
  static const leaf40 = '$_base/level_leaf_40.svg';
  static const xpBolt = '$_base/level_xp_bolt.svg';
  static const taskCheck = '$_base/level_task_check.svg';
  static const taskLogin = '$_base/level_task_login.svg';
  static const taskPost = '$_base/level_task_post.svg';
  static const taskComment = '$_base/level_task_comment.svg';
  static const taskShare = '$_base/level_task_share.svg';
  static const taskDefault = '$_base/level_task_default.svg';
  static const pendingRing = '$_base/level_pending_ring.svg';
  static const tierCheck = '$_base/level_tier_check.svg';
  static const tierSeed = '$_base/level_tier_seed.svg';
  static const tierLeaf = '$_base/level_tier_leaf.svg';
  static const tierFlower = '$_base/level_tier_flower.svg';
  static const tierStar = '$_base/level_tier_star.svg';
  static const tierCrown = '$_base/level_tier_crown.svg';

  static String tierIconAsset(int tierIndex) {
    switch (tierIndex) {
      case 0:
        return tierSeed;
      case 1:
        return tierLeaf;
      case 2:
        return tierFlower;
      case 3:
        return tierStar;
      default:
        return tierCrown;
    }
  }

  static String taskIconAsset(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('login')) return taskLogin;
    if (lower.contains('post') && !lower.contains('receives')) return taskPost;
    if (lower.contains('comment')) return taskComment;
    if (lower.contains('share')) return taskShare;
    return taskDefault;
  }
}

class _ForumLevelSystemPageState extends State<ForumLevelSystemPage> {
  final ForumApiService _service = ForumApiService.instance;

  ForumExpSummary? _summary;
  ForumExpRuleTasks? _rules;
  List<ForumExpTier> _tiers = const [];
  bool _loading = true;
  String? _error;
  Timer? _countdownTimer;

  static const List<ForumExpTier> _fallbackTiers = [
    ForumExpTier(
      name: 'Novice Entry',
      iconUrl: '',
      discountRateDesc: '-',
      levelRange: 'Level 1-3',
      expRange: '0-120 XP',
    ),
    ForumExpTier(
      name: 'Growth & Progression',
      iconUrl: '',
      discountRateDesc:
          'New redemption ratio = Original mall redemption ratio × 98%',
      levelRange: 'Level 4-6',
      expRange: '121-450 XP',
    ),
    ForumExpTier(
      name: 'Professional Deepening',
      iconUrl: '',
      discountRateDesc:
          'New redemption ratio = Original mall redemption ratio × 95%',
      levelRange: 'Level 7-9',
      expRange: '451-1200 XP',
    ),
    ForumExpTier(
      name: 'Authority & Leadership',
      iconUrl: '',
      discountRateDesc:
          'New redemption ratio = Original mall redemption ratio × 90%',
      levelRange: 'Level 10-12',
      expRange: '1201-3000 XP',
    ),
    ForumExpTier(
      name: 'Legendary Hall',
      iconUrl: '',
      discountRateDesc:
          'New redemption ratio = Original mall redemption ratio × 85%',
      levelRange: 'Level 13-15',
      expRange: '3001-6000 XP',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadPage();
    _countdownTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadPage() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<dynamic>([
        _service.fetchMyExpSummary(),
        _service.fetchMyExpRules(),
        _service.fetchExpTiers(),
      ]);
      if (!mounted) return;
      setState(() {
        _summary = results[0] as ForumExpSummary;
        _rules = results[1] as ForumExpRuleTasks;
        _tiers = results[2] as List<ForumExpTier>;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  String _resetCountdownText() {
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1);
    final duration = next.difference(now);
    return 'Resets in ${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
  }

  List<ForumExpTier> get _displayTiers =>
      _tiers.isNotEmpty ? _tiers : _fallbackTiers;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _LevelDesign.pageBg,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final headerHeight =
                MediaQuery.paddingOf(context).top + _kHeaderBarHeight;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                Expanded(
                  child: RefreshIndicator(
                    color: _LevelDesign.progressFill,
                    onRefresh: _loadPage,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - headerHeight,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _buildContent(),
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

  static const double _kHeaderBarHeight = 50;

  Widget _buildHeader() {
    return Container(
      color: _LevelDesign.pageBg,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 50,
          child: Stack(
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: _LevelDesign.border),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                top: 13,
                child: GestureDetector(
                  onTap: Get.back,
                  behavior: HitTestBehavior.opaque,
                  child: const SizedBox(
                    width: 24,
                    height: 24,
                    child: AppBackIcon(color: _LevelDesign.textPrimary),
                  ),
                ),
              ),
              const Center(
                child: Text(
                  'Level System',
                  style: TextStyle(
                    fontSize: 14,
                    height: 17 / 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.33,
                    color: _LevelDesign.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent() {
    final summary = _summary;
    final rules = _rules;
    if (_loading) {
      return const [
        SizedBox(height: 180),
        Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ];
    }
    if (_error != null && summary == null) {
      return [
        SizedBox(height: 160),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: _LevelDesign.textSecondary,
              ),
            ),
          ),
        ),
      ];
    }
    if (summary == null || rules == null) {
      return [
        const SizedBox(height: 160),
        Center(
          child: Text(
            'No level data',
            style: TextStyle(fontSize: 14, color: AppColor.textSecondary),
          ),
        ),
      ];
    }

    return [
      _buildSummaryCard(summary),
      _buildSectionHeader(
        title: 'Daily Tasks',
        trailingText: _resetCountdownText(),
      ),
      ...rules.dailyTasks.map((task) => _buildDailyTaskCard(task)),
      const SizedBox(height: 4),
      _buildSectionHeader(title: 'Advanced Tasks'),
      ...rules.advancedTasks.map(_buildAdvancedTaskCard),
      const SizedBox(height: 4),
      _buildSectionHeader(title: 'Level Tiers'),
      _buildPointMallNote(),
      const SizedBox(height: 10),
      ..._displayTiers.asMap().entries.map(
        (entry) => _buildTierCard(
          entry.value,
          entry.key,
          summary.levelNo,
        ),
      ),
      const SizedBox(height: 24),
    ];
  }

  Widget _buildSummaryCard(ForumExpSummary summary) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 17),
      decoration: BoxDecoration(
        color: _LevelDesign.pageBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _LevelDesign.border),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLevelIcon(summary, 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level ${summary.levelNo}',
                      style: const TextStyle(
                        fontSize: 24,
                        height: 32 / 24,
                        color: _LevelDesign.textPrimary,
                      ),
                    ),
                    Text(
                      summary.displayLevelName,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 24 / 16,
                        color: _LevelDesign.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Total XP',
                    style: TextStyle(
                      fontSize: 14,
                      height: 20 / 14,
                      color: _LevelDesign.textMuted,
                    ),
                  ),
                  Text(
                    summary.expTotal.toString(),
                    style: const TextStyle(
                      fontSize: 24,
                      height: 32 / 24,
                      color: _LevelDesign.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  summary.progressTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 20 / 14,
                    color: _LevelDesign.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                summary.progressText,
                style: const TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  color: _LevelDesign.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 12,
              child: LinearProgressIndicator(
                value: summary.progressRatio,
                backgroundColor: _LevelDesign.progressBg,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  _LevelDesign.progressFill,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: _LevelDesign.border),
          const SizedBox(height: 17),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _buildSummaryMetric(
                    label: "Today's XP",
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          _LevelAssets.xpBolt,
                          width: 20,
                          height: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '+${summary.todayExp}',
                          style: const TextStyle(
                            fontSize: 20,
                            height: 28 / 20,
                            color: _LevelDesign.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const VerticalDivider(width: 16, color: _LevelDesign.border),
                Expanded(
                  child: _buildSummaryMetric(
                    label: 'Daily Tasks',
                    child: Text(
                      '${summary.todayDailyDone}/${summary.todayDailyTotal}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        height: 28 / 20,
                        color: _LevelDesign.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryMetric({
    required String label,
    required Widget child,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            height: 20 / 14,
            color: _LevelDesign.textMuted,
          ),
        ),
        const SizedBox(height: 4),
        child,
      ],
    );
  }

  Widget _buildLevelIcon(ForumExpSummary summary, double size) {
    final url = AppImageUrl.networkUrl(summary.tierIconUrl);
    if (url.isNotEmpty) {
      if (url.toLowerCase().endsWith('.svg')) {
        return SvgPicture.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.contain,
          placeholderBuilder: (_) => SvgPicture.asset(
            _LevelAssets.leaf40,
            width: size,
            height: size,
          ),
        );
      }
      return CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorWidget: (_, _, _) => SvgPicture.asset(
          _LevelAssets.leaf40,
          width: size,
          height: size,
        ),
      );
    }
    return SvgPicture.asset(
      _LevelAssets.leaf40,
      width: size,
      height: size,
    );
  }

  Widget _buildSectionHeader({required String title, String? trailingText}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              height: 28 / 16,
              color: _LevelDesign.textPrimary,
            ),
          ),
          const Spacer(),
          if (trailingText != null)
            Container(
              height: 22,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              decoration: BoxDecoration(
                color: _LevelDesign.pageBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _LevelDesign.border),
              ),
              alignment: Alignment.center,
              child: Text(
                trailingText,
                style: const TextStyle(
                  fontSize: 12,
                  height: 16 / 12,
                  color: _LevelDesign.textPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildXpBadge(int expValue) {
    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: _LevelDesign.xpBadgeBg,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        '+$expValue XP',
        style: const TextStyle(
          fontSize: 12,
          height: 16 / 12,
          color: _LevelDesign.xpBadgeText,
        ),
      ),
    );
  }

  Widget _buildCompletedBadge() {
    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: _LevelDesign.completedBadge,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: const Text(
        'Completed',
        style: TextStyle(
          fontSize: 12,
          height: 16 / 12,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildTaskProgressBar(double progress) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 8,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: _LevelDesign.progressTrack),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress.clamp(0, 1).toDouble(),
              child: const ColoredBox(color: _LevelDesign.progressFill),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskLeading({
    required bool completed,
    required String taskName,
    required String iconUrl,
  }) {
    if (completed) {
      return Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          color: _LevelDesign.completedCircle,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: SvgPicture.asset(
          _LevelAssets.taskCheck,
          width: 20,
          height: 20,
        ),
      );
    }

    final url = AppImageUrl.networkUrl(iconUrl);
    Widget icon;
    if (url.isNotEmpty && url.toLowerCase().endsWith('.svg')) {
      icon = SvgPicture.network(
        url,
        width: 20,
        height: 20,
        placeholderBuilder: (_) => SvgPicture.asset(
          _LevelAssets.taskIconAsset(taskName),
          width: 20,
          height: 20,
        ),
      );
    } else if (url.isNotEmpty) {
      icon = CachedNetworkImage(
        imageUrl: url,
        width: 20,
        height: 20,
        errorWidget: (_, _, _) => SvgPicture.asset(
          _LevelAssets.taskIconAsset(taskName),
          width: 20,
          height: 20,
        ),
      );
    } else {
      icon = SvgPicture.asset(
        _LevelAssets.taskIconAsset(taskName),
        width: 20,
        height: 20,
      );
    }

    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        color: _LevelDesign.taskCircle,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: icon,
    );
  }

  Widget _buildDailyTaskCard(ForumExpTask task) {
    final completed = task.isCompleted;
    final description = task.description;
    final showProgress = task.shouldShowProgressBar;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: EdgeInsets.fromLTRB(
        11,
        completed ? 17 : 13,
        11,
        completed ? 17 : 13,
      ),
      decoration: BoxDecoration(
        color: completed ? _LevelDesign.completedCardBg : _LevelDesign.pageBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: completed
              ? _LevelDesign.completedCardBorder
              : _LevelDesign.border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTaskLeading(
            completed: completed,
            taskName: task.name,
            iconUrl: task.iconUrl,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        task.name,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 24 / 16,
                          color: _LevelDesign.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildXpBadge(task.expValue),
                  ],
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 20 / 14,
                      color: _LevelDesign.textSecondary,
                    ),
                  ),
                ],
                if (showProgress) ...[
                  const SizedBox(height: 8),
                  _buildTaskProgressBar(task.normalizedProgress),
                ],
              ],
            ),
          ),
          if (!completed) ...[
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: SvgPicture.asset(
                _LevelAssets.pendingRing,
                width: 20,
                height: 20,
              ),
            ),
          ] else ...[
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: _buildCompletedBadge(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAdvancedTaskCard(ForumExpTask task) {
    final description = task.description;
    final remark = task.remark.trim();
    final showRemark = remark.isNotEmpty && remark != description;
    final titleStyle = const TextStyle(
      fontSize: 14,
      height: 17 / 14,
      color: _LevelDesign.textPrimary,
    );
    final bodyStyle = const TextStyle(
      fontSize: 12,
      height: 14 / 12,
      color: _LevelDesign.textSecondary,
    );
    final essentialDescriptionStyle = const TextStyle(
      fontSize: 12,
      height: 14 / 12,
      color: _LevelDesign.textEssentialRemark,
    );
    final isEssentialTask = task.name.toLowerCase().contains('essential');

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(11, 13, 11, 13),
      decoration: BoxDecoration(
        color: _LevelDesign.pageBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _LevelDesign.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTaskLeading(
            completed: false,
            taskName: task.name,
            iconUrl: task.iconUrl,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        task.name,
                        style: titleStyle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildXpBadge(task.expValue),
                  ],
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: showRemark
                        ? bodyStyle
                        : (isEssentialTask
                              ? essentialDescriptionStyle
                              : bodyStyle),
                  ),
                ],
                if (showRemark) ...[
                  const SizedBox(height: 4),
                  Text(
                    remark,
                    style: bodyStyle,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPointMallNote() {
    return GestureDetector(
      onTap: () => Get.to(() => const MyPointsPage()),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 12,
              height: 14 / 12,
              color: _LevelDesign.textEssentialRemark,
            ),
            children: [
              TextSpan(
                text:
                    'The higher the forum level, the greater the discount on point redemption. Go to ',
              ),
              TextSpan(
                text: 'Point Mall',
                style: TextStyle(color: _LevelDesign.accent),
              ),
              TextSpan(text: '.'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTierIcon(ForumExpTier tier, int tierIndex) {
    final url = AppImageUrl.networkUrl(tier.iconUrl);
    if (url.isNotEmpty) {
      if (url.toLowerCase().endsWith('.svg')) {
        return SvgPicture.network(
          url,
          width: 32,
          height: 32,
          fit: BoxFit.contain,
          placeholderBuilder: (_) => SvgPicture.asset(
            _LevelAssets.tierIconAsset(tierIndex),
            width: 32,
            height: 32,
          ),
        );
      }
      return CachedNetworkImage(
        imageUrl: url,
        width: 32,
        height: 32,
        fit: BoxFit.contain,
        errorWidget: (_, _, _) => SvgPicture.asset(
          _LevelAssets.tierIconAsset(tierIndex),
          width: 32,
          height: 32,
        ),
      );
    }
    return SvgPicture.asset(
      _LevelAssets.tierIconAsset(tierIndex),
      width: 32,
      height: 32,
    );
  }

  Widget _buildTierCard(ForumExpTier tier, int index, int _) {
    final hasDiscount = tier.discountRateDesc.trim().isNotEmpty &&
        tier.discountRateDesc.trim() != '-';

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(21, 15, 21, 19),
      decoration: BoxDecoration(
        color: _LevelDesign.pageBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _LevelDesign.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTierIcon(tier, index),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tier.name,
                      style: const TextStyle(
                        fontSize: 18,
                        height: 27 / 18,
                        color: _LevelDesign.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tier.levelRange,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 20 / 14,
                        color: _LevelDesign.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tier.expRange,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 16 / 12,
                        color: _LevelDesign.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (!hasDiscount)
            const Padding(
              padding: EdgeInsets.only(left: 24),
              child: Text(
                '-',
                style: TextStyle(
                  fontSize: 13,
                  height: 16 / 13,
                  color: _LevelDesign.textNoviceDash,
                ),
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: SvgPicture.asset(
                    _LevelAssets.tierCheck,
                    width: 16,
                    height: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tier.discountRateDesc,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 20 / 14,
                      color: _LevelDesign.textTierBenefit,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
