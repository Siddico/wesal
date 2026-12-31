import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';

class MosqueCheckinCard extends StatelessWidget {
  final bool loaded;
  final int checkinCount;
  final bool hasCheckedIn;
  final bool isBusy;
  final VoidCallback onToggle;

  const MosqueCheckinCard({super.key, required this.loaded, required this.checkinCount, required this.hasCheckedIn, required this.isBusy, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GlassSurface(
      padding: const EdgeInsets.all(15),
      borderRadius: BorderRadius.circular(18),
      child: Row(
        children: [
          GlassIconBadge(icon: LucideIcons.moonStar, color: hasCheckedIn ? palette.success : palette.gold, size: 42, iconSize: 19, radius: 13),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('حضور التراويح الليلة', style: Theme.of(context).textTheme.titleSmall?.copyWith(height: 1.25)),
                const SizedBox(height: 3),
                Text(
                  !loaded ? 'جاري التحديث...' : (checkinCount == 0 ? 'كن أول من يسجّل حضوره الليلة' : '$checkinCount مصلّي ناوي يصلّي هنا الليلة'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          hasCheckedIn
              ? OutlinedButton.icon(
                  onPressed: isBusy ? null : onToggle,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.success,
                    side: BorderSide(color: palette.success.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  ),
                  icon: const Icon(LucideIcons.check, size: 15),
                  label: const Text('سأصلي'),
                )
              : ElevatedButton(
                  onPressed: isBusy ? null : onToggle,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9)),
                  child: const Text('سأصلي هنا'),
                ),
        ],
      ),
    );
  }
}

class MosqueCrowdCard extends StatelessWidget {
  final Map<String, int> crowdCounts;
  final String? myCrowdLevel;
  final String? dominant;
  final ValueChanged<String> onVote;

  const MosqueCrowdCard({super.key, required this.crowdCounts, required this.myCrowdLevel, required this.dominant, required this.onVote});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final total = crowdCounts.values.fold<int>(0, (a, b) => a + b);
    return GlassSurface(
      padding: const EdgeInsets.all(15),
      borderRadius: BorderRadius.circular(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(LucideIcons.users, size: 16, color: palette.gold),
              const SizedBox(width: 8),
              Expanded(child: Text('حالة الزحام الآن', style: Theme.of(context).textTheme.titleSmall)),
              if (total > 0 && dominant != null)
                Text('آخر ساعتين ($total)', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: palette.textSecondary)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _CrowdOption(label: 'هادئ', count: crowdCounts['quiet'] ?? 0, color: palette.success, selected: myCrowdLevel == 'quiet', dominant: dominant == 'quiet', onTap: () => onVote('quiet')),
              const SizedBox(width: 8),
              _CrowdOption(label: 'متوسط', count: crowdCounts['moderate'] ?? 0, color: palette.warning, selected: myCrowdLevel == 'moderate', dominant: dominant == 'moderate', onTap: () => onVote('moderate')),
              const SizedBox(width: 8),
              _CrowdOption(label: 'مزدحم', count: crowdCounts['crowded'] ?? 0, color: palette.danger, selected: myCrowdLevel == 'crowded', dominant: dominant == 'crowded', onTap: () => onVote('crowded')),
            ],
          ),
        ],
      ),
    );
  }
}

class _CrowdOption extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final bool selected;
  final bool dominant;
  final VoidCallback onTap;

  const _CrowdOption({required this.label, required this.count, required this.color, required this.selected, required this.dominant, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final active = selected || dominant;
    return Expanded(
      child: Material(
        color: selected ? color.withValues(alpha: 0.18) : (dominant ? color.withValues(alpha: 0.08) : palette.brandSoft.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: selected ? color : palette.border, width: selected ? 1.4 : 1)),
            child: Column(children: [
              Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: active ? color : palette.textSecondary, fontWeight: selected ? FontWeight.w700 : FontWeight.w600)),
              if (count > 0) ...[
                const SizedBox(height: 2),
                Text('$count', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: active ? color : palette.textSecondary, fontSize: 10.5)),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
