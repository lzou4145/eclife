import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';

class InvitationRulesPage extends StatelessWidget {
  const InvitationRulesPage({super.key});

  static Color get _pageBackgroundColor => AppColor.surfaceSoft;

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

            return MineFixedHeaderScrollPage(
              title: 'Invitation Code Rules',
              scale: scale,
              viewportHeight: constraints.maxHeight,
              physics: const BouncingScrollPhysics(),
              body: Container(
                width: double.infinity,
                color: _pageBackgroundColor,
                padding: EdgeInsets.fromLTRB(s(12), s(14), s(12), s(35)),
                child: Text(
                        'I. Activity Duration\n'
                        'This activity is valid for an indefinite period. Before participating in the activity, please carefully read the activity rules and relevant terms. By participating in this activity, you are deemed to have read, understood, and agreed to all the contents of the activity rules.\n\n'
                        'II. Eligibility\n'
                        'All registered users of the eclife.com website are eligible to participate.\n\n'
                        'III. Invitation Process\n'
                        '1. Obtaining the Invitation Code: Registered users can enter the "My Account - Invitation Code" page and click to copy the invitation code to share with friends.\n'
                        '2. Tracking Progress: The inviter can keep track of the invitation progress in real-time through the historical records and rewards on the invitation code page.\n'
                        '3. New User Binding: The invitee needs to fill in the invitation code on the "My Account - Invitation Code" page within 7 days after registration. If overdue, the binding will not be possible. Each account can only be bound to one invitation code, and once bound, it cannot be modified or unbound.\n\n'
                        'IV. Code of Conduct\n'
                        '1. Prohibition of Unfair Practices: It is prohibited to use unfair means such as machine registration, bulk registration, and false transactions for invitation. Once discovered, eclife.com has the right to cancel the reward eligibility of the relevant users and reserve the right to pursue legal liability.\n'
                        '2. Handling of Abnormal Behaviors: For multiple accounts registered under the same device or the same IP address, if there are abnormal invitation behaviors (such as a large number of invitations within a short period and abnormal task completion status, etc.), eclife.com has the right to conduct an investigation and handle the situation accordingly.\n\n'
                        'V. Notes\n'
                        '1. Reward Explanation: There is no upper limit to the number of rewards that old users can obtain through the invitation code each month.\n'
                        '2. Activity Adjustment: During the activity period, if the activity cannot be carried out normally due to force majeure or third-party reasons, eclife.com has the right to cancel or suspend this activity without assuming any liability to users.\n'
                        '3. Account Security: Users should properly safeguard their personal account information. Any losses caused by account theft shall be borne by the user himself/herself.\n'
                        '4. Tax Liability: In accordance with relevant laws and regulations, users may be subject to tax obligations for the rewards obtained from participating in this activity, which shall be borne by the user himself/herself.\n\n'
                        'VI. Customer Support\n'
                        'If you encounter any problems during the usage process, please contact us through the following methods:\n'
                        'Email: service@eclife.com\n'
                        'Online Customer Service: 9:00 - 18:00 on working days (through the "Online Customer Service" entry on the website\'s homepage)\n'
                        'Customer Service Phone: +1 (323) 393 - 8260\n'
                        'eclife.com reserves the right of final interpretation of these rules.',
                        style: TextStyle(
                          fontSize: s(12),
                          height: 1.55,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textPrimary,
                        ),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}
