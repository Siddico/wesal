import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/app_logo_mark.dart';
import 'package:wassal/core/widgets/wassal_back_button.dart';
import 'package:wassal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wassal/features/auth/presentation/widgets/login/login_shared_widgets.dart';

class EmailLoginPage extends StatefulWidget {
  const EmailLoginPage({super.key});
  @override
  State<EmailLoginPage> createState() => _EmailLoginPageState();
}

class _EmailLoginPageState extends State<EmailLoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late final TapGestureRecognizer _signupTap;
  bool _isPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _signupTap = TapGestureRecognizer()
      ..onTap = () {
        final from = safeInternalRedirect(GoRouterState.of(context).uri.queryParameters['from']);
        context.push(from == null ? AppRoutes.emailSignup : '${AppRoutes.emailSignup}?from=${Uri.encodeComponent(from)}');
      };
  }

  @override
  void dispose() {
    _signupTap.dispose(); _emailController.dispose(); _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (_formKey.currentState?.validate() == true) {
      context.read<AuthBloc>().add(LoginWithEmailEvent(email: _emailController.text.trim(), password: _passwordController.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const WassalBackButton(), leadingWidth: 56, title: const Text('تسجيل الدخول بالبريد')),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (ctx, state) {
          if (state is AuthAuthenticated) {
            ErrorHandler.showSuccessSnackBar(ctx, 'تم تسجيل الدخول بنجاح');
            final from = safeInternalRedirect(GoRouterState.of(ctx).uri.queryParameters['from']);
            ctx.go(from ?? AppRoutes.home);
          } else if (state is AuthPasswordResetSent) {
            ErrorHandler.showSuccessSnackBar(ctx, 'تم إرسال رابط استعادة كلمة المرور إلى ${state.email}');
          } else if (state is AuthError) {
            ErrorHandler.showErrorSnackBar(ctx, state.message);
          }
        },
        builder: (ctx, state) {
          final isLoading = state is AuthLoading;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const Center(child: Hero(tag: 'app_logo', child: AppLogoMark(size: 112))),
                  const SizedBox(height: 28),
                  Text('البريد الإلكتروني', style: Theme.of(ctx).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(hintText: 'example@email.com'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'البريد الإلكتروني مطلوب';
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v.trim())) return 'البريد الإلكتروني غير صحيح';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  Text('كلمة المرور', style: Theme.of(ctx).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  AuthPasswordField(
                    controller: _passwordController,
                    visible: _isPasswordVisible,
                    onToggle: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                    validator: (v) => (v == null || v.isEmpty) ? 'كلمة المرور مطلوبة' : (v.length < 6 ? 'كلمة المرور يجب أن تكون 6 أحرف على الأقل' : null),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: isLoading ? null : () => showForgotPasswordDialog(
                        ctx, initialEmail: _emailController.text.trim(),
                        onSend: (email) {
                          if (!ctx.mounted) return;
                          if (email.isEmpty || !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)) {
                            ErrorHandler.showErrorSnackBar(ctx, 'invalid-email');
                            return;
                          }
                          ctx.read<AuthBloc>().add(SendPasswordResetEvent(email));
                        },
                      ),
                      child: const Text('نسيت كلمة المرور؟'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity, height: 54,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _handleLogin,
                      child: isLoading
                          ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('تسجيل الدخول'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Text.rich(
                      TextSpan(
                        text: 'ليس لديك حساب؟ ',
                        style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: ctx.palette.textSecondary),
                        children: [
                          TextSpan(text: 'إنشاء حساب', recognizer: _signupTap, style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: ctx.palette.brand, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
