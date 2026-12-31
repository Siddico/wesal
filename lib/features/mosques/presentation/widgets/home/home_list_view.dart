import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/constants/app_strings.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/utils/location_service.dart';
import 'package:wassal/core/utils/road_distance_service.dart';
import 'package:wassal/core/widgets/empty_state_view.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_announcement_banner.dart';
import 'package:wassal/features/mosques/presentation/widgets/mosque_card.dart';

class HomeListView extends StatelessWidget {
  final ScrollController scrollController;
  final List<MosqueEntity> mosques;
  final bool dbEmpty;
  final double bottomClearance;
  final Future<void> Function() onRefresh;
  final Map<String, dynamic>? activeAnnouncement;
  final VoidCallback onDismissAnnouncement;
  final bool hasUserLocation;
  final LocationStatus locationStatus;
  final VoidCallback onLocationAction;
  final VoidCallback onClearFilters;
  final String? currentUid;
  final double latitude;
  final double longitude;
  final Map<String, RoadEstimate> roadEstimates;
  final bool isLoadingMore;
  final bool hasMore;
  final VoidCallback onLoadMore;

  const HomeListView({
    super.key,
    required this.scrollController,
    required this.mosques,
    required this.dbEmpty,
    required this.bottomClearance,
    required this.onRefresh,
    required this.activeAnnouncement,
    required this.onDismissAnnouncement,
    required this.hasUserLocation,
    required this.locationStatus,
    required this.onLocationAction,
    required this.onClearFilters,
    required this.currentUid,
    required this.latitude,
    required this.longitude,
    required this.roadEstimates,
    required this.isLoadingMore,
    required this.hasMore,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: CustomScrollView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (activeAnnouncement != null)
                SliverToBoxAdapter(
                  child: HomeAnnouncementBanner(
                    announcement: activeAnnouncement!,
                    onDismiss: onDismissAnnouncement,
                  ),
                ),
              if (!hasUserLocation)
                SliverToBoxAdapter(
                  child: HomeLocationBanner(
                    status: locationStatus,
                    onAction: onLocationAction,
                  ),
                ),
              if (mosques.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: bottomClearance * 0.5),
                    child: EmptyStateView(
                      icon: LucideIcons.landmark,
                      title: dbEmpty ? AppStrings.neMosquesFound : 'لا توجد نتائج مطابقة',
                      subtitle: dbEmpty
                          ? 'اضغط على زر (+) بالأسفل لإضافة أول مسجد'
                          : 'جرّب تغيير الفلاتر لعرض المزيد',
                      actionLabel: dbEmpty ? null : 'مسح الفلاتر',
                      onAction: dbEmpty ? null : onClearFilters,
                    ),
                  ),
                )
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.only(top: 4, bottom: 8),
                  sliver: SliverList.builder(
                    itemCount: mosques.length,
                    itemBuilder: (context, index) {
                      final mosque = mosques[index];
                      final isUserMosque = currentUid != null && mosque.createdBy == currentUid;
                      final road = roadEstimates[mosque.id];
                      return RepaintBoundary(
                        child: MosqueCard(
                          mosque: mosque,
                          onTap: () => context.push('/mosque/${mosque.id}'),
                          userLatitude: hasUserLocation ? latitude : null,
                          userLongitude: hasUserLocation ? longitude : null,
                          roadDistanceKm: road?.distanceKm,
                          roadDurationMinutes: road?.durationMinutes,
                          trailing: isUserMosque
                              ? IconButton(
                                  tooltip: 'تعديل',
                                  onPressed: () => context.push('/edit-mosque/${mosque.id}'),
                                  icon: Icon(LucideIcons.pencil, size: 18, color: palette.textSecondary),
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 4, 16, bottomClearance),
                    child: Center(
                      child: isLoadingMore
                          ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.2)))
                          : hasMore
                              ? OutlinedButton.icon(onPressed: onLoadMore, icon: const Icon(LucideIcons.chevronDown, size: 17), label: const Text('عرض المزيد'))
                              : const SizedBox.shrink(),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
