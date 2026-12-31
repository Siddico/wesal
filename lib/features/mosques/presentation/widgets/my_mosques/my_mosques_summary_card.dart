import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

class MyMosquesSummaryCard extends StatelessWidget {
  final List<MosqueEntity> mosques;
  const MyMosquesSummaryCard({super.key, required this.mosques});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final approved = mosques.where((m) => m.status == MosqueStatus.approved).length;
    final pending = mosques.where((m) => m.status == MosqueStatus.pending).length;
    final rejected = mosques.where((m) => m.status == MosqueStatus.rejected).length;
    final (badgeTitle, badgeIcon) = approved >= 5
        ? ('سفير وصال', LucideIcons.award)
        : approved >= 3
            ? ('مضيف خيّر', LucideIcons.medal)
            : approved >= 1
                ? ('مساهم نشط', LucideIcons.heartHandshake)
                : (null, null);

    return GlassSurface(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      padding: const EdgeInsets.all(14),
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          Row(children: [
            GlassIconBadge(icon: LucideIcons.landmark, color: palette.gold, size: 44, iconSize: 20, radius: 14),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('مساهماتك', style: Theme.of(context).textTheme.labelSmall),
                Text('${mosques.length} مسجد', style: Theme.of(context).textTheme.titleLarge),
              ]),
            ),
            _StatusCount(label: 'مقبول', count: approved, color: palette.success),
            const SizedBox(width: 6),
            _StatusCount(label: 'مراجعة', count: pending, color: palette.gold),
            if (rejected > 0) ...[
              const SizedBox(width: 6),
              _StatusCount(label: 'مرفوض', count: rejected, color: palette.danger),
            ],
          ]),
          if (badgeTitle != null && badgeIcon != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: palette.goldSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.gold.withValues(alpha: 0.35)),
              ),
              child: Row(children: [
                Icon(badgeIcon, size: 15, color: palette.gold),
                const SizedBox(width: 7),
                Text('شارتك: $badgeTitle', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: palette.textPrimary, fontWeight: FontWeight.w700)),
                const Spacer(),
                Text(
                  approved >= 5 ? 'أعلى شارة' : (approved >= 3 ? '${5 - approved} لـ «سفير وصال»' : '${3 - approved} لـ «مضيف خيّر»'),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: palette.textSecondary),
                ),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusCount extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _StatusCount({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('$count', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color, fontWeight: FontWeight.w700, height: 1.0)),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontSize: 10, height: 1.1)),
      ]),
    );
  }
}
