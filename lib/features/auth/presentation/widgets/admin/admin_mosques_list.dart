import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/empty_state_view.dart';
import 'package:wassal/core/widgets/mosque_card_skeleton.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_inspector_sheet.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_models.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_moderation_card.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_quick_edit_sheet.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_reject_dialog.dart';

class AdminMosquesList extends StatelessWidget {
  final FirebaseFirestore firestore;
  final String filterStatus;
  final String searchQuery;
  final VoidCallback onChanged;

  const AdminMosquesList({
    super.key,
    required this.firestore,
    required this.filterStatus,
    required this.searchQuery,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final query = filterStatus == 'all'
        ? firestore.collection('mosques').limit(100)
        : firestore.collection('mosques').where('status', isEqualTo: filterStatus).limit(100);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return ListView.builder(
            padding: const EdgeInsets.only(top: 4),
            itemCount: 3,
            itemBuilder: (_, _) => const MosqueCardSkeleton(),
          );
        }
        if (snapshot.hasError) {
          return EmptyStateView(
            icon: LucideIcons.circleAlert,
            title: 'تعذر تحميل البيانات',
            subtitle: ErrorHandler.getErrorMessage(snapshot.error),
            accent: palette.danger,
          );
        }
        var docs = List<QueryDocumentSnapshot<Map<String, dynamic>>>.from(snapshot.data?.docs ?? const []);
        // Sort client-side so docs with pending/missing serverTimestamp appear at the top.
        docs.sort((a, b) {
          final da = parseAdminDate(a.data()['createdAt']);
          final db = parseAdminDate(b.data()['createdAt']);
          if (da == null && db == null) return 0;
          if (da == null) return -1;
          if (db == null) return 1;
          return db.compareTo(da);
        });
        final q = searchQuery.trim().toLowerCase();
        if (q.isNotEmpty) {
          docs = docs.where((d) {
            final data = d.data();
            final name = (data['name'] as String? ?? '').toLowerCase();
            final city = (data['city'] as String? ?? '').toLowerCase();
            final host = (data['creatorName'] as String? ?? '').toLowerCase();
            return name.contains(q) || city.contains(q) || host.contains(q);
          }).toList();
        }
        if (docs.isEmpty) {
          return EmptyStateView(
            icon: filterStatus == 'pending' ? LucideIcons.circleCheck : LucideIcons.inbox,
            title: q.isNotEmpty
                ? 'لا توجد نتائج مطابقة'
                : (filterStatus == 'pending' ? 'لا توجد طلبات معلقة' : 'لا توجد مساجد في هذا القسم'),
            subtitle: q.isNotEmpty
                ? 'جرّب كلمة بحث أخرى'
                : (filterStatus == 'pending' ? 'جميع الطلبات تمت مراجعتها' : null),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          itemCount: docs.length,
          itemBuilder: (ctx, index) {
            final doc = docs[index];
            final data = doc.data();
            final name = data['name'] as String? ?? '';
            return RepaintBoundary(
              child: AdminModerationCard(
                mosqueId: doc.id,
                data: data,
                onInspect: () => showAdminMosqueInspectorSheet(
                  ctx, firestore: firestore, mosqueId: doc.id, data: data, onChanged: onChanged,
                ),
                onEdit: () => showAdminQuickEditSheet(
                  ctx, firestore: firestore, mosqueId: doc.id, data: data,
                  initialDua: parseAdminDua(data['duaRepetition']),
                ),
                onApprove: () => adminUpdateMosqueStatus(
                  ctx, firestore, doc.id, 'approved', 'تمت الموافقة ونشر المسجد', onChanged,
                ),
                onRepublish: () => adminUpdateMosqueStatus(
                  ctx, firestore, doc.id, 'approved', 'تمت إعادة نشر المسجد', onChanged,
                ),
                onHide: () => confirmAdminHideMosque(ctx, firestore, doc.id, name, onChanged),
                onReject: () => showAdminRejectAndUpdate(ctx, firestore, doc.id, onChanged),
                onDelete: () => adminDeleteDoc(
                  ctx, firestore, 'mosques', doc.id, 'حذف نهائي',
                  'سيتم حذف المسجد نهائياً ولا يمكن التراجع عن ذلك. هل تفضّل إخفاءه مؤقتاً بدلاً من الحذف؟',
                  'تم حذف المسجد نهائياً', onChanged,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
