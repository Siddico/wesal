import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/theme/app_colors.dart';

Future<bool> confirmAccountDialog(
  BuildContext context, {
  required String title,
  required String content,
  required String confirmLabel,
}) async {
  final palette = context.palette;
  final ok = await showDialog<bool>(
    context: context,
    builder: (dc) => AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dc, false), child: const Text('إلغاء')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: palette.danger, foregroundColor: Colors.white),
          onPressed: () => Navigator.pop(dc, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok == true;
}

class AccountMenuLegalRow extends StatelessWidget {
  final BuildContext parentContext;
  const AccountMenuLegalRow({super.key, required this.parentContext});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              if (parentContext.mounted) parentContext.push(AppRoutes.terms);
            },
            icon: const Icon(LucideIcons.fileText, size: 16),
            label: const Text('الشروط'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              if (parentContext.mounted) parentContext.push(AppRoutes.privacy);
            },
            icon: const Icon(LucideIcons.shieldCheck, size: 16),
            label: const Text('الخصوصية'),
          ),
        ),
      ],
    );
  }
}

class AccountMenuActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? tint;

  const AccountMenuActionRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final iconColor = tint ?? palette.brand;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleSmall)),
            Icon(LucideIcons.chevronLeft, size: 17, color: palette.textSecondary),
          ],
        ),
      ),
    );
  }
}
