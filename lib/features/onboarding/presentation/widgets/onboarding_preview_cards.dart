import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class OnboardingPreviewCards extends StatelessWidget {
  final Color gold;
  const OnboardingPreviewCards({super.key, required this.gold});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _PreviewCard(
          gold: gold,
          icon: LucideIcons.heartHandshake,
          title: 'مسجد قريب منك',
          subtitle: 'يدعو بتزويج الشباب دائماً',
          badge: '0.6 كم',
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 28),
          child: _PreviewCard(
            gold: gold,
            icon: LucideIcons.badgeCheck,
            title: 'توثيق مجتمعي حي',
            subtitle: 'موثّق من 14 مصلّي الليلة',
            badge: '4.9 ★',
            compact: true,
          ),
        ),
      ],
    );
  }
}

class _PreviewCard extends StatelessWidget {
  final Color gold;
  final IconData icon;
  final String title;
  final String subtitle;
  final String badge;
  final bool compact;

  const _PreviewCard({
    required this.gold,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 13 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Colors.white.withValues(alpha: compact ? 0.11 : 0.15),
            Colors.white.withValues(alpha: compact ? 0.05 : 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: compact ? 38 : 44,
            height: compact ? 38 : 44,
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: compact ? 18 : 20, color: gold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.white)),
                Text(subtitle, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white70)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: gold.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(10)),
            child: Text(badge, style: TextStyle(color: gold, fontSize: 11.5, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
