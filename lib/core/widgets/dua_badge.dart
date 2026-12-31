import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

/// Unified, theme-adaptive Dua repetition status pill used across cards,
/// details, map preview sheets, and moderation views.
class DuaBadge extends StatelessWidget {
  final DuaRepetition repetition;
  final bool compact;

  const DuaBadge({
    super.key,
    required this.repetition,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final (color, bg, icon, label) = switch (repetition) {
      DuaRepetition.always => (
          palette.success,
          palette.successSoft,
          LucideIcons.heartHandshake,
          compact ? 'يدعو دائماً' : 'يدعو بتزويج الشباب دائماً',
        ),
      DuaRepetition.sometimes => (
          palette.warning,
          palette.warningSoft,
          LucideIcons.clock,
          compact ? 'يدعو أحياناً' : 'يدعو بتزويج الشباب أحياناً',
        ),
      DuaRepetition.never => (
          palette.textSecondary,
          palette.brandSoft,
          LucideIcons.circleMinus,
          compact ? 'لا يدعو' : 'لا يدعو بتزويج الشباب',
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 14 : 15, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
