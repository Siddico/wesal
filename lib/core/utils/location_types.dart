import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

enum LocationStatus {
  success,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  invalidCoordinates,
  error,
}

extension LocationStatusMessage on LocationStatus {
  String get userMessage => switch (this) {
        LocationStatus.success => '',
        LocationStatus.serviceDisabled => 'خدمة الموقع (GPS) غير مفعّلة.',
        LocationStatus.permissionDenied => 'اسمح بالوصول للموقع لعرض المساجد الأقرب إليك.',
        LocationStatus.permissionDeniedForever => 'تم إيقاف إذن الموقع — يمكنك تفعيله من إعدادات التطبيق.',
        LocationStatus.timeout => 'تعذر التقاط إشارة الموقع حالياً. تأكد من الإشارة وحاول مجدداً.',
        LocationStatus.invalidCoordinates => 'إحداثيات الموقع غير صالحة.',
        LocationStatus.error => 'تعذر تحديد موقعك حالياً.',
      };
}

class LocationResult {
  final LocationStatus status;
  final Position? position;
  final bool isFromCache;

  const LocationResult({
    required this.status,
    this.position,
    this.isFromCache = false,
  });

  bool get isSuccess => status == LocationStatus.success && position != null;
  String get userMessage => status.userMessage;
}

bool isValidGeoCoordinate(double? lat, double? lng) {
  if (lat == null || lng == null) return false;
  if (!lat.isFinite || !lng.isFinite) return false;
  if (lat < -90.0 || lat > 90.0 || lng < -180.0 || lng > 180.0) return false;
  if (lat.abs() < 0.0001 && lng.abs() < 0.0001) return false;
  return true;
}

String formatGeoDistanceKm(double km, {int? durationMinutes}) {
  if (!km.isFinite || km < 0) return '';
  final dist = km < 1.0
      ? '${(km * 1000).round()} م'
      : (km >= 100.0 ? '${km.round()} كم' : '${km.toStringAsFixed(1)} كم');
  if (durationMinutes != null && durationMinutes > 0 && durationMinutes < 600) {
    return '$dist • $durationMinutes د';
  }
  return dist;
}

Future<String?> reverseGeocodeCityName(double lat, double lng) async {
  if (!isValidGeoCoordinate(lat, lng)) return null;
  try {
    final placemarks = await placemarkFromCoordinates(lat, lng)
        .timeout(const Duration(seconds: 5));
    if (placemarks.isEmpty) return null;
    final p = placemarks.first;
    return [p.locality, p.subAdministrativeArea, p.administrativeArea]
        .firstWhere((e) => e != null && e.trim().isNotEmpty, orElse: () => null);
  } catch (_) {
    return null;
  }
}

Future<Position?> forwardGeocodeAddress(String address) async {
  if (address.trim().isEmpty) return null;
  try {
    final list = await locationFromAddress(address).timeout(const Duration(seconds: 5));
    if (list.isEmpty) return null;
    final loc = list.first;
    if (!isValidGeoCoordinate(loc.latitude, loc.longitude)) return null;
    return Position(
      longitude: loc.longitude, latitude: loc.latitude, timestamp: DateTime.now(),
      accuracy: 0, altitude: 0, heading: 0, speed: 0, speedAccuracy: 0,
      altitudeAccuracy: 0, headingAccuracy: 0, isMocked: false,
    );
  } catch (_) {
    return null;
  }
}
