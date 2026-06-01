import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';

class PointRulesPage extends StatelessWidget {
  const PointRulesPage({super.key});

  static Color get _pageBackground => AppColor.pageBackground;
  static Color get _surface => AppColor.surface;
  static Color get _primaryText => AppColor.textPrimary;
  static Color get _secondaryText => AppColor.textSecondary;
  static Color get _divider => AppColor.divider;

  static const List<_TaskRule> _taskRules = [
    _TaskRule(
      title: 'Complete Registration',
      reward: '+50',
      subtitle1: 'One-Time Only',
    ),
    _TaskRule(
      title: 'Daily Login',
      reward: '+5',
      subtitle1: '5 Points/Day (Valid only for first login daily)',
      subtitle2: 'No extra points for consecutive logins',
    ),
    _TaskRule(
      title: 'Publish Valid Posts',
      reward: '+20',
      subtitle1: '60 Points/Day (3 Posts/Day)',
      subtitle2:
          'Valid Criteria: ≥15 words or ≥1 clear image; no duplicate/violating content',
    ),
    _TaskRule(
      title: 'Reply',
      reward: '+10',
      subtitle1: '60 Points/Day (6 Replies/Day)',
      subtitle2:
          'Invalid Reply Definition: Pure emojis, duplicate text, meaningless symbols (e.g., "Hahaha", "111")',
    ),
    _TaskRule(
      title: 'Post Liked',
      reward: '+5 per 10 Likes',
      subtitle1: '20 Points/Day (40 Likes/Day)',
      subtitle2: 'Multiple likes from the same user on one post count as 1',
    ),
    _TaskRule(
      title: 'Post Saved',
      reward: '+5 per 5 Saves',
      subtitle1: '20 Points/Day (20 Saves/Day)',
      subtitle2: 'Multiple saves from the same user on one post count as 1',
    ),
    _TaskRule(
      title: 'Participate in Official Forum Topics',
      reward: '+30-50',
      subtitle1: 'No Daily Limit (By Activity Count)',
      subtitle2:
          'Points determined by content quality; 30 basic points for substandard (e.g., perfunctory) content',
    ),
    _TaskRule(
      title: 'Complete Profile',
      reward: '+20',
      subtitle1: 'Once Only (Complete all required fields)',
      subtitle2:
          'Required Fields: Password Modification, Nickname, Avatar Update, Shipping Address Completion',
    ),
    _TaskRule(
      title: 'Comment on Plans',
      reward: '+10',
      subtitle1: '100 Points/Day (10 Comments/Day)',
      subtitle2:
          'Valid Comment: ≥5 words with specific opinions (e.g., "The color matching in the plan is more suitable for home scenes")',
    ),
    _TaskRule(
      title: 'Upload Plans',
      reward: '+30',
      subtitle1: '90 Points/Day (3 Plans/Day)',
      subtitle2:
          'Valid Plan: Complete text description + ≥1 design image; no infringing content',
    ),
    _TaskRule(
      title: 'Follow Social Media (Ins/Pin/FB)',
      reward: '+30',
      subtitle1: 'Once per Platform, Max 90 Points',
      subtitle2:
          'Account binding and verification required; no repeated points for re-following after unbinding',
    ),
  ];

  static const List<_RuleSection> _sections = [
    _RuleSection(
      title: 'I. Core Redemption Rules ',
      paragraphs: [
        '(1) Eligibility: Users must complete account verification (email verification) and maintain a normal account status (not frozen or banned) to participate in redemption.',
        '(2) Points Requirement: Redemption consumes corresponding valid points within the expiration period. Expired points are not eligible for redemption.',
        '(3) Redemption Frequency: 1 physical gift per user per month; cash and virtual gifts can be redeemed up to once per month. Exceeding the limit will result in failed redemption applications.',
        '(4) Information Standards: Provide true and valid shipping addresses (for physical gifts) or account details (for virtual gifts) during redemption. Users bear full responsibility for failed delivery due to incorrect information.',
        '(5) Irrevocability: Once redeemed (points deducted), redemption cannot be canceled, gifts cannot be changed, and points will not be refunded except for quality issues.',
      ],
    ),
    _RuleSection(
      title: 'II. Category-Specific Redemption Details ',
      paragraphs: [
        '(1) Cash Redemption',
        '-Redemption Ratio: Fixed at 2000 points = 10 yuan. Partial redemption or ratio adjustment is not supported.',
        '-Application Period: Submit applications from the 1st to 25th of each month. Provide valid receiving account details (bank card or PayPal). Submitted information cannot be modified.',
        '-Disbursement Time: Unified calculation and disbursement on the 2nd of the following month. Account credit time depends on the receiving channel (usually 1-3 working days).',
        '(2) Physical Gift Redemption',
        '-Shipping Fee: Free shipping for single redemption with ≥2000 points; 10 yuan shipping fee for <2000 points (included in the total points deduction).',
        '-Shipping Time: Dispatched within 7 working days after successful redemption (postponed on holidays). Track logistics via "My Redemption Records".',
        '-Style Selection: Colors and styles are randomly assigned by default. Gifts marked "Style Optional" allow up to 3 style choices during redemption.',
        '-Return & Exchange: 7-day no-questions-asked return/exchange for quality issues. Submit feedback and evidence within 7 days of receipt; the platform covers round-trip shipping. No returns/exchanges for non-quality reasons (e.g., personal preference, size mismatch).',
        '(3) Virtual Gift Redemption',
        '-Information Requirement: Provide valid account details (e.g., Starbucks account, phone number) corresponding to the gift. Verification is mandatory for successful disbursement.',
        '-Disbursement Time: Unified disbursement on the 2nd of the following month. Redemption codes are sent to the bound email.',
        '-Usage Restrictions: Virtual gifts must be used within the stated validity period (expired gifts are void). Non-transferable, non-refundable for cash, and only usable by the account holder.',
        '-Reissue Policy: For failed disbursement due to incorrect account information, submit feedback within 7 days of the scheduled disbursement. Reissue is allowed after verification; late feedback is deemed voluntary waiver.',
      ],
    ),
    _RuleSection(
      title: 'III. Special Scenario Rules ',
      paragraphs: [
        '(1) Inventory Changes: Limited-quantity gifts may have real-time inventory updates. If "Out of Stock" is displayed after redemption, select another gift. Deducted points will be refunded immediately.',
        '(2) Account Status Changes: If the account is frozen/banned after redemption, unreleased gifts will be canceled (no points refund).',
        '(3) Shipped physical gifts will be delivered as scheduled; virtual gift benefits are retained for personal use only. Gift Removal: If a gift is removed by the platform after redemption application, users will receive alternative gifts of equal points value or full points refund.',
      ],
    ),
  ];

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
            final double bottomInset = MediaQuery.paddingOf(context).bottom;
            double s(double value) => value * scale;

