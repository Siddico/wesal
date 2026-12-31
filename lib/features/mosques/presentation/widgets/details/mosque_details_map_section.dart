import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/map_launcher.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

class MosqueDetailsMapCard extends StatelessWidget {
  final MosqueEntity mosque;

  const MosqueDetailsMapCard({super.key, required this.mosque});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final point = LatLng(mosque.latitude, mosque.longitude);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 168,
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: point,
                initialZoom: 15,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
                onTap: (_, _) => MapLauncher.openDirections(
                  latitude: mosque.latitude,
                  longitude: mosque.longitude,
                  label: mosque.name,
                  context: context,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.wassal.app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: point,
                      width: 44,
                      height: 44,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF0E1D30),
                          border: Border.all(color: palette.gold, width: 2.5),
                        ),
                        child: Icon(
                          LucideIcons.landmark,
                          size: 20,
                          color: palette.gold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            PositionedDirectional(
              bottom: 10,
              end: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E1D30).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.externalLink,
                        size: 13, color: Colors.white),
                    SizedBox(width: 5),
                    Text(
                      'افتح بالخرائط',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
