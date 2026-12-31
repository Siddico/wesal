import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/config/app_release_config.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';

/// Header, toggles, and form fields for [AdminAppUpdateSheet].
class AdminAppUpdateFields extends StatelessWidget {
  final AppUpdateInfo? existing;
  final bool enabled, forceUpdate;
  final ValueChanged<bool> onEnabledChanged, onForceChanged;
  final TextEditingController versionCtrl, buildCtrl, androidUrlCtrl, iosUrlCtrl, notesCtrl;

  const AdminAppUpdateFields({
    super.key,
    required this.existing,
    required this.enabled,
    required this.forceUpdate,
    required this.onEnabledChanged,
    required this.onForceChanged,
    required this.versionCtrl,
    required this.buildCtrl,
    required this.androidUrlCtrl,
    required this.iosUrlCtrl,
    required this.notesCtrl,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final badgeText = existing != null
        ? 'الحالي: ${AppReleaseConfig.currentVersionName}+${AppReleaseConfig.currentBuildNumber} • المنشور: ${existing!.latestVersion}+${existing!.latestBuild}'
        : 'الإصدار الحالي: ${AppReleaseConfig.currentVersionName} (Build ${AppReleaseConfig.currentBuildNumber})';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(color: palette.border, borderRadius: BorderRadius.circular(10)),
          ),
        ),
        Row(
          children: [
            GlassIconBadge(icon: LucideIcons.arrowUpCircle, color: palette.gold, size: 38, iconSize: 18, radius: 12),
            const SizedBox(width: 12),
            Expanded(child: Text('إدارة تحديث التطبيق', style: Theme.of(context).textTheme.titleLarge)),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: palette.brandSoft, borderRadius: BorderRadius.circular(12)),
          child: Text(
            badgeText,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        const SizedBox(height: 6),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('تفعيل رسالة التحديث للمستخدمين'),
          value: enabled,
          onChanged: onEnabledChanged,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('تحديث إجباري (إخفاء زر لاحقاً)'),
          value: forceUpdate,
          onChanged: onForceChanged,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: versionCtrl,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'الإصدار الجديد', hintText: '1.0.2'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: buildCtrl,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(labelText: 'Build الجديد', hintText: '3'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: androidUrlCtrl,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(
            labelText: 'رابط Android (Google Play أو APK)',
            hintText: AppReleaseConfig.defaultDownloadUrl,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: iosUrlCtrl,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(
            labelText: 'رابط iOS (App Store — اختياري)',
            hintText: 'https://apps.apple.com/app/id...',
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: notesCtrl,
          maxLines: 3, maxLength: 350,
          decoration: const InputDecoration(
            labelText: 'ما الجديد في التحديث؟',
            hintText: 'اكتب أبرز المزايا والتحسينات...',
          ),
        ),
      ],
    );
  }
}
