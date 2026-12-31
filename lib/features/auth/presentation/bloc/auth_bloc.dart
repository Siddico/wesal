import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wassal/features/auth/domain/entities/user_entity.dart';
import 'package:wassal/features/auth/domain/repositories/auth_repository.dart';
import 'package:wassal/features/auth/domain/usecases/get_current_user.dart';
import 'package:wassal/features/auth/domain/usecases/login_with_google.dart';
import 'package:wassal/features/auth/domain/usecases/login_with_phone.dart';
import 'package:wassal/features/auth/domain/usecases/logout.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginWithGoogle loginWithGoogle;
  final LoginWithPhone loginWithPhone;
  final GetCurrentUser getCurrentUser;
  final Logout logout;
  final AuthRepository authRepository;

  AuthBloc({
    required this.loginWithGoogle,
    required this.loginWithPhone,
    required this.getCurrentUser,
    required this.logout,
    required this.authRepository,
  }) : super(const AuthInitial()) {
    on<LoginWithGoogleEvent>(_onLoginWithGoogle);
    on<LoginWithPhoneEvent>(_onLoginWithPhone);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<LoginWithEmailEvent>(_onLoginWithEmail);
    on<SignupWithEmailEvent>(_onSignupWithEmail);
    on<SendPasswordResetEvent>(_onSendPasswordReset);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<DeleteAccountEvent>(_onDeleteAccount);
    on<GetCurrentUserEvent>(_onGetCurrentUser);
    on<LogoutEvent>(_onLogout);
  }

  Future<void> _onLoginWithGoogle(LoginWithGoogleEvent e, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    (await loginWithGoogle()).fold((f) => emit(AuthError(f.message)), (u) => emit(AuthAuthenticated(u)));
  }

  Future<void> _onLoginWithPhone(LoginWithPhoneEvent e, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    (await loginWithPhone(e.phoneNumber)).fold(
      (f) => emit(AuthError(f.message)),
      (u) => emit(u != null ? AuthAuthenticated(u) : AuthPhoneVerificationSent(e.phoneNumber)),
    );
  }

  Future<void> _onVerifyOtp(VerifyOtpEvent e, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    (await authRepository.verifyOtp(e.otp)).fold((f) => emit(AuthError(f.message)), (u) => emit(AuthAuthenticated(u)));
  }

  Future<void> _onGetCurrentUser(GetCurrentUserEvent e, Emitter<AuthState> emit) async {
    (await getCurrentUser()).fold((_) => emit(const AuthUnauthenticated()), (u) => emit(AuthAuthenticated(u)));
  }

  Future<void> _onLogout(LogoutEvent e, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    (await logout()).fold((f) => emit(AuthError(f.message)), (_) => emit(const AuthUnauthenticated()));
  }

  Future<void> _onLoginWithEmail(LoginWithEmailEvent e, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    (await authRepository.loginWithEmail(e.email, e.password))
        .fold((f) => emit(AuthError(f.message)), (u) => emit(AuthAuthenticated(u)));
  }

  Future<void> _onSignupWithEmail(SignupWithEmailEvent e, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    (await authRepository.signupWithEmail(e.name, e.email, e.password))
        .fold((f) => emit(AuthError(f.message)), (u) => emit(AuthAuthenticated(u)));
  }

  Future<void> _onSendPasswordReset(SendPasswordResetEvent e, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    (await authRepository.sendPasswordResetEmail(e.email))
        .fold((f) => emit(AuthError(f.message)), (_) => emit(AuthPasswordResetSent(e.email)));
  }

  Future<void> _onUpdateProfile(UpdateProfileEvent e, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    (await authRepository.updateProfile(
      name: e.name, phone: e.phone, city: e.city, photoUrl: e.photoUrl, updatePhoto: e.updatePhoto,
    )).fold((f) => emit(AuthError(f.message)), (u) {
      emit(AuthProfileUpdated(u));
      emit(AuthAuthenticated(u));
    });
  }

  Future<void> _onDeleteAccount(DeleteAccountEvent e, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    (await authRepository.deleteAccount()).fold((f) => emit(AuthError(f.message)), (_) {
      emit(const AuthAccountDeleted());
      emit(const AuthUnauthenticated());
    });
  }
}
