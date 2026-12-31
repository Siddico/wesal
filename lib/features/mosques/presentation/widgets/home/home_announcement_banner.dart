import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/constants/app_strings.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/location_service.dart';
import 'package:wassal/core/widgets/glass_surface.dart';

class HomeAnnouncementBanner extends StatelessWidget {
  final Map<String, dynamic> announcement;
  final VoidCallback onDismiss;

  const HomeAnnouncementBanner({
    super.key,
    required this.announcement,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: context.isDark
              ? const [Color(0xFF1A2D45), Color(0xFF132236)]
              : [palette.goldSoft, Colors.white],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.gold.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: GlassIconBadge(
              icon: LucideIcons.megaphone,
              color: palette.gold,
              size: 32,
              iconSize: 15,
              radius: 10,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  announcement['title'] as String? ?? '',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  announcement['body'] as String? ?? '',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'إخفاء',
            onPressed: onDismiss,
            icon: Icon(LucideIcons.x, size: 16, color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}

class HomeLocationBanner extends StatelessWidget {
  final LocationStatus status;
  final VoidCallback onAction;

  const HomeLocationBanner({
    super.key,
    required this.status,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: palette.goldSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.gold.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(
            status == LocationStatus.serviceDisabled
                ? LucideIcons.mapPinOff
                : LucideIcons.locateOff,
            size: 18,
            color: palette.gold,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              status.userMessage.isNotEmpty
                  ? status.userMessage
                  : AppStrings.enableLocation,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.textPrimary),
            ),
          ),
          TextButton(
            onPressed: onAction,
            child: Text(
              switch (status) {
                LocationStatus.serviceDisabled => 'تشغيل',
                LocationStatus.permissionDeniedForever => 'الإعدادات',
                LocationStatus.timeout || LocationStatus.error => 'إعادة',
                _ => 'تفعيل',
              },
            ),
          ),
        ],
      ),
    );
  }
}
