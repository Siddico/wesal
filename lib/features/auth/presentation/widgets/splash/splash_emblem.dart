import 'package:flutter/material.dart';
import 'package:wassal/core/widgets/app_logo_mark.dart';

class SplashEmblem extends StatelessWidget {
  final Animation<double> glowOpacity;
  final Animation<double> outerRingFade;
  final Animation<double> outerRingScale;
  final Animation<double> innerRingScale;
  final Animation<double> logoFade;
  final Animation<double> logoScale;
  final Color gold;
  final Color goldLight;

  const SplashEmblem({
    super.key,
    required this.glowOpacity,
    required this.outerRingFade,
    required this.outerRingScale,
    required this.innerRingScale,
    required this.logoFade,
    required this.logoScale,
    required this.gold,
    required this.goldLight,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 260,
      child: Stack(
        alignment: Alignment.center,
        children: [
          FadeTransition(
            opacity: glowOpacity,
            child: RepaintBoundary(
              child: Container(
                width: 230,
                height: 230,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0x66DBC07C), Color(0x22C6A45B), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          FadeTransition(
            opacity: outerRingFade,
            child: ScaleTransition(
              scale: outerRingScale,
              child: RepaintBoundary(
                child: Container(
                  width: 184,
                  height: 184,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: gold.withValues(alpha: 0.7), width: 1),
                  ),
                ),
              ),
            ),
          ),
          FadeTransition(
            opacity: logoFade,
            child: ScaleTransition(
              scale: innerRingScale,
              child: RepaintBoundary(
                child: Container(
                  width: 168,
                  height: 168,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: goldLight.withValues(alpha: 0.32), width: 1.2),
                  ),
                ),
              ),
            ),
          ),
          FadeTransition(
            opacity: logoFade,
            child: ScaleTransition(
              scale: logoScale,
              child: const Hero(
                tag: 'app_logo',
                child: AppLogoMark(size: 146, darkSurface: true),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
