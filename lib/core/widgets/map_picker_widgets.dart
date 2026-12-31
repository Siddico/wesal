import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/location_service.dart';

class PickedLocation {
  final double latitude;
  final double longitude;
  final String? city;
  final String? formattedAddress;

  const PickedLocation({
    required this.latitude,
    required this.longitude,
    this.city,
    this.formattedAddress,
  });
}

Future<({String? city, String? address})?> reverseGeocodeMapPoint(LatLng point) async {
  if (!LocationService.isValidCoordinate(point.latitude, point.longitude)) return null;
  final placemarks = await placemarkFromCoordinates(point.latitude, point.longitude)
      .timeout(const Duration(seconds: 5));
  if (placemarks.isEmpty) return (city: null, address: null);
  final place = placemarks.first;
  final city = [place.locality, place.subAdministrativeArea, place.administrativeArea]
      .firstWhere((e) => e != null && e.trim().isNotEmpty, orElse: () => null);
  final parts = <String>[
    if (place.street?.trim().isNotEmpty == true) place.street!.trim(),
    if (place.subLocality?.trim().isNotEmpty == true) place.subLocality!.trim(),
    if (city != null) city.trim(),
  ];
  return (city: city?.trim(), address: parts.isEmpty ? null : parts.join('، '));
}

class MapPickerConfirmSheet extends StatelessWidget {
  final bool isGeocoding;
  final String? address;
  final LatLng selectedCenter;
  final VoidCallback onConfirm;

  const MapPickerConfirmSheet({
    super.key,
    required this.isGeocoding,
    required this.address,
    required this.selectedCenter,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Positioned(
      left: 16,
      right: 16,
      bottom: 24,
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.surfaceElevated,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.border),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: 18, offset: const Offset(0, 6))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.mapPin, color: palette.gold, size: 19),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isGeocoding
                          ? 'جاري تحديد العنوان...'
                          : (address ?? '${selectedCenter.latitude.toStringAsFixed(5)}, ${selectedCenter.longitude.toStringAsFixed(5)}'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: onConfirm,
                icon: const Icon(LucideIcons.check, size: 18),
                label: const Text('تأكيد الموقع'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
