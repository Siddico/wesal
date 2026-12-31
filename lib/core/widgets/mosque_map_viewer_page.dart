import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/wassal_back_button.dart';

/// In-app OpenStreetMap viewer shown when no native maps app is installed.
class MosqueMapViewerPage extends StatelessWidget {
  final double latitude;
  final double longitude;
  final String label;

  const MosqueMapViewerPage({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final point = LatLng(latitude, longitude);
    return Scaffold(
      appBar: AppBar(
        leading: const WassalBackButton(),
        leadingWidth: 56,
        title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(initialCenter: point, initialZoom: 16, minZoom: 3, maxZoom: 19),
            children: [
              TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.wassal.app'),
              MarkerLayer(
                markers: [
                  Marker(
                    point: point,
                    width: 48,
                    height: 48,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF0E1D30),
                        border: Border.all(color: palette.gold, width: 2.5),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.28), blurRadius: 10, offset: const Offset(0, 3))],
                      ),
                      child: Icon(LucideIcons.landmark, size: 22, color: palette.gold),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.surfaceElevated,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.border),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.14), blurRadius: 18, offset: const Offset(0, 6))],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'لم يتم العثور على تطبيق خرائط مثبت على جهازك. يمكنك استخدام الخريطة هنا مباشرة أو نسخ الإحداثيات.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(ClipboardData(text: '$latitude,$longitude'));
                              if (context.mounted) ErrorHandler.showSuccessSnackBar(context, 'تم نسخ الإحداثيات');
                            },
                            icon: const Icon(LucideIcons.copy, size: 16),
                            label: const Text('نسخ الإحداثيات'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => launchUrl(
                              Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude'),
                              mode: LaunchMode.externalApplication,
                            ),
                            icon: const Icon(LucideIcons.externalLink, size: 16),
                            label: const Text('فتح بالمتصفح'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
