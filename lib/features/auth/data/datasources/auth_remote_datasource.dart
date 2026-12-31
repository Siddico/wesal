import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:wassal/features/auth/data/datasources/auth_helpers.dart';
import 'package:wassal/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:wassal/features/auth/data/models/user_model.dart';
import 'package:wassal/features/auth/domain/entities/user_entity.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> loginWithGoogle();
  Future<UserModel?> loginWithPhone(String phoneNumber);
  Future<UserModel> verifyOtp(String otp);
  Future<UserModel> loginWithEmail(String email, String password);
  Future<UserModel> signupWithEmail(String name, String email, String password);
  Future<void> sendPasswordResetEmail(String email);
  Future<UserModel> updateProfile({required String name, String? phone, String? city, String? photoUrl, bool updatePhoto = false});
  Future<void> deleteAccount();
  Future<UserModel> getCurrentUser();
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;
  final GoogleSignIn googleSignIn;
  final AuthLocalDataSource localDataSource;
  late final AuthProfileHelper _profiles = AuthProfileHelper(firestore: firestore, localDataSource: localDataSource);
  late final AuthPhoneHelper _phone = AuthPhoneHelper(firebaseAuth: firebaseAuth, profileHelper: _profiles);

  AuthRemoteDataSourceImpl({required this.firebaseAuth, required this.firestore, required this.googleSignIn, required this.localDataSource});

  @override
  Future<UserModel> loginWithGoogle() async {
    GoogleSignInAccount? googleUser;
    try {
      googleUser = await googleSignIn.signIn();
    } catch (e) {
      final m = e.toString().toLowerCase();
      if (m.contains('service_invalid') || m.contains('service_missing') || m.contains('play services') || m.contains('api_not_connected') || m.contains('sign_in_failed')) {
        throw Exception('تسجيل الدخول بحساب جوجل غير مدعوم على هذا الجهاز. يرجى استخدام البريد الإلكتروني.');
      }
      throw Exception('تعذر فتح تسجيل الدخول بجوجل. يرجى استخدام البريد الإلكتروني.');
    }
    if (googleUser == null) throw Exception('Google sign in cancelled');
    final auth = await googleUser.authentication;
    final user = (await firebaseAuth.signInWithCredential(GoogleAuthProvider.credential(accessToken: auth.accessToken, idToken: auth.idToken))).user;
    if (user == null) throw Exception('Failed to sign in with Google');
    return _profiles.fetchOrCreate(user);
  }

  @override
  Future<UserModel?> loginWithPhone(String phoneNumber) => _phone.sendOtp(phoneNumber);
  @override
  Future<UserModel> verifyOtp(String otp) => _phone.verifyOtp(otp);

  @override
  Future<UserModel> getCurrentUser() async {
    final user = firebaseAuth.currentUser;
    if (user == null) { await localDataSource.clearCache(); throw Exception('No user logged in'); }
    return _profiles.fetchOrCreate(user);
  }

  @override
  Future<UserModel> loginWithEmail(String email, String password) async {
    final user = (await firebaseAuth.signInWithEmailAndPassword(email: email.trim(), password: password)).user;
    if (user == null) throw Exception('Failed to sign in with email');
    return _profiles.fetchOrCreate(user);
  }

  @override
  Future<UserModel> signupWithEmail(String name, String email, String password) async {
    final user = (await firebaseAuth.createUserWithEmailAndPassword(email: email.trim(), password: password)).user;
    if (user == null) throw Exception('Failed to create account');
    final trimmed = name.trim();
    await user.updateDisplayName(trimmed);
    final newUser = UserModel(id: user.uid, name: trimmed, email: email.trim(), role: UserRole.user, createdAt: DateTime.now(), lastLoginAt: DateTime.now());
    await _profiles.users.doc(user.uid).set({
      'id': newUser.id, 'name': newUser.name, 'email': newUser.email, 'role': 'user',
      'createdAt': newUser.createdAt.toIso8601String(), 'lastLoginAt': newUser.lastLoginAt!.toIso8601String(),
    });
    await localDataSource.cacheUser(newUser.toJson());
    return newUser;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) => firebaseAuth.sendPasswordResetEmail(email: email.trim());

  @override
  Future<UserModel> updateProfile({required String name, String? phone, String? city, String? photoUrl, bool updatePhoto = false}) async {
    final user = firebaseAuth.currentUser;
    if (user == null) throw Exception('No user logged in');
    final trimmed = name.trim();
    final updates = <String, dynamic>{
      'name': trimmed,
      'phone': (phone?.trim().isEmpty ?? true) ? null : phone!.trim(),
      'city': (city?.trim().isEmpty ?? true) ? null : city!.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (updatePhoto) updates['photoUrl'] = (photoUrl?.trim().isEmpty ?? true) ? null : photoUrl!.trim();
    await _profiles.users.doc(user.uid).update(updates);
    await user.updateDisplayName(trimmed);
    await localDataSource.clearCache();
    return _profiles.fetchOrCreate(user);
  }

  @override
  Future<void> deleteAccount() async {
    final user = firebaseAuth.currentUser;
    if (user == null) throw Exception('No user logged in');
    final last = user.metadata.lastSignInTime;
    if (last == null || DateTime.now().difference(last) > const Duration(minutes: 5)) {
      throw FirebaseAuthException(code: 'requires-recent-login', message: 'Please sign in again before deleting your account.');
    }
    await _profiles.cleanupUserSubcollections(user.uid);
    await user.delete();
    try { await googleSignIn.signOut(); } catch (_) {}
    await localDataSource.clearCache();
  }

  @override
  Future<void> logout() async {
    await Future.wait([firebaseAuth.signOut(), googleSignIn.signOut().catchError((_) => null)]);
    await localDataSource.clearCache();
  }
}
