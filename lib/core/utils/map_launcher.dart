import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/utils/location_service.dart';
import 'package:wassal/core/widgets/mosque_map_viewer_page.dart';

/// Opens a REAL native maps app directly:
/// - Android: explicit package targeting via MethodChannel (Google Maps ->
///   Huawei Petal Maps -> Waze). Never hijacked by Zoom or opened in Chrome!
/// - iOS: Google Maps app -> Apple Maps app.
/// - Fallback (when no maps app is installed): opens the sleek in-app
///   [MosqueMapViewerPage] instead of forcing a browser open.
class MapLauncher {
  static const _channel = MethodChannel('com.wassal.app/maps');

  static Future<bool> openDirections({
    required double latitude,
    required double longitude,
    String? label,
    BuildContext? context,
  }) async {
    if (!LocationService.isValidCoordinate(latitude, longitude)) {
      if (context != null && context.mounted) {
        ErrorHandler.showErrorSnackBar(
          context,
          'إحداثيات المسجد غير صالحة لفتح الاتجاهات',
        );
      }
      return false;
    }

    final safeLabel = (label == null || label.trim().isEmpty)
        ? 'المسجد'
        : label.trim();

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final opened = await _channel.invokeMethod<bool>(
          'openNativeMap',
          <String, dynamic>{
            'lat': latitude,
            'lng': longitude,
            'label': safeLabel,
          },
        );
        if (opened == true) return true;
      } catch (_) {
        // Fall through to in-app viewer below.
      }
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      final coords = '$latitude,$longitude';
      final encodedLabel = Uri.encodeComponent(safeLabel);
      final iosUris = [
        Uri.parse('comgooglemaps://?daddr=$coords&directionsmode=driving'),
        Uri.parse('maps://?daddr=$coords&q=$encodedLabel'),
      ];
      for (final uri in iosUris) {
        try {
          final ok = await launchUrl(
            uri,
            mode: LaunchMode.externalNonBrowserApplication,
          );
          if (ok) return true;
        } catch (_) {}
      }
    }

    // No native maps app available -> open inside our own app (not browser!).
    if (context != null && context.mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MosqueMapViewerPage(
            latitude: latitude,
            longitude: longitude,
            label: safeLabel,
          ),
        ),
      );
      return true;
    }

    return false;
  }
}
