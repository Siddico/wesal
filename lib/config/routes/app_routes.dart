import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wassal/config/routes/app_route_list.dart';
import 'package:wassal/features/auth/domain/entities/user_entity.dart';
import 'package:wassal/features/auth/presentation/bloc/auth_bloc.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String phoneLogin = '/phone-login';
  static const String emailLogin = '/email-login';
  static const String emailSignup = '/email-signup';
  static const String home = '/home';
  static const String mosqueDetails = '/mosque-details';
  static const String mosqueById = '/mosque/:id';
  static const String addMosque = '/add-mosque';
  static const String editMosque = '/edit-mosque/:id';
  static const String myMosques = '/my-mosques';
  static const String savedMosques = '/saved-mosques';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String adminPanel = '/admin-panel';
  static const String terms = '/terms';
  static const String privacy = '/privacy';

  static const Set<String> authRequiredPrefixes = {
    addMosque,
    '/edit-mosque/',
    myMosques,
    profile,
    editProfile,
  };
}

final navigatorKey = GlobalKey<NavigatorState>();

/// Notifies GoRouter whenever AuthBloc emits a new state so guards re-evaluate.
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Only allow safe internal paths (blocks open redirects like "//evil.com").
String? safeInternalRedirect(String? candidate) {
  if (candidate == null || candidate.isEmpty) return null;
  if (!candidate.startsWith('/') || candidate.startsWith('//')) return null;
  return candidate;
}

bool _requiresAuth(String matchedPath) => AppRoutes.authRequiredPrefixes
    .any((prefix) => matchedPath == prefix || matchedPath.startsWith(prefix));

GoRouter appRouter(AuthBloc authBloc, {Listenable? refreshListenable}) {
  return GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final path = state.matchedLocation.isNotEmpty
          ? state.matchedLocation
          : state.uri.path;
      final authState = authBloc.state;
      final isAuthenticated =
          authState is AuthAuthenticated || FirebaseAuth.instance.currentUser != null;

      if (path == AppRoutes.splash || path == AppRoutes.onboarding) return null;

      if (path == AppRoutes.adminPanel) {
        if (!isAuthenticated) {
          return '${AppRoutes.login}?from=${Uri.encodeComponent(state.uri.toString())}';
        }
        return (authState is AuthAuthenticated && authState.user.role == UserRole.admin)
            ? null
            : AppRoutes.home;
      }

      if (_requiresAuth(path) && !isAuthenticated) {
        return '${AppRoutes.login}?from=${Uri.encodeComponent(state.uri.toString())}';
      }

      final isAuthPage = path == AppRoutes.login ||
          path == AppRoutes.emailLogin ||
          path == AppRoutes.emailSignup ||
          path == AppRoutes.phoneLogin;
      if (isAuthPage && authState is AuthAuthenticated) {
        return safeInternalRedirect(state.uri.queryParameters['from']) ?? AppRoutes.home;
      }
      return null;
    },
    routes: buildWassalRoutes(),
  );
}
