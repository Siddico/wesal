import 'package:flutter_test/flutter_test.dart';
import 'package:wassal/core/utils/location_service.dart';

void main() {
  group('LocationService.isValidCoordinate', () {
    test('accepts valid coordinates', () {
      expect(LocationService.isValidCoordinate(30.0444, 31.2357), isTrue);
      expect(LocationService.isValidCoordinate(24.7136, 46.6753), isTrue);
      expect(LocationService.isValidCoordinate(-33.8688, 151.2093), isTrue);
    });

    test('rejects null, NaN, infinite, out-of-bounds, and (0, 0)', () {
      expect(LocationService.isValidCoordinate(null, 31.0), isFalse);
      expect(LocationService.isValidCoordinate(30.0, null), isFalse);
      expect(LocationService.isValidCoordinate(double.nan, 31.0), isFalse);
      expect(LocationService.isValidCoordinate(30.0, double.infinity), isFalse);
      expect(LocationService.isValidCoordinate(95.0, 31.0), isFalse);
      expect(LocationService.isValidCoordinate(30.0, -185.0), isFalse);
      expect(LocationService.isValidCoordinate(0.0, 0.0), isFalse);
      expect(LocationService.isValidCoordinate(0.00001, -0.00001), isFalse);
    });
  });

  group('LocationService.formatDistanceKm', () {
    test('formats meters, kilometers, large distances, and duration', () {
      expect(LocationService.formatDistanceKm(0.35), '350 م');
      expect(LocationService.formatDistanceKm(2.44), '2.4 كم');
      expect(
        LocationService.formatDistanceKm(2.44, durationMinutes: 7),
        '2.4 كم • 7 د',
      );
      expect(LocationService.formatDistanceKm(145.7), '146 كم');
      expect(LocationService.formatDistanceKm(-1.0), '');
      expect(LocationService.formatDistanceKm(double.nan), '');
      expect(
        LocationService.formatDistanceKm(5.0, durationMinutes: 999),
        '5.0 كم',
      );
    });
  });
}
