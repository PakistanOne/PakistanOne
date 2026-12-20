import 'package:flutter/material.dart';
import 'package:pakistanone/core/theme/app_colors.dart';

import 'package:pakistanone/shared/widgets/app_text.dart';

/// A utility class to show premium, consistent snackbars across the app.
class SnackbarUtil {
  static void _showSnackbar(
    BuildContext context,
    String message,
    Color backgroundColor,
    IconData icon,
  ) {
    // Hide any currently showing snackbar to prevent queuing issues during rapid taps
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: AppText(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        elevation: 6,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Success Snackbar (Soft Green)
  static void showSuccess(BuildContext context, String message) {
    _showSnackbar(
      context,
      message,
      AppColors
          .primaryGreen, // You could use a custom success color, but primaryGreen fits well
      Icons.check_circle_outline,
    );
  }

  /// Error Snackbar (Soft Red)
  static void showError(BuildContext context, String message) {
    _showSnackbar(
      context,
      message,
      const Color(0xFFE57373), // Soft Red
      Icons.error_outline,
    );
  }

  /// Warning Snackbar (Soft Amber)
  static void showWarning(BuildContext context, String message) {
    _showSnackbar(
      context,
      message,
      const Color(0xFFFFB74D), // Soft Amber
      Icons.warning_amber_rounded,
    );
  }

  /// Info Snackbar (Primary Theme)
  static void showInfo(BuildContext context, String message) {
    _showSnackbar(
      context,
      message,
      AppColors.primaryGreen.withValues(
        alpha: 0.9,
      ), // Slightly transparent primary
      Icons.info_outline,
    );
  }
}
