import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';

class ReportMosqueHeader extends StatelessWidget {
  final String mosqueName;
  const ReportMosqueHeader({super.key, required this.mosqueName});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(color: palette.border, borderRadius: BorderRadius.circular(10)),
          ),
        ),
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: palette.danger.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(LucideIcons.flag, size: 19, color: palette.danger),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('إبلاغ عن معلومة غير صحيحة', style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.25)),
                  const SizedBox(height: 3),
                  Text(
                    mosqueName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ReportMosqueCategoryChips extends StatelessWidget {
  static const categories = <String>[
    'الموقع غير دقيق',
    'الإمام لا يدعو',
    'المسجد مغلق أو غير موجود',
    'بيانات خاطئة أو ناقصة',
    'مسجد مكرر',
    'أخرى',
  ];

  final String? selectedCategory;
  final bool enabled;
  final ValueChanged<String> onSelected;

  const ReportMosqueCategoryChips({
    super.key,
    required this.selectedCategory,
    required this.enabled,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((cat) {
        final selected = selectedCategory == cat;
        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: enabled ? () => onSelected(cat) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? palette.danger.withValues(alpha: 0.14) : palette.brandSoft,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? palette.danger : palette.border,
                width: selected ? 1.3 : 1,
              ),
            ),
            child: Text(
              cat,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected ? palette.danger : palette.textPrimary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
