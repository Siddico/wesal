import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wassal/features/mosques/data/models/mosque_model.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

void main() {
  group('MosqueModel', () {
    test('parses legacy ISO String dates and missing optional fields safely', () {
      final model = MosqueModel.fromJson({
        'id': 'm1',
        'name': 'مسجد النور',
        'city': 'القاهرة',
        'location': const GeoPoint(30.0444, 31.2357),
        'rating': 4.5,
        'ratingsCount': 4,
        'duaRepetition': 'sometimes',
        'createdBy': 'u1',
        'createdAt': '2026-03-01T10:00:00.000Z',
      });

      expect(model.id, 'm1');
      expect(model.duaRepetition, DuaRepetition.sometimes);
      expect(model.repeatedDua, isTrue);
      expect(model.ratingSum, closeTo(18.0, 0.001));
      expect(model.geohash, isNotNull);
      expect(model.verificationCount, 0);
      expect(model.status, MosqueStatus.pending);
    });

    test('parses Firestore Timestamp and falls back to lat/lng when GeoPoint missing', () {
      final ts = Timestamp.fromDate(DateTime.utc(2026, 3, 10));
      final model = MosqueModel.fromJson({
        'id': 'm2',
        'latitude': 24.7136,
        'longitude': 46.6753,
        'createdAt': ts,
        'status': 'approved',
      });

      expect(model.latitude, closeTo(24.7136, 0.0001));
      expect(model.longitude, closeTo(46.6753, 0.0001));
      expect(model.status, MosqueStatus.approved);
      expect(model.name, 'مسجد');
    });

    test('toCreateJson enforces pending status and zeroed stats', () {
      final model = MosqueModel(
        id: 'm3',
        name: '  مسجد الرحمة  ',
        city: '  الرياض ',
        location: const GeoPoint(24.7, 46.6),
        latitude: 24.7,
        longitude: 46.6,
        rating: 5.0,
        ratingSum: 10.0,
        ratingsCount: 2,
        verificationCount: 5,
        status: MosqueStatus.approved,
        duaRepetition: DuaRepetition.always,
        createdBy: 'u1',
        createdAt: DateTime.now(),
      );

      final json = model.toCreateJson();
      expect(json['status'], 'pending');
      expect(model.toCreateJson(allowApproved: true)['status'], 'approved');
      expect(json['rating'], 0.0);
      expect(json['ratingSum'], 0.0);
      expect(json['ratingsCount'], 0);
      expect(json['verificationCount'], 0);
      expect(json['name'], 'مسجد الرحمة');
      expect(json['city'], 'الرياض');
      expect(json['geohash'], isA<String>());
    });

    test('toCreatorUpdateJson never includes immutable fields', () {
      final model = MosqueModel(
        id: 'm4',
        name: 'مسجد الهدى',
        city: 'جدة',
        location: const GeoPoint(21.5, 39.2),
        latitude: 21.5,
        longitude: 39.2,
        duaRepetition: DuaRepetition.never,
        createdBy: 'u1',
        createdAt: DateTime.now(),
      );

      final json = model.toCreatorUpdateJson();
      expect(json['status'], 'pending');
      expect(json.containsKey('createdBy'), isFalse);
      expect(json.containsKey('rating'), isFalse);
      expect(json.containsKey('ratingSum'), isFalse);
      expect(json.containsKey('ratingsCount'), isFalse);
      expect(json.containsKey('verificationCount'), isFalse);
      expect(json.containsKey('createdAt'), isFalse);
    });
  });
}
