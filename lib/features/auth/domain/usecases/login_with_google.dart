import 'package:wassal/core/errors/failure.dart';
import 'package:wassal/features/auth/domain/entities/user_entity.dart';
import 'package:wassal/features/auth/domain/repositories/auth_repository.dart';

class LoginWithGoogle {
  final AuthRepository repository;

  LoginWithGoogle(this.repository);

  ResultFuture<UserEntity> call() async {
    return await repository.loginWithGoogle();
  }
}
