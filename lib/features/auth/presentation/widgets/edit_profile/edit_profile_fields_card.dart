import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';

class EditProfileFieldsCard extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController cityController;

  const EditProfileFieldsCard({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.cityController,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GlassSurface(
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('الاسم *', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          TextFormField(
            controller: nameController,
            decoration: const InputDecoration(
              hintText: 'أدخل اسمك',
              prefixIcon: Icon(LucideIcons.user, size: 18),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) return 'الرجاء إدخال الاسم';
              if (value.trim().length < 2) return 'الاسم يجب أن يكون حرفين على الأقل';
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('البريد الإلكتروني', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(width: 6),
              Icon(LucideIcons.lock, size: 13, color: palette.textSecondary),
            ],
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: emailController,
            enabled: false,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              filled: true,
              fillColor: palette.brandSoft.withValues(alpha: 0.7),
              hintText: 'غير مسجّل ببريد إلكتروني',
              prefixIcon: const Icon(LucideIcons.mail, size: 18),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'لا يمكن تغيير البريد الإلكتروني المرتبط بالحساب',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: 16),
          Text('رقم الهاتف (اختياري)', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          TextFormField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(
              hintText: '+2010...',
              prefixIcon: Icon(LucideIcons.phone, size: 18),
            ),
          ),
          const SizedBox(height: 16),
          Text('المدينة (اختياري)', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          TextFormField(
            controller: cityController,
            decoration: const InputDecoration(
              hintText: 'أدخل مدينتك',
              prefixIcon: Icon(LucideIcons.mapPin, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
