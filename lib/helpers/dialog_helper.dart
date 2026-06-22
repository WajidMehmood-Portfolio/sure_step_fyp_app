import 'package:flutter/material.dart';
import 'app_theme.dart';
import '../widgets/modern_widgets.dart';

class DialogHelper {
  static Future<void> showSuccessDialog(
    BuildContext context,
    String message, {
    VoidCallback? onClose,
  }) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _BaseDialog(
        title: 'Success',
        message: message,
        icon: Icons.check_circle_rounded,
        iconColor: AppTheme.success,
        primaryActionText: 'Got it',
        onPrimaryAction: () {
          Navigator.pop(context);
          onClose?.call();
        },
      ),
    );
  }

  static Future<void> showErrorDialog(
    BuildContext context,
    String message, {
    VoidCallback? onClose,
  }) async {
    await showDialog(
      context: context,
      builder: (context) => _BaseDialog(
        title: 'Error',
        message: message,
        icon: Icons.error_outline_rounded,
        iconColor: AppTheme.error,
        primaryActionText: 'Try Again',
        onPrimaryAction: () {
          Navigator.pop(context);
          onClose?.call();
        },
      ),
    );
  }

  static void showLoadingDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppLoadingIndicator(),
              const SizedBox(height: 24),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void hideLoadingDialog(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  static Future<void> showRetryDialog(
    BuildContext context,
    String title,
    String message, {
    VoidCallback? onRetry,
    VoidCallback? onCancel,
  }) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _BaseDialog(
        title: title,
        message: message,
        icon: Icons.refresh_rounded,
        iconColor: AppTheme.warning,
        primaryActionText: 'Retry',
        onPrimaryAction: () {
          Navigator.pop(context);
          onRetry?.call();
        },
        secondaryActionText: 'Cancel',
        onSecondaryAction: () {
          Navigator.pop(context);
          onCancel?.call();
        },
      ),
    );
  }
}

class _BaseDialog extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final Color iconColor;
  final String primaryActionText;
  final VoidCallback onPrimaryAction;
  final String? secondaryActionText;
  final VoidCallback? onSecondaryAction;

  const _BaseDialog({
    required this.title,
    required this.message,
    required this.icon,
    required this.iconColor,
    required this.primaryActionText,
    required this.onPrimaryAction,
    this.secondaryActionText,
    this.onSecondaryAction,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 32),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 32),
            GradientButton(
              text: primaryActionText,
              onPressed: onPrimaryAction,
            ),
            if (secondaryActionText != null) ...[
              const SizedBox(height: 12),
              SecondaryButton(
                text: secondaryActionText!,
                onPressed: onSecondaryAction ?? () => Navigator.pop(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
