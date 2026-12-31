import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_models.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_report_actions.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_shared_widgets.dart';

class AdminReportCard extends StatelessWidget {
  final BuildContext hostContext;
  final BuildContext sheetContext;
  final FirebaseFirestore firestore;
  final String reportId;
  final Map<String, dynamic> data;
  final bool isOpenTab;
  final VoidCallback onChanged;

  const AdminReportCard({
    super.key,
    required this.hostContext,
    required this.sheetContext,
    required this.firestore,
    required this.reportId,
    required this.data,
    required this.isOpenTab,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final mId = data['mosqueId'] as String? ?? '';
    final mName = (data['mosqueName'] as String?)?.trim();
    final mCity = (data['mosqueCity'] as String?)?.trim();
    final reporter = (data['reporterName'] as String?)?.trim();
    final category = (data['category'] as String?)?.trim();
    final reason = data['reason'] as String? ?? '';
    final status = data['status'] as String? ?? 'open';
    final createdAt = parseAdminDate(data['createdAt']);
    final (badgeColor, badgeText) = switch (status) {
      'resolved' => (palette.success, 'تمت المعالجة'),
      'dismissed' => (palette.textSecondary, 'غير صحيح'),
      _ => (palette.danger, 'مفتوح'),
    };
    final icon = status == 'resolved'
        ? LucideIcons.circleCheck
        : (status == 'dismissed' ? LucideIcons.circleMinus : LucideIcons.flag);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isOpenTab ? palette.danger.withValues(alpha: 0.25) : palette.border),
        boxShadow: context.isDark
            ? null
            : [BoxShadow(color: const Color(0xFF0E1D30).withValues(alpha: 0.05), blurRadius: 14, offset: const Offset(0, 5))],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: badgeColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GlassIconBadge(icon: icon, color: badgeColor, size: 40, iconSize: 18, radius: 12),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (mName != null && mName.isNotEmpty) ? mName : 'مسجد غير مسمّى',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(height: 1.25),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  if (mCity != null && mCity.isNotEmpty) ...[
                                    Icon(LucideIcons.mapPin, size: 11, color: palette.textSecondary),
                                    const SizedBox(width: 3),
                                    Flexible(child: Text(mCity, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(sheetContext).textTheme.labelSmall?.copyWith(color: palette.textSecondary))),
                                    const SizedBox(width: 8),
                                  ],
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(color: badgeColor.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(20)),
                                    child: Text(badgeText, style: Theme.of(sheetContext).textTheme.labelSmall?.copyWith(color: badgeColor, fontSize: 10, fontWeight: FontWeight.w700)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        AdminReportMenu(hostContext: hostContext, sheetContext: sheetContext, firestore: firestore, reportId: reportId, mosqueId: mId, isOpenTab: isOpenTab, onChanged: onChanged),
                      ],
                    ),
                    const SizedBox(height: 11),
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.065),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: badgeColor.withValues(alpha: 0.16)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (category != null && category.isNotEmpty) ...[
                            Text(category, style: Theme.of(sheetContext).textTheme.labelSmall?.copyWith(color: badgeColor, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                          ],
                          Text(reason, style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(color: palette.textPrimary, height: 1.45)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 9),
                    Wrap(spacing: 12, runSpacing: 4, children: [
                      if (reporter != null && reporter.isNotEmpty) AdminMiniChip(icon: LucideIcons.user, label: reporter, palette: palette),
                      if (createdAt != null) AdminMiniChip(icon: LucideIcons.calendar, label: '${createdAt.day}/${createdAt.month}/${createdAt.year}', palette: palette),
                    ]),
                    const SizedBox(height: 11),
                    AdminReportActions(hostContext: hostContext, sheetContext: sheetContext, firestore: firestore, reportId: reportId, mosqueId: mId, isOpenTab: isOpenTab, onChanged: onChanged),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
