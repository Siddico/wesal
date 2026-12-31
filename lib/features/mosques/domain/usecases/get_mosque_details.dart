import 'package:wassal/core/errors/failure.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/domain/repositories/mosque_repository.dart';

class GetMosqueDetails {
  final MosqueRepository repository;

  GetMosqueDetails(this.repository);

  ResultFuture<MosqueEntity> call(String mosqueId) async {
    return await repository.getMosqueDetails(mosqueId);
  }
}
