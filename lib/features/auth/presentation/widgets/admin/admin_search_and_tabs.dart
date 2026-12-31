import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:wassal/core/theme/app_colors.dart';
import 'package:wassal/core/widgets/glass_surface.dart';

class AdminSearchAndTabs extends StatelessWidget {
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final TabController tabController;

  const AdminSearchAndTabs({
    super.key,
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.tabController,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final activeBg = context.isDark ? palette.gold : const Color(0xFF0E1D30);
    final activeFg = context.isDark ? const Color(0xFF08111D) : Colors.white;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: GlassSurface(
            borderRadius: BorderRadius.circular(14),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              height: 42,
              child: Row(
                children: [
                  Icon(LucideIcons.search, size: 17, color: palette.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      onChanged: onSearchChanged,
                      style: Theme.of(context).textTheme.bodyMedium,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        hintText: 'ابحث باسم المسجد أو المدينة أو المضيف...',
                        hintStyle: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: palette.textHint),
                      ),
                    ),
                  ),
                  if (searchQuery.isNotEmpty)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: onClearSearch,
                      icon: Icon(LucideIcons.x, size: 16, color: palette.textSecondary),
                    ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: GlassSurface(
            borderRadius: BorderRadius.circular(14),
            padding: const EdgeInsets.all(4),
            child: TabBar(
              controller: tabController,
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(color: activeBg, borderRadius: BorderRadius.circular(10)),
              labelColor: activeFg,
              unselectedLabelColor: palette.textSecondary,
              labelPadding: const EdgeInsets.symmetric(horizontal: 2),
              labelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
              unselectedLabelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w500),
              tabs: const [
                Tab(text: 'معلقة'),
                Tab(text: 'منشورة'),
                Tab(text: 'مخفية'),
                Tab(text: 'مرفوضة'),
                Tab(text: 'الكل'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
