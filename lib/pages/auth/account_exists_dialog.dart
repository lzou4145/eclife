import 'package:eclife/common/app_color.dart';
import 'package:flutter/material.dart';

class AccountExistsDialog extends StatelessWidget {
  const AccountExistsDialog({
    super.key,
    required this.email,
    this.onLogin,
    this.onUseDifferentEmail,
  });

  final String email;
  final VoidCallback? onLogin;
  final VoidCallback? onUseDifferentEmail;

  static Future<T?> show<T>({
    required BuildContext context,
    required String email,
    VoidCallback? onLogin,
    VoidCallback? onUseDifferentEmail,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) {
        return AccountExistsDialog(
          email: email,
          onLogin: onLogin,
          onUseDifferentEmail: onUseDifferentEmail,
        );
      },
    );
  }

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
              'Account already exists',
              style: TextStyle(
                fontSize: 34 / 2,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: AppColor.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            Text(
              'An account with $email is\nalready registered. Would you like to log in instead?',
              style: TextStyle(
                fontSize: 15,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: AppColor.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onLogin?.call();
                },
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
                child: const Text('Log in'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onUseDifferentEmail?.call();
                },
                style: OutlinedButton.styleFrom(
                  elevation: 0,
                  side: BorderSide(color: AppColor.border, width: 1),
                  foregroundColor: AppColor.textPrimary,
                  textStyle: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                child: const Text('Use a different email'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
