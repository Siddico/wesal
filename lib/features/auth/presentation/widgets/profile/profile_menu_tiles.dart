import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/features/auth/domain/entities/user_entity.dart';

class ProfileMenuList extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final VoidCallback onDelete;

  const ProfileMenuList({super.key, required this.user, required this.onLogout, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(children: [
      if (user.role == UserRole.admin) ...[
        _ProfileTile(icon: LucideIcons.shieldCheck, title: 'لوحة التحكم الإدارية', subtitle: 'إدارة المساجد والموافقات', onTap: () => context.push(AppRoutes.adminPanel), tint: palette.gold),
        const SizedBox(height: 10),
      ],
      _ProfileTile(icon: LucideIcons.userPen, title: 'تعديل الملف الشخصي', subtitle: 'تحديث الاسم والمدينة ورقم الهاتف', onTap: () => context.push(AppRoutes.editProfile)),
      const SizedBox(height: 10),
      _ProfileTile(icon: LucideIcons.heart, title: 'المساجد المحفوظة', subtitle: 'مساجدك المفضلة للوصول السريع', onTap: () => context.push(AppRoutes.savedMosques)),
      const SizedBox(height: 10),
      _ProfileTile(icon: LucideIcons.landmark, title: 'مساجدي', subtitle: 'متابعة حالة المساجد التي أضفتها', onTap: () => context.push(AppRoutes.myMosques)),
      const SizedBox(height: 10),
      _ProfileTile(icon: LucideIcons.fileText, title: 'شروط الاستخدام', subtitle: 'قواعد استخدام التطبيق والمجتمع', onTap: () => context.push(AppRoutes.terms)),
      const SizedBox(height: 10),
      _ProfileTile(icon: LucideIcons.shieldCheck, title: 'سياسة الخصوصية', subtitle: 'كيف نحمي بياناتك وموقعك الجغرافي', onTap: () => context.push(AppRoutes.privacy)),
      const SizedBox(height: 24),
      Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onLogout,
            style: OutlinedButton.styleFrom(foregroundColor: palette.textPrimary, side: BorderSide(color: palette.border), padding: const EdgeInsets.symmetric(vertical: 12)),
            icon: const Icon(LucideIcons.logOut, size: 16),
            label: const Text('تسجيل الخروج'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onDelete,
            style: OutlinedButton.styleFrom(foregroundColor: palette.danger, side: BorderSide(color: palette.danger.withValues(alpha: 0.35)), padding: const EdgeInsets.symmetric(vertical: 12)),
            icon: const Icon(LucideIcons.trash2, size: 16),
            label: const Text('حذف الحساب'),
          ),
        ),
      ]),
      const SizedBox(height: 8),
      Text('الإصدار 1.0.0', style: Theme.of(context).textTheme.labelSmall),
    ]);
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? tint;

  const _ProfileTile({required this.icon, required this.title, required this.subtitle, required this.onTap, this.tint});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final iconColor = tint ?? palette.brand;
    return Container(
      decoration: BoxDecoration(color: palette.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: palette.border)),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ]),
              ),
              Icon(LucideIcons.chevronLeft, size: 18, color: palette.textSecondary),
            ]),
          ),
        ),
      ),
    );
  }
}
