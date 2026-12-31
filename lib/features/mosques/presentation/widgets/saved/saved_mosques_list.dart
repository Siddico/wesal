import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/empty_state_view.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/presentation/widgets/mosque_card.dart';

class SavedMosquesList extends StatelessWidget {
  final List<MosqueEntity> mosques;
  final bool isGuest;
  final double bottomPadding;
  final VoidCallback? onExplorePressed;
  final Future<void> Function() onRefresh;
  final Future<void> Function(String mosqueId) onRemove;
  final Future<void> Function() onAfterGuestDetails;

  const SavedMosquesList({
    super.key,
    required this.mosques,
    required this.isGuest,
    required this.bottomPadding,
    required this.onExplorePressed,
    required this.onRefresh,
    required this.onRemove,
    required this.onAfterGuestDetails,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (mosques.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(bottom: bottomPadding * 0.6),
        child: EmptyStateView(
          icon: LucideIcons.heart,
          title: 'المفضلة فارغة',
          subtitle: 'اضغط على القلب في أي مسجد للرجوع إليه لاحقاً',
          actionLabel: 'اكتشف المساجد',
          onAction: () => onExplorePressed != null ? onExplorePressed!() : context.go(AppRoutes.home),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(top: 6, bottom: bottomPadding),
            itemCount: mosques.length + (isGuest ? 1 : 0),
            itemBuilder: (ctx, index) {
              if (isGuest && index == 0) {
                return Container(
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: palette.goldSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: palette.gold.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      Icon(LucideIcons.info, size: 16, color: palette.gold),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'محفوظة على جهازك فقط — سجّل دخولك لمزامنتها',
                          style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: palette.textPrimary),
                        ),
                      ),
                      TextButton(onPressed: () => ctx.push(AppRoutes.login), child: const Text('دخول')),
                    ],
                  ),
                );
              }
              final mosque = mosques[isGuest ? index - 1 : index];
              return RepaintBoundary(
                child: MosqueCard(
                  mosque: mosque,
                  onTap: () async {
                    await ctx.push('/mosque/${mosque.id}');
                    if (isGuest) await onAfterGuestDetails();
                  },
                  trailing: IconButton(
                    tooltip: 'إزالة',
                    onPressed: () => onRemove(mosque.id),
                    icon: const Icon(Icons.favorite_rounded, color: Colors.redAccent, size: 22),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
