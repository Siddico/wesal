import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wassal/core/di/injection_container.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/features/notifications/presentation/widgets/notifications_lists.dart';

const _hiddenAnnouncementsKey = 'WASSAL_HIDDEN_ANNOUNCEMENTS';

/// Opens the sleek in-place Notifications Center bottom sheet.
Future<void> showNotificationsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => const _NotificationsSheetBody(),
  );
}

class _NotificationsSheetBody extends StatefulWidget {
  const _NotificationsSheetBody();
  @override
  State<_NotificationsSheetBody> createState() => _NotificationsSheetBodyState();
}

class _NotificationsSheetBodyState extends State<_NotificationsSheetBody> {
  late Set<String> _hiddenAnnouncementIds;

  @override
  void initState() {
    super.initState();
    _hiddenAnnouncementIds =
        (getIt<SharedPreferences>().getStringList(_hiddenAnnouncementsKey) ?? const []).toSet();
  }

  Future<void> _hideAnnouncementLocally(String id) async {
    setState(() => _hiddenAnnouncementIds.add(id));
    final list = _hiddenAnnouncementIds.toList();
    if (list.length > 200) list.removeRange(0, list.length - 200);
    await getIt<SharedPreferences>().setStringList(_hiddenAnnouncementsKey, list);
    if (mounted) ErrorHandler.showSuccessSnackBar(context, 'تمت إزالة الإشعار');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final user = FirebaseAuth.instance.currentUser;
    final fs = FirebaseFirestore.instance;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (_, scrollCtrl) => Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: palette.border, borderRadius: BorderRadius.circular(10)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
            child: Row(
              children: [
                GlassIconBadge(icon: LucideIcons.bell, color: palette.gold, size: 38, iconSize: 18, radius: 12),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الإشعارات', style: Theme.of(context).textTheme.titleLarge?.copyWith(height: 1.2)),
                      const SizedBox(height: 2),
                      Text('اسحب أي إشعار لإزالته', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: palette.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: palette.border),
          Expanded(
            child: ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                if (user != null) PersonalNotificationsSection(firestore: fs, userId: user.uid),
                PublicAnnouncementsSection(firestore: fs, hiddenIds: _hiddenAnnouncementIds, onHide: _hideAnnouncementLocally),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
