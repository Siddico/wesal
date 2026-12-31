import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/constants/app_strings.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/wassal_back_button.dart';
import 'package:wassal/features/auth/presentation/bloc/auth_bloc.dart';

const _phoneCountryCodes = <({String code, String label})>[
  (code: '+20', label: 'مصر (+20)'), (code: '+966', label: 'السعودية (+966)'),
  (code: '+971', label: 'الإمارات (+971)'), (code: '+965', label: 'الكويت (+965)'),
  (code: '+974', label: 'قطر (+974)'), (code: '+973', label: 'البحرين (+973)'),
  (code: '+968', label: 'عُمان (+968)'), (code: '+962', label: 'الأردن (+962)'),
  (code: '+212', label: 'المغرب (+212)'),
];

class PhoneLoginPage extends StatefulWidget {
  const PhoneLoginPage({super.key});
  @override
  State<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends State<PhoneLoginPage> {
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _selectedCode = '+20';
  bool _showOtp = false;

  @override
  void dispose() { _phoneCtrl.dispose(); _otpCtrl.dispose(); super.dispose(); }

  String _e164() {
    var local = _phoneCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (local.startsWith('0')) local = local.substring(1);
    return '$_selectedCode$local';
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;
    context.read<AuthBloc>().add(_showOtp ? VerifyOtpEvent(_otpCtrl.text.trim()) : LoginWithPhoneEvent(_e164()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const WassalBackButton(), leadingWidth: 56, title: const Text(AppStrings.loginWithPhone)),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (ctx, state) {
          if (state is AuthPhoneVerificationSent) {
            setState(() => _showOtp = true);
            ErrorHandler.showSuccessSnackBar(ctx, 'تم إرسال رمز التحقق');
          } else if (state is AuthAuthenticated) {
            ctx.go(AppRoutes.home);
          } else if (state is AuthError) {
            ErrorHandler.showErrorSnackBar(ctx, state.message);
          }
        },
        builder: (ctx, state) {
          final isLoading = state is AuthLoading;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(_showOtp ? AppStrings.verifyOtp : AppStrings.enterPhone, style: Theme.of(ctx).textTheme.headlineSmall),
                    const SizedBox(height: 24),
                    if (!_showOtp) ...[
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCode,
                        decoration: const InputDecoration(labelText: 'الدولة', prefixIcon: Icon(Icons.public)),
                        items: _phoneCountryCodes.map((c) => DropdownMenuItem(value: c.code, child: Text(c.label))).toList(),
                        onChanged: isLoading ? null : (v) { if (v != null) setState(() => _selectedCode = v); },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        textDirection: TextDirection.ltr,
                        decoration: const InputDecoration(hintText: '1012345678', prefixIcon: Icon(Icons.phone_outlined)),
                        validator: (v) => (v ?? '').replaceAll(RegExp(r'[^0-9]'), '').length < 8 ? 'يرجى إدخال رقم هاتف صحيح' : null,
                      ),
                    ] else
                      TextFormField(
                        controller: _otpCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.ltr,
                        decoration: const InputDecoration(hintText: '000000', prefixIcon: Icon(Icons.lock_outline)),
                        validator: (v) => (v ?? '').trim().length != 6 ? 'أدخل رمز التحقق المكوّن من 6 أرقام' : null,
                      ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _submit,
                        child: isLoading
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Text(_showOtp ? 'تحقق من الرمز' : 'إرسال الرمز'),
                      ),
                    ),
                    if (_showOtp) ...[
                      const SizedBox(height: 12),
                      TextButton(onPressed: isLoading ? null : () => ctx.read<AuthBloc>().add(LoginWithPhoneEvent(_e164())), child: const Text(AppStrings.resendOtp)),
                      TextButton(onPressed: isLoading ? null : () => setState(() { _showOtp = false; _otpCtrl.clear(); }), child: const Text('تغيير رقم الهاتف')),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
