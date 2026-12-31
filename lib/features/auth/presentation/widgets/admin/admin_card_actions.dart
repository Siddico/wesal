import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';

class AdminCardQuickActions extends StatelessWidget {
  final String status;
  final VoidCallback onInspect;
  final VoidCallback onEdit;
  final VoidCallback onApprove;
  final VoidCallback onRepublish;
  final VoidCallback onHide;
  final VoidCallback onReject;
  final VoidCallback onDelete;

  const AdminCardQuickActions({
    super.key,
    required this.status,
    required this.onInspect,
    required this.onEdit,
    required this.onApprove,
    required this.onRepublish,
    required this.onHide,
    required this.onReject,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final detailsBtn = Expanded(
      child: OutlinedButton.icon(
        onPressed: onInspect,
        icon: const Icon(LucideIcons.eye, size: 15),
        label: const Text('التفاصيل'),
        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10)),
      ),
    );
    final deleteIconBtn = OutlinedButton(
      onPressed: onDelete,
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.danger,
        side: BorderSide(color: palette.danger.withValues(alpha: 0.4)),
        minimumSize: const Size(44, 40),
        padding: EdgeInsets.zero,
      ),
      child: const Icon(LucideIcons.trash2, size: 16),
    );

    return switch (status) {
      'pending' => Row(
          children: [
            detailsBtn,
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onReject,
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.danger,
                  side: BorderSide(color: palette.danger.withValues(alpha: 0.4)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                icon: const Icon(LucideIcons.x, size: 15),
                label: const Text('رفض'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onApprove,
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.success,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                icon: const Icon(LucideIcons.check, size: 15),
                label: const Text('موافقة'),
              ),
            ),
          ],
        ),
      'approved' => Row(
          children: [
            detailsBtn,
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onEdit,
                icon: const Icon(LucideIcons.pencil, size: 15),
                label: const Text('تعديل'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onHide,
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.warning,
                  side: BorderSide(color: palette.warning.withValues(alpha: 0.45)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                icon: const Icon(LucideIcons.eyeOff, size: 15),
                label: const Text('إخفاء'),
              ),
            ),
          ],
        ),
      'hidden' => Row(
          children: [
            detailsBtn,
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onRepublish,
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.success,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                icon: const Icon(LucideIcons.eye, size: 15),
                label: const Text('إعادة نشر'),
              ),
            ),
            const SizedBox(width: 8),
            deleteIconBtn,
          ],
        ),
      _ => Row(
          children: [
            detailsBtn,
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onApprove,
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.success,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                icon: const Icon(LucideIcons.check, size: 15),
                label: const Text('موافقة'),
              ),
            ),
            const SizedBox(width: 8),
            deleteIconBtn,
          ],
        ),
    };
  }
}
