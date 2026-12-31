import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Subtle 8-point Islamic geometric pattern cached in a [RepaintBoundary] so it
/// rasterizes ONCE onto a GPU texture (zero per-frame cost during animations).
class IslamicPatternBackground extends StatelessWidget {
  final Color lineColor;
  final double cellSize;
  final double opacity;
  final Widget? child;

  const IslamicPatternBackground({
    super.key,
    required this.lineColor,
    this.cellSize = 62,
    this.opacity = 0.08,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        isComplex: true,
        willChange: false,
        painter: _GeometricStarPainter(
          color: lineColor.withValues(alpha: opacity),
          cellSize: cellSize,
        ),
        child: child,
      ),
    );
  }
}

class _GeometricStarPainter extends CustomPainter {
  final Color color;
  final double cellSize;

  _GeometricStarPainter({required this.color, required this.cellSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    final cols = (size.width / cellSize).ceil() + 1;
    final rows = (size.height / cellSize).ceil() + 1;
    final r = cellSize * 0.36;
    final inner = r * 0.56;
    final path = Path();

    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < cols; col++) {
        final cx = col * cellSize + (row.isOdd ? cellSize / 2 : 0);
        final cy = row * cellSize;
        for (var i = 0; i < 16; i++) {
          final angle = (i * math.pi) / 8 - math.pi / 2;
          final d = i.isEven ? r : inner;
          final x = cx + math.cos(angle) * d;
          final y = cy + math.sin(angle) * d;
          if (i == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        path.close();
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GeometricStarPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.cellSize != cellSize;
}
