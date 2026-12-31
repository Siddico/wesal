import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';

DateTime? parseNotificationDate(dynamic raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is String) return DateTime.tryParse(raw);
  return null;
}

String formatNotificationTime(DateTime? dt) {
  if (dt == null) return '';
  final diff = DateTime.now().difference(dt);
  if (diff.inMinutes < 1) return 'الآن';
  if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} د';
  if (diff.inHours < 24) return 'منذ ${diff.inHours} س';
  return '${dt.day}/${dt.month}/${dt.year}';
}

class NotificationSwipeBg extends StatelessWidget {
  const NotificationSwipeBg({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(color: context.palette.danger, borderRadius: BorderRadius.circular(16)),
      alignment: AlignmentDirectional.centerEnd,
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('حذف', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
          SizedBox(width: 8),
          Icon(LucideIcons.trash2, color: Colors.white, size: 19),
        ],
      ),
    );
  }
}

class NotificationTile extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String body;
  final String timeLabel;
  final bool unread;
  final VoidCallback? onTap;

  const NotificationTile({
    super.key,
    required this.icon,
    required this.accent,
    required this.title,
    required this.body,
    required this.timeLabel,
    this.unread = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GlassSurface(
      margin: const EdgeInsets.only(bottom: 10),
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassIconBadge(icon: icon, color: accent, size: 38, iconSize: 17, radius: 12),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(height: 1.25))),
                        if (unread)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsetsDirectional.only(start: 6),
                            decoration: BoxDecoration(color: palette.danger, shape: BoxShape.circle),
                          ),
                      ]),
                      if (body.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(body, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.textSecondary, height: 1.4)),
                      ],
                      if (timeLabel.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(timeLabel, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: palette.textHint)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
