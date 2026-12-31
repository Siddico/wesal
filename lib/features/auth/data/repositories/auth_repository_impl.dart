import 'package:dartz/dartz.dart';
import 'package:wassal/core/errors/failure.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:wassal/features/auth/domain/entities/user_entity.dart';
import 'package:wassal/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  ResultFuture<UserEntity> loginWithGoogle() async {
    try {
      final userModel = await remoteDataSource.loginWithGoogle();
      return Right(userModel);
    } catch (e) {
      return Left(AuthFailure(ErrorHandler.getErrorMessage(e)));
    }
  }

  @override
  ResultFuture<UserEntity?> loginWithPhone(String phoneNumber) async {
    try {
      final userModel = await remoteDataSource.loginWithPhone(phoneNumber);
      return Right(userModel);
    } catch (e) {
      return Left(AuthFailure(ErrorHandler.getErrorMessage(e)));
    }
  }

  @override
  ResultFuture<UserEntity> verifyOtp(String otp) async {
    try {
      final userModel = await remoteDataSource.verifyOtp(otp);
      return Right(userModel);
    } catch (e) {
      return Left(AuthFailure(ErrorHandler.getErrorMessage(e)));
    }
  }

  @override
  ResultFuture<UserEntity> loginWithEmail(String email, String password) async {
    try {
      final userModel = await remoteDataSource.loginWithEmail(email, password);
      return Right(userModel);
    } catch (e) {
      return Left(AuthFailure(ErrorHandler.getErrorMessage(e)));
    }
  }

  @override
  ResultFuture<UserEntity> signupWithEmail(
    String name,
    String email,
    String password,
  ) async {
    try {
      final userModel = await remoteDataSource.signupWithEmail(
        name,
        email,
        password,
      );
      return Right(userModel);
    } catch (e) {
      return Left(AuthFailure(ErrorHandler.getErrorMessage(e)));
    }
  }

  @override
  ResultFuture<void> sendPasswordResetEmail(String email) async {
    try {
      await remoteDataSource.sendPasswordResetEmail(email);
      return const Right(null);
    } catch (e) {
      return Left(AuthFailure(ErrorHandler.getErrorMessage(e)));
    }
  }

  @override
  ResultFuture<UserEntity> updateProfile({
    required String name,
    String? phone,
    String? city,
    String? photoUrl,
    bool updatePhoto = false,
  }) async {
    try {
      final userModel = await remoteDataSource.updateProfile(
        name: name,
        phone: phone,
        city: city,
        photoUrl: photoUrl,
        updatePhoto: updatePhoto,
      );
      return Right(userModel);
    } catch (e) {
      return Left(AuthFailure(ErrorHandler.getErrorMessage(e)));
    }
  }

  @override
  ResultFuture<void> deleteAccount() async {
    try {
      await remoteDataSource.deleteAccount();
      return const Right(null);
    } catch (e) {
      return Left(AuthFailure(ErrorHandler.getErrorMessage(e)));
    }
  }

  @override
  ResultFuture<UserEntity> getCurrentUser() async {
    try {
      final userModel = await remoteDataSource.getCurrentUser();
      return Right(userModel);
    } catch (e) {
      return Left(AuthFailure(ErrorHandler.getErrorMessage(e)));
    }
  }

  @override
  ResultFuture<void> logout() async {
    try {
      await remoteDataSource.logout();
      return const Right(null);
    } catch (e) {
      return Left(AuthFailure(ErrorHandler.getErrorMessage(e)));
    }
  }
}
