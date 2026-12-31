import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wassal/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:wassal/features/auth/data/models/user_model.dart';
import 'package:wassal/features/auth/domain/entities/user_entity.dart';

class AuthProfileHelper {
  static const Set<String> superAdminUids = {'8cvwKNwZroQElQqKxyrMqgRtRv42'};

  final FirebaseFirestore firestore;
  final AuthLocalDataSource localDataSource;

  AuthProfileHelper({required this.firestore, required this.localDataSource});

  CollectionReference<Map<String, dynamic>> get users => firestore.collection('users');

  Future<UserRole> resolveRole(User firebaseUser, {bool forceRefresh = false}) async {
    if (superAdminUids.contains(firebaseUser.uid)) return UserRole.admin;
    try {
      final tokenResult = await firebaseUser.getIdTokenResult(forceRefresh);
      return tokenResult.claims?['admin'] == true ? UserRole.admin : UserRole.user;
    } catch (_) {
      return UserRole.user;
    }
  }

  Future<UserModel> fetchOrCreate(User user) async {
    final userRef = users.doc(user.uid);
    final userDoc = await userRef.get();
    final role = await resolveRole(user);

    UserModel model;
    if (!userDoc.exists || userDoc.data() == null) {
      model = UserModel(
        id: user.uid,
        name: (user.displayName?.trim().isNotEmpty == true)
            ? user.displayName!.trim()
            : (user.phoneNumber ?? 'مستخدم جديد'),
        email: user.email,
        phone: user.phoneNumber,
        photoUrl: user.photoURL,
        role: role,
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );
      await userRef.set({
        'id': model.id, 'name': model.name, 'email': model.email, 'phone': model.phone,
        'photoUrl': model.photoUrl, 'role': 'user',
        'createdAt': model.createdAt.toIso8601String(),
        'lastLoginAt': model.lastLoginAt!.toIso8601String(),
      });
    } else {
      final loaded = UserModel.fromJson({...userDoc.data()!, 'id': userDoc.id});
      model = UserModel(
        id: loaded.id, name: loaded.name, email: loaded.email, phone: loaded.phone,
        city: loaded.city, photoUrl: loaded.photoUrl, role: role,
        createdAt: loaded.createdAt, lastLoginAt: loaded.lastLoginAt,
      );
      try { await userRef.update({'lastLoginAt': DateTime.now().toIso8601String()}); } catch (_) {}
    }
    await localDataSource.cacheUser(model.toJson());
    return model;
  }

  Future<void> cleanupUserSubcollections(String uid) async {
    final userRef = users.doc(uid);
    for (final sub in ['savedMosques', 'notifications']) {
      try {
        final snap = await userRef.collection(sub).limit(400).get();
        if (snap.docs.isNotEmpty) {
          final batch = firestore.batch();
          for (final doc in snap.docs) {
            batch.delete(doc.reference);
          }
          await batch.commit();
        }
      } catch (_) {}
    }
    await userRef.delete();
  }
}

class AuthPhoneHelper {
  final FirebaseAuth firebaseAuth;
  final AuthProfileHelper profileHelper;
  String? _verificationId;
  int? _resendToken;

  AuthPhoneHelper({required this.firebaseAuth, required this.profileHelper});

  Future<UserModel?> sendOtp(String phoneNumber) async {
    final completer = Completer<UserModel?>();
    await firebaseAuth.verifyPhoneNumber(
      phoneNumber: phoneNumber.trim(),
      forceResendingToken: _resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        try {
          final user = (await firebaseAuth.signInWithCredential(credential)).user;
          if (user != null) {
            final model = await profileHelper.fetchOrCreate(user);
            if (!completer.isCompleted) completer.complete(model);
          }
        } catch (e) {
          if (!completer.isCompleted) completer.completeError(e);
        }
      },
      verificationFailed: (e) { if (!completer.isCompleted) completer.completeError(e); },
      codeSent: (id, token) {
        _verificationId = id; _resendToken = token;
        if (!completer.isCompleted) completer.complete(null);
      },
      codeAutoRetrievalTimeout: (id) => _verificationId = id,
    );
    return completer.future;
  }

  Future<UserModel> verifyOtp(String otp) async {
    final id = _verificationId;
    if (id == null || id.isEmpty) throw Exception('no verification id');
    final cred = PhoneAuthProvider.credential(verificationId: id, smsCode: otp.trim());
    final user = (await firebaseAuth.signInWithCredential(cred)).user;
    if (user == null) throw Exception('Failed to verify OTP');
    _verificationId = null; _resendToken = null;
    return profileHelper.fetchOrCreate(user);
  }
}
