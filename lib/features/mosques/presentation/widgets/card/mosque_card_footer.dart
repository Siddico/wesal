import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

class MosqueCardFooter extends StatelessWidget {
  final MosqueEntity mosque;
  final String? distanceText;
  final bool showCreator;

  const MosqueCardFooter({
    super.key,
    required this.mosque,
    required this.distanceText,
    required this.showCreator,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final creator = mosque.creatorName?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: palette.goldSoft, borderRadius: BorderRadius.circular(10)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(LucideIcons.star, size: 14, color: palette.gold),
                const SizedBox(width: 4),
                Text(
                  mosque.rating.toStringAsFixed(1),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
                const SizedBox(width: 3),
                Text('(${mosque.ratingsCount})', style: Theme.of(context).textTheme.labelSmall),
              ]),
            ),
            if (mosque.verificationCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(color: palette.successSoft, borderRadius: BorderRadius.circular(10)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(LucideIcons.badgeCheck, size: 14, color: palette.success),
                  const SizedBox(width: 4),
                  Text('${mosque.verificationCount}', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: palette.success)),
                ]),
              ),
            ],
            if (mosque.rakahCount != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(color: palette.brandSoft, borderRadius: BorderRadius.circular(10)),
                child: Text(
                  '${mosque.rakahCount} ر',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: palette.textSecondary, fontWeight: FontWeight.w700),
                ),
              ),
            ],
            const Spacer(),
            if (distanceText != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: palette.brandSoft, borderRadius: BorderRadius.circular(10)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(LucideIcons.navigation, size: 13, color: palette.textPrimary),
                  const SizedBox(width: 5),
                  Text(
                    distanceText!,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: palette.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ]),
              ),
          ],
        ),
        if (showCreator && creator != null && creator.isNotEmpty) ...[
          const SizedBox(height: 10),
          Row(children: [
            Icon(LucideIcons.user, size: 13, color: palette.textHint),
            const SizedBox(width: 5),
            Text('أضافه: $creator', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: palette.textSecondary)),
          ]),
        ],
      ],
    );
  }
}
