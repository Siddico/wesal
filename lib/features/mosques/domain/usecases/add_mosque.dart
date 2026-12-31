import 'package:wassal/core/errors/failure.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/domain/repositories/mosque_repository.dart';

class AddMosque {
  final MosqueRepository repository;

  AddMosque(this.repository);

  ResultFuture<void> call(MosqueEntity mosque) async {
    return await repository.addMosque(mosque);
  }
}
