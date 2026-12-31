import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/app_logo_mark.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/features/notifications/presentation/pages/notifications_sheet.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int activeTab;
  final bool hasAnnouncement;
  final bool isAdmin;
  final int pendingAdminCount;
  final VoidCallback onAdminTap;

  const HomeAppBar({
    super.key,
    required this.activeTab,
    required this.hasAnnouncement,
    required this.isAdmin,
    required this.pendingAdminCount,
    required this.onAdminTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppBar(
      titleSpacing: 16,
      title: activeTab == 0
          ? Row(
              children: [
                const AppLogoMark(size: 40),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    'مساجد التراويح القريبة منك',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: palette.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('المفضلة', style: Theme.of(context).textTheme.titleLarge?.copyWith(height: 1.15)),
                const SizedBox(height: 3),
                Text(
                  'المساجد المحفوظة للرجوع إليها',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: palette.textSecondary,
                        height: 1.2,
                      ),
                ),
              ],
            ),
      actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: Tooltip(
            message: 'الإشعارات',
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => showNotificationsSheet(context),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  GlassIconBadge(icon: LucideIcons.bell, color: palette.brand, size: 38, iconSize: 18, radius: 12),
                  if (hasAnnouncement)
                    PositionedDirectional(
                      top: 2,
                      end: 2,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: palette.gold,
                          shape: BoxShape.circle,
                          border: Border.all(color: palette.surface, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (isAdmin)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Tooltip(
              message: 'لوحة التحكم الإدارية',
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onAdminTap,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    GlassIconBadge(icon: LucideIcons.shieldCheck, color: palette.gold, size: 38, iconSize: 19, radius: 12),
                    if (pendingAdminCount > 0)
                      PositionedDirectional(
                        top: -4,
                        end: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: palette.danger,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: palette.surface, width: 1.5),
                          ),
                          child: Text(
                            pendingAdminCount > 99 ? '99+' : '$pendingAdminCount',
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, height: 1.0),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
