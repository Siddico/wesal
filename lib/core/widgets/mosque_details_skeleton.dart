import 'package:flutter/material.dart';
import 'package:wassal/core/theme/app_colors.dart';

/// Pulsing shimmer skeleton mirroring [MosqueDetailsPage] layout for smooth,
/// perceived-fast transitions when tapping any mosque card.
class MosqueDetailsSkeleton extends StatefulWidget {
  const MosqueDetailsSkeleton({super.key});

  @override
  State<MosqueDetailsSkeleton> createState() => _MosqueDetailsSkeletonState();
}

class _MosqueDetailsSkeletonState extends State<MosqueDetailsSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.42, end: 0.92).animate(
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
    final bone = palette.border.withValues(alpha: 0.9);

    Widget block(double width, double height, {double radius = 12}) =>
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: bone,
            borderRadius: BorderRadius.circular(radius),
          ),
        );

    return FadeTransition(
      opacity: _opacity,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 196,
              width: double.infinity,
              color: bone,
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      block(220, 26, radius: 10),
                      const SizedBox(height: 10),
                      block(130, 14, radius: 8),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          block(140, 32, radius: 10),
                          const SizedBox(width: 8),
                          block(84, 32, radius: 10),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(child: block(double.infinity, 52, radius: 14)),
                          const SizedBox(width: 10),
                          Expanded(child: block(double.infinity, 52, radius: 14)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      block(double.infinity, 168, radius: 18),
                      const SizedBox(height: 16),
                      block(double.infinity, 56, radius: 14),
                      const SizedBox(height: 20),
                      block(double.infinity, 146, radius: 18),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
