import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/theme/app_theme.dart';
import 'package:wassal/core/theme/theme_cubit.dart';
import 'package:wassal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wassal/features/mosques/presentation/bloc/mosque_bloc.dart';
import 'package:wassal/features/mosques/presentation/bloc/mosque_details_bloc.dart';
import 'package:wassal/features/notifications/data/services/notification_handler.dart';
import 'package:wassal/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:wassal/features/onboarding/presentation/bloc/onboarding_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServiceLocator();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  runApp(const MyApp());
  // Initialize foreground pop-up & deep-link tap handlers after first frame.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    NotificationHandler.initialize();
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthBloc _authBloc;
  late final ThemeCubit _themeCubit;
  late final GoRouterRefreshStream _authRefreshStream;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>();
    _themeCubit = getIt<ThemeCubit>();
    _authRefreshStream = GoRouterRefreshStream(_authBloc.stream);
    _router = appRouter(_authBloc, refreshListenable: _authRefreshStream);
  }

  @override
  void dispose() {
    _router.dispose();
    _authRefreshStream.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<ThemeCubit>.value(value: _themeCubit),
        BlocProvider<MosqueBloc>(create: (_) => getIt<MosqueBloc>()),
        BlocProvider<MosqueDetailsBloc>(
          create: (_) => getIt<MosqueDetailsBloc>(),
        ),
        BlocProvider<NotificationBloc>(
          create: (_) => getIt<NotificationBloc>(),
        ),
        BlocProvider<OnboardingBloc>(create: (_) => getIt<OnboardingBloc>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            title: 'Wesal | وصال',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            routerConfig: _router,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('ar', 'SA'),
              Locale('en', 'US'),
            ],
            locale: const Locale('ar', 'SA'),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
