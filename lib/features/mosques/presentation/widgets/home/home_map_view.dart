import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/location_service.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_map_preview_card.dart';

class HomeMapView extends StatelessWidget {
  final MapController mapController;
  final List<MosqueEntity> mosques;
  final bool hasUserLocation;
  final double latitude;
  final double longitude;
  final MosqueEntity? selectedMosque;
  final ValueChanged<MosqueEntity?> onSelectMosque;
  final VoidCallback onRecenter;
  final double bottomClearance;

  const HomeMapView({
    super.key,
    required this.mapController,
    required this.mosques,
    required this.hasUserLocation,
    required this.latitude,
    required this.longitude,
    required this.selectedMosque,
    required this.onSelectMosque,
    required this.onRecenter,
    required this.bottomClearance,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final validMosques = mosques
        .where((m) => LocationService.isValidCoordinate(m.latitude, m.longitude))
        .toList();
    final initialCenter = hasUserLocation
        ? LatLng(latitude, longitude)
        : (validMosques.isNotEmpty
            ? LatLng(validMosques.first.latitude, validMosques.first.longitude)
            : LatLng(latitude, longitude));

    final markers = <Marker>[
      if (hasUserLocation)
        Marker(
          point: LatLng(latitude, longitude),
          width: 24,
          height: 24,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF2563EB),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.35),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        ),
      ...validMosques.map((mosque) {
        final isSelected = selectedMosque?.id == mosque.id;
        final isGold = mosque.duaRepetition == DuaRepetition.always;
        return Marker(
          point: LatLng(mosque.latitude, mosque.longitude),
          width: isSelected ? 52 : 42,
          height: isSelected ? 52 : 42,
          child: GestureDetector(
            onTap: () => onSelectMosque(mosque),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isGold ? palette.gold : const Color(0xFF0E1D30),
                border: Border.all(color: Colors.white, width: isSelected ? 3 : 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: isSelected ? 10 : 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                LucideIcons.landmark,
                size: isSelected ? 22 : 18,
                color: isGold ? const Color(0xFF0E1D30) : Colors.white,
              ),
            ),
          ),
        );
      }),
    ];

    return Stack(
      children: [
        FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: initialCenter,
            initialZoom: hasUserLocation || validMosques.isNotEmpty ? 13 : 6,
            minZoom: 3,
            maxZoom: 19,
            onTap: (_, _) => onSelectMosque(null),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.wassal.app',
            ),
            MarkerLayer(markers: markers),
          ],
        ),
        PositionedDirectional(
          top: 12,
          end: 12,
          child: Material(
            color: palette.surface,
            shape: const CircleBorder(),
            elevation: 3,
            child: IconButton(
              tooltip: 'موقعي الحالي',
              onPressed: onRecenter,
              icon: Icon(
                hasUserLocation ? LucideIcons.crosshair : LucideIcons.locateOff,
                color: hasUserLocation ? palette.textPrimary : palette.textSecondary,
              ),
            ),
          ),
        ),
        if (selectedMosque != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: bottomClearance - 8,
            child: HomeMapPreviewCard(
              mosque: selectedMosque!,
              onClose: () => onSelectMosque(null),
            ),
          ),
      ],
    );
  }
}
