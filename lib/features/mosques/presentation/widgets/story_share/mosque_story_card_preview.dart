import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/widgets/app_logo_mark.dart';
import 'package:wassal/core/widgets/islamic_pattern_background.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

class MosqueStoryCardPreview extends StatelessWidget {
  final MosqueEntity mosque;
  const MosqueStoryCardPreview({super.key, required this.mosque});

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFC6A45B);
    const goldLight = Color(0xFFDBC07C);
    const navyDeep = Color(0xFF0B1829);
    const navyMid = Color(0xFF18304D);

    final duaText = switch (mosque.duaRepetition) {
      DuaRepetition.always => 'يدعو بتزويج الشباب دائماً',
      DuaRepetition.sometimes => 'يدعو بتزويج الشباب أحياناً',
      DuaRepetition.never => 'مسجد لصلاة التراويح',
    };
    final address = (mosque.detailedAddress?.trim().isNotEmpty == true)
        ? mosque.detailedAddress!.trim()
        : (mosque.formattedAddress?.trim().isNotEmpty == true)
            ? mosque.formattedAddress!.trim()
            : null;

    return AspectRatio(
      aspectRatio: 9 / 14,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [navyMid, navyDeep, Color(0xFF07101B)],
            ),
          ),
          child: IslamicPatternBackground(
            lineColor: gold,
            opacity: 0.11,
            cellSize: 44,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AppLogoMark(size: 82),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: gold.withValues(alpha: 0.4), width: 1.1),
                    ),
                    child: Column(children: [
                      Text('مسجد', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: goldLight)),
                      const SizedBox(height: 4),
                      Text(
                        mosque.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700, height: 1.25),
                      ),
                      const SizedBox(height: 8),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Icon(LucideIcons.mapPin, size: 13, color: Colors.white70),
                        const SizedBox(width: 4),
                        Flexible(child: Text(mosque.city, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70))),
                      ]),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: gold.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: gold.withValues(alpha: 0.65))),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(LucideIcons.heartHandshake, size: 13, color: goldLight),
                          const SizedBox(width: 5),
                          Flexible(child: Text(duaText, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: goldLight, fontWeight: FontWeight.w700))),
                        ]),
                      ),
                      if (address != null) ...[
                        const SizedBox(height: 10),
                        Text(address, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white70, height: 1.35)),
                      ],
                    ]),
                  ),
                  Column(children: [
                    if (mosque.ratingsCount > 0 || mosque.verificationCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          if (mosque.ratingsCount > 0) ...[
                            const Icon(LucideIcons.star, size: 13, color: goldLight),
                            const SizedBox(width: 3),
                            Text('${mosque.rating.toStringAsFixed(1)} (${mosque.ratingsCount})', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white)),
                          ],
                          if (mosque.ratingsCount > 0 && mosque.verificationCount > 0)
                            const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('•', style: TextStyle(color: Colors.white38))),
                          if (mosque.verificationCount > 0) ...[
                            const Icon(LucideIcons.badgeCheck, size: 13, color: Color(0xFF4ADE80)),
                            const SizedBox(width: 3),
                            Text('${mosque.verificationCount} تأكيد', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white)),
                          ],
                        ]),
                      ),
                    Text('شارك الخير • دُلّ غيرك على مسجد قريب', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white60, fontSize: 10)),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
