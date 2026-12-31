import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/location_service.dart';
import 'package:wassal/core/widgets/dua_badge.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/presentation/widgets/card/mosque_card_footer.dart';

/// Luxury, zero-network mosque card adaptive to Light & Dark modes.
class MosqueCard extends StatelessWidget {
  final MosqueEntity mosque;
  final VoidCallback onTap;
  final bool showCreator;
  final double? userLatitude;
  final double? userLongitude;
  final double? roadDistanceKm;
  final int? roadDurationMinutes;
  final Widget? trailing;

  const MosqueCard({
    super.key,
    required this.mosque,
    required this.onTap,
    this.showCreator = true,
    this.userLatitude,
    this.userLongitude,
    this.roadDistanceKm,
    this.roadDurationMinutes,
    this.trailing,
  });

  String? _computeDistanceText() {
    if (roadDistanceKm != null) {
      final text = LocationService.formatDistanceKm(roadDistanceKm!, durationMinutes: roadDurationMinutes);
      return text.isEmpty ? null : text;
    }
    if (!LocationService.isValidCoordinate(userLatitude, userLongitude) ||
        !LocationService.isValidCoordinate(mosque.latitude, mosque.longitude)) {
      return null;
    }
    final km = Geolocator.distanceBetween(userLatitude!, userLongitude!, mosque.latitude, mosque.longitude) / 1000.0;
    final text = LocationService.formatDistanceKm(km);
    return text.isEmpty ? null : text;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final displayAddress = (mosque.detailedAddress?.trim().isNotEmpty == true)
        ? mosque.detailedAddress!.trim()
        : (mosque.formattedAddress?.trim().isNotEmpty == true)
            ? mosque.formattedAddress!.trim()
            : null;
    final isGoldHighlight = mosque.duaRepetition == DuaRepetition.always;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isGoldHighlight ? palette.gold.withValues(alpha: context.isDark ? 0.35 : 0.45) : palette.border,
          width: isGoldHighlight ? 1.2 : 1,
        ),
        boxShadow: context.isDark
            ? null
            : [BoxShadow(color: const Color(0xFF0E1D30).withValues(alpha: 0.045), blurRadius: 14, offset: const Offset(0, 5))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GlassIconBadge(
                      icon: LucideIcons.landmark,
                      color: isGoldHighlight ? palette.gold : const Color(0xFF0E1D30),
                      iconColor: isGoldHighlight ? const Color(0xFF0E1D30) : palette.goldLight,
                      size: 48, iconSize: 22, radius: 15, filled: true,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(mosque.name, style: Theme.of(context).textTheme.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 3),
                          Row(children: [
                            Icon(LucideIcons.mapPin, size: 14, color: palette.textSecondary),
                            const SizedBox(width: 4),
                            Expanded(child: Text(mosque.city, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
                          ]),
                        ],
                      ),
                    ),
                    ?trailing,
                  ],
                ),
                if (displayAddress != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(color: palette.brandSoft, borderRadius: BorderRadius.circular(12)),
                    child: Row(children: [
                      Icon(LucideIcons.map, size: 15, color: palette.secondary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          displayAddress,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.textPrimary),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ]),
                  ),
                ],
                const SizedBox(height: 14),
                DuaBadge(repetition: mosque.duaRepetition),
                const SizedBox(height: 12),
                MosqueCardFooter(mosque: mosque, distanceText: _computeDistanceText(), showCreator: showCreator),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
