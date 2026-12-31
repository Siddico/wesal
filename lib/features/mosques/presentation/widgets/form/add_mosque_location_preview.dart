import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';

class AddMosqueLocationPreview extends StatelessWidget {
  final bool hasPickedLocation;
  final double latitude;
  final double longitude;
  final String? formattedAddress;
  final VoidCallback onTap;

  const AddMosqueLocationPreview({
    super.key,
    required this.hasPickedLocation,
    required this.latitude,
    required this.longitude,
    required this.formattedAddress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (!hasPickedLocation) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          decoration: BoxDecoration(
            color: palette.goldSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.gold.withValues(alpha: 0.4)),
          ),
          child: Column(
            children: [
              GlassIconBadge(icon: LucideIcons.mapPinPlus, color: palette.gold, size: 48, iconSize: 22, radius: 16),
              const SizedBox(height: 10),
              Text('اضغط لاختيار موقع المسجد', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 2),
              Text('يُفتح في خريطة داخل التطبيق', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.textSecondary)),
            ],
          ),
        ),
      );
    }

    final point = LatLng(latitude, longitude);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.gold.withValues(alpha: 0.45)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 138,
              child: Stack(
                children: [
                  IgnorePointer(
                    child: FlutterMap(
                      key: ValueKey('${latitude.toStringAsFixed(5)}_${longitude.toStringAsFixed(5)}'),
                      options: MapOptions(
                        initialCenter: point,
                        initialZoom: 15,
                        interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                      ),
                      children: [
                        TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.wassal.app'),
                        MarkerLayer(markers: [
                          Marker(
                            point: point, width: 40, height: 40,
                            child: GlassIconBadge(
                              icon: LucideIcons.landmark, color: palette.gold, iconColor: const Color(0xFF0E1D30),
                              size: 36, iconSize: 18, radius: 18, filled: true,
                            ),
                          ),
                        ]),
                      ],
                    ),
                  ),
                  PositionedDirectional(
                    top: 10, end: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: palette.surfaceElevated.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.pencil, size: 12, color: palette.textPrimary),
                          const SizedBox(width: 4),
                          Text('تعديل', style: Theme.of(context).textTheme.labelSmall),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: palette.brandSoft,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(LucideIcons.circleCheck, size: 16, color: palette.success),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      formattedAddress?.trim().isNotEmpty == true
                          ? formattedAddress!
                          : '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
