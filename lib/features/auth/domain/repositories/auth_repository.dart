import 'package:wassal/core/errors/failure.dart';
import 'package:wassal/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  ResultFuture<UserEntity> loginWithGoogle();
  ResultFuture<UserEntity?> loginWithPhone(String phoneNumber);
  ResultFuture<UserEntity> verifyOtp(String otp);
  ResultFuture<UserEntity> loginWithEmail(String email, String password);
  ResultFuture<UserEntity> signupWithEmail(
    String name,
    String email,
    String password,
  );
  ResultFuture<void> sendPasswordResetEmail(String email);
  ResultFuture<UserEntity> updateProfile({
    required String name,
    String? phone,
    String? city,
    String? photoUrl,
    bool updatePhoto = false,
  });
  ResultFuture<void> deleteAccount();
  ResultFuture<UserEntity> getCurrentUser();
  ResultFuture<void> logout();
}
