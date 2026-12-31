import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_models.dart';

Future<void> confirmAdminHideMosque(
  BuildContext ctx,
  FirebaseFirestore fs,
  String mosqueId,
  String name,
  VoidCallback onChanged,
) async {
  final ok = await adminConfirmAction(
    ctx,
    title: 'إخفاء مؤقت',
    content: 'سيتم إخفاء «$name» عن المستخدمين مؤقتاً مع الاحتفاظ بتقييماته، ويمكنك إعادة نشره في أي وقت.',
    confirmLabel: 'إخفاء',
    confirmColor: ctx.palette.warning,
  );
  if (!ok || !ctx.mounted) return;
  await adminUpdateMosqueStatus(ctx, fs, mosqueId, 'hidden', 'تم إخفاء المسجد مؤقتاً', onChanged);
}

Future<void> showAdminRejectAndUpdate(
  BuildContext ctx,
  FirebaseFirestore fs,
  String mosqueId,
  VoidCallback onChanged,
) async {
  final reason = await showDialog<String>(
    context: ctx,
    builder: (_) => AdminRejectDialog(palette: ctx.palette),
  );
  if (reason == null) return;
  try {
    await fs.collection('mosques').doc(mosqueId).update({
      'status': 'rejected',
      'rejectionReason': reason.isEmpty ? null : reason,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    onChanged();
    if (ctx.mounted) ErrorHandler.showSuccessSnackBar(ctx, 'تم رفض المسجد');
  } catch (e) {
    if (ctx.mounted) ErrorHandler.showErrorSnackBar(ctx, e);
  }
}

class AdminRejectDialog extends StatefulWidget {
  final WassalPalette palette;

  const AdminRejectDialog({super.key, required this.palette});

  @override
  State<AdminRejectDialog> createState() => _AdminRejectDialogState();
}

class _AdminRejectDialogState extends State<AdminRejectDialog> {
  static const _quickReasons = [
    'الموقع غير دقيق',
    'المسجد مكرر',
    'بيانات غير مكتملة',
  ];

  final _reasonCtrl = TextEditingController();

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('رفض المسجد'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _quickReasons
                .map((r) => ActionChip(label: Text(r), onPressed: () => _reasonCtrl.text = r))
                .toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reasonCtrl,
            maxLines: 3,
            maxLength: 300,
            decoration: const InputDecoration(
              labelText: 'سبب الرفض (يظهر للمضيف)',
              hintText: 'اكتب السبب باختصار...',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: widget.palette.danger, foregroundColor: Colors.white),
          onPressed: () => Navigator.pop(context, _reasonCtrl.text.trim()),
          child: const Text('رفض'),
        ),
      ],
    );
  }
}
