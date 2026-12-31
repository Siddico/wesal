import 'package:go_router/go_router.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/features/auth/presentation/pages/admin_panel_page.dart';
import 'package:wassal/features/auth/presentation/pages/edit_profile_page.dart';
import 'package:wassal/features/auth/presentation/pages/email_login_page.dart';
import 'package:wassal/features/auth/presentation/pages/email_signup_page.dart';
import 'package:wassal/features/auth/presentation/pages/login_page.dart';
import 'package:wassal/features/auth/presentation/pages/phone_login_page.dart';
import 'package:wassal/features/auth/presentation/pages/profile_page.dart';
import 'package:wassal/features/auth/presentation/pages/splash_page.dart';
import 'package:wassal/features/legal/presentation/pages/legal_page.dart';
import 'package:wassal/features/mosques/presentation/pages/add_mosque_page.dart';
import 'package:wassal/features/mosques/presentation/pages/edit_mosque_page.dart';
import 'package:wassal/features/mosques/presentation/pages/home_page.dart';
import 'package:wassal/features/mosques/presentation/pages/mosque_details_page.dart';
import 'package:wassal/features/mosques/presentation/pages/my_mosques_page.dart';
import 'package:wassal/features/mosques/presentation/pages/saved_mosques_page.dart';
import 'package:wassal/features/onboarding/presentation/pages/onboarding_page.dart';

List<RouteBase> buildWassalRoutes() => [
      GoRoute(path: AppRoutes.splash, name: 'splash', builder: (_, _) => const SplashPage()),
      GoRoute(path: AppRoutes.onboarding, name: 'onboarding', builder: (_, _) => const OnboardingPage()),
      GoRoute(path: AppRoutes.login, name: 'login', builder: (_, _) => const LoginPage()),
      GoRoute(path: AppRoutes.phoneLogin, name: 'phoneLogin', builder: (_, _) => const PhoneLoginPage()),
      GoRoute(path: AppRoutes.emailLogin, name: 'emailLogin', builder: (_, _) => const EmailLoginPage()),
      GoRoute(path: AppRoutes.emailSignup, name: 'emailSignup', builder: (_, _) => const EmailSignupPage()),
      GoRoute(path: AppRoutes.home, name: 'home', builder: (_, _) => const HomePage()),
      GoRoute(
        path: AppRoutes.mosqueDetails,
        name: 'mosqueDetails',
        builder: (_, state) => MosqueDetailsPage(mosqueId: state.uri.queryParameters['id']?.trim() ?? ''),
      ),
      GoRoute(path: AppRoutes.addMosque, name: 'addMosque', builder: (_, _) => const AddMosquePage()),
      GoRoute(path: AppRoutes.profile, name: 'profile', builder: (_, _) => const ProfilePage()),
      GoRoute(path: AppRoutes.editProfile, name: 'editProfile', builder: (_, _) => const EditProfilePage()),
      GoRoute(path: AppRoutes.adminPanel, name: 'adminPanel', builder: (_, _) => const AdminPanelPage()),
      GoRoute(path: AppRoutes.myMosques, name: 'myMosques', builder: (_, _) => const MyMosquesPage()),
      GoRoute(path: AppRoutes.savedMosques, name: 'savedMosques', builder: (_, _) => const SavedMosquesPage()),
      GoRoute(path: AppRoutes.terms, name: 'terms', builder: (_, _) => const LegalPage(type: LegalDocumentType.terms)),
      GoRoute(path: AppRoutes.privacy, name: 'privacy', builder: (_, _) => const LegalPage(type: LegalDocumentType.privacy)),
      GoRoute(
        path: AppRoutes.editMosque,
        name: 'editMosque',
        builder: (_, state) => EditMosquePage(mosqueId: state.pathParameters['id']?.trim() ?? ''),
      ),
      GoRoute(
        path: AppRoutes.mosqueById,
        name: 'mosque',
        builder: (_, state) => MosqueDetailsPage(mosqueId: state.pathParameters['id']?.trim() ?? ''),
      ),
    ];
