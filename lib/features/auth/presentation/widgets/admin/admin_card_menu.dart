import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/utils/map_launcher.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_shared_widgets.dart';

class AdminCardOverflowMenu extends StatelessWidget {
  final String mosqueId;
  final Map<String, dynamic> data;
  final String status;
  final GeoPoint? location;
  final String name;
  final VoidCallback onInspect;
  final VoidCallback onEdit;
  final VoidCallback onApprove;
  final VoidCallback onHide;
  final VoidCallback onReject;
  final VoidCallback onDelete;

  const AdminCardOverflowMenu({
    super.key,
    required this.mosqueId,
    required this.data,
    required this.status,
    required this.location,
    required this.name,
    required this.onInspect,
    required this.onEdit,
    required this.onApprove,
    required this.onHide,
    required this.onReject,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return PopupMenuButton<String>(
      icon: Icon(LucideIcons.ellipsisVertical, size: 18, color: palette.textSecondary),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 180),
      onSelected: (action) {
        switch (action) {
          case 'inspect':
            onInspect();
          case 'open':
            context.push('/mosque/$mosqueId');
          case 'map':
            if (location != null) {
              MapLauncher.openDirections(
                latitude: location!.latitude,
                longitude: location!.longitude,
                label: name,
                context: context,
              );
            }
          case 'edit':
            onEdit();
          case 'approve':
            onApprove();
          case 'hide':
            onHide();
          case 'reject':
            onReject();
          case 'copy_id':
            Clipboard.setData(ClipboardData(text: mosqueId));
            ErrorHandler.showSuccessSnackBar(context, 'تم نسخ معرّف المسجد');
          case 'delete':
            onDelete();
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'inspect', child: AdminMenuRow(icon: LucideIcons.info, label: 'التفاصيل الكاملة')),
        const PopupMenuItem(value: 'open', child: AdminMenuRow(icon: LucideIcons.externalLink, label: 'عرض صفحة المسجد')),
        if (location != null)
          const PopupMenuItem(value: 'map', child: AdminMenuRow(icon: LucideIcons.map, label: 'معاينة الخريطة')),
        const PopupMenuItem(value: 'edit', child: AdminMenuRow(icon: LucideIcons.pencil, label: 'تعديل سريع')),
        const PopupMenuDivider(),
        if (status != 'approved')
          const PopupMenuItem(value: 'approve', child: AdminMenuRow(icon: LucideIcons.circleCheck, label: 'موافقة ونشر')),
        if (status == 'approved')
          const PopupMenuItem(value: 'hide', child: AdminMenuRow(icon: LucideIcons.eyeOff, label: 'إخفاء مؤقت')),
        if (status != 'rejected')
          const PopupMenuItem(value: 'reject', child: AdminMenuRow(icon: LucideIcons.circleX, label: 'رفض مع سبب')),
        const PopupMenuItem(value: 'copy_id', child: AdminMenuRow(icon: LucideIcons.copy, label: 'نسخ المعرّف')),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'delete',
          child: AdminMenuRow(icon: LucideIcons.trash2, label: 'حذف نهائي', color: palette.danger),
        ),
      ],
    );
  }
}
