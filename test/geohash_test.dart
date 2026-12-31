import 'package:flutter_test/flutter_test.dart';
import 'package:wassal/core/utils/geohash.dart';

void main() {
  group('GeoHash', () {
    test('encodes Riyadh coordinates deterministically', () {
      final hash = GeoHash.encode(24.7136, 46.6753, precision: 6);
      expect(hash.length, 6);
      expect(hash, equals(GeoHash.encode(24.7136, 46.6753, precision: 6)));
    });

    test('queryPrefixes returns deduplicated center + neighbor cells', () {
      final prefixes = GeoHash.queryPrefixes(30.0444, 31.2357, 5);
      expect(prefixes, isNotEmpty);
      expect(prefixes.length, lessThanOrEqualTo(9));
      expect(prefixes.toSet().length, equals(prefixes.length));
      final center = GeoHash.encode(
        30.0444,
        31.2357,
        precision: GeoHash.precisionForRadiusKm(5),
      );
      expect(prefixes, contains(center));
    });

    test('handles boundary coordinates safely without throwing', () {
      final prefixes = GeoHash.queryPrefixes(89.9, 179.9, 10);
      expect(prefixes, isNotEmpty);
      for (final p in prefixes) {
        expect(p.isNotEmpty, isTrue);
      }
    });
  });
}
