import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/core/widgets/user_avatar.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_models.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_shared_widgets.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_alerts_controller.dart';

class AdminUserTile extends StatelessWidget {
  final String userId;
  final Map<String, dynamic> data;

  const AdminUserTile({
    super.key,
    required this.userId,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final name = (data['name'] as String?)?.trim().isNotEmpty == true
        ? (data['name'] as String).trim()
        : 'مستخدم';
    final email = (data['email'] as String?)?.trim() ?? '';
    final city = (data['city'] as String?)?.trim() ?? '';
    final photoUrl = data['photoUrl'] as String?;
    final isAdmin = userId == HomeAlertsController.superAdminUid ||
        data['role'] == 'admin';
    final joinedAt = parseAdminDate(data['createdAt']);

    return GlassSurface(
      margin: const EdgeInsets.only(bottom: 10),
      borderRadius: BorderRadius.circular(16),
      padding: const EdgeInsets.all(13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          UserAvatar(photoUrl: photoUrl, radius: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(height: 1.25),
                      ),
                    ),
                    if (isAdmin) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: palette.goldSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'إدارة',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                color: palette.gold,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: palette.textSecondary),
                  ),
                ],
                if (city.isNotEmpty || joinedAt != null) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      if (city.isNotEmpty)
                        AdminMiniChip(
                          icon: LucideIcons.mapPin,
                          label: city,
                          palette: palette,
                        ),
                      if (joinedAt != null)
                        AdminMiniChip(
                          icon: LucideIcons.calendar,
                          label:
                              '${joinedAt.day}/${joinedAt.month}/${joinedAt.year}',
                          palette: palette,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (email.isNotEmpty)
            IconButton(
              tooltip: 'نسخ البريد',
              visualDensity: VisualDensity.compact,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: email));
                ErrorHandler.showSuccessSnackBar(context, 'تم نسخ البريد الإلكتروني');
              },
              icon: Icon(LucideIcons.copy, size: 16, color: palette.textSecondary),
            ),
        ],
      ),
    );
  }
}
