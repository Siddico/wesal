import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/map_launcher.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_models.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_quick_edit_sheet.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_reject_dialog.dart';

class AdminInspectorActions extends StatelessWidget {
  final BuildContext hostContext;
  final BuildContext sheetContext;
  final FirebaseFirestore firestore;
  final String mosqueId;
  final Map<String, dynamic> data;
  final String status;
  final String name;
  final GeoPoint? location;
  final VoidCallback onChanged;

  const AdminInspectorActions({
    super.key,
    required this.hostContext,
    required this.sheetContext,
    required this.firestore,
    required this.mosqueId,
    required this.data,
    required this.status,
    required this.name,
    required this.location,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  hostContext.push('/mosque/$mosqueId');
                },
                icon: const Icon(LucideIcons.externalLink, size: 16),
                label: const Text('صفحة المسجد'),
              ),
            ),
            const SizedBox(width: 8),
            if (location != null)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => MapLauncher.openDirections(
                    latitude: location!.latitude,
                    longitude: location!.longitude,
                    label: name,
                    context: hostContext,
                  ),
                  icon: const Icon(LucideIcons.map, size: 16),
                  label: const Text('الخريطة'),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.pop(sheetContext);
            showAdminQuickEditSheet(
              hostContext,
              firestore: firestore,
              mosqueId: mosqueId,
              data: data,
              initialDua: parseAdminDua(data['duaRepetition']),
            );
          },
          icon: const Icon(LucideIcons.pencil, size: 16),
          label: const Text('تعديل سريع دون تغيير الحالة'),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            if (status != 'approved')
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    adminUpdateMosqueStatus(hostContext, firestore, mosqueId, 'approved', 'تمت الموافقة ونشر المسجد', onChanged);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: palette.success, foregroundColor: Colors.white),
                  icon: const Icon(LucideIcons.check, size: 16),
                  label: Text(status == 'hidden' ? 'إعادة نشر' : 'موافقة ونشر'),
                ),
              ),
            if (status == 'approved')
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    confirmAdminHideMosque(hostContext, firestore, mosqueId, name, onChanged);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.warning,
                    side: BorderSide(color: palette.warning.withValues(alpha: 0.5)),
                  ),
                  icon: const Icon(LucideIcons.eyeOff, size: 16),
                  label: const Text('إخفاء مؤقت'),
                ),
              ),
            const SizedBox(width: 8),
            if (status != 'rejected')
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    showAdminRejectAndUpdate(hostContext, firestore, mosqueId, onChanged);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.danger,
                    side: BorderSide(color: palette.danger.withValues(alpha: 0.4)),
                  ),
                  icon: const Icon(LucideIcons.x, size: 16),
                  label: const Text('رفض'),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () {
            Navigator.pop(sheetContext);
            adminDeleteDoc(
              hostContext, firestore, 'mosques', mosqueId, 'حذف نهائي',
              'سيتم حذف المسجد نهائياً ولا يمكن التراجع عن ذلك. هل تفضّل إخفاءه مؤقتاً بدلاً من الحذف؟',
              'تم حذف المسجد نهائياً', onChanged,
            );
          },
          icon: Icon(LucideIcons.trash2, size: 15, color: palette.danger),
          label: Text('حذف المسجد نهائياً', style: TextStyle(color: palette.danger)),
        ),
      ],
    );
  }
}
