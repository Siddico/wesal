import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wassal/core/config/app_release_config.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/glass_surface.dart';

/// Sleek real-time in-app update dialog driven by `settings/app_update`.
Future<void> showAppUpdateDialog(
  BuildContext context, {
  required AppUpdateInfo info,
  required VoidCallback onLater,
  ValueListenable<int>? cancelSignal,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  DialogRoute<void>? route;
  void handleCancel() {
    final r = route;
    if (r != null && r.isActive) navigator.removeRoute(r);
  }

  cancelSignal?.addListener(handleCancel);
  route = DialogRoute<void>(
    context: context,
    barrierDismissible: !info.forceUpdate,
    builder: (_) => _AppUpdateDialogBody(info: info, onLater: onLater),
  );
  return navigator.push(route).whenComplete(() {
    cancelSignal?.removeListener(handleCancel);
  });
}

class _AppUpdateDialogBody extends StatelessWidget {
  final AppUpdateInfo info;
  final VoidCallback onLater;

  const _AppUpdateDialogBody({required this.info, required this.onLater});

  Future<void> _openDownload(BuildContext context) async {
    final safe = AppReleaseConfig.safeHttpsUrl(info.downloadUrl);
    if (safe == null) {
      ErrorHandler.showErrorSnackBar(context, 'رابط التحديث غير صالح حالياً');
      return;
    }
    try {
      final launched = await launchUrl(
        Uri.parse(safe),
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ErrorHandler.showErrorSnackBar(context, 'تعذر فتح رابط التحميل');
      }
    } catch (_) {
      if (context.mounted) {
        ErrorHandler.showErrorSnackBar(context, 'تعذر فتح رابط التحميل');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final notesText = info.notes.isNotEmpty
        ? info.notes
        : 'يتوفر إصدار أحدث يتضمن تحسينات في الأداء ومزايا جديدة.';

    return PopScope(
      canPop: !info.forceUpdate,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassIconBadge(
              icon: LucideIcons.arrowUpCircle,
              color: palette.gold,
              size: 56,
              iconSize: 26,
              radius: 18,
            ),
            const SizedBox(height: 14),
            Text(
              info.forceUpdate ? 'تحديث ضروري متاح' : 'تحديث جديد متاح',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: palette.goldSoft,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: palette.gold.withValues(alpha: 0.35)),
              ),
              child: Text(
                'الإصدار ${info.latestVersion}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: palette.gold,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: palette.brandSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                notesText,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: palette.textPrimary,
                      height: 1.55,
                    ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => _openDownload(context),
                icon: const Icon(LucideIcons.download, size: 17),
                label: const Text('تحديث الآن'),
              ),
            ),
            if (!info.forceUpdate) ...[
              const SizedBox(height: 6),
              TextButton(
                onPressed: () {
                  onLater();
                  Navigator.of(context).pop();
                },
                child: const Text('لاحقاً'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
