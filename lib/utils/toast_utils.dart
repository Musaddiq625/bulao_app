import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:delightful_toast/delight_toast.dart';
import 'package:delightful_toast/toast/components/toast_card.dart';

/// A utility class to easily show delightful, premium toast messages.
class ToastUtils {
  const ToastUtils._();

  /// Shows a premium toast notification.
  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
    Widget? leading,
  }) {
    DelightToastBar(
      autoDismiss: true,
      builder: (context) => ToastCard(
        leading:
            leading ??
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: isError ? Colors.redAccent : const Color(0xFF6C63FF),
              size: 28,
            ),
        title: Text(
          message,
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
      ),
    ).show(context);
  }
}
