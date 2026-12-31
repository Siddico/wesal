import 'dart:math' as math;

/// Pure-Dart GeoHash encoder and prefix-bound calculator for Firestore
/// proximity queries without paid mapping SDKs or Cloud Functions.
class GeoHash {
  static const String _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

  /// Encodes [latitude]/[longitude] into a base32 geohash string.
  static String encode(
    double latitude,
    double longitude, {
    int precision = 9,
  }) {
    final latRange = [-90.0, 90.0];
    final lonRange = [-180.0, 180.0];
    final buffer = StringBuffer();
    var isEven = true;
    var bit = 0;
    var ch = 0;

    while (buffer.length < precision) {
      final double mid;
      if (isEven) {
        mid = (lonRange[0] + lonRange[1]) / 2;
        if (longitude >= mid) {
          ch |= 1 << (4 - bit);
          lonRange[0] = mid;
        } else {
          lonRange[1] = mid;
        }
      } else {
        mid = (latRange[0] + latRange[1]) / 2;
        if (latitude >= mid) {
          ch |= 1 << (4 - bit);
          latRange[0] = mid;
        } else {
          latRange[1] = mid;
        }
      }
      isEven = !isEven;
      if (bit < 4) {
        bit++;
      } else {
        buffer.write(_base32[ch]);
        bit = 0;
        ch = 0;
      }
    }
    return buffer.toString();
  }

  /// Returns a precision suited for querying roughly within [radiusKm].
  static int precisionForRadiusKm(double radiusKm) {
    if (radiusKm <= 1.2) return 6;
    if (radiusKm <= 6) return 5;
    if (radiusKm <= 25) return 4;
    if (radiusKm <= 120) return 3;
    return 2;
  }

  /// Returns 9 geohash prefixes (center + 8 neighbors) covering a search area
  /// around [latitude]/[longitude] for [radiusKm]. Deduplicated to minimize reads.
  static List<String> queryPrefixes(
    double latitude,
    double longitude,
    double radiusKm,
  ) {
    final precision = precisionForRadiusKm(radiusKm);
    // Approximate cell step in degrees for the chosen precision.
    final latStep = _latStep(precision);
    final lonStep = _lonStep(precision, latitude);
    final prefixes = <String>{};

    for (var dLat = -1; dLat <= 1; dLat++) {
      for (var dLon = -1; dLon <= 1; dLon++) {
        final lat = (latitude + dLat * latStep).clamp(-89.9999, 89.9999);
        var lon = longitude + dLon * lonStep;
        if (lon > 180) lon -= 360;
        if (lon < -180) lon += 360;
        prefixes.add(encode(lat, lon, precision: precision));
      }
    }
    return prefixes.toList();
  }

  static double _latStep(int precision) {
    const heights = {1: 45.0, 2: 5.625, 3: 1.406, 4: 0.175, 5: 0.044, 6: 0.0055};
    return heights[precision] ?? 0.044;
  }

  static double _lonStep(int precision, double lat) {
    const widths = {1: 45.0, 2: 11.25, 3: 1.406, 4: 0.352, 5: 0.044, 6: 0.011};
    final base = widths[precision] ?? 0.044;
    final cosLat = math.cos(lat * math.pi / 180).abs();
    return cosLat < 0.1 ? base : (base / math.max(cosLat, 0.25));
  }
}
