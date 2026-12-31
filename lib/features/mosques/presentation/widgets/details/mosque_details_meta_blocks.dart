import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/constants/app_strings.dart';
import 'package:wassal/core/constants/mosque_amenities.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

class MosqueDetailsMetaBlocks extends StatelessWidget {
  final MosqueEntity mosque;

  const MosqueDetailsMetaBlocks({super.key, required this.mosque});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final manual = mosque.detailedAddress?.trim();
    final auto = mosque.formattedAddress?.trim();
    final displayAddress = (manual != null && manual.isNotEmpty)
        ? manual
        : (auto != null && auto.isNotEmpty)
            ? auto
            : null;
    final hasNotes = mosque.notes != null && mosque.notes!.trim().isNotEmpty;
    final hasExtras = mosque.rakahCount != null || mosque.amenities.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (displayAddress != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(LucideIcons.map, size: 18, color: palette.secondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(displayAddress,
                      style: Theme.of(context).textTheme.bodyMedium),
                ),
              ],
            ),
          ),
        ],
        if (hasNotes) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.stickyNote, size: 16, color: palette.gold),
                    const SizedBox(width: 8),
                    Text(AppStrings.notes,
                        style: Theme.of(context).textTheme.titleSmall),
                  ],
                ),
                const SizedBox(height: 6),
                Text(mosque.notes!.trim(),
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
        if (hasExtras) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (mosque.rakahCount != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(
                    color: palette.goldSoft,
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: palette.gold.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.moonStar, size: 14, color: palette.gold),
                      const SizedBox(width: 6),
                      Text(
                        '${mosque.rakahCount} ركعة',
                        style: Theme.of(context)
                            .textTheme
                            .labelMedium
                            ?.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              for (final key in mosque.amenities)
                if (MosqueAmenities.byKey(key) != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                    decoration: BoxDecoration(
                      color: palette.brandSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(MosqueAmenities.byKey(key)!.icon,
                            size: 14, color: palette.textPrimary),
                        const SizedBox(width: 6),
                        Text(
                          MosqueAmenities.byKey(key)!.label,
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(color: palette.textPrimary),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ],
      ],
    );
  }
}
