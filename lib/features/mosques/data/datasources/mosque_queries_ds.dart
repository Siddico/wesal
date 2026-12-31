import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:wassal/core/utils/geohash.dart';
import 'package:wassal/features/mosques/data/datasources/mosque_page.dart';
import 'package:wassal/features/mosques/data/models/mosque_model.dart';

class MosqueQueriesDs {
  final FirebaseFirestore firestore;
  MosqueQueriesDs(this.firestore);

  CollectionReference<Map<String, dynamic>> get _mosques =>
      firestore.collection('mosques');

  List<MosqueModel> _filterAndSort(
    List<MosqueModel> mosques,
    double lat,
    double lng,
    double radiusKm,
  ) {
    final result = radiusKm <= 0
        ? List<MosqueModel>.from(mosques)
        : mosques
            .where((m) => Geolocator.distanceBetween(lat, lng, m.latitude, m.longitude) <= radiusKm * 1000)
            .toList();
    result.sort((a, b) => Geolocator.distanceBetween(lat, lng, a.latitude, a.longitude)
        .compareTo(Geolocator.distanceBetween(lat, lng, b.latitude, b.longitude)));
    return result;
  }

  MosqueModel _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
      MosqueModel.fromJson({...doc.data(), 'id': doc.id});

  Future<MosquePage> getApprovedMosquesPage({
    DocumentSnapshot<Map<String, dynamic>>? lastDocument,
    int limit = 20,
  }) async {
    try {
      var q = _mosques.where('status', isEqualTo: 'approved').orderBy('createdAt', descending: true).limit(limit);
      if (lastDocument != null) q = q.startAfterDocument(lastDocument);
      final snap = await q.get();
      return MosquePage(
        mosques: snap.docs.map(_fromDoc).toList(),
        lastDocument: snap.docs.isNotEmpty ? snap.docs.last : null,
        hasMore: snap.docs.length >= limit,
      );
    } on FirebaseException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to fetch mosques page: $e');
    }
  }

  Future<List<MosqueModel>> getNearbyMosques(double lat, double lng, double radiusKm, {int limit = 50}) async {
    try {
      if (radiusKm <= 0) {
        final snap = await _mosques.where('status', isEqualTo: 'approved').orderBy('createdAt', descending: true).limit(limit).get();
        return _filterAndSort(snap.docs.map(_fromDoc).toList(), lat, lng, 0);
      }
      final prefixes = GeoHash.queryPrefixes(lat, lng, radiusKm);
      final byId = <String, MosqueModel>{};
      await Future.wait(prefixes.map((prefix) async {
        final snap = await _mosques
            .where('status', isEqualTo: 'approved')
            .orderBy('geohash')
            .startAt([prefix])
            .endAt(['$prefix\uf8ff'])
            .limit(limit)
            .get();
        for (final doc in snap.docs) {
          byId[doc.id] = _fromDoc(doc);
        }
      }));
      final filtered = _filterAndSort(byId.values.toList(), lat, lng, radiusKm);
      return filtered.length > limit ? filtered.sublist(0, limit) : filtered;
    } on FirebaseException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to fetch nearby mosques: $e');
    }
  }

  Stream<List<MosqueModel>> getNearbyMosquesStream(double lat, double lng, double radiusKm, {int limit = 50}) {
    return _mosques.where('status', isEqualTo: 'approved').orderBy('createdAt', descending: true).limit(limit).snapshots()
        .map((snap) => _filterAndSort(snap.docs.map(_fromDoc).toList(), lat, lng, radiusKm));
  }

  Future<MosqueModel?> findNearbyDuplicate(double lat, double lng, {double radiusMeters = 75}) async {
    try {
      final nearby = await getNearbyMosques(lat, lng, radiusMeters / 1000.0, limit: 10);
      for (final m in nearby) {
        if (Geolocator.distanceBetween(lat, lng, m.latitude, m.longitude) <= radiusMeters) return m;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<List<MosqueModel>> getMosquesByCity(String city, {int limit = 50}) async {
    try {
      final snap = await _mosques
          .where('status', isEqualTo: 'approved')
          .where('city', isEqualTo: city.trim())
          .orderBy('rating', descending: true)
          .limit(limit)
          .get();
      return snap.docs.map(_fromDoc).toList();
    } on FirebaseException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to fetch mosques by city: $e');
    }
  }

  Stream<List<MosqueModel>> getUserMosquesStream(String userId) {
    return _mosques.where('createdBy', isEqualTo: userId).orderBy('createdAt', descending: true).limit(100).snapshots()
        .map((snap) => snap.docs.map(_fromDoc).toList());
  }
}
