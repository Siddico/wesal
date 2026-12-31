import 'package:wassal/core/errors/failure.dart';
import 'package:wassal/features/mosques/domain/repositories/mosque_repository.dart';

class SubmitRating {
  final MosqueRepository repository;

  SubmitRating(this.repository);

  ResultFuture<void> call(String mosqueId, double rating, String userId) async {
    return await repository.submitRating(mosqueId, rating, userId);
  }
}
