import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';
import 'package:wassal/features/mosques/presentation/widgets/home/home_filter_pill.dart';

class HomeTopControls extends StatelessWidget {
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final bool isMapView;
  final ValueChanged<bool> onMapViewChanged;
  final List<String> cities;
  final String? selectedCity;
  final VoidCallback onPickCity;
  final int selectedSorting;
  final ValueChanged<int> onSortingChanged;
  final bool onlyAlwaysDua;
  final VoidCallback onToggleAlwaysDua;
  final bool isSignedIn;
  final bool showMyMosques;
  final VoidCallback onToggleMyMosques;

  const HomeTopControls({
    super.key,
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.isMapView,
    required this.onMapViewChanged,
    required this.cities,
    required this.selectedCity,
    required this.onPickCity,
    required this.selectedSorting,
    required this.onSortingChanged,
    required this.onlyAlwaysDua,
    required this.onToggleAlwaysDua,
    required this.isSignedIn,
    required this.showMyMosques,
    required this.onToggleMyMosques,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Column(
        children: [
          GlassSurface(
            borderRadius: BorderRadius.circular(16),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              height: 44,
              child: Row(
                children: [
                  Icon(LucideIcons.search, size: 18, color: palette.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      onChanged: onSearchChanged,
                      textInputAction: TextInputAction.search,
                      style: Theme.of(context).textTheme.bodyMedium,
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        hintText: 'ابحث باسم المسجد أو الحي أو المدينة...',
                        hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.textHint),
                      ),
                    ),
                  ),
                  if (searchQuery.isNotEmpty)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'مسح البحث',
                      onPressed: onClearSearch,
                      icon: Icon(LucideIcons.x, size: 16, color: palette.textSecondary),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          GlassSurface(
            borderRadius: BorderRadius.circular(16),
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                Expanded(
                  child: HomeViewToggleButton(
                    selected: !isMapView,
                    icon: LucideIcons.list,
                    label: 'القائمة',
                    onTap: () => onMapViewChanged(false),
                  ),
                ),
                Expanded(
                  child: HomeViewToggleButton(
                    selected: isMapView,
                    icon: LucideIcons.map,
                    label: 'الخريطة',
                    onTap: () => onMapViewChanged(true),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                if (cities.isNotEmpty) ...[
                  HomeFilterPill(label: selectedCity ?? 'كل المدن', icon: LucideIcons.mapPin, selected: selectedCity != null, onTap: onPickCity),
                  const SizedBox(width: 8),
                ],
                HomeFilterPill(label: 'الأقرب', icon: LucideIcons.navigation, selected: selectedSorting == 0, onTap: () => onSortingChanged(0)),
                const SizedBox(width: 8),
                HomeFilterPill(label: 'الأعلى تقييماً', icon: LucideIcons.star, selected: selectedSorting == 1, onTap: () => onSortingChanged(1)),
                const SizedBox(width: 8),
                HomeFilterPill(label: 'يدعو دائماً', icon: LucideIcons.heartHandshake, selected: onlyAlwaysDua, goldIconWhenIdle: true, onTap: onToggleAlwaysDua),
                if (isSignedIn) ...[
                  const SizedBox(width: 8),
                  HomeFilterPill(label: 'مساجدي', icon: LucideIcons.landmark, selected: showMyMosques, onTap: onToggleMyMosques),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
