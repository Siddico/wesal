import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class OnboardingGlassPanel extends StatelessWidget {
  final Color gold;
  final VoidCallback onExplore;
  final VoidCallback onLogin;

  const OnboardingGlassPanel({
    super.key,
    required this.gold,
    required this.onExplore,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Colors.white.withValues(alpha: 0.14),
                  Colors.white.withValues(alpha: 0.06),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white.withValues(alpha: 0.22), width: 1.1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'أقرب مساجد التراويح\nفي لحظات',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white, height: 1.35),
                ),
                const SizedBox(height: 10),
                Text(
                  'اكتشف المساجد القريبة، وتأكد من وجود دعاء تزويج الشباب بتجربة هادئة وسريعة.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 18),
                _FeatureRow(icon: LucideIcons.map, gold: gold, label: 'خريطة تفاعلية واتجاهات مباشرة'),
                const SizedBox(height: 10),
                _FeatureRow(icon: LucideIcons.badgeCheck, gold: gold, label: 'معلومات مؤكّدة من المصلين'),
                const SizedBox(height: 10),
                _FeatureRow(icon: LucideIcons.heart, gold: gold, label: 'مفضلة وإضافة مساجد لمشاركة الأجر'),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onExplore,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: const Color(0xFF0E1D30),
                      minimumSize: const Size(0, 54),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: const Icon(LucideIcons.compass, size: 19),
                    label: const Text('ابدأ الاستكشاف'),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: TextButton(
                    onPressed: onLogin,
                    style: TextButton.styleFrom(foregroundColor: Colors.white70),
                    child: const Text('لديّ حساب — تسجيل الدخول'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final Color gold;
  final String label;
  const _FeatureRow({required this.icon, required this.gold, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: gold.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(9)),
          child: Icon(icon, size: 15, color: gold),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.92)),
          ),
        ),
      ],
    );
  }
}
