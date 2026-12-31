import 'package:wassal/core/errors/failure.dart';
import 'package:wassal/features/auth/domain/entities/user_entity.dart';
import 'package:wassal/features/auth/domain/repositories/auth_repository.dart';

class LoginWithPhone {
  final AuthRepository repository;

  LoginWithPhone(this.repository);

  ResultFuture<UserEntity?> call(String phoneNumber) {
    return repository.loginWithPhone(phoneNumber);
  }
}
