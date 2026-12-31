import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_inspector_sheet.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_models.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_shared_widgets.dart';

class AdminReportMenu extends StatelessWidget {
  final BuildContext hostContext;
  final BuildContext sheetContext;
  final FirebaseFirestore firestore;
  final String reportId;
  final String mosqueId;
  final bool isOpenTab;
  final VoidCallback onChanged;

  const AdminReportMenu({
    super.key,
    required this.hostContext,
    required this.sheetContext,
    required this.firestore,
    required this.reportId,
    required this.mosqueId,
    required this.isOpenTab,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return PopupMenuButton<String>(
      icon: Icon(LucideIcons.ellipsisVertical, size: 17, color: palette.textSecondary),
      padding: EdgeInsets.zero,
      onSelected: (action) async {
        if (action == 'open' && mosqueId.isNotEmpty) {
          Navigator.pop(sheetContext);
          hostContext.push('/mosque/$mosqueId');
        } else if (action == 'dismiss') {
          await firestore.collection('reports').doc(reportId).update({
            'status': 'dismissed',
            'resolvedAt': FieldValue.serverTimestamp(),
          });
          onChanged();
        } else if (action == 'delete') {
          await adminDeleteDoc(
            hostContext, firestore, 'reports', reportId,
            'حذف البلاغ', 'هل تريد حذف هذا البلاغ نهائياً؟', null, onChanged,
          );
        }
      },
      itemBuilder: (_) => [
        if (mosqueId.isNotEmpty)
          const PopupMenuItem(value: 'open', child: AdminMenuRow(icon: LucideIcons.externalLink, label: 'عرض صفحة المسجد')),
        if (isOpenTab)
          const PopupMenuItem(value: 'dismiss', child: AdminMenuRow(icon: LucideIcons.circleX, label: 'رفض البلاغ (غير صحيح)')),
        PopupMenuItem(value: 'delete', child: AdminMenuRow(icon: LucideIcons.trash2, label: 'حذف البلاغ', color: palette.danger)),
      ],
    );
  }
}

class AdminReportActions extends StatelessWidget {
  final BuildContext hostContext;
  final BuildContext sheetContext;
  final FirebaseFirestore firestore;
  final String reportId;
  final String mosqueId;
  final bool isOpenTab;
  final VoidCallback onChanged;

  const AdminReportActions({
    super.key,
    required this.hostContext,
    required this.sheetContext,
    required this.firestore,
    required this.reportId,
    required this.mosqueId,
    required this.isOpenTab,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        if (mosqueId.isNotEmpty)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () async {
                final doc = await firestore.collection('mosques').doc(mosqueId).get();
                if (!hostContext.mounted) return;
                if (!doc.exists || doc.data() == null) {
                  ErrorHandler.showErrorSnackBar(hostContext, 'هذا المسجد محذوف بالفعل');
                  return;
                }
                if (sheetContext.mounted) Navigator.pop(sheetContext);
                await showAdminMosqueInspectorSheet(
                  hostContext, firestore: firestore, mosqueId: doc.id, data: doc.data()!, onChanged: onChanged,
                );
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(LucideIcons.shield, size: 15),
              label: const Text('إدارة المسجد'),
            ),
          ),
        if (mosqueId.isNotEmpty && isOpenTab) const SizedBox(width: 8),
        if (isOpenTab)
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () async {
                await firestore.collection('reports').doc(reportId).update({
                  'status': 'resolved',
                  'resolvedAt': FieldValue.serverTimestamp(),
                });
                onChanged();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.success,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(LucideIcons.check, size: 15),
              label: const Text('تمت المعالجة'),
            ),
          ),
      ],
    );
  }
}
