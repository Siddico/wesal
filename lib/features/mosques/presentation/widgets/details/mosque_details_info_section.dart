import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/map_launcher.dart';
import 'package:wassal/core/widgets/dua_badge.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

class MosqueDetailsInfoSection extends StatelessWidget {
  final MosqueEntity mosque;
  final bool hasVerified;
  final bool isVerifying;
  final VoidCallback onVerify;

  const MosqueDetailsInfoSection({
    super.key,
    required this.mosque,
    required this.hasVerified,
    required this.isVerifying,
    required this.onVerify,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(mosque.name, style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(LucideIcons.mapPin, size: 16, color: palette.textSecondary),
            const SizedBox(width: 6),
            Text(
              mosque.city,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: palette.textSecondary),
            ),
            if (mosque.creatorName?.trim().isNotEmpty == true) ...[
              Text('  •  ', style: TextStyle(color: palette.textHint)),
              Flexible(
                child: Text(
                  'أضافه ${mosque.creatorName}',
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            DuaBadge(repetition: mosque.duaRepetition),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: palette.goldSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.star, size: 15, color: palette.gold),
                  const SizedBox(width: 5),
                  Text(
                    '${mosque.rating.toStringAsFixed(1)} (${mosque.ratingsCount})',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: palette.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
            if (mosque.verificationCount > 0)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: palette.successSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.badgeCheck,
                        size: 15, color: palette.success),
                    const SizedBox(width: 5),
                    Text(
                      'موثّق من ${mosque.verificationCount}',
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(color: palette.success),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => MapLauncher.openDirections(
                  latitude: mosque.latitude,
                  longitude: mosque.longitude,
                  label: mosque.name,
                  context: context,
                ),
                icon: const Icon(LucideIcons.navigation, size: 18),
                label: const Text('الاتجاهات'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: hasVerified || isVerifying ? null : onVerify,
                icon: isVerifying
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        hasVerified
                            ? LucideIcons.badgeCheck
                            : LucideIcons.circleCheck,
                        size: 18,
                      ),
                label: Text(hasVerified ? 'تم التأكيد' : 'تأكيد المعلومة'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
