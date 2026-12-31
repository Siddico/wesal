import 'package:geolocator/geolocator.dart';
import 'package:wassal/core/utils/location_service.dart';
import 'package:wassal/core/utils/road_distance_service.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

List<String> extractAvailableCities(List<MosqueEntity> mosques) {
  final cities = mosques
      .map((m) => m.city.trim())
      .where((c) => c.isNotEmpty)
      .toSet()
      .toList()
    ..sort();
  return cities;
}

double sortDistanceForMosque({
  required MosqueEntity mosque,
  required Map<String, RoadEstimate> roadEstimates,
  required double latitude,
  required double longitude,
}) {
  final road = roadEstimates[mosque.id];
  if (road != null) return road.distanceKm;
  if (!LocationService.isValidCoordinate(mosque.latitude, mosque.longitude)) {
    return double.infinity;
  }
  return Geolocator.distanceBetween(
        latitude,
        longitude,
        mosque.latitude,
        mosque.longitude,
      ) /
      1000.0;
}

List<MosqueEntity> filterAndSortMosques({
  required List<MosqueEntity> source,
  required String? selectedCity,
  required String searchQuery,
  required bool onlyAlwaysDua,
  required bool showMyMosques,
  required String? currentUid,
  required int selectedSorting,
  required bool hasUserLocation,
  required double latitude,
  required double longitude,
  required Map<String, RoadEstimate> roadEstimates,
}) {
  var list = List<MosqueEntity>.from(source);
  if (selectedCity != null) {
    list = list.where((m) => m.city.trim() == selectedCity).toList();
  }
  final q = searchQuery.trim().toLowerCase();
  if (q.isNotEmpty) {
    list = list.where((m) {
      return m.name.toLowerCase().contains(q) ||
          m.city.toLowerCase().contains(q) ||
          (m.detailedAddress ?? '').toLowerCase().contains(q) ||
          (m.formattedAddress ?? '').toLowerCase().contains(q);
    }).toList();
  }
  if (onlyAlwaysDua) {
    list = list.where((m) => m.duaRepetition == DuaRepetition.always).toList();
  }
  if (showMyMosques && currentUid != null) {
    list = list.where((m) => m.createdBy == currentUid).toList();
  }
  if (selectedSorting == 1 || !hasUserLocation) {
    list.sort((a, b) => b.rating.compareTo(a.rating));
  } else {
    list.sort(
      (a, b) => sortDistanceForMosque(
        mosque: a,
        roadEstimates: roadEstimates,
        latitude: latitude,
        longitude: longitude,
      ).compareTo(
        sortDistanceForMosque(
          mosque: b,
          roadEstimates: roadEstimates,
          latitude: latitude,
          longitude: longitude,
        ),
      ),
    );
  }
  return list;
}
