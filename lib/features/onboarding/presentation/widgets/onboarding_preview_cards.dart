import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/widgets/app_logo_mark.dart';

/// Sculptural hero centerpiece: glowing dual-ring emblem + two airy floating pills.
class OnboardingPreviewCards extends StatelessWidget {
  final Color gold;
  const OnboardingPreviewCards({super.key, required this.gold});

  @override
  Widget build(BuildContext context) {
    const goldLight = Color(0xFFEBD49B);
    return SizedBox(
      height: 270,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Warm champagne ambient spotlight
          Container(
            width: 245,
            height: 245,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0x47E2C378), Color(0x18C6A45B), Colors.transparent],
              ),
            ),
          ),
          // Outer delicate orbital ring
          Container(
            width: 204,
            height: 204,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: gold.withValues(alpha: 0.24), width: 1),
            ),
          ),
          // Inner crisp orbital ring
          Container(
            width: 156,
            height: 156,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: goldLight.withValues(alpha: 0.42), width: 1.2),
              gradient: RadialGradient(
                colors: [Colors.white.withValues(alpha: 0.08), Colors.transparent],
              ),
            ),
          ),
          // Focal brand emblem
          const Hero(
            tag: 'app_logo',
            child: AppLogoMark(size: 118, darkSurface: true),
          ),
          // Floating micro-pill (top-start)
          PositionedDirectional(
            top: 26,
            start: 6,
            child: _FloatingGlassPill(
              leading: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF4ADE80),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Color(0x884ADE80), blurRadius: 8)],
                ),
              ),
              label: 'موثّق من المصلّين',
            ),
          ),
          // Floating micro-pill (bottom-end)
          PositionedDirectional(
            bottom: 24,
            end: 6,
            child: _FloatingGlassPill(
              leading: Icon(LucideIcons.heartHandshake, size: 14, color: goldLight),
              label: 'يدعو دائماً • 0.6 كم',
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingGlassPill extends StatelessWidget {
  final Widget leading;
  final String label;

  const _FloatingGlassPill({required this.leading, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0A192D).withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFEBD49B).withValues(alpha: 0.30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.34),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(width: 7),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.94),
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
