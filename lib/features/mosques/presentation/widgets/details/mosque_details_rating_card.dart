import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/constants/app_strings.dart';
import 'package:wassal/core/theme/app_colors.dart';

class MosqueDetailsRatingCard extends StatelessWidget {
  final bool isCheckingRating;
  final double? existingRating;
  final double userRating;
  final ValueChanged<double> onRatingChanged;
  final VoidCallback onSubmit;
  final VoidCallback onReport;

  const MosqueDetailsRatingCard({
    super.key,
    required this.isCheckingRating,
    required this.existingRating,
    required this.userRating,
    required this.onRatingChanged,
    required this.onSubmit,
    required this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.border),
          ),
          child: isCheckingRating
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existingRating != null
                          ? 'تعديل تقييمك السابق (${existingRating!.toStringAsFixed(0)} نجوم)'
                          : 'قيّم تجربتك في المسجد',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(5, (index) {
                        final selected = index < userRating.toInt();
                        return GestureDetector(
                          onTap: () => onRatingChanged((index + 1).toDouble()),
                          child: AnimatedScale(
                            scale: selected ? 1.18 : 1.0,
                            duration: const Duration(milliseconds: 160),
                            child: Icon(
                              Icons.star_rounded,
                              size: 40,
                              color: selected ? palette.gold : palette.border,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: userRating > 0 ? onSubmit : null,
                        child: Text(
                          existingRating != null
                              ? 'تحديث التقييم'
                              : AppStrings.submitRating,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 14),
        Center(
          child: TextButton.icon(
            onPressed: onReport,
            style: TextButton.styleFrom(
              foregroundColor: palette.textSecondary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(LucideIcons.flag, size: 15),
            label: const Text('إبلاغ عن معلومة غير صحيحة'),
          ),
        ),
      ],
    );
  }
}
