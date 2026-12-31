import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:wassal/core/errors/failure.dart';
import 'package:wassal/features/mosques/data/datasources/mosque_remote_datasource.dart';
import 'package:wassal/features/mosques/data/models/mosque_model.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/domain/repositories/mosque_repository.dart';

class MosqueRepositoryImpl implements MosqueRepository {
  final MosqueRemoteDataSource remoteDataSource;
  MosqueRepositoryImpl({required this.remoteDataSource});

  ResultFuture<T> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  ResultFuture<MosquePage> getApprovedMosquesPage({
    DocumentSnapshot<Map<String, dynamic>>? lastDocument,
    int limit = 20,
  }) =>
      _guard(() => remoteDataSource.getApprovedMosquesPage(lastDocument: lastDocument, limit: limit));

  @override
  ResultFuture<List<MosqueEntity>> getNearbyMosques(double latitude, double longitude, double radiusKm) =>
      _guard(() => remoteDataSource.getNearbyMosques(latitude, longitude, radiusKm));

  @override
  Stream<List<MosqueEntity>> getNearbyMosquesStream(double latitude, double longitude, double radiusKm) =>
      remoteDataSource.getNearbyMosquesStream(latitude, longitude, radiusKm);

  @override
  ResultFuture<MosqueEntity> getMosqueDetails(String mosqueId) =>
      _guard(() => remoteDataSource.getMosqueDetails(mosqueId));

  @override
  ResultFuture<void> addMosque(MosqueEntity mosque) =>
      _guard(() => remoteDataSource.addMosque(MosqueModel.fromEntity(mosque)));

  @override
  ResultFuture<void> submitRating(String mosqueId, double rating, String userId) =>
      _guard(() => remoteDataSource.submitRating(mosqueId, rating, userId));

  @override
  ResultFuture<double?> getUserRating(String mosqueId, String userId) =>
      _guard(() => remoteDataSource.getUserRating(mosqueId, userId));

  @override
  ResultFuture<void> verifyMosque(String mosqueId, String userId) =>
      _guard(() => remoteDataSource.verifyMosque(mosqueId, userId));

  @override
  ResultFuture<bool> hasUserVerified(String mosqueId, String userId) =>
      _guard(() => remoteDataSource.hasUserVerified(mosqueId, userId));

  @override
  ResultFuture<MosqueEntity?> findNearbyDuplicate(double latitude, double longitude, {double radiusMeters = 75}) =>
      _guard(() => remoteDataSource.findNearbyDuplicate(latitude, longitude, radiusMeters: radiusMeters));

  @override
  ResultFuture<List<MosqueEntity>> getMosquesByCity(String city) =>
      _guard(() => remoteDataSource.getMosquesByCity(city));

  @override
  ResultFuture<void> updateMosque(MosqueEntity mosque) =>
      _guard(() => remoteDataSource.updateMosque(MosqueModel.fromEntity(mosque)));

  @override
  Stream<List<MosqueEntity>> getUserMosquesStream(String userId) =>
      remoteDataSource.getUserMosquesStream(userId);

  @override
  ResultFuture<bool> isMosqueSaved(String userId, String mosqueId) =>
      _guard(() => remoteDataSource.isMosqueSaved(userId, mosqueId));

  @override
  ResultFuture<bool> toggleSavedMosque(String userId, String mosqueId) =>
      _guard(() => remoteDataSource.toggleSavedMosque(userId, mosqueId));

  @override
  Stream<List<MosqueEntity>> getSavedMosquesStream(String userId) =>
      remoteDataSource.getSavedMosquesStream(userId);

  @override
  ResultFuture<List<MosqueEntity>> getMosquesByIds(List<String> ids) =>
      _guard(() => remoteDataSource.getMosquesByIds(ids));

  @override
  ResultFuture<void> mergeLocalFavorites(String userId, List<String> mosqueIds) =>
      _guard(() => remoteDataSource.mergeLocalFavorites(userId, mosqueIds));

  @override
  ResultFuture<String> getCreatorName(String userId) =>
      _guard(() => remoteDataSource.getCreatorName(userId));
}
