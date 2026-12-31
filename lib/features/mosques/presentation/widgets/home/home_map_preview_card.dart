import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/map_launcher.dart';
import 'package:wassal/core/widgets/dua_badge.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

class HomeMapPreviewCard extends StatelessWidget {
  final MosqueEntity mosque;
  final VoidCallback onClose;

  const HomeMapPreviewCard({
    super.key,
    required this.mosque,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mosque.name,
                      style: Theme.of(context).textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(mosque.city, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              IconButton(
                onPressed: onClose,
                icon: Icon(LucideIcons.x, size: 18, color: palette.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          DuaBadge(repetition: mosque.duaRepetition, compact: true),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => context.push('/mosque/${mosque.id}'),
                  icon: const Icon(LucideIcons.info, size: 16),
                  label: const Text('التفاصيل'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => MapLauncher.openDirections(
                  latitude: mosque.latitude,
                  longitude: mosque.longitude,
                  label: mosque.name,
                  context: context,
                ),
                icon: const Icon(LucideIcons.navigation, size: 16),
                label: const Text('اتجاهات'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
