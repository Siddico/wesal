import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/constants/app_strings.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/empty_state_view.dart';
import 'package:wassal/core/widgets/mosque_card_skeleton.dart';
import 'package:wassal/features/mosques/domain/entities/mosque_entity.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_city_picker_sheet.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_data_controller.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_list_view.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_map_view.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_top_controls.dart';

class HomeExploreTab extends StatelessWidget {
  final HomeDataController data;
  final MapController mapController;
  final ScrollController scrollController;
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final bool isMapView;
  final ValueChanged<bool> onMapViewChanged;
  final List<String> cities;
  final String? selectedCity;
  final ValueChanged<String?> onSelectCity;
  final int selectedSorting;
  final ValueChanged<int> onSortingChanged;
  final bool onlyAlwaysDua;
  final VoidCallback onToggleAlwaysDua;
  final String? currentUid;
  final bool showMyMosques;
  final VoidCallback onToggleMyMosques;
  final List<MosqueEntity> mosques;
  final MosqueEntity? selectedMapMosque;
  final ValueChanged<MosqueEntity?> onSelectMapMosque;
  final double navClearance;
  final VoidCallback onRecenter;
  final Future<void> Function() onRefresh;
  final Map<String, dynamic>? activeAnnouncement;
  final VoidCallback onDismissAnnouncement;
  final VoidCallback onLocationAction;
  final VoidCallback onClearFilters;

  const HomeExploreTab({
    super.key,
    required this.data, required this.mapController, required this.scrollController,
    required this.searchController, required this.searchQuery, required this.onSearchChanged,
    required this.onClearSearch, required this.isMapView, required this.onMapViewChanged,
    required this.cities, required this.selectedCity, required this.onSelectCity,
    required this.selectedSorting, required this.onSortingChanged, required this.onlyAlwaysDua,
    required this.onToggleAlwaysDua, required this.currentUid, required this.showMyMosques,
    required this.onToggleMyMosques, required this.mosques, required this.selectedMapMosque,
    required this.onSelectMapMosque, required this.navClearance, required this.onRecenter,
    required this.onRefresh, required this.activeAnnouncement, required this.onDismissAnnouncement,
    required this.onLocationAction, required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HomeTopControls(
          searchController: searchController, searchQuery: searchQuery, onSearchChanged: onSearchChanged,
          onClearSearch: onClearSearch, isMapView: isMapView, onMapViewChanged: onMapViewChanged,
          cities: cities, selectedCity: selectedCity,
          onPickCity: () => showHomeCityPickerSheet(context: context, cities: cities, selectedCity: selectedCity, onSelected: onSelectCity),
          selectedSorting: selectedSorting, onSortingChanged: onSortingChanged, onlyAlwaysDua: onlyAlwaysDua,
          onToggleAlwaysDua: onToggleAlwaysDua, isSignedIn: currentUid != null, showMyMosques: showMyMosques,
          onToggleMyMosques: onToggleMyMosques,
        ),
        Expanded(
          child: data.isInitialLoading
              ? ListView.builder(padding: EdgeInsets.only(top: 6, bottom: navClearance), itemCount: 5, itemBuilder: (_, _) => const MosqueCardSkeleton())
              : data.loadError != null
                  ? EmptyStateView(
                      icon: LucideIcons.wifiOff,
                      title: AppStrings.errorLoadingMosques,
                      subtitle: data.loadError,
                      accent: context.palette.danger,
                      actionLabel: AppStrings.retry,
                      onAction: onRefresh,
                    )
                  : isMapView
                      ? HomeMapView(
                          mapController: mapController, mosques: mosques, hasUserLocation: data.hasUserLocation,
                          latitude: data.latitude, longitude: data.longitude, selectedMosque: selectedMapMosque,
                          onSelectMosque: onSelectMapMosque, bottomClearance: navClearance, onRecenter: onRecenter,
                        )
                      : HomeListView(
                          scrollController: scrollController, mosques: mosques, dbEmpty: data.loadedMosques.isEmpty,
                          bottomClearance: navClearance, onRefresh: onRefresh, activeAnnouncement: activeAnnouncement,
                          onDismissAnnouncement: onDismissAnnouncement, hasUserLocation: data.hasUserLocation,
                          locationStatus: data.locationStatus, onLocationAction: onLocationAction,
                          onClearFilters: onClearFilters, currentUid: currentUid, latitude: data.latitude,
                          longitude: data.longitude, roadEstimates: data.roadEstimates,
                          isLoadingMore: data.isLoadingMore, hasMore: data.hasMore, onLoadMore: data.loadNextPage,
                        ),
        ),
      ],
    );
  }
}
