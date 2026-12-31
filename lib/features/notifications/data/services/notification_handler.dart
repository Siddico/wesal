import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/firebase_options.dart';

/// Top-level background handler invoked when an FCM push arrives while the app
/// is in the background or terminated. Must be a top-level entry-point function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {}
  if (kDebugMode) {
    debugPrint('FCM background message: ${message.messageId}');
  }
}

/// Coordinates foreground pop-ups, background taps, and terminated-app deep-links.
class NotificationHandler {
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    _initialized = true;

    try {
      final messaging = FirebaseMessaging.instance;

      // Ensure iOS shows native banner/sound/badge even while app is open.
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // Foreground FCM push -> sleek top pop-up toast inside the app.
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final ctx = navigatorKey.currentContext;
        if (ctx == null || !ctx.mounted) return;
        final title = message.notification?.title ??
            (message.data['title'] as String?) ??
            '';
        final body = message.notification?.body ??
            (message.data['body'] as String?) ??
            '';
        final text = [title, body].where((s) => s.trim().isNotEmpty).join(' — ');
        if (text.isNotEmpty) {
          ErrorHandler.showSuccessSnackBar(ctx, text);
        }
      });

      // Background -> user tapped the notification.
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        _navigateForMessage(message);
      });

      // Terminated (cold-start) -> user tapped the notification to launch app.
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        Future.delayed(const Duration(milliseconds: 1950), () {
          _navigateForMessage(initialMessage);
        });
      }
    } catch (_) {
      // Safe no-op on devices without Google Play Services (e.g., HMS Huawei).
    }
  }

  /// Routes safely based on FCM `data` payload.
  static void _navigateForMessage(RemoteMessage message) {
    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;

    final target = resolveRouteFromData(message.data);
    if (target != null) {
      ctx.go(target);
    }
  }

  /// Exposed helper for unit testing deep-link resolution.
  static String? resolveRouteFromData(Map<String, dynamic> data) {
    final explicitRoute = safeInternalRedirect(data['route'] as String?);
    if (explicitRoute != null) return explicitRoute;

    final type = (data['type'] as String? ?? '').toLowerCase();
    final mosqueId = (data['mosqueId'] as String? ?? '').trim();

    if (type == 'report' || type == 'admin' || type == 'pending_mosque') {
      return AppRoutes.adminPanel;
    }
    if (mosqueId.isNotEmpty) {
      return '/mosque/$mosqueId';
    }
    return AppRoutes.home;
  }
}
