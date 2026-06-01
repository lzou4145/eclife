import 'package:eclife/common/app_color.dart';
import 'package:flutter/material.dart';

/// Username rules (register step 3). Tap **OK** to dismiss.
class UsernameRuleDialog extends StatelessWidget {
  const UsernameRuleDialog({super.key});

  static Future<void> show({
    required BuildContext context,
    bool barrierDismissible = true,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => const UsernameRuleDialog(),
    );
  }

  /// 每条一行；换行时第二行起与正文首字对齐（悬挂缩进），由 [_BulletRuleLine] 实现。
  static const String _rulesText =
      'Length: 3–20 characters\n'
      'Characters: Letters (a-z), numbers (0-9), underscores (_), and periods (.)\n'
      'Unique: Your nickname must be one-of-a-kind\n'
      'No spaces or special characters (@, #, -, etc.)\n'
      'No impersonation of others, brands, or "official" accounts\n'
      'No offensive language or hate speech\n'
      'No excessive repetition (e.g., "aaa", "___", "ooo")\n'
      'Cannot start with a number or period';

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      backgroundColor: Colors.transparent,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                color: AppColor.surfaceMuted,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.error_outline_rounded,
                color: AppColor.primary,
                size: 34,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Username Rules',
              style: TextStyle(
                fontSize: 34 / 2,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: AppColor.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.42,
              ),
              child: SingleChildScrollView(
                child: _rulesAndFooter(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: AppColor.primary,
                  foregroundColor: Colors.white,
                  textStyle: TextStyle(
                    fontSize: 31 / 2,
                    fontWeight: FontWeight.w700,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rulesAndFooter() {
    final lines = _rulesText.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lines.length; i++) ...[
          _BulletRuleLine(text: lines[i]),
          if (i < lines.length - 1) const SizedBox(height: 0),
        ],
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: Text.rich(
            textAlign: TextAlign.start,
            TextSpan(
              style: TextStyle(
                fontSize: 15,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: AppColor.textSecondary,
              ),
              children: const [
                TextSpan(
                  text: 'You can change your nickname once every ',
                ),
                TextSpan(
                  text: '30 days',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: '. Choose wisely!'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BulletRuleLine extends StatelessWidget {
  const _BulletRuleLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 15,
      height: 1.2,
      fontWeight: FontWeight.w500,
      color: AppColor.textSecondary,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('• ', style: style.copyWith(fontWeight: FontWeight.w600)),
        Expanded(
          child: Text(text, style: style),
        ),
      ],
    );
  }
}
