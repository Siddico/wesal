import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';

class AdminStats {
  final int totalMosques;
  final int pending;
  final int approved;
  final int hidden;
  final int rejected;
  final int totalUsers;
  final int openReports;

  const AdminStats({
    this.totalMosques = 0,
    this.pending = 0,
    this.approved = 0,
    this.hidden = 0,
    this.rejected = 0,
    this.totalUsers = 0,
    this.openReports = 0,
  });
}

DuaRepetition parseAdminDua(dynamic raw) => switch (raw) {
      'always' => DuaRepetition.always,
      'sometimes' => DuaRepetition.sometimes,
      _ => DuaRepetition.never,
    };

DateTime? parseAdminDate(dynamic raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is String) return DateTime.tryParse(raw);
  return null;
}

(Color, String, IconData) adminStatusStyle(String s, WassalPalette p) =>
    switch (s) {
      'approved' => (p.success, 'منشور', LucideIcons.circleCheck),
      'hidden' => (p.warning, 'مخفي', LucideIcons.eyeOff),
      'rejected' => (p.danger, 'مرفوض', LucideIcons.circleX),
      _ => (p.gold, 'معلق', LucideIcons.clock),
    };

Future<AdminStats> loadAdminStats(FirebaseFirestore fs) async {
  final m = fs.collection('mosques');
  final r = await Future.wait([
    m.count().get(),
    m.where('status', isEqualTo: 'pending').count().get(),
    m.where('status', isEqualTo: 'approved').count().get(),
    m.where('status', isEqualTo: 'hidden').count().get(),
    m.where('status', isEqualTo: 'rejected').count().get(),
    fs.collection('users').count().get(),
    fs.collection('reports').where('status', isEqualTo: 'open').count().get(),
  ]);
  return AdminStats(
    totalMosques: r[0].count ?? 0,
    pending: r[1].count ?? 0,
    approved: r[2].count ?? 0,
    hidden: r[3].count ?? 0,
    rejected: r[4].count ?? 0,
    totalUsers: r[5].count ?? 0,
    openReports: r[6].count ?? 0,
  );
}

Future<void> adminUpdateMosqueStatus(
  BuildContext ctx,
  FirebaseFirestore fs,
  String mosqueId,
  String newStatus,
  String successMessage,
  VoidCallback onDone,
) async {
  try {
    await fs.collection('mosques').doc(mosqueId).update({
      'status': newStatus,
      if (newStatus == 'approved') 'rejectionReason': null,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    onDone();
    if (ctx.mounted) ErrorHandler.showSuccessSnackBar(ctx, successMessage);
  } catch (e) {
    if (ctx.mounted) ErrorHandler.showErrorSnackBar(ctx, e);
  }
}

Future<bool> adminConfirmAction(
  BuildContext ctx, {
  required String title,
  required String content,
  required String confirmLabel,
  required Color confirmColor,
}) async {
  final ok = await showDialog<bool>(
    context: ctx,
    builder: (dc) => AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dc, false),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: confirmColor,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(dc, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok == true;
}

Future<void> adminDeleteDoc(
  BuildContext ctx,
  FirebaseFirestore fs,
  String collection,
  String id,
  String title,
  String message,
  String? successMsg,
  VoidCallback onDone,
) async {
  final ok = await adminConfirmAction(
    ctx,
    title: title,
    content: message,
    confirmLabel: 'حذف',
    confirmColor: ctx.palette.danger,
  );
  if (!ok) return;
  try {
    await fs.collection(collection).doc(id).delete();
    onDone();
    if (successMsg != null && ctx.mounted) {
      ErrorHandler.showSuccessSnackBar(ctx, successMsg);
    }
  } catch (e) {
    if (ctx.mounted) ErrorHandler.showErrorSnackBar(ctx, e);
  }
}
