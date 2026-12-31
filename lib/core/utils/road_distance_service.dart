import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:wassal/core/utils/location_service.dart';

class RoadEstimate {
  final double distanceKm;
  final int durationMinutes;

  const RoadEstimate({
    required this.distanceKm,
    required this.durationMinutes,
  });
}

/// Computes real road driving distance & duration in ONE batched request using
/// the free public OSRM Table API (no API key, no billing).
/// Falls back silently if offline, invalid coords, or timed out.
class RoadDistanceService {
  static const String _baseUrl =
      'https://router.project-osrm.org/table/v1/driving';
  static const int _maxBatchSize = 25;
  static const int _maxCacheEntries = 200;

  final Map<String, RoadEstimate> _cache = {};

  String _cacheKey(
    double userLat,
    double userLng,
    double destLat,
    double destLng,
  ) {
    // Round user origin to ~100m grid so tiny GPS jitter reuses cache.
    final uLat = userLat.toStringAsFixed(3);
    final uLng = userLng.toStringAsFixed(3);
    final dLat = destLat.toStringAsFixed(4);
    final dLng = destLng.toStringAsFixed(4);
    return '$uLat,$uLng->$dLat,$dLng';
  }

  void _putCache(String key, RoadEstimate estimate) {
    if (_cache.length >= _maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = estimate;
  }

  /// Returns a map of `mosqueId -> RoadEstimate` for mosques near the user.
  Future<Map<String, RoadEstimate>> fetchEstimates({
    required double userLatitude,
    required double userLongitude,
    required List<({String id, double lat, double lng})> destinations,
  }) async {
    final result = <String, RoadEstimate>{};
    if (!LocationService.isValidCoordinate(userLatitude, userLongitude)) {
      return result;
    }

    final pending = <({String id, double lat, double lng, String key})>[];

    for (final dest in destinations) {
      if (!LocationService.isValidCoordinate(dest.lat, dest.lng)) continue;
      final key = _cacheKey(userLatitude, userLongitude, dest.lat, dest.lng);
      final cached = _cache[key];
      if (cached != null) {
        result[dest.id] = cached;
      } else {
        pending.add((id: dest.id, lat: dest.lat, lng: dest.lng, key: key));
      }
    }

    if (pending.isEmpty) return result;

    // Split into batches of 25 destinations per HTTP request.
    for (var i = 0; i < pending.length; i += _maxBatchSize) {
      final chunk = pending.sublist(
        i,
        i + _maxBatchSize > pending.length ? pending.length : i + _maxBatchSize,
      );

      final coordParts = <String>[
        '$userLongitude,$userLatitude',
        ...chunk.map((c) => '${c.lng},${c.lat}'),
      ];
      final uri = Uri.parse(
        '$_baseUrl/${coordParts.join(';')}?sources=0&annotations=distance,duration',
      );

      try {
        final response = await http
            .get(uri, headers: {'User-Agent': 'WassalApp/1.0'})
            .timeout(const Duration(seconds: 5));
        if (response.statusCode != 200) continue;

        final json = jsonDecode(response.body);
        if (json is! Map<String, dynamic>) continue;
        final distancesList = json['distances'];
        final durationsList = json['durations'];
        if (distancesList is! List ||
            distancesList.isEmpty ||
            durationsList is! List ||
            durationsList.isEmpty) {
          continue;
        }
        final distances = distancesList.first;
        final durations = durationsList.first;
        if (distances is! List || durations is! List) continue;

        for (var j = 0; j < chunk.length; j++) {
          if (j + 1 >= distances.length || j + 1 >= durations.length) continue;
          // Index 0 is the origin itself; destinations start at index 1.
          final distMeters = (distances[j + 1] as num?)?.toDouble();
          final durSeconds = (durations[j + 1] as num?)?.toDouble();
          if (distMeters == null ||
              durSeconds == null ||
              !distMeters.isFinite ||
              !durSeconds.isFinite ||
              distMeters < 0 ||
              durSeconds < 0) {
            continue;
          }

          final estimate = RoadEstimate(
            distanceKm: distMeters / 1000.0,
            durationMinutes: (durSeconds / 60.0).ceil().clamp(1, 999),
          );
          _putCache(chunk[j].key, estimate);
          result[chunk[j].id] = estimate;
        }
      } catch (_) {
        // Silent graceful fallback to straight-line estimate.
      }
    }

    return result;
  }
}
