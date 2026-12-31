import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/dua_badge.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_inspector_actions.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_inspector_host_card.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_inspector_widgets.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_models.dart';

Future<void> showAdminMosqueInspectorSheet(
  BuildContext context, {
  required FirebaseFirestore firestore,
  required String mosqueId,
  required Map<String, dynamic> data,
  required VoidCallback onChanged,
}) {
  final palette = context.palette;
  final status = data['status'] as String? ?? 'pending';
  final name = data['name'] as String? ?? 'غير معروف';
  final city = data['city'] as String? ?? '';
  final createdBy = data['createdBy'] as String?;
  final location = data['location'] as GeoPoint?;
  final ratingsCount = (data['ratingsCount'] as num?)?.toInt() ?? 0;
  final rating = (data['rating'] as num?)?.toDouble() ?? 0.0;
  final verifications = (data['verificationCount'] as num?)?.toInt() ?? 0;
  final createdAt = parseAdminDate(data['createdAt']);
  final (statusColor, statusText, statusIcon) = adminStatusStyle(status, palette);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (_, scrollCtrl) => SingleChildScrollView(
        controller: scrollCtrl,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40, height: 4, margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: palette.border, borderRadius: BorderRadius.circular(10)),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassIconBadge(icon: LucideIcons.landmark, color: statusColor, size: 46, iconSize: 22, radius: 15),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(height: 1.2)),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(statusIcon, size: 12, color: statusColor),
                                const SizedBox(width: 4),
                                Text(statusText, style: Theme.of(sheetContext).textTheme.labelSmall?.copyWith(color: statusColor, fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                          if (city.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Text(city, style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(color: palette.textSecondary)),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DuaBadge(repetition: parseAdminDua(data['duaRepetition'])),
            const SizedBox(height: 14),
            Row(
              children: [
                AdminInspectorStat(icon: LucideIcons.star, value: rating.toStringAsFixed(1), label: '$ratingsCount تقييم', color: palette.gold, palette: palette),
                const SizedBox(width: 8),
                AdminInspectorStat(icon: LucideIcons.badgeCheck, value: '$verifications', label: 'تأكيد', color: palette.success, palette: palette),
                const SizedBox(width: 8),
                AdminInspectorStat(
                  icon: LucideIcons.calendar,
                  value: createdAt != null ? '${createdAt.day}/${createdAt.month}' : '—',
                  label: createdAt != null ? '${createdAt.year}' : 'غير محدد',
                  color: palette.brand,
                  palette: palette,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (createdBy != null && createdBy.isNotEmpty)
              AdminInspectorHostCard(firestore: firestore, createdBy: createdBy, fallbackName: data['creatorName'] as String?),
            AdminInspectorLocationCard(hostContext: context, data: data),
            const SizedBox(height: 16),
            AdminInspectorActions(
              hostContext: context, sheetContext: sheetContext, firestore: firestore,
              mosqueId: mosqueId, data: data, status: status, name: name, location: location, onChanged: onChanged,
            ),
          ],
        ),
      ),
    ),
  );
}
