import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wassal/core/errors/failure.dart';
import 'package:wassal/features/mosques/data/datasources/mosque_remote_datasource.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

abstract class MosqueRepository {
  ResultFuture<MosquePage> getApprovedMosquesPage({
    DocumentSnapshot<Map<String, dynamic>>? lastDocument,
    int limit = 20,
  });

  ResultFuture<List<MosqueEntity>> getNearbyMosques(
    double latitude,
    double longitude,
    double radiusKm,
  );

  Stream<List<MosqueEntity>> getNearbyMosquesStream(
    double latitude,
    double longitude,
    double radiusKm,
  );

  ResultFuture<MosqueEntity> getMosqueDetails(String mosqueId);

  ResultFuture<void> addMosque(MosqueEntity mosque);

  ResultFuture<void> updateMosque(MosqueEntity mosque);

  ResultFuture<void> submitRating(
    String mosqueId,
    double rating,
    String userId,
  );

  ResultFuture<double?> getUserRating(String mosqueId, String userId);

  ResultFuture<void> verifyMosque(String mosqueId, String userId);

  ResultFuture<bool> hasUserVerified(String mosqueId, String userId);

  ResultFuture<MosqueEntity?> findNearbyDuplicate(
    double latitude,
    double longitude, {
    double radiusMeters = 75,
  });

  ResultFuture<List<MosqueEntity>> getMosquesByCity(String city);

  Stream<List<MosqueEntity>> getUserMosquesStream(String userId);

  ResultFuture<bool> isMosqueSaved(String userId, String mosqueId);

  ResultFuture<bool> toggleSavedMosque(String userId, String mosqueId);

  Stream<List<MosqueEntity>> getSavedMosquesStream(String userId);

  ResultFuture<List<MosqueEntity>> getMosquesByIds(List<String> ids);

  ResultFuture<void> mergeLocalFavorites(String userId, List<String> mosqueIds);

  ResultFuture<String> getCreatorName(String userId);
}
