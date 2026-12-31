import 'package:flutter/material.dart';
import 'package:wassal/core/theme/app_colors.dart';

class AdminHeroStatTile extends StatelessWidget {
  final String value;
  final String label;
  final Color highlightColor;
  final VoidCallback onTap;

  const AdminHeroStatTile({
    super.key,
    required this.value,
    required this.label,
    required this.highlightColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.white.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Column(
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: highlightColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 10.5, height: 1.1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AdminMiniChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final WassalPalette palette;
  final Color? color;

  const AdminMiniChip({
    super.key,
    required this.icon,
    required this.label,
    required this.palette,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? palette.textSecondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: c),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: palette.textSecondary),
        ),
      ],
    );
  }
}

class AdminMenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const AdminMenuRow({super.key, required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 10),
        Text(label, style: color != null ? TextStyle(color: color) : null),
      ],
    );
  }
}
