import 'package:wassal/core/errors/failure.dart';
import 'package:wassal/features/auth/domain/repositories/auth_repository.dart';

class Logout {
  final AuthRepository repository;

  Logout(this.repository);

  ResultFuture<void> call() async {
    return await repository.logout();
  }
}
