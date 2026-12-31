import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/utils/location_service.dart';
import 'package:wassal/core/utils/road_distance_service.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

class HomeLocationHelper {
  final LocationService locationService;
  final RoadDistanceService roadDistanceService;

  HomeLocationHelper({
    required this.locationService,
    required this.roadDistanceService,
  });

  Future<LocationResult> resolve({bool silent = false}) {
    return locationService.resolveCurrentLocation(
      requestPermission: !silent,
      accuracy: LocationAccuracy.low,
      timeout: const Duration(seconds: 8),
    );
  }

  Future<bool> handleBannerAction(
    BuildContext context,
    LocationStatus status, {
    required VoidCallback onMarkSettingsReturn,
    required Future<LocationResult> Function() onRetry,
  }) async {
    if (status == LocationStatus.serviceDisabled) {
      onMarkSettingsReturn();
      final opened = await locationService.openLocationSettings();
      if (!opened && context.mounted) {
        ErrorHandler.showErrorSnackBar(context, 'افتح إعدادات الهاتف وفعّل خدمة الموقع (GPS)');
      }
      return opened;
    }
    if (status == LocationStatus.permissionDeniedForever) {
      onMarkSettingsReturn();
      final opened = await locationService.openAppSettings();
      if (!opened && context.mounted) {
        ErrorHandler.showErrorSnackBar(context, 'افتح إعدادات التطبيق واسمح بالوصول للموقع');
      }
      return opened;
    }
    final result = await onRetry();
    if (context.mounted && !result.isSuccess && result.userMessage.isNotEmpty) {
      ErrorHandler.showErrorSnackBar(context, result.userMessage);
    }
    return result.isSuccess;
  }

  Future<Map<String, RoadEstimate>> fetchRoadEstimates({
    required double userLat,
    required double userLng,
    required List<MosqueEntity> mosques,
  }) {
    if (mosques.isEmpty) return Future.value(const {});
    return roadDistanceService.fetchEstimates(
      userLatitude: userLat,
      userLongitude: userLng,
      destinations: mosques.map((m) => (id: m.id, lat: m.latitude, lng: m.longitude)).toList(),
    );
  }
}
