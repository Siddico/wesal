import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/empty_state_view.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_models.dart';

class AdminBroadcastHistory extends StatelessWidget {
  final FirebaseFirestore firestore;

  const AdminBroadcastHistory({super.key, required this.firestore});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: firestore
          .collection('announcements')
          .orderBy('createdAt', descending: true)
          .limit(30)
          .snapshots(),
      builder: (_, snap) {
        if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snap.data?.docs ?? const [];
        if (docs.isEmpty) {
          return const EmptyStateView(
            icon: LucideIcons.megaphone,
            title: 'لم ترسل أي إشعارات عامة بعد',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final d = docs[i];
            final a = d.data();
            final dt = parseAdminDate(a['createdAt']);
            return GlassSurface(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(13),
              borderRadius: BorderRadius.circular(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a['title'] as String? ?? '',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          a['body'] as String? ?? '',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (dt != null) ...[
                          const SizedBox(height: 5),
                          Text(
                            '${dt.day}/${dt.month}/${dt.year}',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: palette.textSecondary),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'حذف الإشعار',
                    onPressed: () =>
                        firestore.collection('announcements').doc(d.id).delete(),
                    icon: Icon(
                      LucideIcons.trash2,
                      size: 16,
                      color: palette.danger,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
