import 'package:flutter/material.dart';
import 'package:wassal/core/constants/mosque_amenities.dart';
import 'package:wassal/core/theme/app_colors.dart';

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [8, 20].map((r) {
            return ChoiceChip(
              label: Text('$r ركعة'),
              selected: rakahCount == r,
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
              avatar: Icon(
                item.icon,
                size: 15,
                color: selected ? palette.gold : palette.textSecondary,
              ),
              label: Text(item.label),
              selected: selected,
              onSelected: (on) => onAmenityToggled(item.key, on),
            );
          }).toList(),
        ),
      ],
    );
  }
}
