import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/empty_state_view.dart';
import 'package:wassal/features/notifications/presentation/widgets/notification_tile.dart';

class PersonalNotificationsSection extends StatelessWidget {
  final FirebaseFirestore firestore;
  final String userId;

  const PersonalNotificationsSection({super.key, required this.firestore, required this.userId});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: firestore.collection('users').doc(userId).collection('notifications').orderBy('createdAt', descending: true).limit(20).snapshots(),
      builder: (_, snap) {
        final docs = snap.data?.docs ?? const [];
        if (docs.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8, right: 4),
              child: Text('إشعاراتك الخاصة', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: palette.textSecondary)),
            ),
            for (final d in docs)
              Dismissible(
                key: ValueKey('user_notif_${d.id}'),
                direction: DismissDirection.endToStart,
                background: const NotificationSwipeBg(),
                onDismissed: (_) async {
                  try {
                    await d.reference.delete();
                    if (context.mounted) ErrorHandler.showSuccessSnackBar(context, 'تم حذف الإشعار');
                  } catch (_) {}
                },
                child: NotificationTile(
                  icon: LucideIcons.bellRing,
                  accent: palette.success,
                  title: d.data()['title'] as String? ?? 'إشعار',
                  body: d.data()['body'] as String? ?? '',
                  timeLabel: formatNotificationTime(parseNotificationDate(d.data()['createdAt'])),
                  unread: d.data()['isRead'] != true,
                  onTap: () {
                    final mId = (d.data()['mosqueId'] as String? ?? '').trim();
                    d.reference.update({'isRead': true, 'readAt': FieldValue.serverTimestamp()});
                    if (mId.isNotEmpty) { Navigator.pop(context); context.push('/mosque/$mId'); }
                  },
                ),
              ),
            const SizedBox(height: 14),
          ],
        );
      },
    );
  }
}

class PublicAnnouncementsSection extends StatelessWidget {
  final FirebaseFirestore firestore;
  final Set<String> hiddenIds;
  final ValueChanged<String> onHide;

  const PublicAnnouncementsSection({super.key, required this.firestore, required this.hiddenIds, required this.onHide});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: firestore.collection('announcements').orderBy('createdAt', descending: true).limit(20).snapshots(),
      builder: (_, snap) {
        if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
          return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
        }
        final docs = (snap.data?.docs ?? const []).where((d) => !hiddenIds.contains(d.id)).toList();
        if (docs.isEmpty) {
          return const EmptyStateView(
            icon: LucideIcons.bellOff,
            title: 'لا توجد إشعارات حالياً',
            subtitle: 'ستظهر هنا أي إعلانات أو تحديثات جديدة',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8, right: 4),
              child: Text('إعلانات عامة', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: palette.textSecondary)),
            ),
            for (final d in docs)
              Dismissible(
                key: ValueKey('announcement_${d.id}'),
                direction: DismissDirection.endToStart,
                background: const NotificationSwipeBg(),
                onDismissed: (_) => onHide(d.id),
                child: NotificationTile(
                  icon: LucideIcons.megaphone,
                  accent: palette.gold,
                  title: d.data()['title'] as String? ?? 'إعلان',
                  body: d.data()['body'] as String? ?? '',
                  timeLabel: formatNotificationTime(parseNotificationDate(d.data()['createdAt'])),
                  onTap: () {
                    final mId = (d.data()['mosqueId'] as String? ?? '').trim();
                    if (mId.isNotEmpty) { Navigator.pop(context); context.push('/mosque/$mId'); }
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
