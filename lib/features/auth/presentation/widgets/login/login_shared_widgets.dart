import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:wassal/core/theme/app_colors.dart';

class LoginTermsCheckbox extends StatelessWidget {
  final bool accepted;
  final ValueChanged<bool> onChanged;
  final TapGestureRecognizer termsTap;
  final TapGestureRecognizer privacyTap;

  const LoginTermsCheckbox({
    super.key,
    required this.accepted,
    required this.onChanged,
    required this.termsTap,
    required this.privacyTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final linkStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: palette.gold,
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.underline,
          decorationColor: palette.gold,
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: accepted,
            onChanged: (v) => onChanged(v ?? false),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            activeColor: context.isDark ? palette.gold : const Color(0xFF0E1D30),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text.rich(
            TextSpan(
              text: 'أوافق على ',
              style: Theme.of(context).textTheme.labelSmall,
              children: [
                TextSpan(text: 'شروط الاستخدام', recognizer: termsTap, style: linkStyle),
                const TextSpan(text: ' و'),
                TextSpan(text: 'سياسة الخصوصية', recognizer: privacyTap, style: linkStyle),
              ],
            ),
            textAlign: TextAlign.start,
          ),
        ),
      ],
    );
  }
}

class AuthPasswordField extends StatelessWidget {
  final TextEditingController controller;
  final bool visible;
  final VoidCallback onToggle;
  final FormFieldValidator<String> validator;

  const AuthPasswordField({
    super.key,
    required this.controller,
    required this.visible,
    required this.onToggle,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: !visible,
      decoration: InputDecoration(
        hintText: '••••••••',
        suffixIcon: IconButton(
          icon: Icon(visible ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 19),
          onPressed: onToggle,
        ),
      ),
      validator: validator,
    );
  }
}

Future<void> showForgotPasswordDialog(BuildContext context, {required String initialEmail, required ValueChanged<String> onSend}) async {
  final resetCtrl = TextEditingController(text: initialEmail);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dc) => AlertDialog(
      title: const Text('استعادة كلمة المرور'),
      content: TextField(
        controller: resetCtrl,
        keyboardType: TextInputType.emailAddress,
        textDirection: TextDirection.ltr,
        decoration: const InputDecoration(labelText: 'البريد الإلكتروني', hintText: 'example@email.com'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dc, false), child: const Text('إلغاء')),
        ElevatedButton(onPressed: () => Navigator.pop(dc, true), child: const Text('إرسال الرابط')),
      ],
    ),
  );
  final email = resetCtrl.text.trim();
  resetCtrl.dispose();
  if (confirmed == true) onSend(email);
}
