import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/presentation/widgets/mosque_card.dart';

class MyMosqueListItem extends StatelessWidget {
  final MosqueEntity mosque;
  const MyMosqueListItem({super.key, required this.mosque});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (color, icon, label) = switch (mosque.status) {
      MosqueStatus.approved => (palette.success, LucideIcons.circleCheck, 'موافق عليه'),
      MosqueStatus.pending => (palette.gold, LucideIcons.clock, 'قيد المراجعة'),
      MosqueStatus.rejected => (palette.danger, LucideIcons.circleX, 'مرفوض'),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withValues(alpha: 0.28)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(icon, size: 13, color: color),
                  const SizedBox(width: 5),
                  Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
                ]),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => context.push('/edit-mosque/${mosque.id}'),
                icon: const Icon(LucideIcons.pencil, size: 14),
                label: const Text('تعديل'),
                style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              ),
            ],
          ),
        ),
        if (mosque.status == MosqueStatus.rejected && mosque.rejectionReason?.trim().isNotEmpty == true)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 2),
            child: Text(
              'السبب: ${mosque.rejectionReason}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.danger),
            ),
          ),
        RepaintBoundary(
          child: MosqueCard(
            mosque: mosque,
            showCreator: false,
            onTap: () => context.push('/mosque/${mosque.id}'),
          ),
        ),
      ],
    );
  }
}
