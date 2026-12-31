part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
}

class LoginWithGoogleEvent extends AuthEvent {
  const LoginWithGoogleEvent();

  @override
  List<Object?> get props => [];
}

class LoginWithPhoneEvent extends AuthEvent {
  final String phoneNumber;

  const LoginWithPhoneEvent(this.phoneNumber);

  @override
  List<Object?> get props => [phoneNumber];
}

class VerifyOtpEvent extends AuthEvent {
  final String otp;

  const VerifyOtpEvent(this.otp);

  @override
  List<Object?> get props => [otp];
}

class GetCurrentUserEvent extends AuthEvent {
  const GetCurrentUserEvent();

  @override
  List<Object?> get props => [];
}

class LogoutEvent extends AuthEvent {
  const LogoutEvent();

  @override
  List<Object?> get props => [];
}

class LoginWithEmailEvent extends AuthEvent {
  final String email;
  final String password;

  const LoginWithEmailEvent({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class SignupWithEmailEvent extends AuthEvent {
  final String name;
  final String email;
  final String password;

  const SignupWithEmailEvent({
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [name, email, password];
}

class SendPasswordResetEvent extends AuthEvent {
  final String email;

  const SendPasswordResetEvent(this.email);

  @override
  List<Object?> get props => [email];
}

class UpdateProfileEvent extends AuthEvent {
  final String name;
  final String? phone;
  final String? city;
  final String? photoUrl;
  final bool updatePhoto;

  const UpdateProfileEvent({
    required this.name,
    this.phone,
    this.city,
    this.photoUrl,
    this.updatePhoto = false,
  });

  @override
  List<Object?> get props => [name, phone, city, photoUrl, updatePhoto];
}

class DeleteAccountEvent extends AuthEvent {
  const DeleteAccountEvent();

  @override
  List<Object?> get props => [];
}
