import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wassal/core/theme/theme_cubit.dart';
import 'package:wassal/core/utils/road_distance_service.dart';
import 'package:wassal/features/mosques/data/datasources/local_favorites_datasource.dart';
import 'package:wassal/firebase_options.dart';

import 'package:wassal/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:wassal/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:wassal/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:wassal/features/auth/domain/repositories/auth_repository.dart';
import 'package:wassal/features/auth/domain/usecases/login_with_google.dart';
import 'package:wassal/features/auth/domain/usecases/login_with_phone.dart';
import 'package:wassal/features/auth/domain/usecases/get_current_user.dart';
import 'package:wassal/features/auth/domain/usecases/logout.dart';
import 'package:wassal/features/auth/presentation/bloc/auth_bloc.dart';

import 'package:wassal/features/mosques/data/datasources/mosque_remote_datasource.dart';
import 'package:wassal/features/mosques/data/repositories/mosque_repository_impl.dart';
import 'package:wassal/features/mosques/domain/repositories/mosque_repository.dart';
import 'package:wassal/features/mosques/domain/usecases/get_nearby_mosques.dart';
import 'package:wassal/features/mosques/domain/usecases/add_mosque.dart';
import 'package:wassal/features/mosques/domain/usecases/submit_rating.dart';
import 'package:wassal/features/mosques/domain/usecases/get_mosque_details.dart';
import 'package:wassal/features/mosques/presentation/bloc/mosque_bloc.dart';
import 'package:wassal/features/mosques/presentation/bloc/mosque_details_bloc.dart';

import 'package:wassal/features/notifications/data/datasources/notification_remote_datasource.dart';
import 'package:wassal/features/notifications/presentation/bloc/notification_bloc.dart';

import 'package:wassal/features/onboarding/presentation/bloc/onboarding_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  // Firebase (explicitly pass platform options for Android, iOS, web, etc.)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // SharedPreferences & Theme
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);
  getIt.registerSingleton<ThemeCubit>(ThemeCubit(prefs: sharedPreferences));
  getIt.registerSingleton<RoadDistanceService>(RoadDistanceService());
  getIt.registerSingleton<LocalFavoritesDataSource>(
    LocalFavoritesDataSource(prefs: sharedPreferences),
  );

  // Firebase Services
  final firebaseAuth = FirebaseAuth.instance;
  await firebaseAuth.setLanguageCode('ar');
  final firestore = FirebaseFirestore.instance;
  if (!kIsWeb) {
    firestore.settings = const Settings(persistenceEnabled: true);
  }
  final firebaseMessaging = FirebaseMessaging.instance;
  final googleSignIn = GoogleSignIn();

  // Register Firebase instances
  getIt.registerSingleton<FirebaseAuth>(firebaseAuth);
  getIt.registerSingleton<FirebaseFirestore>(firestore);
  getIt.registerSingleton<FirebaseMessaging>(firebaseMessaging);
  getIt.registerSingleton<GoogleSignIn>(googleSignIn);

  // Auth - Local DataSource
  getIt.registerSingleton<AuthLocalDataSource>(
    AuthLocalDataSourceImpl(sharedPreferences: sharedPreferences),
  );

  // Auth - Remote DataSource
  getIt.registerSingleton<AuthRemoteDataSource>(
    AuthRemoteDataSourceImpl(
      firebaseAuth: firebaseAuth,
      firestore: firestore,
      googleSignIn: googleSignIn,
      localDataSource: getIt(),
    ),
  );

  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(remoteDataSource: getIt()),
  );

  getIt.registerSingleton<LoginWithGoogle>(LoginWithGoogle(getIt()));

  getIt.registerSingleton<LoginWithPhone>(LoginWithPhone(getIt()));

  getIt.registerSingleton<GetCurrentUser>(GetCurrentUser(getIt()));

  getIt.registerSingleton<Logout>(Logout(getIt()));

  getIt.registerSingleton<AuthBloc>(
    AuthBloc(
      loginWithGoogle: getIt(),
      loginWithPhone: getIt(),
      getCurrentUser: getIt(),
      logout: getIt(),
      authRepository: getIt(),
    ),
  );

  // Mosques
  getIt.registerSingleton<MosqueRemoteDataSource>(
    MosqueRemoteDataSourceImpl(firestore: firestore),
  );

  getIt.registerSingleton<MosqueRepository>(
    MosqueRepositoryImpl(remoteDataSource: getIt()),
  );

  getIt.registerSingleton<GetNearbyMosques>(GetNearbyMosques(getIt()));

  getIt.registerSingleton<AddMosque>(AddMosque(getIt()));

  getIt.registerSingleton<SubmitRating>(SubmitRating(getIt()));

  getIt.registerSingleton<GetMosqueDetails>(GetMosqueDetails(getIt()));

  getIt.registerSingleton<MosqueBloc>(
    MosqueBloc(
      getNearbyMosques: getIt(),
      addMosque: getIt(),
      submitRating: getIt(),
    ),
  );

  getIt.registerSingleton<MosqueDetailsBloc>(
    MosqueDetailsBloc(getMosqueDetails: getIt(), submitRating: getIt()),
  );

  // Notifications
  getIt.registerSingleton<NotificationRemoteDataSource>(
    NotificationRemoteDataSourceImpl(firebaseMessaging: firebaseMessaging),
  );

  getIt.registerSingleton<NotificationBloc>(
    NotificationBloc(remoteDataSource: getIt()),
  );

  // Onboarding
  getIt.registerSingleton<OnboardingBloc>(OnboardingBloc());
}
