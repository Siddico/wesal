import 'package:flutter/material.dart';
import 'package:wassal/core/theme/app_colors.dart';

/// Displays the official logo (`logorb.png`) cleanly with generous breathing
/// room so the minaret tip, crescent, gold heart, and calligraphy are NEVER
/// clipped on any screen size or theme mode.
class AppLogoMark extends StatelessWidget {
  final double size;
  final bool darkSurface;

  const AppLogoMark({
    super.key,
    this.size = 120,
    this.darkSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final innerPad = size * 0.16;

    return RepaintBoundary(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.036),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              palette.goldLight,
              palette.gold,
              const Color(0xFFA38440),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: (darkSurface ? palette.gold : const Color(0xFF0E1D30))
                  .withValues(alpha: darkSurface ? 0.22 : 0.12),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Container(
          padding: EdgeInsets.all(innerPad),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFFAF8F4),
          ),
          child: Center(
            child: Image.asset(
              'assets/images/logorb.png',
              fit: BoxFit.contain,
              cacheWidth: 320,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      ),
    );
  }
}
