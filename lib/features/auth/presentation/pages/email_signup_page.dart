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

class EmailSignupPage extends StatefulWidget {
  const EmailSignupPage({super.key});
  @override
  State<EmailSignupPage> createState() => _EmailSignupPageState();
}

class _EmailSignupPageState extends State<EmailSignupPage> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late final TapGestureRecognizer _loginTap;
  bool _passVisible = false, _confirmVisible = false;

  @override
  void initState() {
    super.initState();
    _loginTap = TapGestureRecognizer()..onTap = () => context.pop();
  }

  @override
  void dispose() {
    _loginTap.dispose(); _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  void _handleSignup() {
    if (_formKey.currentState?.validate() == true) {
      context.read<AuthBloc>().add(SignupWithEmailEvent(
        name: _nameCtrl.text.trim(), email: _emailCtrl.text.trim(), password: _passCtrl.text,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const WassalBackButton(), leadingWidth: 56, title: const Text('إنشاء حساب جديد')),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (ctx, state) {
          if (state is AuthAuthenticated) {
            ErrorHandler.showSuccessSnackBar(ctx, 'تم إنشاء الحساب بنجاح');
            final from = safeInternalRedirect(GoRouterState.of(ctx).uri.queryParameters['from']);
            ctx.go(from ?? AppRoutes.home);
          } else if (state is AuthError) {
            ErrorHandler.showErrorSnackBar(ctx, state.message);
          }
        },
        builder: (ctx, state) {
          final isLoading = state is AuthLoading;
          final t = Theme.of(ctx).textTheme;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(child: Hero(tag: 'app_logo', child: AppLogoMark(size: 104))),
                  const SizedBox(height: 24),
                  Text('الاسم الكامل', style: t.titleMedium),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(hintText: 'أحمد محمد'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'الاسم مطلوب' : (v.trim().length < 3 ? 'الاسم يجب أن يكون 3 أحرف على الأقل' : null),
                  ),
                  const SizedBox(height: 16),
                  Text('البريد الإلكتروني', style: t.titleMedium),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(hintText: 'example@email.com'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'البريد الإلكتروني مطلوب'
                        : (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v.trim()) ? 'البريد الإلكتروني غير صحيح' : null),
                  ),
                  const SizedBox(height: 16),
                  Text('كلمة المرور', style: t.titleMedium),
                  const SizedBox(height: 8),
                  AuthPasswordField(
                    controller: _passCtrl, visible: _passVisible,
                    onToggle: () => setState(() => _passVisible = !_passVisible),
                    validator: (v) => (v == null || v.isEmpty) ? 'كلمة المرور مطلوبة' : (v.length < 6 ? 'كلمة المرور يجب أن تكون 6 أحرف على الأقل' : null),
                  ),
                  const SizedBox(height: 16),
                  Text('تأكيد كلمة المرور', style: t.titleMedium),
                  const SizedBox(height: 8),
                  AuthPasswordField(
                    controller: _confirmCtrl, visible: _confirmVisible,
                    onToggle: () => setState(() => _confirmVisible = !_confirmVisible),
                    validator: (v) => (v == null || v.isEmpty) ? 'تأكيد كلمة المرور مطلوب' : (v != _passCtrl.text ? 'كلمات المرور غير متطابقة' : null),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity, height: 54,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _handleSignup,
                      child: isLoading
                          ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('إنشاء الحساب'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text.rich(
                      TextSpan(
                        text: 'لديك حساب بالفعل؟ ',
                        style: t.bodyMedium?.copyWith(color: ctx.palette.textSecondary),
                        children: [
                          TextSpan(text: 'تسجيل الدخول', recognizer: _loginTap, style: t.bodyMedium?.copyWith(color: ctx.palette.brand, fontWeight: FontWeight.w700)),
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
