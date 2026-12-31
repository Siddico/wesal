import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_broadcast_form.dart';
import 'package:wassal/features/auth/presentation/widgets/admin/admin_broadcast_history.dart';

Future<void> showAdminBroadcastSheet(
  BuildContext context, {
  required FirebaseFirestore firestore,
}) {
  final palette = context.palette;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => DefaultTabController(
      length: 2,
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        builder: (sheetContext, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: palette.border,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  GlassIconBadge(
                    icon: LucideIcons.megaphone,
                    color: palette.gold,
                    size: 38,
                    iconSize: 18,
                    radius: 12,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'إشعار عام للجميع',
                      style: Theme.of(sheetContext).textTheme.titleLarge,
                    ),
                  ),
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
                  indicator: BoxDecoration(
                    color: context.isDark
                        ? palette.gold
                        : const Color(0xFF0E1D30),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelColor: context.isDark
                      ? const Color(0xFF08111D)
                      : Colors.white,
                  unselectedLabelColor: palette.textSecondary,
                  tabs: const [
                    Tab(text: 'إرسال جديد'),
                    Tab(text: 'السجل'),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  AdminBroadcastForm(
                    parentContext: context,
                    firestore: firestore,
                    scrollCtrl: scrollCtrl,
                  ),
                  AdminBroadcastHistory(firestore: firestore),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
