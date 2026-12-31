import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:wassal/features/mosques/data/datasources/mosque_favorites_ds.dart';
import 'package:wassal/features/mosques/data/datasources/mosque_interactions_ds.dart';
import 'package:wassal/features/mosques/data/datasources/mosque_page.dart';
import 'package:wassal/features/mosques/data/datasources/mosque_queries_ds.dart';
import 'package:wassal/features/mosques/data/models/mosque_model.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_alerts_controller.dart';

export 'package:wassal/features/mosques/data/datasources/mosque_page.dart';

abstract class MosqueRemoteDataSource {
  Future<MosquePage> getApprovedMosquesPage({DocumentSnapshot<Map<String, dynamic>>? lastDocument, int limit = 20});
  Future<List<MosqueModel>> getNearbyMosques(double latitude, double longitude, double radiusKm, {int limit = 50});
  Stream<List<MosqueModel>> getNearbyMosquesStream(double latitude, double longitude, double radiusKm, {int limit = 50});
  Future<MosqueModel> getMosqueDetails(String mosqueId);
  Future<void> addMosque(MosqueModel mosque);
  Future<void> updateMosque(MosqueModel mosque);
  Future<void> submitRating(String mosqueId, double rating, String userId);
  Future<double?> getUserRating(String mosqueId, String userId);
  Future<void> verifyMosque(String mosqueId, String userId);
  Future<bool> hasUserVerified(String mosqueId, String userId);
  Future<MosqueModel?> findNearbyDuplicate(double latitude, double longitude, {double radiusMeters = 75});
  Future<List<MosqueModel>> getMosquesByCity(String city, {int limit = 50});
  Stream<List<MosqueModel>> getUserMosquesStream(String userId);
  Future<bool> isMosqueSaved(String userId, String mosqueId);
  Future<bool> toggleSavedMosque(String userId, String mosqueId);
  Stream<List<MosqueModel>> getSavedMosquesStream(String userId);
  Future<List<MosqueModel>> getMosquesByIds(List<String> ids);
  Future<void> mergeLocalFavorites(String userId, List<String> mosqueIds);
  Future<String> getCreatorName(String userId);
}

class MosqueRemoteDataSourceImpl implements MosqueRemoteDataSource {
  final FirebaseFirestore firestore;
  late final MosqueQueriesDs _queries = MosqueQueriesDs(firestore);
  late final MosqueInteractionsDs _interactions = MosqueInteractionsDs(firestore);
  late final MosqueFavoritesDs _favorites = MosqueFavoritesDs(firestore);

  MosqueRemoteDataSourceImpl({required this.firestore});

  CollectionReference<Map<String, dynamic>> get _mosques => firestore.collection('mosques');

  @override
  Future<MosquePage> getApprovedMosquesPage({DocumentSnapshot<Map<String, dynamic>>? lastDocument, int limit = 20}) =>
      _queries.getApprovedMosquesPage(lastDocument: lastDocument, limit: limit);
  @override
  Future<List<MosqueModel>> getNearbyMosques(double latitude, double longitude, double radiusKm, {int limit = 50}) =>
      _queries.getNearbyMosques(latitude, longitude, radiusKm, limit: limit);
  @override
  Stream<List<MosqueModel>> getNearbyMosquesStream(double latitude, double longitude, double radiusKm, {int limit = 50}) =>
      _queries.getNearbyMosquesStream(latitude, longitude, radiusKm, limit: limit);
  @override
  Future<MosqueModel?> findNearbyDuplicate(double latitude, double longitude, {double radiusMeters = 75}) =>
      _queries.findNearbyDuplicate(latitude, longitude, radiusMeters: radiusMeters);
  @override
  Future<List<MosqueModel>> getMosquesByCity(String city, {int limit = 50}) =>
      _queries.getMosquesByCity(city, limit: limit);
  @override
  Stream<List<MosqueModel>> getUserMosquesStream(String userId) => _queries.getUserMosquesStream(userId);

  @override
  Future<MosqueModel> getMosqueDetails(String mosqueId) async {
    try {
      final doc = await _mosques.doc(mosqueId).get();
      if (!doc.exists || doc.data() == null) throw Exception('Mosque not found');
      return MosqueModel.fromJson({...doc.data()!, 'id': doc.id});
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('[addMosque] FirebaseException code=${e.code} message=${e.message}');
      }
      rethrow;
    } catch (e) {
      throw Exception('Failed to fetch mosque details: $e');
    }
  }

  @override
  Future<void> addMosque(MosqueModel mosque) async {
    try {
      final isSuperAdmin =
          FirebaseAuth.instance.currentUser?.uid == HomeAlertsController.superAdminUid;
      await _mosques.doc(mosque.id).set(mosque.toCreateJson(allowApproved: isSuperAdmin));
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('[addMosque] FirebaseException code=${e.code} message=${e.message}');
      }
      rethrow;
    } catch (e) {
      throw Exception('Failed to add mosque: $e');
    }
  }

  @override
  Future<void> updateMosque(MosqueModel mosque) async {
    try {
      await _mosques.doc(mosque.id).update(mosque.toCreatorUpdateJson());
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('[addMosque] FirebaseException code=${e.code} message=${e.message}');
      }
      rethrow;
    } catch (e) {
      throw Exception('فشل تحديث بيانات المسجد: $e');
    }
  }

  @override
  Future<void> submitRating(String mosqueId, double rating, String userId) =>
      _interactions.submitRating(mosqueId, rating, userId);
  @override
  Future<double?> getUserRating(String mosqueId, String userId) => _interactions.getUserRating(mosqueId, userId);
  @override
  Future<void> verifyMosque(String mosqueId, String userId) => _interactions.verifyMosque(mosqueId, userId);
  @override
  Future<bool> hasUserVerified(String mosqueId, String userId) => _interactions.hasUserVerified(mosqueId, userId);
  @override
  Future<bool> isMosqueSaved(String userId, String mosqueId) => _favorites.isMosqueSaved(userId, mosqueId);
  @override
  Future<bool> toggleSavedMosque(String userId, String mosqueId) => _favorites.toggleSavedMosque(userId, mosqueId);
  @override
  Stream<List<MosqueModel>> getSavedMosquesStream(String userId) => _favorites.getSavedMosquesStream(userId);
  @override
  Future<List<MosqueModel>> getMosquesByIds(List<String> ids) => _favorites.getMosquesByIds(ids);
  @override
  Future<void> mergeLocalFavorites(String userId, List<String> mosqueIds) =>
      _favorites.mergeLocalFavorites(userId, mosqueIds);
  @override
  Future<String> getCreatorName(String userId) => _favorites.getCreatorName(userId);
}
