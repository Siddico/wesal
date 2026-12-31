import 'package:flutter/material.dart';
import 'package:wassal/core/theme/app_colors.dart';

/// Smooth pulsing skeleton placeholder matching MosqueCard proportions.
class MosqueCardSkeleton extends StatefulWidget {
  const MosqueCardSkeleton({super.key});

  @override
  State<MosqueCardSkeleton> createState() => _MosqueCardSkeletonState();
}

class _MosqueCardSkeletonState extends State<MosqueCardSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.45, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bone = palette.border.withValues(alpha: 0.85);

    Widget box(double width, double height, {double radius = 8}) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: bone,
            borderRadius: BorderRadius.circular(radius),
          ),
        );

    return FadeTransition(
      opacity: _opacity,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                box(48, 48, radius: 14),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      box(160, 16),
                      const SizedBox(height: 8),
                      box(100, 12),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            box(double.infinity, 34, radius: 10),
            const SizedBox(height: 14),
            Row(
              children: [
                box(82, 28, radius: 10),
                const SizedBox(width: 8),
                box(64, 28, radius: 10),
                const Spacer(),
                box(72, 28, radius: 10),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
