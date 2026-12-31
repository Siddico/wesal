import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/constants/app_strings.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/theme_mode_selector.dart';
import 'package:wassal/core/widgets/user_avatar.dart';
import 'package:wassal/features/auth/domain/entities/user_entity.dart';
import 'package:wassal/features/auth/presentation/widgets/account_menu/account_menu_shared.dart';

class AccountMenuMemberView extends StatelessWidget {
  final BuildContext parentContext;
  final User firebaseUser;
  final UserEntity? user;
  final bool isBusy;
  final bool isLoggingOut;
  final bool isDeleting;
  final VoidCallback onLogout;
  final VoidCallback onDeleteAccount;

  const AccountMenuMemberView({
    super.key,
    required this.parentContext,
    required this.firebaseUser,
    required this.user,
    required this.isBusy,
    required this.isLoggingOut,
    required this.isDeleting,
    required this.onLogout,
    required this.onDeleteAccount,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final displayName = (user?.name.trim().isNotEmpty == true)
        ? user!.name.trim()
        : (firebaseUser.displayName?.trim().isNotEmpty == true
            ? firebaseUser.displayName!.trim()
            : 'عضو ${AppStrings.appName}');
    final subtitle = user?.email ?? firebaseUser.email ?? user?.phone ?? firebaseUser.phoneNumber;
    final photoUrl = user?.photoUrl ?? firebaseUser.photoURL;
    final isAdmin = user?.role == UserRole.admin;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: palette.brandSoft,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.gold.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              UserAvatar(photoUrl: photoUrl, radius: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Flexible(child: Text(displayName, style: Theme.of(context).textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      if (isAdmin) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(color: palette.goldSoft, borderRadius: BorderRadius.circular(10)),
                          child: Text('مدير', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: palette.gold, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ]),
                    if (subtitle != null && subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(subtitle, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const ThemeModeSelector(),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(color: palette.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: palette.border)),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            if (isAdmin) ...[
              AccountMenuActionRow(
                icon: LucideIcons.shieldCheck, title: 'لوحة التحكم الإدارية', tint: palette.gold,
                onTap: () { Navigator.pop(context); if (parentContext.mounted) parentContext.push(AppRoutes.adminPanel); },
              ),
              Divider(height: 1, color: palette.border),
            ],
            AccountMenuActionRow(
              icon: LucideIcons.userPen, title: 'تعديل الملف الشخصي',
              onTap: () { Navigator.pop(context); if (parentContext.mounted) parentContext.push(AppRoutes.editProfile); },
            ),
            Divider(height: 1, color: palette.border),
            AccountMenuActionRow(
              icon: LucideIcons.landmark, title: 'مساجدي',
              onTap: () { Navigator.pop(context); if (parentContext.mounted) parentContext.push(AppRoutes.myMosques); },
            ),
          ]),
        ),
        const SizedBox(height: 12),
        AccountMenuLegalRow(parentContext: parentContext),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: isBusy ? null : onLogout,
              style: OutlinedButton.styleFrom(foregroundColor: palette.textPrimary, side: BorderSide(color: palette.border), padding: const EdgeInsets.symmetric(vertical: 12)),
              icon: isLoggingOut ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(LucideIcons.logOut, size: 16),
              label: const Text('تسجيل الخروج'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: isBusy ? null : onDeleteAccount,
              style: OutlinedButton.styleFrom(foregroundColor: palette.danger, side: BorderSide(color: palette.danger.withValues(alpha: 0.35)), padding: const EdgeInsets.symmetric(vertical: 12)),
              icon: isDeleting ? SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: palette.danger)) : const Icon(LucideIcons.trash2, size: 16),
              label: const Text('حذف الحساب'),
            ),
          ),
        ]),
      ],
    );
  }
}
