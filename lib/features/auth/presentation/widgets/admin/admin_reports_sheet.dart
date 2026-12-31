import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/empty_state_view.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_models.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_report_card.dart';

Future<void> showAdminReportsSheet(
  BuildContext context, {
  required FirebaseFirestore firestore,
  required VoidCallback onChanged,
}) {
  final palette = context.palette;
  final isDark = context.isDark;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (sheetContext) => DefaultTabController(
      length: 2,
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        builder: (_, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: palette.border, borderRadius: BorderRadius.circular(10))),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  GlassIconBadge(icon: LucideIcons.flag, color: palette.danger, size: 38, iconSize: 18, radius: 12),
                  const SizedBox(width: 12),
                  Expanded(child: Text('إدارة بلاغات المستخدمين', style: Theme.of(sheetContext).textTheme.titleLarge)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: GlassSurface(
                borderRadius: BorderRadius.circular(14),
                padding: const EdgeInsets.all(4),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(color: isDark ? palette.gold : const Color(0xFF0E1D30), borderRadius: BorderRadius.circular(10)),
                  labelColor: isDark ? const Color(0xFF08111D) : Colors.white,
                  unselectedLabelColor: palette.textSecondary,
                  tabs: const [Tab(text: 'مفتوحة'), Tab(text: 'معالجة / مرفوضة')],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _AdminReportsList(hostContext: context, sheetContext: sheetContext, firestore: firestore, scrollCtrl: scrollCtrl, isOpenTab: true, onChanged: onChanged),
                  _AdminReportsList(hostContext: context, sheetContext: sheetContext, firestore: firestore, scrollCtrl: scrollCtrl, isOpenTab: false, onChanged: onChanged),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AdminReportsList extends StatelessWidget {
  final BuildContext hostContext;
  final BuildContext sheetContext;
  final FirebaseFirestore firestore;
  final ScrollController scrollCtrl;
  final bool isOpenTab;
  final VoidCallback onChanged;

  const _AdminReportsList({
    required this.hostContext,
    required this.sheetContext,
    required this.firestore,
    required this.scrollCtrl,
    required this.isOpenTab,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final query = isOpenTab
        ? firestore.collection('reports').where('status', isEqualTo: 'open').limit(50)
        : firestore.collection('reports').where('status', whereIn: const ['resolved', 'dismissed']).limit(50);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: query.snapshots(),
      builder: (_, snap) {
        if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return EmptyStateView(
            icon: LucideIcons.circleAlert,
            title: 'تعذر تحميل البلاغات',
            subtitle: ErrorHandler.getErrorMessage(snap.error),
            accent: palette.danger,
          );
        }
        final docs = List<QueryDocumentSnapshot<Map<String, dynamic>>>.from(snap.data?.docs ?? const []);
        docs.sort((a, b) => (parseAdminDate(b.data()['createdAt']) ?? DateTime(1970))
            .compareTo(parseAdminDate(a.data()['createdAt']) ?? DateTime(1970)));
        if (docs.isEmpty) {
          return EmptyStateView(
            icon: LucideIcons.circleCheck,
            title: isOpenTab ? 'لا توجد بلاغات مفتوحة' : 'لا توجد بلاغات مغلقة',
            subtitle: isOpenTab ? 'كل شيء على ما يرام' : null,
          );
        }
        return ListView.builder(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: docs.length,
          itemBuilder: (_, i) => AdminReportCard(
            hostContext: hostContext,
            sheetContext: sheetContext,
            firestore: firestore,
            reportId: docs[i].id,
            data: docs[i].data(),
            isOpenTab: isOpenTab,
            onChanged: onChanged,
          ),
        );
      },
    );
  }
}
