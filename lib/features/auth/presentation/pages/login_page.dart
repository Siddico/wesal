import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/constants/app_strings.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/app_logo_mark.dart';
import 'package:wassal/core/widgets/islamic_pattern_background.dart';
import 'package:wassal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wassal/features/auth/presentation/widgets/login/login_shared_widgets.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final TapGestureRecognizer _termsTap;
  late final TapGestureRecognizer _privacyTap;
  bool _acceptedTerms = false;

  @override
  void initState() {
    super.initState();
    _termsTap = TapGestureRecognizer()..onTap = () => context.push(AppRoutes.terms);
    _privacyTap = TapGestureRecognizer()..onTap = () => context.push(AppRoutes.privacy);
  }

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  bool _ensureTermsAccepted() {
    if (_acceptedTerms) return true;
    ErrorHandler.showErrorSnackBar(context, 'يرجى الموافقة على شروط الاستخدام وسياسة الخصوصية أولاً');
    return false;
  }

  String? get _fromParam => safeInternalRedirect(GoRouterState.of(context).uri.queryParameters['from']);
  String _forwardFrom(String base) => _fromParam == null ? base : '$base?from=${Uri.encodeComponent(_fromParam!)}';

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (ctx, state) {
          if (state is AuthAuthenticated) {
            ErrorHandler.showSuccessSnackBar(ctx, AppStrings.successfullyLoggedIn);
            ctx.go(_fromParam ?? AppRoutes.home);
          } else if (state is AuthError) {
            ErrorHandler.showErrorSnackBar(ctx, state.message);
          }
        },
        builder: (ctx, state) {
          final isLoading = state is AuthLoading;
          return Stack(
            children: [
              Positioned(
                top: 0, left: 0, right: 0, height: 250,
                child: IslamicPatternBackground(lineColor: palette.gold, opacity: context.isDark ? 0.08 : 0.14, cellSize: 58),
              ),
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Hero(tag: 'app_logo', child: AppLogoMark(size: 122, darkSurface: context.isDark)),
                          const SizedBox(height: 22),
                          Text('أهلاً بك في ${AppStrings.appName}', style: Theme.of(ctx).textTheme.displaySmall, textAlign: TextAlign.center),
                          const SizedBox(height: 8),
                          Text(
                            'سجّل دخولك مجاناً لإضافة المساجد، التقييم، وحفظ المفضلة',
                            style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: palette.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 36),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: isLoading ? null : () { if (_ensureTermsAccepted()) ctx.read<AuthBloc>().add(const LoginWithGoogleEvent()); },
                              icon: isLoading
                                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                  : Icon(LucideIcons.globe, size: 20, color: palette.gold),
                              label: const Text(AppStrings.loginWithGoogle),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: isLoading ? null : () { if (_ensureTermsAccepted()) ctx.push(_forwardFrom(AppRoutes.emailLogin)); },
                              icon: const Icon(LucideIcons.mail, size: 19),
                              label: const Text('تسجيل الدخول بالبريد'),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextButton.icon(
                            onPressed: () => ctx.go(AppRoutes.home),
                            icon: const Icon(LucideIcons.compass, size: 18),
                            label: const Text('تصفح المساجد كضيف'),
                          ),
                          const SizedBox(height: 14),
                          LoginTermsCheckbox(
                            accepted: _acceptedTerms,
                            onChanged: (v) => setState(() => _acceptedTerms = v),
                            termsTap: _termsTap,
                            privacyTap: _privacyTap,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
