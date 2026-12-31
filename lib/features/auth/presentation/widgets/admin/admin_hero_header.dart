import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_models.dart';

class AdminHeroHeader extends StatelessWidget {
  final AdminStats stats;
  final bool isLoading;
  final VoidCallback onOpenReports;

  const AdminHeroHeader({
    super.key,
    required this.stats,
    required this.isLoading,
    required this.onOpenReports,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hasReports = stats.openReports > 0;
    return Row(
      children: [
        GlassIconBadge(
          icon: LucideIcons.shieldCheck,
          color: palette.gold,
          size: 42,
          iconSize: 20,
          radius: 13,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مركز إدارة المساجد',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: Colors.white, height: 1.2),
              ),
              const SizedBox(height: 4),
              Text(
                isLoading
                    ? 'جاري تحديث الإحصائيات...'
                    : '${stats.totalMosques} مسجد • ${stats.totalUsers} عضو',
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: Colors.white70),
              ),
            ],
          ),
        ),
        Material(
          color: hasReports
              ? palette.danger.withValues(alpha: 0.25)
              : Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onOpenReports,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasReports
                      ? palette.danger.withValues(alpha: 0.6)
                      : Colors.white.withValues(alpha: 0.15),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.flag,
                    size: 13,
                    color: hasReports ? const Color(0xFFFCA5A5) : Colors.white70,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'البلاغات (${stats.openReports})',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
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
