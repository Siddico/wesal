import 'package:wassal/core/errors/failure.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/domain/repositories/mosque_repository.dart';

class GetNearbyMosques {
  final MosqueRepository repository;

  GetNearbyMosques(this.repository);

  ResultFuture<List<MosqueEntity>> call(
    double latitude,
    double longitude,
    double radiusKm,
  ) async {
    return await repository.getNearbyMosques(latitude, longitude, radiusKm);
  }
}