            return MineFixedHeaderScrollPage(
              title: 'Point Rules',
              scale: scale,
              viewportHeight: constraints.maxHeight,
              headerBackgroundColor: _surface,
              physics: const BouncingScrollPhysics(),
              scrollPadding: EdgeInsets.only(
                bottom: bottomInset > 0 ? bottomInset + s(14) : s(28),
              ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: s(12)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: s(12)),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: _surface,
                          borderRadius: BorderRadius.circular(s(12)),
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            s(12),
                            s(10),
                            s(12),
                            s(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tasks',
                                style: TextStyle(
                                  fontSize: s(16),
                                  height: 19 / 16,
                                  fontWeight: FontWeight.w500,
                                  color: _primaryText,
                                ),
                              ),
                              SizedBox(height: s(8)),
                              for (int i = 0; i < _taskRules.length; i++) ...[
                                _TaskRuleTile(
                                  scale: scale,
                                  rule: _taskRules[i],
                                ),
                                if (i != _taskRules.length - 1)
                                  Container(
                                    margin: EdgeInsets.fromLTRB(
                                      s(4),
                                      s(13),
                                      s(5),
                                      s(11),
                                    ),
                                    height: 1,
                                    color: _divider,
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: s(12)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: s(16)),
                      child: Text(
                        'Redemption Rules for Points Mall',
                        style: TextStyle(
                          fontSize: s(14),
                          height: 17 / 14,
                          fontWeight: FontWeight.w500,
                          color: _primaryText,
                        ),
                      ),
                    ),
                    SizedBox(height: s(10)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: s(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _sections
                            .map(
                              (section) => Padding(
                                padding: EdgeInsets.only(bottom: s(18)),
                                child: _RuleSectionView(
                                  scale: scale,
                                  section: section,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TaskRuleTile extends StatelessWidget {
  final double scale;
  final _TaskRule rule;

  const _TaskRuleTile({required this.scale, required this.rule});

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                rule.title,
                style: TextStyle(
                  fontSize: s(12),
                  height: 14 / 12,
                  fontWeight: FontWeight.w400,
                  color: PointRulesPage._primaryText,
                ),
              ),
            ),
            SizedBox(width: s(6)),
            SvgPicture.asset(
              'assets/images/points_rule_coin.svg',
              width: s(14),
              height: s(13),
              fit: BoxFit.contain,
            ),
            SizedBox(width: s(1)),
            Text(
              rule.reward,
              style: TextStyle(
                fontSize: s(12),
                height: 14 / 12,
                fontWeight: FontWeight.w400,
                color: PointRulesPage._primaryText,
              ),
            ),
          ],
        ),
        if (rule.subtitle1 != null) ...[
          SizedBox(height: s(7)),
          Text(
            rule.subtitle1!,
            style: TextStyle(
              fontSize: s(12),
              height: 16 / 12,
              fontWeight: FontWeight.w400,
              color: PointRulesPage._secondaryText,
            ),
          ),
        ],
        if (rule.subtitle2 != null) ...[
          SizedBox(height: s(8)),
          Text(
            rule.subtitle2!,
            style: TextStyle(
              fontSize: s(12),
              height: 16 / 12,
              fontWeight: FontWeight.w400,
              color: PointRulesPage._secondaryText,
            ),
          ),
        ],
      ],
    );
  }
}

class _RuleSectionView extends StatelessWidget {
  final double scale;
  final _RuleSection section;

  const _RuleSectionView({required this.scale, required this.section});

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section.title,
          style: TextStyle(
            fontSize: s(12),
            height: 15 / 12,
            fontWeight: FontWeight.w500,
            color: PointRulesPage._primaryText,
          ),
        ),
        SizedBox(height: s(10)),
        for (int i = 0; i < section.paragraphs.length; i++) ...[
          Text(
            section.paragraphs[i],
            style: TextStyle(
              fontSize: s(12),
              height: 16 / 12,
              fontWeight: FontWeight.w400,
              color: PointRulesPage._primaryText,
            ),
          ),
          if (i != section.paragraphs.length - 1) SizedBox(height: s(10)),
        ],
      ],
    );
  }
}

class _TaskRule {
  final String title;
  final String reward;
  final String? subtitle1;
  final String? subtitle2;

  const _TaskRule({
    required this.title,
    required this.reward,
    this.subtitle1,
    this.subtitle2,
  });
}

class _RuleSection {
  final String title;
  final List<String> paragraphs;

  const _RuleSection({required this.title, required this.paragraphs});
}
