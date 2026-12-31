import 'package:wassal/core/errors/failure.dart';
import 'package:wassal/features/auth/domain/entities/user_entity.dart';
import 'package:wassal/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUser {
  final AuthRepository repository;

  GetCurrentUser(this.repository);

  ResultFuture<UserEntity> call() async {
    return await repository.getCurrentUser();
  }
}
