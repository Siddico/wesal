import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:wassal/core/utils/error_messages.dart';
import 'package:wassal/core/utils/wassal_toast.dart';

class ErrorHandler {
  static OverlayEntry? _activeToast;
  static Timer? _dismissTimer;

  /// Converts technical exceptions into user-friendly Arabic messages.
  static String getErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      return mapFirebaseAuthErrorMessage(error);
    } else if (error is FirebaseException) {
      return mapFirebaseErrorMessage(error);
    } else if (error is String) {
      final trimmed = error.replaceFirst('Exception: ', '').trim();
      if (RegExp(r'[\u0600-\u06FF]').hasMatch(trimmed)) return trimmed;
      return mapExceptionErrorMessage(Exception(trimmed));
    } else if (error is Exception) {
      return mapExceptionErrorMessage(error);
    }
    return 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
  }

  static void _dismissActive() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    final active = _activeToast;
    _activeToast = null;
    if (active != null) {
      try {
        active.remove();
      } catch (_) {}
    }
  }

  static void _showToast(BuildContext context, String message, ToastTone tone) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    // Capture ThemeData BEFORE the caller's BuildContext can deactivate on navigation.
    final capturedTheme = Theme.of(context);
    _dismissActive();

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => WassalToastWidget(
        message: message,
        tone: tone,
        theme: capturedTheme,
        onDismiss: () {
          if (_activeToast == entry) _dismissActive();
        },
      ),
    );
    _activeToast = entry;
    overlay.insert(entry);
    _dismissTimer = Timer(const Duration(milliseconds: 3200), () {
      if (_activeToast == entry) _dismissActive();
    });
  }

  static void showErrorSnackBar(BuildContext context, dynamic error) =>
      _showToast(context, getErrorMessage(error), ToastTone.error);

  static void showSuccessSnackBar(BuildContext context, String message) =>
      _showToast(context, message, ToastTone.success);

  static void showInfoSnackBar(BuildContext context, String message) =>
      _showToast(context, message, ToastTone.info);
}
