import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/utils/location_service.dart';
import 'package:wassal/core/utils/road_distance_service.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/domain/repositories/mosque_repository.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_location_helper.dart';

class HomeDataController extends ChangeNotifier {
  static const int pageSize = 20;

  final MosqueRepository repo = getIt<MosqueRepository>();
  final HomeLocationHelper locationHelper = HomeLocationHelper(
    locationService: LocationService(),
    roadDistanceService: getIt<RoadDistanceService>(),
  );

  final List<MosqueEntity> loadedMosques = [];
  final Map<String, RoadEstimate> roadEstimates = {};
  DocumentSnapshot<Map<String, dynamic>>? _lastDoc;

  bool hasMore = true;
  bool isInitialLoading = true;
  bool isLoadingMore = false;
  bool hasUserLocation = false;
  String? loadError;
  double latitude = 24.7136;
  double longitude = 46.6753;
  LocationStatus locationStatus = LocationStatus.permissionDenied;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> init() async {
    final last = await locationHelper.locationService.getLastKnownValidPosition();
    if (last != null) {
      latitude = last.latitude;
      longitude = last.longitude;
      hasUserLocation = true;
      locationStatus = LocationStatus.success;
    } else {
      locationStatus = await locationHelper.locationService.checkStatus();
    }
    await loadFirstPage();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!_disposed) getUserLocation(silent: true);
    });
  }

  Future<void> loadFirstPage() async {
    isInitialLoading = true;
    loadError = null;
    _lastDoc = null;
    hasMore = true;
    _notify();
    final res = await repo.getApprovedMosquesPage(limit: pageSize);
    if (_disposed) return;
    res.fold(
      (_) {
        loadError = 'تعذر تحميل المساجد. تحقق من اتصالك بالإنترنت.';
        isInitialLoading = false;
        _notify();
      },
      (p) {
        loadedMosques
          ..clear()
          ..addAll(p.mosques);
        _lastDoc = p.lastDocument;
        hasMore = p.hasMore;
        isInitialLoading = false;
        _notify();
        enrichRoadDistances(p.mosques);
      },
    );
  }

  Future<void> loadNextPage() async {
    if (isLoadingMore || !hasMore || _lastDoc == null) return;
    isLoadingMore = true;
    _notify();
    final res = await repo.getApprovedMosquesPage(lastDocument: _lastDoc, limit: pageSize);
    if (_disposed) return;
    res.fold(
      (_) {
        isLoadingMore = false;
        _notify();
      },
      (p) {
        final ids = loadedMosques.map((m) => m.id).toSet();
        final fresh = p.mosques.where((m) => !ids.contains(m.id)).toList();
        loadedMosques.addAll(fresh);
        _lastDoc = p.lastDocument;
        hasMore = p.hasMore;
        isLoadingMore = false;
        _notify();
        enrichRoadDistances(fresh);
      },
    );
  }

  Future<LocationResult> getUserLocation({bool silent = false}) async {
    final res = await locationHelper.resolve(silent: silent);
    if (_disposed) return res;
    if (res.isSuccess && res.position != null) {
      final p = res.position!;
      if ((p.latitude - latitude).abs() > 0.001 ||
          (p.longitude - longitude).abs() > 0.001 ||
          !hasUserLocation ||
          locationStatus != LocationStatus.success) {
        latitude = p.latitude;
        longitude = p.longitude;
        hasUserLocation = true;
        locationStatus = LocationStatus.success;
        _notify();
        enrichRoadDistances(loadedMosques);
      }
    } else if (locationStatus != res.status ||
        res.status == LocationStatus.serviceDisabled ||
        res.status == LocationStatus.permissionDeniedForever) {
      locationStatus = res.status;
      if (res.status != LocationStatus.timeout && res.status != LocationStatus.error) {
        hasUserLocation = false;
      }
      _notify();
    }
    return res;
  }

  Future<void> enrichRoadDistances(List<MosqueEntity> mosques) async {
    if (!hasUserLocation || mosques.isEmpty) return;
    final est = await locationHelper.fetchRoadEstimates(userLat: latitude, userLng: longitude, mosques: mosques);
    if (!_disposed && est.isNotEmpty) {
      roadEstimates.addAll(est);
      _notify();
    }
  }
}
