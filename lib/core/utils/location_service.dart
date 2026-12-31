import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:wassal/core/utils/location_types.dart';

export 'package:wassal/core/utils/location_types.dart'
    show LocationResult, LocationStatus, LocationStatusMessage;

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  Future<LocationResult>? _inFlightRequest;

  static bool isValidCoordinate(double? lat, double? lng) =>
      isValidGeoCoordinate(lat, lng);

  static String formatDistanceKm(double km, {int? durationMinutes}) =>
      formatGeoDistanceKm(km, durationMinutes: durationMinutes);

  Future<LocationStatus> checkStatus() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationStatus.serviceDisabled;
      }
      return switch (await Geolocator.checkPermission()) {
        LocationPermission.always || LocationPermission.whileInUse => LocationStatus.success,
        LocationPermission.deniedForever => LocationStatus.permissionDeniedForever,
        _ => LocationStatus.permissionDenied,
      };
    } catch (_) {
      return LocationStatus.error;
    }
  }

  Future<Position?> getLastKnownValidPosition() async {
    try {
      if (await checkStatus() != LocationStatus.success) return null;
      final last = await Geolocator.getLastKnownPosition();
      return (last == null || !isValidCoordinate(last.latitude, last.longitude)) ? null : last;
    } catch (_) {
      return null;
    }
  }

  Future<LocationStatus> ensurePermission({bool requestIfDenied = true}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationStatus.serviceDisabled;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestIfDenied) {
        permission = await Geolocator.requestPermission();
      }
      return switch (permission) {
        LocationPermission.always || LocationPermission.whileInUse => LocationStatus.success,
        LocationPermission.deniedForever => LocationStatus.permissionDeniedForever,
        _ => LocationStatus.permissionDenied,
      };
    } catch (_) {
      return LocationStatus.error;
    }
  }

  Future<LocationResult> resolveCurrentLocation({
    bool requestPermission = true,
    LocationAccuracy accuracy = LocationAccuracy.medium,
    Duration timeout = const Duration(seconds: 9),
  }) {
    final active = _inFlightRequest;
    if (active != null) return active;
    final future = _resolveInternal(
      requestPermission: requestPermission,
      accuracy: accuracy,
      timeout: timeout,
    ).whenComplete(() => _inFlightRequest = null);
    _inFlightRequest = future;
    return future;
  }

  Future<LocationResult> _resolveInternal({
    required bool requestPermission,
    required LocationAccuracy accuracy,
    required Duration timeout,
  }) async {
    final permStatus = await ensurePermission(requestIfDenied: requestPermission);
    if (permStatus != LocationStatus.success) {
      return LocationResult(status: permStatus);
    }
    try {
      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: accuracy, timeLimit: timeout);
      if (!isValidCoordinate(pos.latitude, pos.longitude)) {
        return const LocationResult(status: LocationStatus.invalidCoordinates);
      }
      return LocationResult(status: LocationStatus.success, position: pos);
    } on TimeoutException {
      final fb = await getLastKnownValidPosition();
      return fb != null
          ? LocationResult(status: LocationStatus.success, position: fb, isFromCache: true)
          : const LocationResult(status: LocationStatus.timeout);
    } on LocationServiceDisabledException {
      return const LocationResult(status: LocationStatus.serviceDisabled);
    } on PermissionDeniedException {
      return const LocationResult(status: LocationStatus.permissionDenied);
    } catch (_) {
      final fb = await getLastKnownValidPosition();
      return fb != null
          ? LocationResult(status: LocationStatus.success, position: fb, isFromCache: true)
          : const LocationResult(status: LocationStatus.error);
    }
  }

  Future<bool> requestLocationPermission() async => (await ensurePermission()) == LocationStatus.success;
  Future<Position?> getCurrentLocation() async => (await resolveCurrentLocation(accuracy: LocationAccuracy.high)).position;
  Future<bool> openLocationSettings() async { try { return await Geolocator.openLocationSettings(); } catch (_) { return false; } }
  Future<bool> openAppSettings() async { try { return await Geolocator.openAppSettings(); } catch (_) { return false; } }
  Future<String?> getCityFromCoordinates(double lat, double lng) => reverseGeocodeCityName(lat, lng);
  Future<Position?> getLocationFromAddress(String address) => forwardGeocodeAddress(address);
}
