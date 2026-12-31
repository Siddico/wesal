import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/theme/app_colors.dart';

void showHomeCityPickerSheet({
  required BuildContext context,
  required List<String> cities,
  required String? selectedCity,
  required ValueChanged<String?> onSelected,
}) {
  final palette = context.palette;
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: palette.border,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Text('اختر المدينة', style: Theme.of(sheetContext).textTheme.titleLarge),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  leading: Icon(
                    LucideIcons.globe,
                    size: 18,
                    color: selectedCity == null ? palette.gold : palette.textSecondary,
                  ),
                  title: const Text('كل المدن'),
                  trailing: selectedCity == null ? Icon(LucideIcons.check, size: 18, color: palette.gold) : null,
                  onTap: () {
                    onSelected(null);
                    Navigator.pop(sheetContext);
                  },
                ),
                for (final city in cities)
                  ListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    leading: Icon(
                      LucideIcons.mapPin,
                      size: 18,
                      color: selectedCity == city ? palette.gold : palette.textSecondary,
                    ),
                    title: Text(city),
                    trailing: selectedCity == city ? Icon(LucideIcons.check, size: 18, color: palette.gold) : null,
                    onTap: () {
                      onSelected(city);
                      Navigator.pop(sheetContext);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

void showHomeLoginPromptDialog(BuildContext context, String route) {
  final palette = context.palette;
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(shape: BoxShape.circle, color: palette.goldSoft),
        child: Icon(LucideIcons.lockKeyhole, color: palette.gold, size: 22),
      ),
      title: const Text('سجّل دخولك أولاً', textAlign: TextAlign.center),
      content: const Text(
        'هذه الميزة متاحة للأعضاء المسجّلين.',
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('لاحقاً'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            context.push('${AppRoutes.login}?from=${Uri.encodeComponent(route)}');
          },
          child: const Text('دخول'),
        ),
      ],
    ),
  );
}
