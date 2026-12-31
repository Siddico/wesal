import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_card_actions.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_card_menu.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_models.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_shared_widgets.dart';

class AdminModerationCard extends StatelessWidget {
  final String mosqueId;
  final Map<String, dynamic> data;
  final VoidCallback onInspect;
  final VoidCallback onEdit;
  final VoidCallback onApprove;
  final VoidCallback onRepublish;
  final VoidCallback onHide;
  final VoidCallback onReject;
  final VoidCallback onDelete;

  const AdminModerationCard({
    super.key,
    required this.mosqueId,
    required this.data,
    required this.onInspect,
    required this.onEdit,
    required this.onApprove,
    required this.onRepublish,
    required this.onHide,
    required this.onReject,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final status = data['status'] as String? ?? 'pending';
    final name = data['name'] as String? ?? 'غير معروف';
    final city = data['city'] as String? ?? '';
    final creatorName = data['creatorName'] as String?;
    final ratingsCount = (data['ratingsCount'] as num?)?.toInt() ?? 0;
    final rating = (data['rating'] as num?)?.toDouble() ?? 0.0;
    final verifications = (data['verificationCount'] as num?)?.toInt() ?? 0;
    final location = data['location'] as GeoPoint?;
    final createdAt = parseAdminDate(data['createdAt']);
    final (statusColor, statusText, statusIcon) = adminStatusStyle(status, palette);

    return GlassSurface(
      margin: const EdgeInsets.only(bottom: 12),
      borderRadius: BorderRadius.circular(18),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onInspect,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GlassIconBadge(icon: LucideIcons.landmark, color: statusColor, size: 42, iconSize: 19, radius: 13),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.25)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(LucideIcons.mapPin, size: 12, color: palette.textSecondary),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  city.isNotEmpty ? city : 'بدون مدينة',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.textSecondary),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(statusIcon, size: 12, color: statusColor),
                          const SizedBox(width: 4),
                          Text(statusText, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: statusColor, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    AdminCardOverflowMenu(
                      mosqueId: mosqueId, data: data, status: status, location: location, name: name,
                      onInspect: onInspect, onEdit: onEdit, onApprove: onApprove,
                      onHide: onHide, onReject: onReject, onDelete: onDelete,
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                Wrap(
                  spacing: 12, runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (creatorName != null && creatorName.trim().isNotEmpty)
                      AdminMiniChip(icon: LucideIcons.user, label: creatorName.trim(), palette: palette),
                    if (ratingsCount > 0)
                      AdminMiniChip(icon: LucideIcons.star, label: '${rating.toStringAsFixed(1)} ($ratingsCount)', palette: palette, color: palette.gold),
                    if (verifications > 0)
                      AdminMiniChip(icon: LucideIcons.badgeCheck, label: '$verifications تأكيد', palette: palette, color: palette.success),
                    if (createdAt != null)
                      AdminMiniChip(icon: LucideIcons.calendar, label: '${createdAt.day}/${createdAt.month}/${createdAt.year}', palette: palette),
                  ],
                ),
                const SizedBox(height: 12),
                AdminCardQuickActions(
                  status: status, onInspect: onInspect, onEdit: onEdit, onApprove: onApprove,
                  onRepublish: onRepublish, onHide: onHide, onReject: onReject, onDelete: onDelete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
