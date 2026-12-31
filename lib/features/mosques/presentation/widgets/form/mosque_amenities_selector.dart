import 'package:flutter/material.dart';
import 'package:wassal/core/constants/mosque_amenities.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/theme/app_theme.dart';

class MosqueAmenitiesSelector extends StatelessWidget {
  final int? rakahCount;
  final ValueChanged<int?> onRakahChanged;
  final Set<String> selectedAmenities;
  final void Function(String key, bool selected) onAmenityToggled;

  const MosqueAmenitiesSelector({
    super.key,
    required this.rakahCount,
    required this.onRakahChanged,
    required this.selectedAmenities,
    required this.onAmenityToggled,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final selectedFg = context.isDark ? palette.goldLight : Colors.white;
    final selectedIcon = context.isDark ? palette.gold : palette.goldLight;
    final baseLabel = Theme.of(context).textTheme.labelMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [8, 20].map((r) {
            final selected = rakahCount == r;
            return ChoiceChip(
              showCheckmark: false,
              label: Text(
                '$r ركعة',
                style: baseLabel?.copyWith(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12.5,
                  color: selected ? selectedFg : palette.textPrimary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
              selected: selected,
              onSelected: (on) => onRakahChanged(on ? r : null),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: MosqueAmenities.all.map((item) {
            final selected = selectedAmenities.contains(item.key);
            return FilterChip(
              showCheckmark: false,
              avatar: Icon(
                item.icon,
                size: 16,
                color: selected ? selectedIcon : palette.textSecondary,
              ),
              label: Text(
                item.label,
                style: baseLabel?.copyWith(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12.5,
                  color: selected ? selectedFg : palette.textPrimary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
              selected: selected,
              onSelected: (on) => onAmenityToggled(item.key, on),
            );
          }).toList(),
        ),
      ],
    );
  }
}
